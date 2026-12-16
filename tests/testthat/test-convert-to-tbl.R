
lst <- list(C1 = c(48.385, 28.998), C2 = c(42.491, 99.284, 17.959, 33.837))
df  <- data.frame(lst)
dbl <- df$C1
int <- 1:4L
lgl <- c(TRUE, FALSE, FALSE, TRUE, TRUE, TRUE)
tbl <- table(lgl)
chr <- LETTERS[seq(1, 11, by = 2)]
fct <- as.factor(chr)
mtx <- as.matrix(df)

test_that("convert_to_tbl() returns a tibble for all inputs", {
  for ( x in list(df, lst, tbl, fct, mtx, dbl, chr, lgl, int) ) {
    if ( inherits(x, "tbl_df") ) next
    expect_s3_class(suppressWarnings(convert_to_tbl(x)), "tbl_df")
  }
})

test_that("convert_to_tbl() returns the correct values for each class", {
  expect_equal(convert_to_tbl(tbl),
               tibble::tibble("FALSE" = 2, "TRUE" = 4))
  expect_equal(convert_to_tbl(lst), tibble::as_tibble(data.frame(lst)))
  x <- tibble::as_tibble(setNames(data.frame("A", "C", "E", "G", "I", "K"),
                                  paste0("v", 1:6)))
  expect_equal(convert_to_tbl(chr), x)
  expect_equal(convert_to_tbl(mtx), tibble::as_tibble(df, rownames = NA))
  x <- tibble::as_tibble(
    setNames(data.frame(as.list(c(lst$C1, lst$C1))), paste0("v", 1:4))
  )
  expect_equal(convert_to_tbl(dbl), x)
})

test_that("convert_to_tbl() converts a data frame, warns for a tibble", {
  # a plain data frame is converted, without a warning
  expect_no_warning(x <- convert_to_tbl(df))
  expect_s3_class(x, "tbl_df")
  expect_equal(as.data.frame(x), df)
  # a tibble has nothing to do
  tb <- tibble::as_tibble(df)
  expect_warning(
    x <- convert_to_tbl(tb),
    "`x` is already a `tibble`. Returning 'tb'",
    fixed = TRUE
  )
  expect_identical(x, tb)
})

test_that("convert_to_tbl() keeps the row names of a data frame", {
  d <- data.frame(a = 1:2, row.names = c("x", "y"))
  expect_equal(rownames(convert_to_tbl(d)), c("x", "y"))
})

test_that("convert_to_tbl() on a factor gives default names, keeps levels", {
  # was blank names, which a tibble does not allow
  out <- convert_to_tbl(fct)
  expect_named(out, paste0("v", seq_along(fct)))
  expect_equal(attr(out, "levels"), levels(fct))
  expect_equal(unlist(out, use.names = FALSE), chr)
  # a named factor keeps its names
  f <- factor(c(a = "x", b = "y"))
  expect_named(convert_to_tbl(f), c("a", "b"))
})

test_that("convert_to_tbl() fills in blank names of a partially named vector", {
  x <- convert_to_tbl(c(a = 1, 2, c = 3))
  expect_named(x, c("a", "v2", "c"))
  expect_equal(unlist(x, use.names = FALSE), c(1, 2, 3))
  expect_named(convert_to_tbl(c(a = "x", "y")), c("a", "v2"))
})

test_that("convert_to_tbl() handles zero-length vectors", {
  # used to fail: "'names' attribute [1] must be the same length ..."
  for ( x in list(character(0), numeric(0), integer(0), logical(0)) ) {
    out <- convert_to_tbl(x)
    expect_s3_class(out, "tbl_df")
    expect_equal(dim(out), c(0L, 0L))
  }
})

test_that("convert_to_tbl() gives default names to a matrix without dimnames", {
  m <- matrix(1:4, nrow = 2L)
  out <- convert_to_tbl(m)
  expect_named(out, c("V1", "V2"))
  expect_equal(out$V2, c(3L, 4L))
  # one-sided dimnames
  colnames(m) <- c("a", "b")
  expect_named(convert_to_tbl(m), c("a", "b"))
  m2 <- matrix(1:4, nrow = 2L, dimnames = list(c("r1", "r2"), NULL))
  expect_equal(rownames(convert_to_tbl(m2)), c("r1", "r2"))
  expect_named(convert_to_tbl(m2), c("V1", "V2"))
})

test_that("convert_to_tbl() on a 1-D and 2-D table", {
  expect_equal(dim(convert_to_tbl(table(c("a", "b", "a")))), c(1L, 2L))
  t2 <- table(mtcars$cyl, mtcars$gear)
  expect_equal(dim(convert_to_tbl(t2)), c(3L, 3L))
})

test_that("convert_to_tbl() errors for unsupported classes", {
  expect_error(convert_to_tbl(NULL), "No method available for class", fixed = TRUE)
  expect_error(convert_to_tbl(sum), "No method available for class", fixed = TRUE)
})
