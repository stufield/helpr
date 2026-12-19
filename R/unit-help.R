#' Unit Test Helpers
#'
#' Manage whether certain tests are skipped during
#'   [devtools::check()], [devtools::test()], or
#'   during a temporary automated pipeline builds.
#'   This may be desired if certain tests are time
#'   consuming or special environment characteristics
#'   make them undesirable.
#'   See [testthat::skip_if()] and
#'   [testthat::skip_on_cran()] for details.
#'
#' @rdname unit-help
#' @references https://testthat.r-lib.org/reference/expect_snapshot_file.html
#'
#' @param ... Arguments passed to [testthat::expect_no_error()].
#'   [expect_snapshot_plot()] takes none: it stops with the advice to use
#'   `vdiffr::expect_doppelganger()`.
#'
#' @export
expect_error_free <- function(...) {
  signal_info(
    "`helpr::expect_error_free()` has been superseded by",
    "testthat::expect_no_error()"
  )
  testthat::expect_no_error(...)
}

#' @rdname unit-help
#' @export
skip_on_check <- function() {
  on_check <- !identical(Sys.getenv("_R_CHECK_PACKAGE_NAME_"), "")
  testthat::skip_if(on_check, "On devtools::check()")
}

#' @rdname unit-help
#' @export
skip_on_test <- function() {
  on_test <- identical(Sys.getenv("_R_CHECK_PACKAGE_NAME_"), "")
  testthat::skip_if(on_test, "On devtools::test()")
}

#' @rdname unit-help
#' @export
expect_snapshot_plot <- function(...) {
  stop(
    "`helpr::expect_snapshot_plot()` has been superseded.\n",
    "Use `vdiffr::expect_doppelganger(title, fig)` instead.",
    call. = FALSE
  )
}

#' @importFrom grDevices png dev.off
#' @noRd
save_fig <- function(code, type, gg = TRUE) {
  device <- switch(type, png = grDevices::png, pdf = grDevices::pdf)
  hw <- ifelse(type == "png", 480, 5)
  # the extension of the device: a `pdf()` was written to a "*.png" path
  path <- tempfile(fileext = paste0(".", type))
  device(path, height = hw, width = hw)   # square plot
  withr::defer(dev.off())
  if ( gg ) {
    print(force(code))
  } else {
    force(code)
  }
  path
}
