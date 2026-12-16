#' File System Utilities
#'
#' Generalized file system utilities and operations customized for
#'   data structures.
#'   It was heavily influenced by the
#'   \pkg{fs} package: \url{https://github.com/r-lib/fs}.
#'
#' @name filesystem
#'
#' @param file,x,dir A file-system location, directory, or path.
#'   Vectorized paths are allowed where possible.
NULL


#' @describeIn filesystem
#'   Construct a path to a file.
#'
#' @param ext,value An optional extension to append to the generated path.
#'
#' @param ... Character vectors to construct paths, `length == 1`
#'   values are recycled as appropriate too complete pasting.
#'   Alternatively, arguments passed to [dir()] (for [ls_dir()]).
#'
#' @examples
#' # paths
#' helpr_path("foo", "bar", "baz")    # no ext
#'
#' helpr_path("foo", "bar", "baz", ext = "zip")  # ext
#'
#' helpr_path("foo", letters[1:3], ext = "txt")  # recycled args
#'
#' @export
helpr_path <- function(..., ext = "") {
  args <- list(...)
  stopifnot(
    "All '...' must be character." = all(vapply(args, is.character, NA))
  )
  # any zero-length input gives a zero-length path, as in `file.path()`;
  # `paste()` would silently treat it as "" and return e.g. "/a"
  if ( length(args) > 0L && any(lengths(args) == 0L) ) {
    return(as_helpr_path(character(0)))
  }
  # find NAs *before* pasting; searching the pasted string for "NA"
  # wrongly flagged real paths containing it, e.g. "DATA/NAME.csv"
  n  <- max(0L, lengths(args))
  na <- Reduce(`|`, lapply(args, function(.x) is.na(rep_len(.x, n))), logical(n))
  args$sep <- .Platform$file.sep
  res <- do.call(paste, args)
  res[na] <- NA_character_
  if ( !missing(ext) ) {
    set_file_ext(res, ext)
  } else {
    as_helpr_path(res)
  }
}

#' @noRd
#' @export
print.helpr_path <- function(x, ..., max = getOption("max.print")) {
  x <- x[seq_len(min(length(x), max))]
  if ( length(x) == 0L ) {
    print(character(0))
  }
  cat(multicol(colorize_paths(x)), sep = "")
  invisible(x)
}

#' @describeIn filesystem
#'   Coerce to a `helpr_path` object.
#'
#' @export
as_helpr_path <- function(x) {
  x <- enc2utf8(as.character(x))
  x <- gsub("/+", "/", x)   # nuke duplicate slashes
  names(x) <- x
  structure(x, class = c("helpr_path", "character"))
}

#' @noRd
#' @export
`+.helpr_path` <- function(e1, e2) {
  join_path(e1, e2)
}

#' @noRd
#' @export
`/.helpr_path` <- function(e1, e2) {
  join_path(e1, e2)
}

#' @noRd
#' @export
`[.helpr_path` <- function(x, i, ...) {
  as_helpr_path(NextMethod("["))
}

#' @noRd
#' @export
`[[.helpr_path` <- function(x, i, ...) {
  as_helpr_path(NextMethod("["))
}

# Join 2 paths with "/", as `helpr_path()` does: a missing part gives `NA`
# (was "a/NA") and a zero-length part gives a zero-length path (was "a/").
join_path <- function(e1, e2) {
  e1 <- path.expand(e1)
  if ( length(e1) == 0L || length(e2) == 0L ) {
    return(as_helpr_path(character(0)))
  }
  n <- max(length(e1), length(e2))
  x <- paste0(e1, "/", e2)
  x[is.na(rep_len(e1, n)) | is.na(rep_len(e2, n))] <- NA_character_
  as_helpr_path(x)
}

pillar_shaft.helpr_path <- function(x, ..., min_width = 15) {
  pillar::new_pillar_shaft_simple(colorize_paths(x), ..., min_width = min_width)
}



