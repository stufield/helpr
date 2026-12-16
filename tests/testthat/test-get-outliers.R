
# Setup ----
x  <- withr::with_seed(101, round(rnorm(26, 15, 2), 1L))
lo <- median(x) / 5.01
hi <- median(x) * 5.01
x  <- c(lo, x, hi)

# Testing ----
test_that("get_outliers() unit test 'parametric' default returns as expected", {
  y <- get_outliers(x, type = "para")
  expect_type(y, "integer")
  expect_null(names(y))
  expect_equal(y, c(1, 28), ignore_attr = TRUE)
  expect_equal(attributes(y),
               list(mu    = 14.625201157333,
                    sigma = 2.035172248935,
                    crit  = c(8.5196844105275, 20.7307179041375))
  )
})

test_that("get_outliers() unit test 'non-parametric' returns as expected", {
  a <- get_outliers(x)
  expect_type(a, "integer")
  expect_equal(get_outliers(x[-a], type = "non"), integer(0))     # no outliers
  y <- get_outliers(x, mad_crit = 1, fold_crit = 1, type = "non") # 2 outliers
  expect_type(y, "integer")
})

test_that("a constant sample with one deviant is *only* that deviant", {
  # sigma = 0: with `<=`/`>=` every value, not only the deviant, was flagged
  y <- c(rep(10, 9), 30)
  expect_warning(out <- get_outliers(y, type = "para"), "Refitting")
  expect_equal(out, 10L, ignore_attr = TRUE)
  expect_equal(attr(out, "sigma"), 0)
})

test_that("parametric outliers are strictly outside the limits", {
  out  <- get_outliers(x, n_sigma = 1.5, type = "para")
  crit <- attr(out, "crit")
  expect_true(all(x[out] < crit[1L] | x[out] > crit[2L]))
  expect_true(all(x[-out] >= crit[1L] & x[-out] <= crit[2L]))
})

test_that("`get_outliers()` ignores missing values, and all-NA gives none", {
  # non-parametric used to return no outliers at all if any value was `NA`,
  # as `mad()` was called without `na.rm = TRUE`
  expect_equal(get_outliers(c(x, NA)), get_outliers(x))
  expect_equal(get_outliers(c(NA, x)), get_outliers(x) + 1L)
  expect_equal(get_outliers(c(x, NA), type = "para"),
               get_outliers(x, type = "para"))
  expect_length(get_outliers(c(NA_real_, NA)), 0L)
})
