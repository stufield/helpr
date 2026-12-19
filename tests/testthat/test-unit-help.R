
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