#' @describeIn filesystem
#'   Test if location is a directory.
#'
#' @examples
#' # directories
#' ls_dir()
#'
#' is.dir(ls_dir())
#'
#' info_dir()
#'
#' @export
is.dir <- function(x) {
  info <- file.info(x, extra_cols = FALSE)
  res  <- !is.na(info$isdir) & info$isdir
  names(res) <- x
  res
}

#' @describeIn filesystem
#'   List the directory contents. As [fs::dir_ls()], it is an error if
#'   `dir` does not exist or is not a directory.
#'
#' @param regexp A regular expression, e.g. "`[.]csv$`",
#'   see the `pattern` argument to [dir()]. Files are
#'   collated according to `"C"` locale rules, so that
#'   they are ordered consistently with [fs::dir_ls()].
#'
#' @param all If `TRUE` hidden files are also returned.
#'
#' @export
ls_dir <- function(dir = ".", regexp = NULL, all = FALSE, ...) {
  # `full.names = dir != "."` (below) is a single value: a vector of
  # directories gave only the first one's prefix, so paths of the others
  # came back without their directory
  stopifnot(
    "`dir` must be a single directory path." =
      is.character(dir) && length(dir) == 1L && !is.na(dir)
  )
  # As `fs::dir_ls()` (and its ENOENT/ENOTDIR errors): a missing directory,
  # or a file, is an error. `dir()` returned an empty result for both, so a
  # typo in `dir` looked like an empty directory.
  if ( !file.exists(path.expand(dir)) ) {
    stop("The directory ", value(dir), " does not exist.", call. = FALSE)
  }
  if ( !dir.exists(path.expand(dir)) ) {
    stop(value(dir), " is not a directory.", call. = FALSE)
  }
  # "C" collation orders files identically across platforms; the user's
  # locale is restored on exit, also if dir() errors
  old <- Sys.getlocale("LC_COLLATE")
  Sys.setlocale("LC_COLLATE", "C")   # nolint: undesirable_linter.
  on.exit(Sys.setlocale("LC_COLLATE", old))   # nolint: undesirable_linter.
  dir(
    path.expand(dir),
    pattern = regexp,
    all.files = all,
    full.names = dir != ".",   # consistent with `fs`
    include.dirs = TRUE,
    no.. = TRUE, ...
  ) |> as_helpr_path()
}

#' @describeIn filesystem
#'   Lists the directory contents similar to `ls -l`.
#'
#' @export
info_dir <- function(dir = ".", ...) {
  x <- ls_dir(dir, ...)
  if ( length(x) == 0L ) {
    # was `character(0)`: a different type to the tibble of a non-empty
    # directory, so e.g. `info_dir(d)$size` failed for an empty `d`
    return(
      tibble::tibble(
        path = as_helpr_path(character(0)), type = character(0),
        size = as_helpr_bytes(numeric(0)), permissions = character(0),
        modified = .POSIXct(numeric(0)), user = character(0),
        group = character(0), changed = .POSIXct(numeric(0)),
        accessed = .POSIXct(numeric(0))
      )
    )
  }
  tbl <- file.info(x)[, c("size", "isdir", "mode", "ctime",
                          "mtime", "atime", "uname", "grname")]
  names(tbl) <- c("size", "isdir", "permissions", "changed", "modified",
                  "accessed", "user", "group")
  tbl <- rn2col(tbl, "path")
  tbl$path <- as_helpr_path(tbl$path)   # use S3 print
  tbl$size <- as_helpr_bytes(tbl$size)  # use S3 print
  tbl$type <- ifelse(tbl$isdir, "directory", "file")
  tbl$type[Sys.readlink(x) != ""] <- "symlink"
  tbl$permissions <- as_symperm(tbl$permissions)
  tbl <- tbl[, c("path", "type", "size", "permissions", "modified",
                 "user", "group", "changed", "accessed")]
  tibble::as_tibble(tbl)
}


