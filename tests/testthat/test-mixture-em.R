
# Setup ----
# Two well separated components, fixed by a seed
y <- withr::with_seed(
  101, c(rnorm(100, mean = 10, sd = 1), rnorm(100, mean = 2, sd = 2))
)
start <- list(mu = c(2, 10), sigma = c(2, 1), pi_hat = 0.5)

# Iterate `em_1_step()` n times from `start`; return all steps
run_em <- function(y, start, n) {
  step <- start
  out  <- vector("list", n)
  for ( i in seq_len(n) ) {
    step <- em_1_step(y, step$mu[1L], step$mu[2L], step$sigma[1L], step$sigma[2L],
                      step$pi_hat)
    out[[i]] <- step
  }
  out
}

# Testing ----
test_that("`em_1_step()` returns the expected elements", {
  x <- em_1_step(y, 2, 10, 2, 1, 0.5)
  expect_named(x, c("mu", "sigma", "pi_hat", "loglik", "responsibilities_2"))
  expect_length(x$mu, 2L)
  expect_length(x$sigma, 2L)
  expect_length(x$responsibilities_2, length(y))
  expect_true(all(x$responsibilities_2 >= 0 & x$responsibilities_2 <= 1))
  expect_equal(x$pi_hat, mean(x$responsibilities_2))
})

test_that("`em_1_step()` M-step: means and variances use the same weights", {
  x <- em_1_step(y, 2, 10, 2, 1, 0.5)
  g <- x$responsibilities_2
  expect_equal(x$mu, c(sum((1 - g) * y) / sum(1 - g), sum(g * y) / sum(g)))
  # variances are about the *new* means (they were about the old ones)
  expect_equal(
    x$sigma^2,
    c(sum((1 - g) * (y - x$mu[1L])^2) / sum(1 - g),
      sum(g * (y - x$mu[2L])^2) / sum(g))
  )
})

test_that("the log-likelihood never decreases from step to step", {
  for ( seed in 1:20 ) {
    d  <- withr::with_seed(seed, c(rnorm(60), rnorm(40, 3, 1.5)))
    ll <- vapply(run_em(d, list(mu = c(-1, 4), sigma = c(2, 0.5), pi_hat = 0.5), 50L),
                 function(.s) .s$loglik, 0.1)
    expect_false(any(diff(ll) < -1e-8), info = paste("seed", seed))
  }
})

test_that("`em_1_step()` converges to a fixed point of the M-step", {
  last <- run_em(y, start, 300L)[[300L]]
  nxt  <- em_1_step(y, last$mu[1L], last$mu[2L], last$sigma[1L], last$sigma[2L],
                    last$pi_hat)
  expect_equal(nxt$mu, last$mu, tolerance = 1e-6)
  expect_equal(nxt$sigma, last$sigma, tolerance = 1e-6)
  expect_equal(nxt$pi_hat, last$pi_hat, tolerance = 1e-6)
  # and recovers the generating parameters of the data
  expect_equal(last$mu, c(2, 10), tolerance = 0.3)
  expect_equal(last$sigma, c(2, 1), tolerance = 0.3)
  expect_equal(last$pi_hat, 0.5, tolerance = 0.1)
})

test_that("`check_start_pars()` returns all 3 entries, `NULL` if absent", {
  x <- check_start_pars(list(start_mu = c(1, 2)))
  expect_named(x, c("start_mu", "start_sd", "start_pi"))
  expect_equal(x$start_mu, c(1, 2))
  expect_null(x$start_sd)
  expect_null(x$start_pi)
  expect_named(check_start_pars(list()), c("start_mu", "start_sd", "start_pi"))
})

