
test_that("be_safe() returns the correct captures", {
  safelog <- be_safe(log2)
  foo <- safelog("a")
  bar <- safelog("foo" + 10)
  ok  <- safelog(32)
  expect_equal(foo,
               list(result = NULL,
                    error = "non-numeric argument to mathematical function"))
  expect_equal(bar,
               list(result = NULL,
                    error = "non-numeric argument to binary operator"))
  expect_equal(ok, list(result = 5, error = NULL))
})

test_that("be_safe() otherwise= argument passed to result", {
  safelog <- be_safe(log2, NA_real_)
  foo <- safelog("foo")
  expect_equal(foo,
               list(result = NA_real_,
                    error = "non-numeric argument to mathematical function"))
})

test_that("be_quiet() returns the correct captures", {
  # create a chatty function:
  fun <- function(x) {
    message("Message #1.")
    message("Message #2.")
    warning("Warning!")
    warning("Second warning!")
    cat("Multiplying pi:\n")
    pi * x
  }
  f <- be_quiet(fun)
  expect_equal(f(5),
               list(result   = 15.707963267949,
                    output   = "Multiplying pi:",
                    warnings = c("Warning!", "Second warning!"),
                    messages = c("Message #1.\n", "Message #2.\n"))
               )
})

test_that("be_quiet() can still error out", {
  fun <- function(x) x * pi
  f <- be_quiet(fun)
  expect_error(f("foo"), "non-numeric argument to binary operator")
})

test_that("be_quiet() can still error out", {
  x <- withr::with_seed(1, rnorm(100))
  fun <- be_hard(quantile, probs = c(0.025, 0.975), names = FALSE)
  expect_s3_class(fun, "hard_coded")
  expect_equal(fun(x), c(-1.6712975103719, 1.7974683277310))
  fun <- be_hard(median, na.rm = TRUE)
  expect_s3_class(fun, "hard_coded")
  expect_true(is.na(median(c(x, NA_real_))))
  expect_equal(fun(c(x, NA_real_)), median(x))
})

test_that("be_safe(), be_quiet() and be_hard() require a function", {
  msg <- "`.f` must be a function."
  expect_error(be_safe("log"), msg, fixed = TRUE)
  expect_error(be_quiet(1), msg, fixed = TRUE)
  expect_error(be_hard("log"), "is.function")
})

test_that("be_quiet() leaves no sink or connection open, also after an error", {
  n_sink <- sink.number()
  n_con  <- nrow(showConnections())
  be_quiet(function() 1)()
  expect_error(be_quiet(function() stop("boom"))(), "boom")
  expect_equal(sink.number(), n_sink)
  expect_equal(nrow(showConnections()), n_con)
})

test_that("print() of a hard-coded function shows its arguments", {
  out <- capture.output(print(be_hard(round, digits = 2)))
  expect_equal(out[1L], "Hard-coded function: round()")
  expect_match(out[3L], "digits 2")
  # a vector argument is collapsed
  out <- capture.output(print(be_hard(quantile, probs = c(0.1, 0.9))))
  expect_match(out[3L], "probs 0.1, 0.9", fixed = TRUE)
})

test_that("print() of a hard-coded function copes with odd arguments", {
  # a function argument failed in `paste()`; an unnamed argument made the
  # data frame of arguments fail
  out <- capture.output(res <- print(be_hard(sapply, FUN = mean)))
  expect_match(out[3L], "FUN.*function")
  expect_s3_class(res, "hard_coded")
  expect_no_error(capture.output(print(be_hard(round, 2))))
  expect_no_error(capture.output(print(be_hard(round))))   # no arguments
  expect_no_error(capture.output(print(be_hard(c, NULL))))
})

test_that("an inline function is named '<anonymous>', not its source", {
  h <- be_hard(function(x, y) x + y, y = 1)
  expect_equal(h(2), 3)
  expect_equal(capture.output(print(h))[1L],
               "Hard-coded function: <anonymous>()")
  # a namespaced function keeps its name
  expect_equal(capture.output(print(be_hard(stats::median)))[1L],
               "Hard-coded function: stats::median()")
})

test_that("be_safe() turns an interrupt into an error, not a result", {
  interrupt <- function() {
    signalCondition(structure(class = c("interrupt", "condition"),
                              list(message = "", call = NULL)))
  }
  expect_error(be_safe(interrupt)(), "Terminated by user", fixed = TRUE)
})

test_that("be_safe() keeps the error message, and `otherwise` for the result", {
  res <- be_safe(function(x) stop("bad ", x), otherwise = -1)("input")
  expect_equal(res, list(result = -1, error = "bad input"))
  ok <- be_safe(function(x) x + 1)(1)
  expect_equal(ok, list(result = 2, error = NULL))
})
