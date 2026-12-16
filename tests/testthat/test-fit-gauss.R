
test_that("`fit_gauss()` generates the correct values", {
  vec <- withr::with_seed(101, stats::rnorm(100, mean = 50, sd = 10))
  est_pars <- fit_gauss(vec)
  expect_type(est_pars, "double")
  expect_match(names(est_pars)[1], "mu")
  expect_match(names(est_pars)[2], "sigma")
  expect_equal(est_pars["mu"], c(mu = 49.8780223247234 ))
  expect_equal(est_pars["sigma"], c(sigma = 9.6203414939696))
  est2 <- fit_gauss(1:10)
  expect_equal(est2["mu"], c(mu = 4.96711451938914 ))
  expect_equal(est2["sigma"], c(sigma = 3.35364325340742))
})

test_that("`fit_gauss()` validates `x`", {
  expect_error(fit_gauss(letters), "`x` must be numeric.", fixed = TRUE)
  expect_error(fit_gauss(c(NA_real_, NA)), "no non-missing values", fixed = TRUE)
  expect_error(fit_gauss(numeric(0), mad = TRUE), "no non-missing values",
               fixed = TRUE)
  expect_error(fit_gauss(c(1, 2)), "at least 3 non-missing", fixed = TRUE)
  expect_error(fit_gauss(rep(2, 10)), "no spread", fixed = TRUE)
})

test_that("`fit_gauss()` ignores missing values", {
  vec <- withr::with_seed(101, stats::rnorm(100, mean = 50, sd = 10))
  expect_equal(fit_gauss(c(vec, NA, NA)), fit_gauss(vec))
})

test_that("`fit_gauss(mad = TRUE)` returns the estimates, even with no spread", {
  expect_equal(fit_gauss(rep(2, 10), mad = TRUE), c(mu = 2, sigma = 0))
  expect_equal(fit_gauss(c(1, 2, 3, 4, 100), mad = TRUE)[["mu"]], 3)
  expect_no_error(fit_gauss(5, mad = TRUE))
})
