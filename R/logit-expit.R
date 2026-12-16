#' `Logit` and `Expit` Transformations
#'
#' `logit()` computes the binary logit function.
#'   This is a simple wrapper for `stats::qlogis()`
#'   with default input arguments.
#'
#' @rdname logit
#'
#' @param x `numeric(n)`.
#' @return A `numeric(n)` corresponding to transformed `x`.
#'
#' @examples
#' x <- stats::runif(n = 100L)
#' logit(x)
#'
#' @importFrom stats qlogis runif
#' @export
logit <- function(x) {

  # `is.double()`, not `inherits(x, "numeric")`: the latter is FALSE for
  # matrices and arrays (class is c("matrix", "array")), which `qlogis()`
  # handles fine. Integers are still rejected on purpose; only 0L and 1L
  # are valid probabilities, and both give infinite values.
  stopifnot("`x` must be numeric." = is.double(x))

  if ( any(is.nan(x)) ) {
    warning("`x` contains NaNs.", call. = FALSE)
  }

  if ( any(is.na(x) & !is.nan(x)) ) {
    warning("`x` contains NAs.", call. = FALSE)
  }

  result <- collect_warnings(stats::qlogis(p = x))

  if ( length(result$warnings) != 0L ) {
    warning(result$warnings, call. = FALSE)
  }

  if ( any(is.infinite(result$result)) ) {
    warning("Some values are infinite.", call. = FALSE)
  }

  result$result
}

#' Logit and Expit Transformations
#'
#' `expit()` computes the logistic function. This is a
#'   simple wrapper for `stats::plogis()` with
#'   default input arguments.
#'
#' @rdname logit
#'
#' @examples
#' x <- stats::rnorm(n = 100L)
#' expit(x)
#' @importFrom stats plogis rnorm
#' @export
expit <- function(x) {

  stopifnot("`x` must be numeric." = is.numeric(x))

  if ( any(is.nan(x)) ) {
    warning("`x` contains NaNs.", call. = FALSE)
  }

  if ( any(is.na(x) & !is.nan(x)) ) {
    warning("`x` contains NAs.", call. = FALSE)
  }

  # `plogis()` has no warnings of its own to relay (unlike `qlogis()`, which
  # gives "NaNs produced" outside [0, 1]); the NA/NaN warnings are above
  stats::plogis(q = x)
}

# Evaluate `expr`, holding back its warnings so they can be re-issued
# once, in the caller's name. This used `be_quiet()`, which also captures
# the output through a `sink()` to a new `file()` connection on every call:
# ~0.12 ms per call, ~250x slower than `qlogis()` itself, which adds up in
# a loop or an `apply()`.
collect_warnings <- function(expr) {
  warns  <- character(0)
  result <- withCallingHandlers(
    expr,
    warning = function(w) {
      warns <<- c(warns, conditionMessage(w))   # nolint: undesirable_operator_linter.
      invokeRestart("muffleWarning")
    }
  )
  list(result = result, warnings = warns)
}
