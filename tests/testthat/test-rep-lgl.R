test_that("rep_lgl() correctly identifies identical values for all classes", {
  # Testing the documented examples
  expect_false(rep_lgl(1:4))
  expect_true(rep_lgl(rep(5, 10)))
  expect_true(rep_lgl(rep("A", 10)))
  expect_false(rep_lgl(letters))
  expect_true(rep_lgl(c(TRUE, TRUE, TRUE)))
  expect_false(rep_lgl(c(TRUE, TRUE, FALSE)))

  # Testing additional data classes
  fac <- factor(c(rep("A", 10), rep("B", 5), rep("C", 30)))
  expect_false(rep_lgl(fac))
  expect_true(rep_lgl(factor(rep("A", 20))))

  expect_equal(rep_lgl(c(TRUE, TRUE)), rep_lgl(c(1, 1)))
  expect_equal(rep_lgl(c(FALSE, FALSE)), rep_lgl(c(0, 0)))
  expect_equal(rep_lgl(c(FALSE, TRUE)), rep_lgl(c(0, 1)))
  expect_equal(rep_lgl(c(TRUE, FALSE)), rep_lgl(c(1, 0)))
  expect_false(rep_lgl(c(NA, NA, "A", "A"))) # Will distinguish characters & NA values
  expect_true(rep_lgl(c(NA, NA, 1.9, 1.9))) # Does not distinguish for doubles
})

test_that("rep_lgl() is FALSE, without warnings, for empty or all-NA input", {
  # used to warn "no non-missing arguments to min/max" (twice) for doubles
  expect_no_warning(expect_false(rep_lgl(numeric(0))))
  expect_no_warning(expect_false(rep_lgl(c(NA_real_, NA))))
  expect_no_warning(expect_false(rep_lgl(NaN)))
  expect_no_warning(expect_false(rep_lgl(logical(0))))
  expect_no_warning(expect_false(rep_lgl(NA)))
  # character(0) was TRUE (an empty `all()`), unlike the other classes
  expect_false(rep_lgl(character(0)))
  expect_false(rep_lgl(factor(character(0))))
})

test_that("rep_lgl() handles infinite values", {
  # `diff(range(c(Inf, Inf)))` is NaN, so this was FALSE
  expect_true(rep_lgl(c(Inf, Inf)))
  expect_true(rep_lgl(c(-Inf, -Inf)))
  expect_false(rep_lgl(c(Inf, -Inf)))
  expect_false(rep_lgl(c(Inf, 5)))
})

test_that("rep_lgl() NA handling: removed for doubles, a value for strings", {
  expect_true(rep_lgl(c(1, NA, 1)))
  expect_false(rep_lgl(c(1, NA, 2)))
  expect_false(rep_lgl(c("a", NA, "a")))
  expect_false(rep_lgl(c(NA_character_, NA)))
  expect_false(rep_lgl(factor(c("a", NA, "a"))))
  expect_true(rep_lgl(c(TRUE, NA, TRUE)))   # logical goes via numeric
})

test_that("rep_lgl() allows rounding error in doubles only", {
  expect_true(rep_lgl(c(0.1 + 0.2, 0.3)))
  expect_false(rep_lgl(c(1, 1 + 1e-4)))
  expect_false(rep_lgl(c("0.3", "0.30000000000000004")))
})

test_that("rep_lgl() has no method for other classes", {
  expect_error(rep_lgl(list(1, 1)), "no applicable method")
})
