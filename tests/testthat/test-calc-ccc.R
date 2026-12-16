
test_that("`calc_ccc()` returns the correct values", {
  withr::with_seed(101, {
    x <- rnorm(100)
    y <- rnorm(100)
  })
  ccc <- calc_ccc(x, y)
  expect_error(calc_ccc(x, c(y, 1)))
  expect_named(ccc, c("rho_c", "ci95", "Z", "p_value"))
  expect_equal(ccc$ci95, c(lower = -0.089276638680582,
                           upper = 0.296252008416967))
  expect_equal(ccc$rho_c, 0.10752819)
  expect_equal(ccc$Z, 0.10794551224656)
  expect_equal(ccc$p_value, 0.91403891446702)
})

test_that("`calc_ccc()` errors for missing values or fewer than 3 pairs", {
  x <- c(1, 2, 3, 4, 5)
  y <- c(1.1, 2.3, 2.9, 4.2, 5.1)
  expect_error(calc_ccc(c(x[1:4], NA), y), "must not contain missing",
               fixed = TRUE)
  expect_error(calc_ccc(x, c(y[1:4], NA)), "must not contain missing",
               fixed = TRUE)
  expect_error(calc_ccc(c(1, 2), c(1, 3)), "at least 3 pairs", fixed = TRUE)
  expect_error(calc_ccc("a", "b"), "is.numeric")
  expect_no_error(calc_ccc(x[1:3], y[1:3]))
})

test_that("`calc_ccc()` is 1 for perfect agreement and symmetric in x and y", {
  x <- c(1, 2, 3, 4, 5, 6)
  y <- c(1.3, 1.9, 3.4, 3.8, 5.2, 6.4)
  expect_equal(calc_ccc(x, x)$rho_c, 1)
  expect_equal(calc_ccc(x, y)$rho_c, calc_ccc(y, x)$rho_c)
  # a location shift lowers concordance, not correlation
  expect_lt(calc_ccc(x, y + 10)$rho_c, calc_ccc(x, y)$rho_c)
})
