#' All Values Same
#'
#' Returns a boolean testing if all values of a vector
#'   are identical. This function does NOT compare two independent
#'   vectors. Use `isTRUE(all.equal())` for such comparisons.
#'
#' @param x A vector of values. Can be one of:
#'   `numeric`, `character`, `factor`, or `logical`.
#'   If the vector is type `double` and NA values are present,
#'   they are first removed. For `character` (and `factor`)
#'   an `NA` is a value of its own, so any `NA` gives `FALSE`.
#'   An empty vector, or one with only `NA` values (`double`),
#'   gives `FALSE`.
#' @return `logical(1)`.
#' @author Stu Field
#' @seealso [rep()], [isTRUE()], [all.equal()]
#' @examples
#' rep_lgl(1:4)
#'
#' rep_lgl(rep(5, 10))
#'
#' rep_lgl(rep("A", 10))
#'
#' rep_lgl(letters)
#'
#' rep_lgl(c(TRUE, TRUE, TRUE))
#'
#' rep_lgl(c(TRUE, TRUE, FALSE))
#' @export
rep_lgl <- function(x) UseMethod("rep_lgl")


#' @noRd
#' @export
rep_lgl.numeric <- function(x) {
  x <- x[!is.na(x)]   # NaN too
  if ( length(x) == 0L ) {
    return(FALSE)     # nothing to compare; was FALSE, but with 2 warnings
  }
  # equal, or within a tolerance for doubles. `x == x[1L]` is needed too:
  # `Inf - Inf` is `NaN`, so `rep_lgl(c(Inf, Inf))` was FALSE
  isTRUE(all(x == x[1L] | abs(x - x[1L]) < sqrt(.Machine$double.eps)))
}

#' @noRd
#' @export
rep_lgl.character <- function(x) {
  # `NA` is a value here: any `NA` makes the result FALSE (see ?rep_lgl)
  length(x) > 0L && isTRUE(all(x == x[1L]))
}

#' @noRd
#' @export
rep_lgl.factor <- function(x) {
  rep_lgl(as.character(x))
}

#' @noRd
#' @export
rep_lgl.logical <- function(x) {
  rep_lgl(as.numeric(x))
}
