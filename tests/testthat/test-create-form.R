
# Setup ----
ft <- c("ft_2802.68", "ft_9251.29", "ft_1942.70", "ft_5751.80", "ft_9608.12")

# Testing ----
test_that("it is a formula with the correct elements", {
  form <- create_form("Group", ft)
  expect_s3_class(form, "formula")
  expect_equal(as.character(form),
               c("~", "Group",
                 paste(ft, collapse = " + ")))
})

test_that("it is as light as possible", {
  form <- create_form("class", ft)
  expect_equal(ls(environment(form)), c("env", "expr"))
  expect_equal(get("expr", environment(form)), unclass(form), ignore_attr = TRUE)
  expect_equal(get("env", environment(form)), attr(form, ".Environment"))
})

test_that("non-default collapse argument is properly parsed", {
  form <- create_form("Group", ft, collapse = "*")
  expect_s3_class(form, "formula")
  expect_equal(as.character(form),
               c("~", "Group",
                 paste(ft, collapse = " * ")))
})

test_that("the calling environment can be easliy captured", {
  x    <- 1:100
  form <- create_form("class", ft, env = environment())
  expect_equal(ls(environment(form)), c("form", "x"))
  expect_equal(get("x", environment(form)), 1:100)
})

test_that("non-syntactic names are backticked, syntactic ones are not", {
  form <- create_form("my class", c("a b", "2x", "ok_1.5"))
  expect_equal(
    as.character(form),
    c("~", "`my class`", "`a b` + `2x` + ok_1.5")
  )
  expect_equal(all.vars(form), c("my class", "a b", "2x", "ok_1.5"))
})

test_that("terms that parse as expressions are left as they are", {
  form <- create_form("log(y)", "x", "I(z^2)", "a:b")
  expect_equal(as.character(form), c("~", "log(y)", "x + I(z^2) + a:b"))
})

test_that("`...` takes features as separate strings or a vector", {
  expect_equal(create_form("y", "a", "b"), create_form("y", c("a", "b")),
               ignore_attr = TRUE)
})

test_that("a formula with backticked names can be used to fit a model", {
  df <- data.frame(`my y` = c(1, 2, 3, 5), `x 1` = c(1, 2, 4, 5),
                   check.names = FALSE)
  fit <- lm(create_form("my y", "x 1"), data = df)
  expect_equal(names(coef(fit)), c("(Intercept)", "`x 1`"))
})
