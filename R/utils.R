
# determine of RStudio is using a dark theme
# RStudio must be available; otherwise FALSE
is_dark_theme <- function() {
  identical(.Platform$GUI, "RStudio") && .rs.readUserState("theme")$isDark
}

# The helpers below are internal but NOT unused: wranglr, calcr, libml, mixr,
# pcapkg and featureselectr import them with `getFromNamespace("<fn>", "helpr")`
# (or `helpr:::<fn>()` in examples). Deleting them breaks those packages at
# load. Do not remove or rename them without changing the other packages.

add_seq <- function(x) {
  stopifnot(inherits(x, "character"))
  x <- vapply(strsplit(x, "_", fixed = TRUE), `[[`, i = 1L, "")
  paste0("seq.", sub("-", ".", x))
}

is_seq <- function(x) {
  grepl("[0-9]{4,5}[-.][0-9]{1,3}([._][0-9]{1,3})?$", x)
}

get_analytes <- function(x) {
  if ( inherits(x, "data.frame") ) {
    x <- names(x)
  }
  x[is_seq(x)]
}

get_meta <- function(x) {
  if ( inherits(x, "data.frame") ) {
    x <- names(x)
  }
  setdiff(x, get_analytes(x))
}

is_soma_adat <- function(x) {
  inherits(x, "soma_adat")
}

# A wrapper so tests can mock it. `interactive()` itself can't be mocked:
# the byte-compiler inlines it in an installed package, so a mock of
# `base::interactive()` works under `devtools::test()` but is ignored in
# `R CMD check` and `covr`.
is_interactive <- function() {
  interactive()
}
