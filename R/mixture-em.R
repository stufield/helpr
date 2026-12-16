#' 1 Step of E-M
#'
#' A single step of the EM algorithm.
#'
#' @param y value.
#' @param mu1 value.
#' @param mu2 value.
#' @param sd1 value.
#' @param sd2 value.
#' @param pi_hat value.
#'
#' @importFrom stats dnorm
#' @noRd
em_1_step <- function(y, mu1, mu2, sd1, sd2, pi_hat) {
  # responsibilities of dist-2
  gamma      <- pi_hat * dnorm(y, mu2, sd2) / ((1 - pi_hat) * dnorm(y, mu1, sd1) +
    pi_hat * dnorm(y, mu2, sd2))
  new_mu1    <- sum((1 - gamma) * y) / sum(1 - gamma)
  new_mu2    <- sum(gamma * y) / sum(gamma)
  # The variances are taken about the *new* means (Hastie, Tibshirani and
  # Friedman, Algorithm 8.1, step 3). They were taken about the old
  # `mu1`/`mu2`: it reached the same fixed point and the likelihood still
  # rose in every test, but it is not the M-step of the cited reference,
  # so monotonicity was not guaranteed and the first steps were slower.
  new_var1   <- sum((1 - gamma) * (y - new_mu1)^2) / sum(1 - gamma) # variance
  new_var2   <- sum(gamma * (y - new_mu2)^2) / sum(gamma)           # variance
  new_pi_hat <- mean(gamma)
  LL         <- log((1 - new_pi_hat) * dnorm(y, new_mu1, sqrt(new_var1)) +
                    new_pi_hat * (dnorm(y, new_mu2, sqrt(new_var2))) )
  list(mu     = c(new_mu1, new_mu2),
       sigma  = sqrt(c(new_var1, new_var2)),
       pi_hat = new_pi_hat,
       loglik = sum(LL),
       responsibilities_2 = gamma
  )
}

#' Choose Initial Conditions
#'
#' @param y value.
#' @param k value.
#' @importFrom stats rexp rnorm runif sd
#' @noRd
choose_init <- function(y, k = 2) {
  # every bin needs >= 2 values for `sd()`; redraw otherwise. A bin of 0 or
  # 1 values gave `NA`, and an obscure error, for small `y`. For a normal
  # draw the first sample is kept, so the RNG stream is unchanged.
  repeat {
    idx <- sample(1:k, length(y), replace = TRUE)
    if ( all(tabulate(idx, k) >= 2L) ) break
  }
  bins   <- split(y, idx)
  emp_mu <- vapply(bins, mean, numeric(1))
  emp_sd <- vapply(bins, sd, numeric(1))
  if ( any(emp_sd == 0) ) {
    emp_sd[which(emp_sd == 0)] <- runif(sum(emp_sd == 0), 0, sd(y))
  }
  sigma_k <- 1 / rexp(k, rate = emp_sd)
  mu_k    <- rnorm(k, mean = emp_mu, sd = sigma_k)
  list(start_mu = mu_k, start_sd = sigma_k, start_pi = runif(1))
}

#' Check the Data
#'
#' @param data The `data` of [normal_k2_mixture()].
#' @return `NULL`, invisibly; errors if `data` can't be fit.
#' @noRd
check_mixture_data <- function(data) {
  if ( !is.numeric(data) || anyNA(data) || any(is.infinite(data)) ) {
    stop("`data` must be a numeric vector without missing or infinite values.",
         call. = FALSE)
  }
  if ( length(data) < 4L || sd(data) == 0 ) {
    stop("`data` must have at least 4 values, which are not all equal.",
         call. = FALSE)
  }
  invisible(NULL)
}

