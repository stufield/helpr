
# Setup ----
# `dots_list2()` must be called from a function that forwards its `...`
f <- function(...) dots_list2(...)

# Testing ----
test_that("`dots_list2()` returns arguments as a list, names kept", {
  expect_equal(f(a = 1, b = "x"), list(a = 1, b = "x"))
  expect_equal(f(a = 1, 2), list(a = 1, 2))
  expect_equal(f(1, 2), list(1, 2))
  expect_null(names(f(1, 2)))          # as `list(1, 2)`
})

test_that("`dots_list2()` returns an empty list for no arguments", {
  expect_equal(f(), list())
})

test_that("`dots_list2()` keeps NULL and function arguments", {
  expect_equal(f(a = NULL, b = 1), list(a = NULL, b = 1))
  fun <- function(x) x
  expect_equal(f(fun = fun), list(fun = fun))
  expect_equal(f(data.frame(a = 1)), list(data.frame(a = 1)))
})

test_that("`dots_list2()` splices `!!!` of a list, inline or a variable", {
  expect_equal(f(!!!list(a = 1, b = 2)), list(a = 1, b = 2))
  args <- list(a = 2, b = 4)
  expect_equal(f(!!!args), list(a = 2, b = 4))
})

test_that("`dots_list2()` keeps all other arguments when splicing", {
  # used to return only the spliced `a`
  args <- list(a = 1)
  expect_equal(f(!!!args, b = 2), list(a = 1, b = 2))
  expect_equal(f(z = 0, !!!args, b = 2), list(z = 0, a = 1, b = 2))
  expect_equal(f(!!!list(a = 1), !!!list(b = 2)), list(a = 1, b = 2))
})

test_that("`dots_list2()` splices an atomic vector and ignores NULL", {
  expect_equal(f(!!!c(a = 1, b = 2)), list(a = 1, b = 2))
  expect_equal(f(!!!NULL, a = 1), list(a = 1))
})

test_that("`dots_list2()` splices using the caller's variables", {
  g <- function(...) {
    local_args <- list(k = 5)
    f(!!!local_args)
  }
  expect_equal(g(), list(k = 5))
})
