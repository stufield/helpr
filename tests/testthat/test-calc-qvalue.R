
x <- withr::with_seed(101, c(seq(0.0001, 0.05, length = 50), runif(950)))
q <- calc_qvalue(x)

test_that("`calc_qvalue()` returns all expected list elements", {
  expect_named(q, c("call", "p_value", "m", "lambda", "lambda_eval",
                    "pi_lambda", "spline_fit", "pi0", "q_value"))
})

test_that("`calc_qvalue()` output vector is the same length as inputted p-values", {
  expect_equal(length(x), length(q$p_value))
})

test_that("`calc_qvalue()` outputs the expected values", {
  expect_equal(sum(q$q_value), 785.22142788827)
})

test_that("`calc_qvalue()` q-values are monotone in p and in [0, 1]", {
  o <- order(x)
  expect_false(is.unsorted(q$q_value[o]))
  expect_true(all(q$q_value >= 0 & q$q_value <= 1))
  expect_true(q$pi0 > 0 && q$pi0 <= 1)
})

test_that("`calc_qvalue()` returns q-values in the order of the input `p`", {
  p   <- withr::with_seed(7, c(runif(20, 0, 0.01), runif(80)))
  shf <- withr::with_seed(8, sample(length(p)))
  expect_equal(calc_qvalue(p)$q_value[shf], calc_qvalue(p[shf])$q_value)
})

test_that("`calc_qvalue()` works with a scalar `lambda`", {
  q2 <- calc_qvalue(x, lambda = 0.5)
  expect_false("spline_fit" %in% names(q2))
  expect_equal(length(q2$q_value), length(x))
  expect_equal(q2$pi0, sum(x > 0.5) / (length(x) * 0.5))
})

test_that("`match_storey = TRUE` uses the `qvalue()` lambda sequence", {
  expect_equal(calc_qvalue(x, match_storey = TRUE)$lambda, seq(0, 0.9, 0.05))
})

test_that("`calc_qvalue()` validates `p`", {
  expect_error(calc_qvalue("a"), "`p` must be numeric.", fixed = TRUE)
  expect_error(calc_qvalue(c(0.1, NA, 0.5)), "must not contain missing",
               fixed = TRUE)
  expect_error(calc_qvalue(c(0.1, 1.5)), "must be in [0, 1]", fixed = TRUE)
  expect_error(calc_qvalue(c(-0.1, 0.5)), "must be in [0, 1]", fixed = TRUE)
  expect_error(calc_qvalue(0.01), "at least 2 p-values", fixed = TRUE)
  expect_error(calc_qvalue(numeric(0)), "at least 2 p-values", fixed = TRUE)
})

test_that("`calc_qvalue()` validates `lambda`", {
  expect_error(calc_qvalue(x, lambda = c(0.1, 0.5, 0.8)),
               "at least 4 unique values", fixed = TRUE)
  expect_error(calc_qvalue(x, lambda = 1), "Invalid choice of `lambda", fixed = TRUE)
  expect_error(calc_qvalue(x, lambda = -1), "Invalid choice of `lambda", fixed = TRUE)
})

test_that("`calc_qvalue()` errors when pi0 cannot be estimated", {
  expect_error(calc_qvalue(rep(0, 50)), "pi0 <= 0", fixed = TRUE)
})

test_that("`calc_qvalue()` works for 2 tests, the smallest allowed", {
  out <- calc_qvalue(c(0.01, 0.9), lambda = 0.5)
  expect_equal(length(out$q_value), 2L)
  expect_false(anyNA(out$q_value))
})

test_that("`plot.q_value()` draws without error and restores `par()`", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  mar <- par("mar")   # nolint: undesirable_linter.
  expect_no_error(plot(q))
  expect_equal(par("mar"), mar)   # nolint: undesirable_linter.
})

test_that("`calc_qvalue()` rejects a `lambda` vector outside [0, 1)", {
  expect_error(calc_qvalue(x, lambda = c(-0.1, 0.2, 0.4, 0.6)),
               "Invalid choice of `lambda", fixed = TRUE)
  expect_error(calc_qvalue(x, lambda = c(0, 0.2, 0.4, 1.5)),
               "Invalid choice of `lambda", fixed = TRUE)
})

test_that("`lambda_eval` sets where `pi0` is evaluated", {
  q_lo <- calc_qvalue(x, lambda_eval = 0.5)
  expect_equal(q_lo$lambda_eval, 0.5)
  expect_equal(q$lambda_eval, max(q$lambda))      # the default
  expect_false(isTRUE(all.equal(q_lo$pi0, q$pi0)))
  expect_equal(q_lo$pi0, predict(q_lo$spline_fit, 0.5)$y)
})

test_that("`calc_qvalue()` records the call, `m`, and the original p-values", {
  expect_equal(q$m, length(x))
  expect_equal(q$p_value, x)
  expect_equal(q$call[[1L]], quote(calc_qvalue))
})

test_that("`plot.q_value()` works for a scalar `lambda` and for large q-values", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  expect_no_error(plot(calc_qvalue(x, lambda = 0.5)))
  # all q-values above `rng[2]`: the range is reset to the smallest ones
  p_hi <- withr::with_seed(3, runif(200, 0.4, 1))
  expect_gt(min(calc_qvalue(p_hi)$q_value), 0.25)
  expect_no_error(plot(calc_qvalue(p_hi)))
  expect_no_error(plot(q, rng = c(0, 0.1)))
})
