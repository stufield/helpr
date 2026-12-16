# `covr` runs the tests from an installed copy of the package, where the source
# directory cannot be found: the spell check then only gives a warning, and a
# difference from `spelling.Rout.save`. It is not coverage, so skip it there.
if ( requireNamespace("spelling", quietly = TRUE) &&
     !identical(Sys.getenv("R_COVR"), "true") ) {
  spelling::spell_check_test(vignettes = TRUE,
                             error = FALSE,
                             skip_on_cran = TRUE)
}
