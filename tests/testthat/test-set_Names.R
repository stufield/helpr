
# Setup ----
x <- head(LETTERS)

# Testing ----
test_that("default behavior adds names", {
  expect_named(set_Names(x, head(letters)), tolower(x))
})

test_that("default behavior adds names its OWN names to itself when nothing passed", {
  expect_named(set_Names(x), x)
})

test_that("passing a function applies the function to the names", {
  expect_named(set_Names(x, tolower), tolower(x))
})

test_that("passing `...` to a function applies the `...` to the function", {
  expect_named(
    set_Names(x, paste, "X", sep = "-"),
    paste(x, "X", sep = "-")
  )
})

test_that("passing `...` assigns names according to `c(nms, ...)`", {
  expect_named(set_Names(x, "a", "b"), rep(c("a", "b"), length.out = length(x)))
  expect_named(set_Names(x, "a", "b", c("c", "d"), "e", "f"), tolower(x))
  expect_equal(set_Names(x, "a", "b"), set_Names(x, c("a", "b")))
})

test_that("passing `nms = NULL` removes names", {
  y <- set_Names(x)
  expect_null(names(set_Names(y, NULL)))
  expect_null(names(set_Names(x, NULL, "a", "b")))
})

test_that("passing `nms = NULL` overrides all other arguments", {
  y <- set_Names(x)
  expect_null(names(set_Names(y, NULL, "foo")))
})

test_that("zero-length names error, `NULL` removes names", {
  # used to give a vector of `NA` names
  expect_error(set_Names(x, character(0)), "must not have length zero",
               fixed = TRUE)
  expect_error(set_Names(1:3, NULL, character(0)), NA)   # NULL wins
  expect_null(names(set_Names(1:3, NULL)))
  # nothing to name is fine
  expect_equal(set_Names(integer(0), "a"), setNames(integer(0), character(0)))
})

test_that("`nms` is recycled, and a function is applied to existing names", {
  expect_named(set_Names(1:5, c("a", "b")), c("a", "b", "a", "b", "a"))
  expect_named(set_Names(c(a = 1, b = 2), toupper), c("A", "B"))
  expect_equal(set_Names(list(1, 2), c("a", "b")), list(a = 1, b = 2))
})