#' Check the Starting Parameters
#'
#' Names, lengths and ranges of the user supplied `pars`. `NULL` entries
#' (and absent ones) are allowed; they are filled in later.
#'
#' @param pars A list, see [normal_k2_mixture()].
#' @return `pars`, with all 3 entries present (`NULL` if not supplied).
#' @noRd
check_start_pars <- function(pars) {
  good_names <- c("start_mu", "start_sd", "start_pi")
  if ( !is.list(pars) || any(!names(pars) %in% good_names) ) {
    signal_oops("Pars arg is:", value(names(pars)))
    signal_info("Should be:", value(good_names))
    stop(
      "Check spelling of list names for `pars =` argument.",
      call. = FALSE
    )
  }
  # (the old code also accepted e.g. `start_pi = 1.5` or a negative sd)
  ok_num <- function(.x, n) {
    is.numeric(.x) && length(.x) == n && all(is.finite(.x))
  }
  is_ok <- list(
    start_mu = function(.x) ok_num(.x, 2L),
    start_sd = function(.x) ok_num(.x, 2L) && all(.x > 0),
    start_pi = function(.x) ok_num(.x, 1L) && .x > 0 && .x < 1
  )
  msg <- c(
    start_mu = "`start_mu` must be 2 finite numbers.",
    start_sd = "`start_sd` must be 2 positive numbers.",
    start_pi = "`start_pi` must be 1 number between 0 and 1."
  )
  for ( nm in names(pars) ) {
    if ( !is.null(pars[[nm]]) && !is_ok[[nm]](pars[[nm]]) ) {
      stop(msg[[nm]], call. = FALSE)
    }
  }
  pars[good_names] <- pars[good_names]   # add absent names as NULL
  pars
}

#' Fill in Missing Starting Parameters
#'
#' Replace only the `NULL` entries of `pars` with random starts.
#' Before, `names(nulls)` (all names) was used in place of the names of
#' the `NULL` ones, so *every* entry was replaced as soon as any was
#' `NULL`; e.g. a supplied `start_mu` was silently ignored.
#'
#' @param pars A list from `check_start_pars()`.
#' @param data The data.
#' @noRd
fill_start_pars <- function(pars, data) {
  nulls <- vapply(pars, is.null, NA)
  if ( any(nulls) ) {
    null_nms <- names(nulls)[nulls]           # which are NULL
    def_pars <- choose_init(y = data, k = 2)  # get start pars
    pars[null_nms] <- def_pars[null_nms]      # replace NULLs with starts
  }
  pars
}

