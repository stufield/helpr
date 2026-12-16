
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