#' @describeIn filesystem
#'   Extracts the file extension from a file path.
#'
#' @examples
#' # extensions
#' file_ext("foo.txt")
#'
#' rm_file_ext("foo/bar.txt")
#'
#' set_file_ext("foo/bar.csv", "tsv")
#' set_file_ext(c("foo.txt", NA, "bar.csv"), "R")   # NAs unchanged & 'R' recycled
#'
#' x <- "foo.txt"
#' file_ext(x) <- "csv"
#' x
#' @export
file_ext <- function(file) {
  if ( length(file) == 0L ) {
    return(character(0))
  }
  ext <- capture(file, "(?<!^|[.]|/)[.]([^.]+)$")[[1L]]
  ifelse(is.na(ext), "", ext)
}

#' @describeIn filesystem
#'   Replaces an existing extension. See [set_file_ext()].
#'
#' @export
`file_ext<-` <- function(file, value) {
  set_file_ext(file, value)
}

#' @describeIn filesystem
#'   Removes the file extension from a file path.
#'
#' @export
rm_file_ext <- function(file) {
  file <- sub("[.](gz|bz2|xz)$", "", file)
  sub("([^.]+)\\.[[:alnum:]]+$", "\\1", file)
}

#' @describeIn filesystem
#'   Replaces the existing file extension with `ext`.
#'   Extensions of `length == 1` are recycled.
#'
#' @export
set_file_ext <- function(file, ext) {
  stopifnot(is.character(ext), !is.na(ext))
  if ( length(ext) > 1L && length(file) != length(ext) ) {
    stop(
      "The `ext` length must match the number of files provided. ",
      value(length(file)), " != ", value(length(ext)), ".", call. = FALSE
    )
  }
  if ( typeof(file) == "list" ) file <- unlist(file)
  file <- rm_file_ext(file)
  ext  <- sub("[.]", "", ext)
  add  <- !is.na(file) & nzchar(ext)
  ext  <- ifelse(add, ext, "")
  dot  <- ifelse(add, ".", "")
  res  <- paste0(file, dot, ext)
  res[is.na(file)] <- NA_character_    # put NAs back
  as_helpr_path(res)
}



# Bytes ----
# `byte_units`, not `units`, which masked `base::units()` inside the package
byte_units <- c("B" = 1, "K" = 1024, "M" = 1024^2, "G" = 1024^3, "T" = 1024^4,
           "P" = 1024^5, "E" = 1024^6, "Z" = 1024^7, "Y" = 1024^8)

#' @describeIn filesystem
#'   Coerce to a `helpr_bytes` object.
#'
#' @export
as_helpr_bytes <- function(x) {
  x <- as.numeric(x)
  structure(x, class = c("helpr_bytes", "numeric"))
}

#' @export
format.helpr_bytes <- function(x, scientific = FALSE, digits = 3,
                            drop0trailing = TRUE, ...) {
  bytes <- unclass(x)
  # Work from the absolute size and keep the exponent in [0, 8]. `log()` of a
  # size below 1 is negative (0.5 gave an exponent of -1, so unit `NA`: "512NA")
  # and of a negative size `NaN` with a warning ("NaNNA"); 0 is `-Inf`.
  exponent <- pmin(pmax(floor(log(abs(bytes), 1024)), 0), length(byte_units) - 1L)
  res  <- round(bytes / 1024^exponent, 2)
  unit <- ifelse(exponent == 0, "B", names(byte_units)[exponent + 1])

  # Zero bytes
  res[bytes == 0]  <- 0
  unit[bytes == 0] <- ""

  # NA and NaN bytes
  res[is.na(bytes)]  <- NA_real_
  res[is.nan(bytes)] <- NaN
  unit[is.na(bytes)] <- ""            # Includes NaN as well

  res <- format(res, scientific = scientific, digits = digits,
                drop0trailing = drop0trailing, ...)
  res <- paste0(res, unit)
  colormap <- function(.x) {
    switch(.x, K = "\033[01;34m", M = "\033[01;31m", G = "\033[01;35m",
               "T" = "\033[01;32m", P = "\033[01;36m", "")
  }
  colors <- vapply(unit, colormap, "", USE.NAMES = FALSE)
  close  <- ifelse(colors == "", "", "\033[0m")
  paste0(colors, res, close)
}

