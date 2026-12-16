
# Setup ----
p_sorted   <- c(0.01, 0.013, 0.014, 0.19, 0.35, 0.5, 0.63, 0.67, 0.75, 0.81)
# not sorted, and the sort order is not its own inverse
p_shuffled <- c(0.04, 0.001, 0.03, 0.02, 0.5)

# Testing ----
test_that("`p_value_FDR()` returns an `fdr` tibble with expected columns", {
  x <- p_value_FDR(p_sorted)
  expect_s3_class(x, c("fdr", "tbl_df"))
  expect_equal(nrow(x), length(p_sorted))
  expect_named(
    x, c("p_value", "penalty (k/m)", "threshold", "p_hat",
         "fdr", "idx", "fdr_p", "alpha")
  )
  expect_equal(attr(x, "alpha"), 0.05)
})

test_that("`fdr_p` matches `p.adjust()` for sorted input", {
  expect_equal(p_value_FDR(p_sorted)$fdr_p, p.adjust(p_sorted, "fdr"))
})

test_that("`fdr_p` is returned in the original order of unsorted `p`", {
  # previously `fdr[order(p)]`, which is wrong unless the order is an
  # involution; gave c(0.05, 0.05, 0.05, 0.005, 0.5)
  expect_equal(p_value_FDR(p_shuffled)$fdr_p, p.adjust(p_shuffled, "fdr"))
  set.seed(1001)
  p <- runif(50, 0, 0.2)
  expect_equal(p_value_FDR(p)$fdr_p, p.adjust(p, "fdr"))
})

test_that("`idx` gives the position of each sorted p-value in `p`", {
  x <- p_value_FDR(p_shuffled)
  expect_equal(p_shuffled[x$idx], x$p_value)
})

test_that("`alpha` flags significant rows of the step-up procedure", {
  x <- p_value_FDR(p_sorted, alpha = 0.05)
  expect_equal(x$alpha, c(rep("sig.", 3L), rep("null", 7L)))
  x <- p_value_FDR(p_sorted, alpha = 1e-4)
  expect_true(all(x$alpha == "null"))
})

test_that("`alpha` is validated", {
  msg <- "must be a scalar value in [0, 1]"
  expect_error(p_value_FDR(p_sorted, alpha = 5), msg, fixed = TRUE)
  expect_error(p_value_FDR(p_sorted, alpha = -0.1), msg, fixed = TRUE)
  expect_error(p_value_FDR(p_sorted, alpha = NA_real_), msg, fixed = TRUE)
  expect_error(p_value_FDR(p_sorted, alpha = c(0.1, 0.2)), msg, fixed = TRUE)
  expect_error(p_value_FDR(p_sorted, alpha = "a"), msg, fixed = TRUE)
  # integer bounds are fine; used to be rejected by `is_dbl()`
  expect_no_error(p_value_FDR(p_sorted, alpha = 1L))
  expect_no_error(p_value_FDR(p_sorted, alpha = 0))
})

test_that("`p` is validated", {
  expect_error(p_value_FDR("a"), "`p` must be numeric.", fixed = TRUE)
  expect_error(p_value_FDR(c(0.1, 1.5)), "must be in [0, 1]", fixed = TRUE)
  expect_error(p_value_FDR(c(-0.1, 0.5)), "must be in [0, 1]", fixed = TRUE)
  expect_error(p_value_FDR(numeric(0)), "at least one non-missing", fixed = TRUE)
  expect_error(p_value_FDR(c(NA_real_, NA)), "at least one non-missing",
               fixed = TRUE)
})

test_that("missing p-values are removed with a warning, as `p.adjust()`", {
  p <- c(0.04, NA, 0.001, 0.03)
  expect_warning(x <- p_value_FDR(p), "Removing 1 missing p-value", fixed = TRUE)
  expect_equal(nrow(x), 3L)
  # `idx` points into the original vector, NA included
  expect_equal(p[x$idx], x$p_value)
  expect_equal(x$fdr_p, p.adjust(p, "fdr")[!is.na(p)])
})

test_that("ties and a single p-value are handled", {
  p <- c(0.02, 0.02, 0.5)
  expect_equal(p_value_FDR(p)$fdr_p, p.adjust(p, "fdr"))
  expect_equal(p_value_FDR(0.03)$fdr_p, 0.03)
})

test_that("`plot.fdr()` draws without error and restores `par()`", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  op <- par(no.readonly = TRUE)   # nolint: undesirable_linter.
  expect_no_error(plot(p_value_FDR(p_shuffled)))
  expect_equal(par("mar"), op$mar)   # nolint: undesirable_linter.
  expect_equal(par("mgp"), op$mgp)   # nolint: undesirable_linter.
})