test_that("`check_start_pars()` validates names, lengths and ranges", {
  withr::local_options(list(signal.quiet = TRUE))
  expect_error(check_start_pars(list(mu = 1)), "Check spelling", fixed = TRUE)
  expect_error(check_start_pars(1:3), "Check spelling", fixed = TRUE)
  expect_error(check_start_pars(list(start_mu = 5)), "`start_mu` must be 2",
               fixed = TRUE)
  expect_error(check_start_pars(list(start_mu = c(1, NA))), "`start_mu` must be 2",
               fixed = TRUE)
  expect_error(check_start_pars(list(start_sd = c(-1, 1))), "`start_sd` must be 2",
               fixed = TRUE)
  expect_error(check_start_pars(list(start_sd = c(0, 1))), "`start_sd` must be 2",
               fixed = TRUE)
  expect_error(check_start_pars(list(start_pi = 1.5)), "`start_pi` must be 1",
               fixed = TRUE)
  expect_error(check_start_pars(list(start_pi = 0)), "`start_pi` must be 1",
               fixed = TRUE)
  expect_error(check_start_pars(list(start_pi = c(0.2, 0.3))),
               "`start_pi` must be 1", fixed = TRUE)
})

test_that("`fill_start_pars()` replaces only the `NULL` entries", {
  # used to replace *all* entries if any was NULL
  pars <- check_start_pars(list(start_mu = c(1, 9), start_pi = 0.3))
  out  <- withr::with_seed(1, fill_start_pars(pars, y))
  expect_equal(out$start_mu, c(1, 9))
  expect_equal(out$start_pi, 0.3)
  expect_length(out$start_sd, 2L)
  expect_true(all(out$start_sd > 0))
  # all supplied: nothing to fill, and the RNG is not touched
  full <- list(start_mu = c(1, 9), start_sd = c(1, 2), start_pi = 0.4)
  seed_before <- withr::with_seed(5, runif(1))
  expect_equal(withr::with_seed(5, {
    fill_start_pars(full, y)
    runif(1)
  }), seed_before)
  expect_equal(fill_start_pars(full, y), full)
})

test_that("`choose_init()` works for the smallest allowed data", {
  # a bin of < 2 values gave `NA` for `sd()`
  for ( seed in 1:50 ) {
    out <- withr::with_seed(seed, choose_init(c(1, 2, 5, 6), k = 2))
    expect_false(anyNA(unlist(out)), info = paste("seed", seed))
    expect_true(all(out$start_sd > 0))
  }
})

test_that("`normal_k2_mixture()` returns a `mix_k2` with expected elements", {
  withr::local_options(list(signal.quiet = TRUE))
  x <- withr::with_seed(2, normal_k2_mixture(y))
  expect_s3_class(x, c("mix_k2", "list"), exact = TRUE)
  expect_named(
    x, c("y", "mu", "sigma", "pi_hat", "lambda", "loglik", "loglik_vec",
         "niter", "restarts", "posterior", "fn")
  )
  expect_equal(x$y, y)
  expect_equal(sum(x$lambda), 1)
  expect_equal(x$lambda, c(1 - x$pi_hat, x$pi_hat))
  expect_length(x$loglik_vec, x$niter)
  expect_false(any(diff(x$loglik_vec) < -1e-8))
  expect_equal(x$loglik, tail(x$loglik_vec, 1L))
  expect_length(x$posterior, length(y))
})

test_that("`normal_k2_mixture()` recovers the 2 components", {
  withr::local_options(list(signal.quiet = TRUE))
  x   <- withr::with_seed(2, normal_k2_mixture(y))
  ord <- order(x$mu)    # the order of the components is arbitrary
  expect_equal(x$mu[ord], c(2, 10), tolerance = 0.3)
  expect_equal(x$sigma[ord], c(2, 1), tolerance = 0.3)
  expect_equal(x$lambda, c(0.5, 0.5), tolerance = 0.1)
})

test_that("`normal_k2_mixture()` is reproducible, and exact with full `pars`", {
  withr::local_options(list(signal.quiet = TRUE))
  a <- withr::with_seed(7, normal_k2_mixture(y))
  b <- withr::with_seed(7, normal_k2_mixture(y))
  expect_equal(a, b)
  # supplied starts: no RNG, so no seed is needed
  full <- list(start_mu = c(2, 10), start_sd = c(2, 1), start_pi = 0.5)
  expect_equal(normal_k2_mixture(y, full), normal_k2_mixture(y, full))
  # components then follow the order of the starts
  x <- normal_k2_mixture(y, full)
  expect_true(x$mu[1L] < x$mu[2L])
})

