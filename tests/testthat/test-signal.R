
# Setup ----
#   many tests below require Sys.setenv(TESTTHAT = "false")
#   b/c colors are not added in a testing context (is_testing() == TRUE)


test_that("`signal_*()` produces expected messages", {
  expect_snapshot({
    signal_done("Test done")
    signal_todo("Test todo")
    signal_info("Test info")
    signal_oops("Test oops")
    signal_rule("Test single rule")
    signal_rule("Test double rule",  lty = "double")
  })
})

test_that("all signaling can be silenced with the signal.quiet option", {
  withr::local_options(list(signal.quiet = TRUE))
  expect_silent(signal_done("Test done"))
  expect_silent(signal_todo("Test todo"))
  expect_silent(signal_info("Test info"))
  expect_silent(signal_oops("Test oops"))
  expect_silent(signal_rule("Test rule"))
  expect_invisible(signal_rule())
  expect_null(signal_rule())
})

test_that("the colors work correctly via `add_color()`", {
  withr::local_envvar(TESTTHAT = "false")
  expect_snapshot_output(add_color("string", "red"))
  expect_snapshot_output(add_color("string space", "red"))
})

test_that("error trips if invalid `col` argument is passed", {
  expect_error(
    add_color("blue", "foo"),   # args reversed
    "Problem with `col` argument. Possible values are:"
  )
  expect_error(
    add_color("foo", "reed"),  # typo
    "Problem with `col` argument. Possible values are:"
  )
  expect_error(
    add_color("foo", 1L),  # bad `col` argument
    "is.character(col) is not TRUE", fixed = TRUE
  )
  expect_error(
    add_color("foo", TRUE),  # bad `col` argument
    "is.character(col) is not TRUE", fixed = TRUE
  )
  expect_error(
    add_color("foo", c("red", "blue")),  # bad `col` argument
    "`col` must be a single string."
  )
})

test_that("the font styles work correctly via `add_style()`", {
  withr::local_envvar(TESTTHAT = "false")
  expect_snapshot(add_style$bold("foo"))
  expect_snapshot(add_style$italic("foo"))
  expect_snapshot(add_style$underline("foo"))
  expect_snapshot(add_style$inverse("foo"))
  expect_snapshot(add_style$strikethrough("foo"))

})

test_that("the colors work correctly via `add_style()`", {
  withr::local_envvar(TESTTHAT = "false")
  expect_snapshot(add_style$blue("string"))
  expect_snapshot(add_style$blue("string space"))
})

test_that("combining colors works correctly", {
  withr::local_envvar(TESTTHAT = "false")
  # red `&` nothing
  x <- c(add_color("with red", "red"), "without red")
  expect_equal(x, c("\033[31mwith red\033[39m", "without red"))
  # red `&` blue
  a <- add_color("red", "red")
  b <- add_color("blue", "blue")
  expect_equal(c(a, b), c("\033[31mred\033[39m", "\033[34mblue\033[39m"))
  # blue `&` bold
  expect_snapshot(add_style$bold(a))
})

test_that("the colors with `signal_*()` functions works correctly", {
  withr::local_envvar(TESTTHAT = "false")
  expect_snapshot(
    signal_oops("You shall", add_style$red("not"), "pass!")
  )
})

test_that("style chains properly handled by the `$` dispatch", {
  withr::local_envvar(TESTTHAT = "false")
  expect_snapshot(add_style$bold("Success"))
  expect_snapshot(add_style$bold$green("Success"))
  expect_snapshot(add_style$bold$green$italic("Success"))
  expect_snapshot(add_style$bold$green$italic$red("Success"))
  # spelling errors are properly trapped by `$` dispatch
  expect_error(
    add_style$bold$greeen$italic("Success"),
    "Invalid argument in `$`, is \033[34m'greeen'\033[39m a typo?", fixed = TRUE
  )
})

test_that("testing and removing style", {
  # shouldn't have any style b/c TESTTHAT envvar
  str <- add_color("string", "red")
  expect_false(has_style(str))
  withr::local_envvar(TESTTHAT = "false")
  str <- add_color("string", "red")
  expect_true(has_style(str))
  expect_false(has_style(rm_style(str)))
})

test_that("`signal_rule()` requires a single string", {
  expect_error(signal_rule(c("a", "b")), "`text` must be a single string.",
               fixed = TRUE)
  expect_error(signal_rule(1L), "`text` must be a single string.", fixed = TRUE)
  expect_error(signal_rule(character(0)), "`text` must be a single string.",
               fixed = TRUE)
})

test_that("`signal_rule()` rules have the same width with coloured text", {
  withr::local_options(list(width = 40L))
  withr::local_envvar(TESTTHAT = "false")   # colours on
  plain  <- capture.output(signal_rule("abc", line_col = "black"))
  styled <- capture.output(signal_rule(add_style$red("abc"), line_col = "black"))
  expect_equal(nchar(rm_style(styled)), nchar(rm_style(plain)))
  # indent of 2, 3 text characters, 2 spaces, and the remaining 33
  expect_equal(nchar(rm_style(plain)), 40L)
})

test_that("`add_color()` requires a single `col`", {
  expect_error(add_color("x", character(0)), "`col` must be a single string.",
               fixed = TRUE)
})

test_that("`rm_style()` removes colour codes only", {
  withr::local_envvar(TESTTHAT = "false")
  str <- add_color("some text", "red")
  expect_equal(rm_style(str), "some text")
  expect_equal(rm_style(add_color("a|b", "bold")), "a|b")   # the "|" stays
  expect_false(has_style("a|b"))
  expect_false(has_style("[31m not an escape"))
  expect_equal(rm_style(c("plain", NA)), c("plain", NA))
})
