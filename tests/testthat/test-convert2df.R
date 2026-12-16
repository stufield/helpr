
lst <- list(C1 = c(48.385, 28.998), C2 = c(42.491, 99.284, 17.959, 33.837))
df  <- data.frame(lst)
dbl <- df$C1
int <- 1:4L
lgl <- c(TRUE, FALSE, FALSE, TRUE, TRUE, TRUE)
tbl <- table(lgl)
chr <- LETTERS[seq(1, 11, by = 2)]
fct <- as.factor(chr)
mtx <- as.matrix(df)

test_that("convert2df() returns the correct data class for all inputs", {
  # For all input classes, returned object should be a data frame
  expect_s3_class(convert2df(lst), "data.frame")
  expect_s3_class(convert2df(tbl), "data.frame")
  expect_s3_class(convert2df(fct), "data.frame")
  expect_s3_class(convert2df(mtx), "data.frame")

  # These classes are all converted using the 'numeric' method
  expect_s3_class(convert2df(dbl), "data.frame")
  expect_s3_class(convert2df(chr), "data.frame")
  expect_s3_class(convert2df(lgl), "data.frame")
})

test_that("convert2df() returns the correct values for the classes it dispatches on", {
  # Should throw warning if object is already a df
  expect_warning(
    x <- convert2df(df),
    "`x` is already a `data.frame`. Returning 'df'",
    fixed = TRUE
  )
  expect_equal(x, df)
  expect_equal(convert2df(tbl),
               data.frame("FALSE" = 2, "TRUE" = 4, check.names = FALSE))
  expect_equal(convert2df(lst), data.frame(lst))
  x <- setNames(data.frame("A", "C", "E", "G", "I", "K"), paste0("v", 1:6))
  expect_equal(convert2df(chr), x)
  attr(x, "levels") <- levels(fct)
  expect_equal(convert2df(fct), unname(x))
  expect_equal(convert2df(mtx), df)
  x <- setNames(data.frame(as.list(c(lst$C1, lst$C1))), paste0("v", 1:4))
  expect_equal(convert2df(dbl), x)
})

test_that("convert2df() fills in blank names of a partially named vector", {
  x <- convert2df(c(a = 1, 2, c = 3))
  expect_named(x, c("a", "v2", "c"))
  expect_equal(unlist(x, use.names = FALSE), c(1, 2, 3))
  expect_named(convert2df(c(a = "x", "y")), c("a", "v2"))
})

test_that("convert2df() handles zero-length vectors", {
  # used to fail: "'names' attribute [1] must be the same length ..."
  for ( x in list(character(0), numeric(0), integer(0), logical(0)) ) {
    out <- convert2df(x)
    expect_s3_class(out, "data.frame")
    expect_equal(dim(out), c(0L, 0L))
  }
})

test_that("convert2df() gives default names to a matrix without dimnames", {
  m <- matrix(1:4, nrow = 2L)
  out <- convert2df(m)
  expect_named(out, c("V1", "V2"))
  expect_equal(out$V2, c(3L, 4L))
  # one-sided dimnames
  colnames(m) <- c("a", "b")
  expect_named(convert2df(m), c("a", "b"))
  m2 <- matrix(1:4, nrow = 2L, dimnames = list(c("r1", "r2"), NULL))
  expect_equal(rownames(convert2df(m2)), c("r1", "r2"))
  expect_named(convert2df(m2), c("V1", "V2"))
})

test_that("convert2df() on a 1-D and 2-D table", {
  expect_equal(dim(convert2df(table(c("a", "b", "a")))), c(1L, 2L))
  t2 <- table(mtcars$cyl, mtcars$gear)
  expect_equal(dim(convert2df(t2)), c(3L, 3L))
})

test_that("convert2df() errors for unsupported classes", {
  expect_error(convert2df(NULL), "No method available for class", fixed = TRUE)
  expect_error(convert2df(sum), "No method available for class", fixed = TRUE)
})
