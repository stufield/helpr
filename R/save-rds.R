#' Save Compressed `*.rds` File
#'
#' A thin wrapper around [saveRDS()] that ensures two things:
#' \itemize{
#'   \item The path extension is consistent and lowercase `*.rds`
#'   \item The compression used is `"xz"`, which is often optimal
#'         for proteomic data
#' }
#'
#' @inheritParams base::saveRDS
#' @inheritParams base::save
#'
#' @return Returns `file`, invisibly.
#'
#' @examples
#' \dontrun{
#' # all are the same
#' save_rds(x, "outfile.rds")
#' save_rds(x, "outfile.RDS")
#' save_rds(x, "outfile.Rds")
#'
#' # similar functionality for rda
#' # as with `save()`, must specify file argument explicitly
#' save_rda(x, file = "outfile.rda")
#'
#' # determine the compression ('xz')
#' get_compression("outfile.rda")
#' }
#' @export
save_rds <- function(object, file) {
  # a vector `file` failed in an `if ()` with "the condition has length > 1"
  stopifnot("`file` must be a single path." = is_chr(file) && !is.na(file))
  ext <- file_ext(file)
  if ( "rds" != tolower(ext) ) {
    stop(paste("Incorrect file extension to `*.rds` file:", value(ext)), call. = FALSE)
  }
  file_ext(file) <- tolower(ext)
  con  <- xzfile(file)
  on.exit(close(con))
  saveRDS(object, con)
  invisible(file)
}

#' @describeIn save_rds
#'   similar to [save_rds()], but for saving
#'   serialized `*.rda` compressed files.
#' @export
save_rda <- function(..., file) {
  stopifnot("`file` must be a single path." = is_chr(file) && !is.na(file))
  ext <- file_ext(file)
  if ( "rda" != tolower(ext) ) {
    stop(paste("Incorrect file extension to `*.rda` file:",
               value(ext)), call. = FALSE)
  }
  file_ext(file) <- tolower(ext)
  con  <- xzfile(file)
  on.exit(close(con))
  save(..., file = con, envir = parent.frame(n = 1))
  invisible(file)
}

#' @describeIn save_rds
#'   determine the type of compression for a
#'   serialized binary file.
#' @export
get_compression <- function(file) {
  # a missing file gave a warning plus "cannot open the connection"
  stopifnot("`file` must be a single path." = is_chr(file) && !is.na(file))
  if ( !file.exists(file) || dir.exists(file) ) {
    stop("File not found: ", value(file), call. = FALSE)
  }
  magic <- readBin(file, what = "raw", n = 5)
  if ( all(magic[1:2] == c(31, 139)) ) {
    "gzip"
  } else if ( rawToChar(magic[1:3]) == "BZh" ) {
    "bzip2"
  } else if ( magic[1L] == 253 && rawToChar(magic[2:5L]) == "7zXZ" ) {
    "xz"
  } else if ( grepl("RD[ABX][1-9]", rawToChar(magic), useBytes = TRUE) ) {
    "none"   # uncompressed `save()`/`.rda`: "RDX3\n" etc.
  } else if ( length(magic) >= 2L && magic[1L] %in% as.raw(c(0x41, 0x42, 0x58)) &&
              magic[2L] == as.raw(0x0a) ) {
    "none"   # uncompressed `saveRDS()`: "X\n" (binary), "A\n" (ascii), "B\n"
  } else {
    "unknown"
  }
}
