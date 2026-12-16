
test_that("the `is_logspace()` numeric method gets it right", {
  expect_type(is_logspace(runif(100, 5, 10)), "logical")
  expect_false(is_logspace(matrix(rnorm(100, mean = 1000), ncol = 10)))
  expect_true(is_logspace(matrix(rnorm(100, mean = 10), ncol = 10)))
  expect_false(is_logspace(runif(100, 1000, 10000)))
})


test_that("the `is_logspace()` integer method gets it right", {
  expect_true(is_logspace(2:15))
  expect_false(is_logspace(500:600))
})


test_that("the `is_logspace()` S3 `soma_adat` method gets it right", {
  data <- withr::with_seed(1,
    structure(
      data.frame(id = LETTERS[1:5L],
                 ft_1234.56 = rnorm(5, mean = 5000, sd = 100)),
      class = c("soma_adat", "data.frame")
    )
  )
  expect_false(is_logspace(data))
  apts <- "ft_1234.56"
  new1 <- log10(data[, apts])
  expect_true(is_logspace(new1))
  new2 <- log(data[, apts])
  expect_true(is_logspace(new2))
  new3 <- log2(data[, apts])
  expect_true(is_logspace(new3))
})

test_that("the `is_logspace()` data.frame method gets it right", {
  df <- data.frame(1:15, 15:1)
  expect_true(is_logspace(df))
  df2 <- data.frame(a = round(runif(50, 500, 1000)),
                    b = round(runif(50, 550, 650)),
                    c = round(runif(50, 1000, 1500)))
  expect_false(is_logspace(df2))
})

test_that("`is_logspace()` errors if there is nothing to judge", {
  msg <- "`x` has no non-missing values"
  expect_error(is_logspace(numeric(0)), msg, fixed = TRUE)
  expect_error(is_logspace(c(NA_real_, NA)), msg, fixed = TRUE)
  expect_error(is_logspace(data.frame(a = letters[1:3])), msg, fixed = TRUE)
  expect_true(is_logspace(c(NA, 5, 6)))       # NAs are ignored
})

test_that("`is_logspace()` has no method for other classes", {
  expect_error(is_logspace("a"), "Could not find the appropriate S3 method",
               fixed = TRUE)
  expect_error(is_logspace(list(1)), "'list'", fixed = TRUE)
  expect_error(is_logspace(NULL), "'NULL'", fixed = TRUE)
})

test_that("`is_logspace()` uses only the numeric columns of a data frame", {
  df <- data.frame(id = letters[1:4], a = c(1000, 2000, 3000, 4000), b = 5:8)
  expect_false(is_logspace(df))
  df$a <- log10(df$a)
  expect_true(is_logspace(df))
  expect_true(is_logspace(tibble::as_tibble(df)))
})
