
test_that("`give_praise()` generates expected output", {
  # must temporarily turn off the testing env var
  withr::local_envvar(TESTTHAT = "false")
  expect_snapshot(withr::with_seed(1, give_praise()))
  expect_snapshot(withr::with_seed(2, give_praise()))
})

test_that("color is turned off in knitr/rmarkdown", {
  withr::local_options(c(knitr.in.progress = TRUE))
  expect_snapshot(withr::with_seed(4, give_praise()))
  expect_snapshot(withr::with_seed(8, give_praise()))
})

test_that("give_praise() is silenced with `signal.quiet` option", {
  expect_silent(
    withr::with_options(c(signal.quiet = TRUE), give_praise())
  )
  expect_null(
    withr::with_options(c(signal.quiet = TRUE), give_praise())
  )
})

test_that("give_praise() does nothing in an interactive session", {
  # mock the package's own wrapper: a mock of `base::interactive()` is ignored
  # once the package is installed (`R CMD check`, `covr`)
  testthat::local_mocked_bindings(is_interactive = function() TRUE)
  expect_silent(res <- give_praise())
  expect_null(res)
  expect_invisible(give_praise())
})

test_that("give_praise() praise has the form 'Exclamation! You are adjective!'", {
  withr::local_options(list(signal.quiet = FALSE))
  out <- capture.output(withr::with_seed(1, give_praise()))
  expect_match(rm_style(out), "^[A-Z][^!]*! You are [^!]+!$")
  # a different seed gives a different praise
  out2 <- capture.output(withr::with_seed(2, give_praise()))
  expect_false(identical(out, out2))
})