#' 2-distribution (k2) Gaussian Mixture Model
#'
#' Estimates the parameters of a 2 distribution mixture model
#' via expectation maximization.
#'
#' @param data `numeric(n)`. At least 4 finite values that are not all equal.
#' @param pars A named list of initial values: `start_mu` (2 means),
#'   `start_sd` (2 positive standard deviations), and `start_pi`
#'   (the mixing proportion of the second component, in (0, 1)).
#'   Any that are `NULL` or absent are chosen at random, so set a seed
#'   (e.g. `set.seed()`) for reproducible results. The order of the 2
#'   components in the result depends on the starting values. A single
#'   random start can end in a poor local optimum (compare
#'   the final `loglik` over several seeds, or supply `pars`).
#' @param max_iter `integer(1)`. Max number of iterations to perform.
#' @param max_restarts `integer(1)`. Max number of restarts to perform.
#' @param eps `double(1)`. Machine precision for when to stop the algorithm.
#'
#' @return A `mix_k2` class object.
#' @author Stu Field
#' @references Tibshirani and Hastie
#'
#' @examples
#' # Generate 2 gaussian distributions
#' x <- withr::with_seed(101,
#'   c(rnorm(100, mean = 10, sd = 1), rnorm(100, mean = 2, sd = 2)))
#' mix_theta <- normal_k2_mixture(x)
#' mix_theta
#'
#' @export
normal_k2_mixture <- function(data, pars = list(start_mu = NULL,
                                                start_sd = NULL,
                                                start_pi = NULL),
                              max_iter = 1000,
                              max_restarts = 25,
                              eps = 1e-08) {

  check_mixture_data(data)
  pars <- check_start_pars(pars)
  pars <- fill_start_pars(pars, data)

  mu_par     <- pars$start_mu
  sigma_par  <- pars$start_sd
  pi_par     <- pars$start_pi
  iter       <- numeric(1)
  loglik     <- numeric(1)
  loglik_vec <- numeric(0)
  restarts   <- numeric(1)
  dll        <- 1 + eps

  while ( dll > eps ) {
    iter <- iter + 1
    tmp  <- em_1_step(y   = data,
                      mu1 = mu_par[1L],
                      mu2 = mu_par[2L],
                      sd1 = sigma_par[1L],
                      sd2 = sigma_par[2L],
                      pi_hat = pi_par)
    mu_par    <- tmp$mu
    sigma_par <- tmp$sigma
    pi_par    <- tmp$pi_hat
    dll       <- abs(loglik - tmp$loglik)
    loglik    <- tmp$loglik
    loglik_vec[iter] <- loglik
    if ( iter >= max_iter || min(sigma_par) < 1e-06 ) {
      signal_oops(
        "No convergence ... OR ... One of the variances is going to zero."
      )
      signal_info("Restarting with new initial conditions.")
      new_pars  <- choose_init(y = data, k = 2)
      mu_par    <- new_pars$start_mu
      sigma_par <- new_pars$start_sd
      pi_par    <- new_pars$start_pi
      restarts  <- restarts + 1
      if ( restarts > max_restarts ) {
        stop(
          "Too many restarts. Possible extreme outliers in distribution.",
          call. = FALSE
        )
      }
      iter   <- 0
      loglik <- 0
      loglik_vec <- numeric(0)
      dll    <- 1 + eps
    }
  }

  signal_done("Iteration ...", iter)
  structure(
    list(y      = data,
         mu     = mu_par,
         sigma  = sigma_par,
         pi_hat = pi_par,
         lambda = c(1 - pi_par, pi_par),
         loglik = loglik,
         loglik_vec = loglik_vec,
         niter      = iter,
         restarts   = restarts,
         posterior  = tmp$responsibilities_2,
         fn         = "normal_k2_mixture"),
    class = c("mix_k2", "list")
  )
}

#' Print Method
#' @param x A `mix_k2` object generated from [normal_k2_mixture()].
#' @noRd
#' @export
print.mix_k2 <- function(x, ...) {
  signal_rule(paste("Mix Type:", x$fn), line_col = "blue", lty = "double")
  key <- c("n", "iter", "mu", "sigma", "pi_hat",
           "lambda", "final loglik") |> pad(15)
  value <- list(n = length(x$y), iter = x$niter, muvec = x$mu,
                sigmavec = x$sigma, pi = x$pi_hat, lambda = x$lambda,
                loglik = x$loglik)
  value <- lapply(value, function(.x) {
    .x <- round(.x, digits = 3L)
    if ( length(.x) > 1L ) {
      .x <- paste0("[", paste0(.x, collapse = ", "), "]")
    }
    add_style$blue(.x)
  })
  liter(key, value, function(.x, .y) {
    writeLines(paste(add_style$red(symbl$bullet), .x, .y))
  })
  signal_rule(line_col = "green", lty = "double")
  invisible(x)
}

