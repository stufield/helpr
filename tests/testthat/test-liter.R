
# Testing ----
test_that("`liter()` iterates over paired `.x` and `.y`", {
  expect_equal(liter(1:3, 4:6, function(a, b) a + b), list(5L, 7L, 9L))
  expect_equal(liter(1:3, 4:6, ~ .x + .y), list(5L, 7L, 9L))
})

test_that("`liter()` passes `...` to `.f`", {
  expect_equal(liter(1:2, 3:4, paste, sep = "-"), list("1-3", "2-4"))
  expect_equal(
    liter(1:2, 3:4, function(a, b, s, t) paste(a, b, s, t), s = "x", t = "y"),
    list("1 3 x y", "2 4 x y")
  )
})

test_that("`liter()` takes names from `.x` when `.y` is missing", {
  x <- c(a = "A", b = "B")
  expect_equal(liter(x, .f = paste, sep = "-"), list(a = "A-a", b = "B-b"))
  # no names: by index
  expect_equal(liter(c(p = 1, q = 2), .f = function(v, i) v + 10),
               list(p = 11, q = 12))
})

test_that("`liter()` names the result after `.x`, if possible", {
  expect_named(liter(c(a = 1, b = 2), c(3, 4), ~ .x * .y), c("a", "b"))
  expect_null(names(liter(1:2, 3:4, ~ .x * .y)))
})

test_that("`liter()` handles zero-length input", {
  expect_length(liter(character(0), character(0), function(a, b) 1), 0L)
})

test_that("`liter()` errors for unequal lengths or a bad `.f`", {
  expect_error(liter(1:3, 1:2, ~ .x + .y), "Lengths of `.x` and `.y`",
               fixed = TRUE)
  expect_error(liter(1:3, 1:3, "mean"), "`.f` must be a function or formula",
                fixed = TRUE)
})

test_that("`piter()` iterates over the elements of a named list", {
  l <- list(a = 1:2, b = 3:4)
  expect_equal(piter(l, function(a, b) a + b), list(4L, 6L))
  expect_equal(piter(l, ~ a * b), list(3L, 8L))
})

test_that("`piter()` passes `...` to `.f`, named or unnamed", {
  l <- list(a = 1:2, b = 3:4)
  expect_equal(piter(l, function(a, b, k) a + b + k, k = 10), list(14L, 16L))
  expect_equal(piter(l, function(a, b, k) a + b + k, 10), list(14L, 16L))
  expect_equal(
    piter(l, function(a, b, k, j) a + b + k + j, k = 10, j = 1),
    list(15L, 17L)
  )
})

test_that("`piter()` supports data frames, row by row", {
  df <- data.frame(a = 1:2, b = 3:4)
  expect_equal(piter(df, ~ a + b), list(4L, 6L))
})

test_that("`piter()` names the result by the first element", {
  # a character first element names the result
  l <- list(a = c("x", "y"), b = c("u", "v"))
  expect_equal(piter(l, ~ paste0(a, b)), list(x = "xu", y = "yv"))
  # a named first element does too
  l <- list(a = c(p = 1, q = 2), b = 3:4)
  expect_equal(piter(l, ~ a + b), list(p = 4, q = 6))
  # otherwise unnamed
  expect_null(names(piter(list(a = 1:2, b = 3:4), ~ a + b)))
})

test_that("`piter()` handles zero-length elements", {
  expect_length(piter(list(a = integer(0), b = integer(0)), ~ a + b), 0L)
})

test_that("`piter()` errors for an unnamed or ragged list", {
  expect_error(piter(list(1:2, 3:4), function(a, b) a + b),
               "must be a *named* list", fixed = TRUE)
  expect_error(piter(list(a = 1:2, b = 3:5), ~ a + b),
               "must be of equal length", fixed = TRUE)
  expect_error(piter(1:3, ~ a), "`.l` must be a list", fixed = TRUE)
})

test_that("`piter()` names an empty result by a zero-length character element", {
  out <- piter(list(a = character(0), b = character(0)), ~ paste0(a, b))
  expect_length(out, 0L)
  expect_equal(names(out), character(0))
})
