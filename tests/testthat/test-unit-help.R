
# Setup ----
# first bytes of a file, as hex
magic <- function(path, n = 4L) paste(readBin(path, "raw", n), collapse = " ")

# Testing ----
test_that("`expect_error_free()` runs the code and points to its replacement", {
  out <- capture.output(res <- expect_error_free(1 + 1), type = "output")
  expect_true(any(grepl("superseded", out)))
  expect_true(any(grepl("testthat::expect_no_error()", out, fixed = TRUE)))
  # it still fails on an error
  expect_failure(
    capture.output(expect_error_free(stop("boom"))),
    "boom"
  )
})

test_that("`skip_on_check()` and `skip_on_test()` skip in the right place", {
  withr::local_envvar(c("_R_CHECK_PACKAGE_NAME_" = ""))      # as `devtools::test()`
  expect_condition(skip_on_test(), class = "skip")
  expect_no_error(skip_on_check())
  withr::local_envvar(c("_R_CHECK_PACKAGE_NAME_" = "helpr"))  # as `R CMD check`
  expect_condition(skip_on_check(), class = "skip")
  expect_no_error(skip_on_test())
})

test_that("`save_fig()` writes a png or pdf with the matching extension", {
  # the path always ended in ".png", also for a pdf
  png <- save_fig(plot(1:3), "png", gg = FALSE)
  expect_match(png, "[.]png$")
  expect_equal(magic(png), "89 50 4e 47")          # PNG signature
  pdf <- save_fig(plot(1:3), "pdf", gg = FALSE)
  expect_match(pdf, "[.]pdf$")
  expect_equal(magic(pdf), "25 50 44 46")          # "%PDF"
})

test_that("`save_fig()` prints a ggplot-style object when `gg = TRUE`", {
  obj <- structure(list(), class = "fake_plot")
  printed <- FALSE
  # `print()` of this class draws the plot
  registerS3method("print", "fake_plot", function(x, ...) {
    plot(1:3)
    printed <<- TRUE   # nolint: undesirable_operator_linter.
    invisible(x)
  })
  path <- save_fig(obj, "png", gg = TRUE)
  expect_true(printed)
  expect_true(file.exists(path))
})

test_that("`save_fig()` closes the device it opened", {
  n <- length(dev.list())    # nolint: undesirable_linter.
  save_fig(plot(1:3), "png", gg = FALSE)
  expect_equal(length(dev.list()), n)   # nolint: undesirable_linter.
})

test_that("`expect_snapshot_plot()` stops and points to `vdiffr`", {
  expect_error(
    expect_snapshot_plot(plot(1), "x"),
    "vdiffr::expect_doppelganger(title, fig)",
    fixed = TRUE
  )
  # one message, whatever the old arguments, and it does not draw anything
  expect_error(expect_snapshot_plot(plot(1), "x", type = "pdf"),
               "has been superseded")
  expect_error(expect_snapshot_plot(), "has been superseded")
  # no call and no empty line in the error
  err <- tryCatch(expect_snapshot_plot(), error = identity)
  expect_null(conditionCall(err))
  expect_match(conditionMessage(err), "^`helpr::expect_snapshot_plot")
})
