#' Set Names of an Object
#'
#' Similar to [stats::setNames()], but with more features.
#'   You can specify names in the following ways:
#'     * a character vector (recycled if `length(nms) != length(x)`)
#'     * a function to be applied to names of `x`
#'     * via `...` if not passing a function, `c(nms, ...)`
#'
#' @param x An R object to name.
#' @param nms The names to apply to `x`. If empty, names
#'   are "self" applied. Alternatively a function
#'   to be applied to the names.
#' @param ... Arguments passed to `nms` if a function.
#'
#' @examples
#' set_Names(head(letters), head(LETTERS)) # apply names
#'
#' set_Names(head(letters))                # names self
#'
#' set_Names(head(letters), toupper)       # apply fn
#'
#' set_Names(set_Names(head(letters)), NULL)     # NULL always removes names
#'
#' set_Names(head(letters), "foo")               # repeat to length
#'
#' set_Names(head(letters), c("foo", "bar"))     # repeat to length
#'
#' set_Names(head(letters), "foo", "bar", "baz") # repeat to length via `...`
#' @export
set_Names <- function(x, nms = x, ...) {

  if ( is.null(nms) ) {
    return(structure(x, names = NULL))
  }

  if ( is.function(nms) ) {
    nms <- nms(names(x) %||% x, ...)
  } else {
    nms  <- as.character(nms)
    dots <- list(...)
    if ( length(dots) > 0L ) {
      nms <- c(nms, unlist(dots, use.names = FALSE))
    }
  }

  # zero-length names gave all-`NA` names via `rep_len()`; to remove names
  # use `nms = NULL`
  if ( length(nms) == 0L && length(x) > 0L ) {
    stop("`nms` must not have length zero; use `NULL` to remove names.",
         call. = FALSE)
  }

  if (  length(nms) != length(x) ) {
    nms <- rep_len(nms, length(x))
  }
  structure(x, names = nms)
}