test_that("`normal_k2_mixture()` uses partial `pars` given", {
  withr::local_options(list(signal.quiet = TRUE))
  x <- withr::with_seed(3, normal_k2_mixture(y, list(start_mu = c(2, 10))))
  expect_s3_class(x, "mix_k2")
  expect_true(x$mu[1L] < x$mu[2L])
})

test_that("`normal_k2_mixture()` works for a very small sample", {
  withr::local_options(list(signal.quiet = TRUE))
  d <- c(1, 1.1, 1.2, 8, 8.1, 8.3)
  # supplied starts: a single random start can end in a poor local optimum
  x <- normal_k2_mixture(
    d, list(start_mu = c(0, 9), start_sd = c(1, 1), start_pi = 0.5)
  )
  expect_equal(x$mu, c(1.1, 8.1333333), tolerance = 1e-4)
  # and a random start must at least run for this size of data
  for ( seed in 1:10 ) {
    expect_s3_class(withr::with_seed(seed, normal_k2_mixture(d)), "mix_k2")
  }
})

test_that("`normal_k2_mixture()` validates `data`", {
  msg <- "`data` must be a numeric vector without missing or infinite values."
  expect_error(normal_k2_mixture(letters), msg, fixed = TRUE)
  expect_error(normal_k2_mixture(c(y, NA)), msg, fixed = TRUE)
  expect_error(normal_k2_mixture(c(y, Inf)), msg, fixed = TRUE)
  expect_error(normal_k2_mixture(c(1, 2, 3)), "at least 4 values", fixed = TRUE)
  expect_error(normal_k2_mixture(rep(1, 20)), "not all equal", fixed = TRUE)
})

test_that("`normal_k2_mixture()` passes bad `pars` on to the check", {
  expect_error(normal_k2_mixture(y, list(start_pi = 1.5)), "`start_pi` must be 1",
               fixed = TRUE)
})

# Equal likelihood point ----
make_mix <- function(mu, sigma, lambda) {
  structure(list(mu = mu, sigma = sigma, lambda = lambda), class = "mix_k2")
}
# the 2 weighted densities must be equal at the point
dens_diff <- function(m, pt) {
  m$lambda[1L] * dnorm(pt, m$mu[1L], m$sigma[1L]) -
    m$lambda[2L] * dnorm(pt, m$mu[2L], m$sigma[2L])
}

test_that("`equal_likelihood_pt()` is where the weighted densities cross", {
  for ( m in list(
    make_mix(c(0, 4), c(1, 2), c(0.5, 0.5)),
    make_mix(c(2, 10), c(2, 1), c(0.5, 0.5)),
    make_mix(c(2, 10), c(2, 1), c(0.3, 0.7)),
    make_mix(c(-3, 5), c(1.5, 0.7), c(0.8, 0.2))
  ) ) {
    pt <- equal_likelihood_pt(m)
    expect_length(pt, 1L)
    expect_true(pt > min(m$mu) && pt < max(m$mu))
    expect_equal(dens_diff(m, pt), 0, tolerance = 1e-10)
  }
})

test_that("`equal_likelihood_pt()` handles equal standard deviations", {
  # used to return `numeric(0)`: the quadratic term is 0, so `a = 0`
  m <- make_mix(c(0, 4), c(1, 1), c(0.5, 0.5))
  expect_equal(equal_likelihood_pt(m), 2)
  m <- make_mix(c(0, 4), c(1.5, 1.5), c(0.7, 0.3))
  pt <- equal_likelihood_pt(m)
  expect_length(pt, 1L)
  expect_equal(dens_diff(m, pt), 0, tolerance = 1e-10)
  # a larger weight on component 1 moves the point towards component 2
  expect_true(pt > 2)
})

