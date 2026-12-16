#' Write to a Text File
#'
#' Writes as UTF-8 encoding and with `\n` line
#'   endings on UNIX systems and `\r\n` on Windows.
#'   This avoids some of the unintended side-effects of
#'   `usethis::write_over()` with R-projects.
#'
#' @inheritParams usethis::write_over
#'
#' @param overwrite `logical(1)`. If file exists, over-write it?
#'
#' @export
write_text <- function(path, lines, overwrite = FALSE) {
  stopifnot(
    "`path` must be a character path to a file." =
      is.character(path) && length(path) == 1L && !is.na(path),
    "`lines` must be a character of text to write." = is.character(lines),
    "`lines` must be a character of text to write." = length(lines) > 0L
  )
  path <- path.expand(path)
  # "Writing <path>" was shown, then `file()` failed with "cannot open the
  # connection" and a warning, if the directory did not exist
  if ( !dir.exists(dirname(path)) ) {
    stop("The directory ", value(dirname(path)), " does not exist.",
         call. = FALSE)
  }
  if ( !overwrite && file.exists(path) ) {
    signal_oops(value(path), "already exists. Leaving as is.")
    return(invisible(FALSE))
  }
  signal_done("Writing", value(path))
  eol <- eol_for(.Platform$OS.type)
  con <- file(path, open = "wb", encoding = "utf-8")
  on.exit(close(con))
  lines <- gsub("\r?\n", eol, lines)
  writeLines(enc2utf8(lines), con, sep = eol, useBytes = TRUE)
  invisible(TRUE)
}

#' @describeIn write_text
#'   a convenient wrapper to [readLines()] with default
#'   UTF-8 encoding for reading text into an R session.
#'
#' @inheritParams base::readLines
#'
#' @export
read_text <- function(path, n = -1L) {
  base::readLines(path, n = n, encoding = "UTF-8", warn = FALSE)
}

#' @describeIn write_text
#'   write the contents of a data frame to a *LaTeX* table.
#'
#' @inheritParams rownames
#'
#' @param append `logical(1)`. See [write.table()].
#'
#' @param include_rn `logical(1)`. Should the row names
#'   (if present) of `data` be included?
#'   Passed to [write.table()] as `row.names =` parameter.
#'
#' @param rn_label `character(1)`. If row names are to be
#'   included, the column title to be used.
#'
#' @param caption `character(1)`. A caption for the table
#'   once in *LaTeX* format.
#'
#' @param long `logical(1)`. Should the table be written
#'   in long format. Better for very data frames with
#'   many rows.
#'
#' @param ... Arguments passed to [write.table()].
#'
#' @export
write_latex_tbl <- function(data, path, append = FALSE, include_rn = TRUE,
                            rn_label = "", caption = NULL, long = FALSE,  ...) {

  stopifnot(is.data.frame(data))
  # divert all `cat()` / `write.table()` output to `path`; sink() on exit
  # also runs if an error occurs, so the sink stack is never left unbalanced
  sink(path, append = append)   # nolint: undesirable_linter.
  on.exit(sink())               # nolint: undesirable_linter.

  table <- ifelse(long, "longtable", "tabular")

  # names and row names are escaped here; character cells further below
  names(data) <- tex_escape(names(data))
  data <- set_rn(data, tex_escape(rownames(data)))

  nc <- ifelse(include_rn, ncol(data), ncol(data) - 1L)
  cols <-  paste0("l", strrep("c", nc))
  col_nms <- names(data)
  if ( include_rn ) {
    col_nms <- c(rn_label, col_nms)
  }
  spr_s   <- paste(col_nms, collapse = "} & \\textbf{")
  spr_fmt <- "\\hline\n\\textbf{%s} \\\\\n\\hline\n"
  header  <- sprintf(spr_fmt, spr_s)

  cat(sprintf("\\begin{%s}{", table), cols, "}\n", sep = "")

  if ( !is.null(caption) ) {
    sprintf("\\multicolumn{%i}{c}", nchar(cols)) |>
      paste0("\n{\\small \\textbf{\\tablename\\ ") |>
      paste0("\\thetable{} -- ", caption, "}} \\\\\n") |>
      cat()
  }

  cat(header)

  if ( long ) {
    cat("\\endfirsthead\n\n")
    sprintf("\\multicolumn{%i}{c}", nchar(cols)) |>
      paste0("\n{{\\tablename\\ \\thetable{} -- ") |>
      paste0("continued from previous page}} \\\\\n") |>
      cat()
    cat(header)
    cat("\\endhead\n\n")
  }

  do_sci <- function(x) abs(min(x, na.rm = TRUE)) < 0.001
  dbl_idx <- which(vapply(data, function(x) !is_int_vec(x) && is.numeric(x), NA))
  for ( i in dbl_idx ) {
    data[[i]] <- format(data[[i]], nsmall = 2L, digits = 3L,
                        scientific = do_sci(data[[i]]))
  }

  fct_idx <- which(vapply(data, is.factor, NA))
  for ( i in fct_idx ) {
    data[[i]] <- as.character(data[[i]])
  }

  chr_idx <- which(vapply(data, is.character, NA))
  for ( i in chr_idx ) {
    data[[i]] <- tex_escape(data[[i]])
  }

  write.table(data, sep = " & ", quote = FALSE, col.names = FALSE,
              row.names = include_rn, eol = "\\\\\n", ...)
  cat(sprintf("\\hline\n\\end{%s}\n", table))
  invisible(path)
}

# Escape the characters LaTeX treats as special, in a single pass so that
# the backslashes added are not escaped again. Before, only "_" (names)
# and "%" (character cells) were escaped, so "x_y" or "a&b" in a cell
# produced a table that failed to compile.
tex_escape <- function(x) {
  map <- c(
    "\\" = "\\textbackslash{}", "&" = "\\&", "%" = "\\%", "$" = "\\$",
    "#" = "\\#", "_" = "\\_", "{" = "\\{", "}" = "\\}",
    "~" = "\\textasciitilde{}", "^" = "\\textasciicircum{}"
  )
  na   <- is.na(x)
  hits <- gregexpr("[\\\\&%$#_{}~^]", x)
  regmatches(x, hits) <- lapply(regmatches(x, hits), function(.m) unname(map[.m]))
  x[na] <- NA_character_   # `regmatches<-` turns NA into "NA"
  x
}

# Line ending for an OS type; a function so both can be tested on one OS
eol_for <- function(os) {
  switch(tolower(os), windows = "\r\n", "\n")
}
