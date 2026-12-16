#' Convert R Objects to a Tibble
#'
#' Attempt to "smartly" convert an arbitrary object
#'   into a `tibble` (`tbl_df`) object while keeping the dimensions
#'   of the same style. Formerly `convert2df()`, which returned a
#'   `data.frame`.
#'
#' @param x One of the following classes:
#'   * `data.frame`
#'   * `list`
#'   * `table`
#'   * `matrix`
#'   * `numeric`
#'   * `integer`
#'   * `factor`
#'   * `character`
#'
#' @return `x`, converted into a `tibble`. Row names of a matrix or
#'   table (and of a `data.frame`) are kept as row names.
#' @author Stu Field
#' @seealso [tibble::as_tibble()], [as.data.frame()]
#'
#' @examples
#' # Compare outputs:
#'
#' # Character
#' char <- head(letters, 10)
#' char
#'
#' as.data.frame(char)
#' convert_to_tbl(char)
#'
#' # table
#' tab <- table(sample(c("A", "B"), 30, replace = TRUE))
#' tab
#'
#' as.data.frame(tab)
#' convert_to_tbl(tab)
#'
#' # matrix
#' mat <- matrix(1:9, ncol = 3L)
#' mat
#'
#' as.data.frame(mat)
#' convert_to_tbl(mat)
#' @export
convert_to_tbl <- function(x) UseMethod("convert_to_tbl")


#' @noRd
#' @export
convert_to_tbl.default <- function(x) {
  stop(
    paste("No method available for class:", value(class(x))),
    call. = FALSE
  )
}

#' @noRd
#' @export
convert_to_tbl.data.frame <- function(x) {
  if ( inherits(x, "tbl_df") ) {
    warning(
      paste("`x` is already a `tibble`. Returning",
            value(deparse(substitute(x)))),
      call. = FALSE
    )
    return(x)
  }
  tibble::as_tibble(x, rownames = NA)
}

#' @noRd
#' @export
convert_to_tbl.list <- function(x) {
  tibble::as_tibble(data.frame(x))
}

#' @noRd
#' @export
convert_to_tbl.table <- function(x) {
  if ( length(dim(x)) == 1L ) {
    convert_to_tbl(c(x))       # convert to integer with `c()`
  } else {
    convert_to_tbl(unclass(x)) # unclass >> 'matrix'
  }
}

#' @noRd
#' @export
convert_to_tbl.matrix <- function(x) {
  nms <- dimnames(x)
  res <- as.data.frame(x, row.names = nms[[1L]])
  # without column names, `names<-` with NULL gave blank column names;
  # keep the `V1`, `V2`, ... defaults of `as.data.frame()` instead
  if ( !is.null(nms[[2L]]) ) {
    names(res) <- nms[[2L]]
  }
  tibble::as_tibble(res, rownames = NA)   # NA: keep the row names
}

#' @noRd
#' @export
convert_to_tbl.numeric <- function(x) {
  # Default names `v1`, `v2`, ... fill in any missing or blank names.
  # (`paste0("v", integer(0))` is "v", not character(0), which made
  # zero-length input fail when the names were set). A tibble does not
  # allow blank names at all.
  nms   <- names(x) %||% character(length(x))
  blank <- is.na(nms) | nms == ""
  nms[blank] <- paste0("v", seq_along(x))[blank]
  tibble::as_tibble(structure(data.frame(as.list(x)), names = nms))
}

#' @noRd
#' @export
convert_to_tbl.factor <- function(x) {
  # `as.character()` drops the names; put them back so a named factor
  # keeps them, and an unnamed one gets the default `v1`, `v2`, ...
  chr <- structure(as.character(x), names = names(x))
  structure(convert_to_tbl(chr), levels = levels(x))
}

#' @noRd
#' @export
convert_to_tbl.character <- function(x) convert_to_tbl.numeric(x)

#' @noRd
#' @export
convert_to_tbl.logical <- function(x) convert_to_tbl.numeric(x)

#' @noRd
#' @export
convert_to_tbl.integer <- function(x) convert_to_tbl.numeric(x)