test_that("`equal_likelihood_pt()` returns nothing when there is no crossing", {
  # no real root; used to warn "NaNs produced"
  # same centre; the wide, heavy component 2 is always the larger density
  m <- make_mix(c(0, 0), c(1, 3), c(0.1, 0.9))
  expect_no_warning(pt <- equal_likelihood_pt(m))
  expect_length(pt, 0L)
  # roots outside the range of the means are dropped too
  m <- make_mix(c(0, 0.1), c(1, 1.001), c(0.99, 0.01))
  expect_length(equal_likelihood_pt(m), 0L)
  expect_error(equal_likelihood_pt(list()), "inherits")
})

# print and plot methods ----
fitted <- local({
  withr::local_options(list(signal.quiet = TRUE))
  normal_k2_mixture(y, list(start_mu = c(2, 10), start_sd = c(2, 1),
                            start_pi = 0.5))
})

test_that("`print.mix_k2()` shows the fit and returns `x` invisibly", {
  out <- capture.output(res <- withVisible(print(fitted)))
  expect_false(res$visible)
  res <- res$value
  expect_identical(res, fitted)
  expect_true(any(grepl("Mix Type: normal_k2_mixture", out, fixed = TRUE)))
  expect_true(any(grepl("n ", out) & grepl("200", out)))
  expect_true(any(grepl("final loglik", out, fixed = TRUE)))
})

test_that("`plot.mix_k2()` draws each type and restores `par()`", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  op <- par(c("mar", "mgp"))   # nolint: undesirable_linter.
  for ( type in c("density", "likelihood", "posterior") ) {
    expect_no_error(plot(fitted, type))
  }
  expect_no_error(plot(fitted, title = "My title"))
  expect_equal(par(c("mar", "mgp")), op)   # nolint: undesirable_linter.
  expect_error(plot(fitted, "foo"), "should be one of")
})

# Restarts ----
slow <- list(start_mu = c(6, 6.1), start_sd = c(10, 10), start_pi = 0.5)

test_that("`normal_k2_mixture()` restarts when it does not converge in time", {
  # seed 6: the slow start is abandoned once, then a random start converges
  withr::local_options(list(signal.quiet = TRUE))
  x <- withr::with_seed(6, normal_k2_mixture(y, slow, max_iter = 15))
  expect_s3_class(x, "mix_k2")
  expect_gte(x$restarts, 1)
  expect_lt(x$niter, 15)
  # the trajectory is the one of the *last* start only
  expect_length(x$loglik_vec, x$niter)
  expect_false(any(diff(x$loglik_vec) < -1e-8))
})

test_that("`normal_k2_mixture()` says when it restarts", {
  out <- capture.output(
    withr::with_seed(6, normal_k2_mixture(y, slow, max_iter = 15))
  )
  out <- rm_style(out)
  expect_true(any(grepl("No convergence", out, fixed = TRUE)))
  expect_true(any(grepl("Restarting with new initial conditions", out, fixed = TRUE)))
  expect_true(any(grepl("Iteration ...", out, fixed = TRUE)))
})

test_that("`normal_k2_mixture()` stops after too many restarts", {
  withr::local_options(list(signal.quiet = TRUE))
  expect_error(
    normal_k2_mixture(y, slow, max_iter = 2L, max_restarts = 0L),
    "Too many restarts", fixed = TRUE
  )
  expect_error(
    withr::with_seed(1, normal_k2_mixture(y, max_iter = 2L, max_restarts = 3L)),
    "Too many restarts", fixed = TRUE
  )
})

test_that("`choose_init()` replaces a zero standard deviation of a bin", {
  # values repeat, so a bin of identical values has sd = 0 (seed 21 draws one)
  d   <- c(1, 1, 1, 1, 5, 5, 5, 5, 9, 9)
  out <- withr::with_seed(21, choose_init(d, k = 2))
  expect_true(all(out$start_sd > 0 & is.finite(out$start_sd)))
  expect_length(out$start_mu, 2L)
  expect_gt(out$start_pi, 0)
  expect_lt(out$start_pi, 1)
})