#' @export
print.helpr_bytes <- function(x, ...) {
  y <- format.helpr_bytes(x)
  cat(y, "\n")
  invisible(x)
}

#' @export
sum.helpr_bytes <- function(x, ...) {
  as_helpr_bytes(NextMethod())
}

#' @export
min.helpr_bytes <- function(x, ...) {
  as_helpr_bytes(NextMethod())
}

#' @export
max.helpr_bytes <- function(x, ...) {
  as_helpr_bytes(NextMethod())
}

#' @export
`[.helpr_bytes` <- function(x, i, ...) {
  as_helpr_bytes(NextMethod("["))
}

#' @export
`[[.helpr_bytes` <- function(x, i, ...) {
  as_helpr_bytes(NextMethod("[["))
}

pillar_shaft.helpr_bytes <- function(x, ...) {
  pillar::new_pillar_shaft_simple(format.helpr_bytes(x), align = "right", ...)
}


# file utils ----

# From gaborcsardi/crayon/R/utils.r
multicol <- function(x) {
  if ( length(x) == 0L ) {
    return(character(0))
  }
  xs <- vapply(x, rm_style, "", USE.NAMES = FALSE)
  max_len <- max(nchar(xs, keepNA = FALSE)) + 1
  screen_width <- getOption("width")
  num_cols <- min(length(x), max(trunc(screen_width / max_len), 1L))
  if ( num_cols > 1 ) {
    pad <- max_len - nchar(xs, keepNA = FALSE)
    x   <- paste0(x, strrep(" ", pad))
  }
  num_rows <- ceiling(length(x) / num_cols)
  x  <- c(x, rep("", num_cols * num_rows - length(x)))
  xm <- matrix(x, ncol = num_cols, byrow = TRUE)
  paste0(apply(xm, 1, paste0, collapse = ""), "\n")
}

# x = a triplet of codes in octal format, e.g. "755", see [file.mode()]
# convert to symbol permissions
as_symperm <- function(x) {
  y <- sprintf("%o", as.octmode(x))
  y <- substr(y, nchar(y) - 2L, nchar(y))
  y <- strsplit(y, "")
  res <- lapply(y, function(.m) vapply(.m, oct2sym, ""))
  unlist(lapply(res, paste, collapse = ""))
}

# s = a single element of the file permissions; e.g. "6"
oct2sym <- function(s) {
  stopifnot(s >= 0 && s <= 7)
  s <- as.character(s)
  switch(s, "0" = "---", "1" = "--x", "2" = "-w-", "3" = "-wx",
         "4" = "r--", "5" = "r-x", "6" = "rw-", "7" = "rwx")
}

# Add color a vector of paths
colorize_paths <- function(paths) {
  ext    <- file_ext(basename(paths))
  green  <- "\033[32m"
  red    <- "\033[01;31m"
  yellow <- "\033[33m"
  blue   <- "\033[01;34m"
  cyan   <- "\033[01;36m"
  magenta  <- "\033[01;35m"
  colormap <- c(ADat = red, adat = red, zip = red, sh = red,
                bz = red, gz = red, png = blue, jpeg = blue, tiff = blue,
                py = yellow, json = yellow,
                R = green, Rmd = green, md = green, yml = green)
  colors <- colormap[ext]
  colors[is.na(colors)] <- ""
  colors[grepl("^\\.", paths)] <- magenta     # do this first
  colors[is.dir(paths)]        <- blue
  colors[Sys.readlink(paths) != ""] <- cyan   # do this last
  close <- ifelse(colors == "", "", "\033[0m")
  paste0(colors, paths, close)
}