#' Plot Method
#'
#' S3 plot method for `"mix_k2"` objects.
#'
#' @rdname normal_k2_mixture
#'
#' @param x A `mix_k2` object generated from `normal_k2_mixture`.
#' @param type `character(1)`. Matched string one of: "density",
#'   "likelihood" or "posterior".
#' @param title `character(1)`. Title for the plot.
#' @param ... Additional parameters for extensibility.
#'
#' @author Stu Field
#' @references See Tibshirani and Hastie ("bible"); pg. 273.
#'
#' @examples
#' plot(mix_theta)
#' plot(mix_theta, "like")
#' plot(mix_theta, "post")
#' @importFrom graphics plot par lines hist axis box
#' @importFrom stats density
#' @export
plot.mix_k2 <- function(x, type = c("density", "likelihood", "posterior"),
                        title = NULL, ...) {
  type <- match.arg(type)
  k    <- length(x$mu)
  # restore graphics params on exit, also if a plot call errors
  op <- par(   # nolint: undesirable_linter.
    mgp = c(2.00, 0.75, 0.00), mar = c(3L, 4L, 3L, 1L)
  )
  on.exit(par(op))   # nolint: undesirable_linter.

  if ( type == "density" ) {
    if ( is.null(title) ) {
      title <- "Density Histogram"
    }
    sort_y <- sort(x$y)
    col_vec <- c("darkred", "navy")
    plot_df <- lapply(1:k, function(.i) {
      dnorm(sort_y, mean = x$mu[.i], sd = x$sigma[.i]) * x$lambda[.i]
    })
    max <- max(unlist(plot_df))
    hist(sort_y, prob = TRUE, main = title,
         xlab = sprintf("Data (n = %i)", length(x$y)), ylab = "Prob",
         col = "gray80", ylim = c(0, max), ...)
    box()
    lines(density(sort_y), lty = 2, lwd = 1, col = 1)
    for ( i in 1:k ) {
      lines(sort_y, plot_df[[i]], col = col_vec[i], lwd = 2)
    }
    abline(v = equal_likelihood_pt(x), lty = 2, col = "green")
  } else if ( type == "likelihood" ) {
    plot(x$loglik_vec, main = "Log-likelihood Trajectory", type = "b",
         ylab = "Log-Likelihood", xlab = "Iteration", lty = 2,
         col = "navy", pch = 21, bg = "darkred", lwd = 1.5, cex = 1.2)
    grid(col = "gray75")
  } else if ( type == "posterior" ) {
    max <- max(1, hist(x$y, plot = FALSE)$density)
    hist(x$y, prob = TRUE, main = "Posterior Responsibilities", xlab = "Data",
         breaks = 20, col = "gray80", ylim = c(0, max), ...)
    lines(density(x$y), lty = 2, col = 1, lwd = 1.5)
    lines(sort(x$y), x$posterior[order(x$y)], type = "b", lty = 2,
          col = "navy", pch = 21, bg = "darkred", lwd = 1.5, cex = 1.2)
    axis(1, at = x$y, labels = NA, col.ticks = 3, lwd.ticks = 2, tcl = 0.5)
  }
}

#' Calculate Equal Probability
#'
#' Calculate the point of equal likelihood between *2* distributions.
#'
#' @param x A `mix_k2` class object.
#' @return A scalar.
#' @examples
#' equal_likelihood_pt(mix_theta)
#' @noRd
equal_likelihood_pt <- function(x) {
  stopifnot(inherits(x, "mix_k2"))
  a <- (1 / (2 * x$sigma[1L]^2)) - (1 / (2 * x$sigma[2L]^2))
  b <- (x$mu[2L] / x$sigma[2L]^2) - (x$mu[1L] / x$sigma[1L]^2)
  cc <- (x$mu[1L]^2 / (2 * x$sigma[1]^2)) - (x$mu[2L]^2 / (2 * x$sigma[2L]^2)) -
    (log(x$sigma[2L] / x$sigma[1L] * x$lambda[1L] / x$lambda[2L]))
  if ( abs(a) < sqrt(.Machine$double.eps) ) {
    # equal variances: the quadratic is a line. Dividing by `a` (0) gave
    # `NaN`, so no point was returned; e.g. for `mu = c(0, 4)` it is 2
    lik <- -cc / b
  } else {
    disc <- b^2 - 4 * a * cc
    # no real root: the curves never cross. `sqrt()` of a negative gave
    # `NaN` and a warning
    lik <- if ( disc < 0 ) {
      numeric(0)
    } else {
      (-b + c(1, -1) * sqrt(disc)) / (2 * a)
    }
  }
  lik[which(lik > min(x$mu) & lik < max(x$mu))]
}
