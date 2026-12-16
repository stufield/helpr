#' Cross Tabulate Counts
#'
#' Create a contingency table of counts generated
#'   by cross-classifying factors from groups
#'   splitting on the values passed in the `...` argument.
#'   A thin wrapper around [table()] but with simplifying
#'   features. The sums of each row and column are added to the result.
#'
#' @param data A `data.frame` (-like) object containing the
#'   data variables from which counts are desired.
#' @param ... A number (1 to 2) unquoted strings separated by commas.
#'   Greater than 2 is generally not useful. Or additional
#'   parameters passed to [table()].
#' @param useNA See [table()].
#'
#' @return A table of grouped counts based on splitting
#'   variables with sums from each factor.
#'
#' @author Stu Field
#' @seealso [table()], [addmargins()]
#'
#' @examples
#' # 1 factor
#' cross_tab(mtcars, cyl)
#'
#' # 2 factors
#' cross_tab(mtcars, cyl, gear)
#'
#' \dontrun{
#'   # No quoted strings (!)
#'   cross_tab(mtcars, "cyl")
#'
#'   # No external variable (!)
#'   var <- "cyl"
#'   cross_tab(mtcars, var)
#' }
#' @importFrom stats addmargins
#' @export
cross_tab <- function(data, ..., useNA = "ifany") {
  exprs <- as.list(substitute(list(...)))[-1L]
  env   <- parent.frame()
  named <- if ( is.null(names(exprs)) ) rep(FALSE, length(exprs)) else names(exprs) != ""

  # Catch a column *name* passed as a string or held in a variable. The
  # old check evaluated `list(...)` and so also fired whenever a variable
  # with the same name as a column existed in the calling environment,
  # e.g. `cyl <- "x"; cross_tab(mtcars, cyl)`.
  # A symbol that is a column of `data` is always fine.
  for ( e in exprs[!named] ) {
    val <- if ( is.character(e) ) {
      e
    } else if ( is.symbol(e) && !as.character(e) %in% names(data) ) {
      get0(as.character(e), envir = env, mode = "character")
    }
    if ( !is.null(val) ) {
      stop("Must pass naked strings to `cross_tab()`, not ",
           value(val), ".", call. = FALSE)
    }
  }

  # Evaluate in `data`, falling back on the *caller's* environment (not
  # this function's frame), so `cross_tab(df, x > thr)` finds a local `thr`.
  # The `table()` function is embedded so a user's `table` can't mask it.
  cl <- as.call(c(list(base::table), exprs, list(useNA = useNA)))
  addmargins(eval(cl, envir = data, enclos = env))
}
