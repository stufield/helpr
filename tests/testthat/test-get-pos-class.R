# Setup -------
n <- 100
withr::with_seed(298734, {
  x             <- matrix(rnorm(n * 20), n, 20)
  class_integer <- sample(c(0, 1), n, replace = TRUE)
  # factors intentionally inverted to test warning message:
  class_factor  <- factor(class_integer, levels = c("1", "0"))
  class_labels  <- factor(ifelse(class_integer == 1, "positive", "negative"),
                          levels = c("negative", "positive"))
  pos_size      <- sample(1:100, size = n, replace = TRUE)
  neg_size      <- 100 - pos_size
})

# Testing -----
# binomial
test_that("`get_pos_class.glm()` works for glm with binomial family", {
  # supplying binary 0, 1 vector
  fit <- glm(class_integer ~ x, family = "binomial")
  expect_equal(get_pos_class(fit), 1)

  fit <- glm(class_labels ~ x, family = "binomial")
  expect_equal(as.character(get_pos_class(fit)), "positive")

  fit <- glm(cbind(pos_size, neg_size) ~ x, family = "binomial")
  expect_equal(get_pos_class(fit), "pos_size")
})

test_that("`get_pos_class.glm()` warns about strange results", {
  reverse_labels <- factor(class_labels, levels = c("positive", "negative"),
                              ordered = TRUE)
  fit <- glm(reverse_labels ~ x, family = "binomial")
  expect_message(
    out <- get_pos_class(fit), fixed = TRUE,
    "Check how the response was supplied to `glm()`."
  )
  expect_equal(out, "negative")

  fit <- glm(cbind(N = neg_size, Y = pos_size) ~ x, family = "binomial")
  expect_message(
    out <- get_pos_class(fit), fixed = TRUE,
    "Check how the response was supplied to `glm()`."
  )
  expect_equal(out, "N")

  fit <- glm(class_factor ~ x, family = "binomial")
  expect_message(
    get_pos_class(fit),
   "Extracted positive class is `0`, `N`, `neg`, or `negative`"
  )
})

# Other model classes ----
# The packages are not dependencies, so a minimal object of the class
# (with the element the method reads) is used instead of a fitted model.
fake <- function(cls, ...) structure(list(...), class = cls)

test_that("`get_pos_class()` takes the 2nd level for most model classes", {
  expect_equal(get_pos_class(fake("lda", lev = c("ctl", "case"))), "case")
  expect_equal(get_pos_class(fake("libml_nb", levels = c("ctl", "case"))), "case")
  expect_equal(get_pos_class(fake("naiveBayes", levels = c("ctl", "case"))), "case")
  expect_equal(get_pos_class(fake("kknn", classes = c("ctl", "case"))), "case")
  expect_equal(get_pos_class(fake("svm", levels = c("ctl", "case"))), "case")
  expect_equal(get_pos_class(fake("randomForest", classes = c("ctl", "case"))),
               "case")
  expect_equal(get_pos_class(fake("glmnet", classnames = c("ctl", "case"))),
               "case")
})

test_that("`get_pos_class()` takes the 1st level for `caret::train`", {
  expect_equal(get_pos_class(fake("train", levels = c("case", "ctl"))), "case")
})

test_that("`get_pos_class.gbm()` uses `class` levels, or the last of `classes`", {
  m <- fake("gbm", class = factor(c("ctl", "case", "ctl"), levels = c("ctl", "case")))
  expect_equal(get_pos_class(m), "case")
  expect_equal(get_pos_class(fake("gbm", classes = c("a", "b", "c"))), "c")
})

test_that("survival model classes always have the positive class '1'", {
  for ( cls in c("psm", "survreg", "survregnet", "coxnet2") ) {
    expect_equal(get_pos_class(fake(cls)), "1")
  }
})

test_that("a non-binary classification model is an error", {
  msg <- "Non-binary classification model detected"
  expect_error(get_pos_class(fake("lda", lev = c("a", "b", "c"))), msg, fixed = TRUE)
  expect_error(get_pos_class(fake("svm", levels = "a")), msg, fixed = TRUE)
  expect_error(get_pos_class(fake("randomForest", classes = c("a", "a"))), msg,
               fixed = TRUE)
  expect_error(get_pos_class(fake("train", levels = letters[1:3])), msg,
               fixed = TRUE)
})

test_that("`select_binary()` picks the requested element of 2 values", {
  expect_equal(select_binary(c("a", "b"), 1L), "a")
  expect_equal(select_binary(c("a", "b"), 2L), "b")
  expect_equal(select_binary(c(0, 1), 2L), 1)
})

test_that("`get_pos_class.glm()` errors for a family other than binomial", {
  fit <- glm(pos_size ~ x, family = "poisson")
  expect_error(get_pos_class(fit), "`glm` models with family 'poisson'",
               fixed = TRUE)
})
