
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

test_that("`print()` of a `value()` prints it, returns it invisibly", {
  x <- value(c("a", "b"))
  out <- capture.output(res <- withVisible(print(x)))
  expect_false(res$visible)
  expect_identical(res$value, x)
  expect_equal(out, "'a', 'b'")
  expect_equal(capture.output(print(value(1:2), sep = "|")), "1, 2")
})

test_that("`add_color()` wraps text in the code of each colour and style", {
  withr::local_envvar(TESTTHAT = "false")
  open <- c(red = 31, green = 32, yellow = 33, blue = 34, magenta = 35,
            cyan = 36, black = 30, white = 37, grey = 90, bold = 1,
            italic = 3, inverse = 7, underline = 4, strikethrough = 9)
  # styles have their own closing code; all colours close with 39
  close <- c(bold = 22, italic = 23, inverse = 27, underline = 24,
             strikethrough = 29)
  for ( nm in names(open) ) {
    cl <- if ( nm %in% names(close) ) close[[nm]] else 39
    expect_equal(
      add_color("x", nm),
      sprintf("\033[%im%s\033[%im", open[[nm]], "x", cl),
      info = nm
    )
  }
  expect_equal(add_color("x", "none"), "\033[39mx\033[39m")
})

test_that("`add_color()` is vectorized over `x`, and keeps `NA` as text", {
  withr::local_envvar(TESTTHAT = "false")
  expect_equal(add_color(c("a", "b"), "red"),
               c("\033[31ma\033[39m", "\033[31mb\033[39m"))
  expect_equal(add_color(character(0), "red"), character(0))
})

test_that("`add_color()` does not cancel an inner colour at its close", {
  withr::local_envvar(TESTTHAT = "false")
  inner <- add_color("in", "blue")
  out   <- add_color(paste0(inner, " out"), "red")
  # the red is re-opened after the blue closes
  expect_equal(out, "\033[31m\033[34min\033[31m out\033[39m")
})

test_that("`add_color()` adds nothing in testing or when knitting", {
  # TESTTHAT is "true" under test_that(); then, and for knitr, text is plain
  expect_equal(add_color("x", "red"), "x")
  withr::local_envvar(TESTTHAT = "false")
  withr::local_options(list(knitr.in.progress = TRUE))
  expect_equal(add_color("x", "red"), "x")
})

test_that("`%+%` pastes with recycling, and zero length gives zero length", {
  expect_equal("a" %+% "b", "ab")
  expect_equal("a" %+% c("b", "c"), c("ab", "ac"))
  expect_equal(c("a", "b") %+% "c", c("ac", "bc"))
  expect_equal(c("a", "b") %+% c("c", "d"), c("ac", "bd"))
  expect_equal(character(0) %+% "b", character(0))
  expect_equal("a" %+% character(0), character(0))
  expect_equal(character(0) %+% character(0), character(0))
  expect_error(c("a", "b", "c") %+% c("d", "e"), "length")
  expect_error(1 %+% "a", "is.character")
})

test_that("`add_style` has one function per style, and a print method", {
  withr::local_envvar(TESTTHAT = "false")
  expect_named(add_style, avail_col_sty)
  expect_s3_class(add_style$red, "helpr_style")
  expect_equal(add_style$red("x"), add_color("x", "red"))
  out <- capture.output(res <- withVisible(print(add_style$red)))
  expect_false(res$visible)
  txt <- rm_style(paste(out, collapse = ""))
  # was "megaverse styling function", the name of another package
  expect_equal(txt, "helpr styling function, red: example output.")
})

test_that("`add_style` functions chain with `$`", {
  withr::local_envvar(TESTTHAT = "false")
  chained <- add_style$bold$red("x")
  expect_equal(chained, add_style$bold(add_style$red("x")))
  expect_s3_class(add_style$bold$red, "helpr_style")
  expect_error(add_style$bold$foo, "Invalid argument in `$`", fixed = TRUE)
})

test_that("`signal_rule()` draws a rule the width of the console", {
  withr::local_options(list(width = 30L))
  out <- capture.output(signal_rule(line_col = "none"))
  expect_equal(nchar(rm_style(out)), 30L)
  out <- capture.output(signal_rule("hi", line_col = "none", lty = "double"))
  expect_match(out, "hi", fixed = TRUE)
  expect_equal(nchar(rm_style(out)), 30L)
})
