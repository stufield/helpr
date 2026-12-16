#' Create A Formula
#'
#' A convenient utility to quickly generate formula
#'   objects in a standardized format and environment.
#'
#' @param response A quoted string representing the LHS of the
#'   formula, i.e. the response variable (`Y`).
#' @param ... quoted strings representing the features/predictors.
#'   Used to generate the right-hand side (RHS) of the formula.
#'   Names that are not valid R syntax (e.g. `"my var"`) are wrapped in
#'   backticks; terms that parse (e.g. `"log(x)"`) are kept as written.
#' @param collapse `character(1)`. The separator for features.
#'   Typically either `+` for main effects, `*` for interactions.
#' @param env The environment in which to evaluate the formula.
#'   To keep the formula object as light-weight as possible,
#'   the default is the current function environment/scope.
#'   However, some occasions (e.g. unit testing) may require
#'   the formula's environment to capture certain objects
#'   necessary to fit a model (e.g. weights).
#'
#' @return A stats formula. See [formula()].
#' @author Stu Field
#' @seealso [eval()], [environment()]
#'
#' @examples
#' ft <- c("ft_1234.56", "ft_8899.8", "ft_3334.3")
#' f1 <- create_form("class", ft)
#' print(f1, showEnv = FALSE)
#'
#' # environment manipulation
#' # cleanest light-weight formula (default)
#' ls(environment(f1))
#'
#' # capture another environment
#' e     <- new.env()
#' e$new <- LETTERS
#' e$obj <- rnorm(100)
#' f2    <- create_form("class", ft, env = e)
#' ls(environment(f2))
#' @export
create_form <- function(response, ..., collapse = c("+", "*"), env = NULL) {
  collapse <- match.arg(collapse)
  if ( is.null(env) ) {
    env <- environment()
  }
  # `quote_term()` is a package function, so it adds nothing to this frame
  # (the formula's environment must stay as light as possible, see above)
  expr <- str2lang(paste(quote_term(response), "~",
                         paste(quote_term(c(...)), collapse = collapse)))
  # clean up environment to ensure small-footprint
  rm(response, collapse)
  eval(expr, envir = env)
}

# Backtick terms that do not parse, e.g. "my var" or "2x", so they are
# read as a single column name. Terms that parse are kept as they are,
# which allows expressions such as "log(x)" or "x:z"; before, any term
# with a space or a leading digit was a syntax error in `str2lang()`.
# Note "a-b" parses (as a subtraction) so it is *not* backticked.
quote_term <- function(x) {
  vapply(x, function(.x) {
    ok <- tryCatch({
      str2lang(.x)
      TRUE
    }, error = function(e) FALSE)
    if ( ok ) .x else paste0("`", .x, "`")
  }, character(1L), USE.NAMES = FALSE)
}
