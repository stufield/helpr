#' Dynamic List Param Collection Rename Elements of a List
#'
#' Helper to collect the `...` params internally
#'   passed that support non-standard evaluation
#'   and splicing. See `rlang::dots_list()`
#'   and `rlang::list2()`.
#'   In general this is a stripped down version
#'   to avoid the `rlang` import keeping the
#'   package footprint minimal.
#'
#' @param ... Arguments to collect in a list.
#'   These arguments are dynamic. `!!!` may be used on any number of
#'   arguments. `dots_list2()` must be called from a function that
#'   forwards its own `...`, e.g. `foo <- function(...) dots_list2(...)`;
#'   a `!!!` expression is evaluated in the caller of that function.
#'
#' @return A named list corresponding to the
#'   expressions passed to the `...` inputs.
#'
#' @examples
#' foo <- function(...) {
#'   print(dots_list2(...))
#'   invisible()
#' }
#' foo(a = 2, b = 4)
#'
#' foo(a = 2, b = 4, fun = function(x) mean(x))
#'
#' foo(data.frame(a = 1, b = 2), data.frame(a = 8, b = 4))
#'
#' # supports !!! splicing
#' args <- list(a = 2, b = 4, fun = function(x) mean(x))
#' foo(!!!args)
#' @export
dots_list2 <- function(...) {
  n     <- ...length()
  exprs <- as.list(substitute(list(...)))[-1L]   # unevaluated, as passed
  nms   <- names(exprs) %||% character(n)
  # `...` is forwarded from the caller's caller, so that is where a
  # `!!!` expression has to be evaluated
  env   <- parent.frame(n = 2L)
  # Go through the arguments one at a time. Evaluating `list(...)` first,
  # and falling back on splicing only if that errored, dropped every
  # argument but the first as soon as one `!!!` was present,
  # e.g. `f(!!!list(a = 1), b = 2)` returned only `a`.
  parts <- lapply(seq_len(n), function(i) {
    if ( is_splice(exprs[[i]]) ) {
      as.list(eval(exprs[[i]][[2L]][[2L]][[2L]], envir = env))   # strip `!!!`
    } else {
      setNames(list(...elt(i)), nms[i])
    }
  })
  res <- do.call(c, parts) %||% list()
  if ( all(names(res) == "") ) {
    names(res) <- NULL   # as `list()`: no names if none were given
  }
  res
}

# is `x` the call `!!!<expr>`, i.e. 3 nested calls to `!`
is_splice <- function(x) {
  is_not <- function(.x) is.call(.x) && identical(.x[[1L]], quote(`!`))
  is_not(x) && is_not(x[[2L]]) && is_not(x[[2L]][[2L]])
}
