
# https://testthat.r-lib.org/reference/expect_snapshot_file.html
expect_snapshot_csv2 <- function(code, name, ...) {
  name <- paste0(name, ".csv")
  # Announce the file before touching `code`. This way, if `code`
  # unexpectedly fails or skips, testthat will not auto-delete the
  # corresponding snapshot file.
  withr::defer(unlink(name, force = TRUE))
  announce_snapshot_file(name = name)
  path <- suppressMessages(write_list(code, file = name, ...))
  expect_snapshot_file(path, name)
}

# Setup ----
df_list <- list(Cars = head(mtcars), Iris = head(iris))

# Testing ----
test_that("`write_list()` only accepts a list with at least one named element", {
  expect_error(
    write_list(unname(df_list), "write-list-nonames-test.csv"), # un-named list
    "`x` argument must be a named list for at least one entry."
  )
})

test_that("`write_list()` triggers an error if `rn_title` isn't the right length", {
  expect_error(
    # `rn_title` must be vector of length 2
    write_list(df_list, "write-list-error.csv", rn_title = "Foo"),
    "Length of `rn_title =` argument (1) *must* be identical to", fixed = TRUE
  )
})

test_that("`write_list()` generates expected default *.csv", {
  expect_snapshot_csv2(df_list, "write-list-no-rn", rn_title = NULL)
})

test_that("`write_list()` generates expected *.csv if rowname col specified", {
  expect_snapshot_csv2(df_list, "write-list-rn",
                       rn_title = rep_len("Test", 2L))
})

# Setup ----
write_lines <- function(x, ...) {
  f <- withr::local_tempfile(fileext = ".csv", .local_envir = parent.frame())
  suppressMessages(write_list(x, f, ...))
  readLines(f)
}

# Testing ----
test_that("`write_list()` writes an unnamed vector on one row", {
  expect_equal(write_lines(list(a = 1:2, b = 3:4)), c("", "a,1,2", "", "b,3,4"))
})

test_that("`write_list()` writes the names of a named vector as a header", {
  expect_equal(
    write_lines(list(a = c(x = 1, y = 2), b = 3:4)),
    c("", "a,\"x\",\"y\"", "1,2", "", "b,3,4")
  )
})

test_that("`write_list()` writes a zero-length vector as `NA`", {
  expect_equal(write_lines(list(a = character(0), b = 1:2)),
               c("", "a,NA", "", "b,1,2"))
})

test_that("`write_list()` writes a matrix with row names and a title", {
  m <- matrix(1:4, 2L, dimnames = list(c("r1", "r2"), c("c1", "c2")))
  out <- write_lines(list(a = 1:2, m = m), rn_title = c("", "id"))
  expect_equal(
    out,
    c("", "a,1,2", "", "m,", "id,\"c1\",\"c2\"", "\"r1\",1,3", "\"r2\",2,4")
  )
})

test_that("`write_list()` passes `...` to `write.table()`", {
  expect_equal(write_lines(list(a = c("x", "y")), quote = FALSE), c("", "a,x,y"))
})

test_that("`write_list()` overwrites by default and appends with `append`", {
  f <- withr::local_tempfile(fileext = ".csv")
  suppressMessages({
    write_list(list(a = 1), f)
    write_list(list(b = 2), f)
  })
  expect_equal(readLines(f), c("", "b,2"))
  suppressMessages(write_list(list(c = 3), f, append = TRUE))
  expect_equal(readLines(f), c("", "b,2", "", "c,3"))
})

test_that("`write_list()` returns the file invisibly, and reports it", {
  f <- withr::local_tempfile(fileext = ".csv")
  expect_invisible(suppressMessages(write_list(list(a = 1), f)))
  expect_equal(suppressMessages(write_list(list(a = 1), f)), f)
  out <- capture.output(write_list(list(a = 1), f))
  expect_true(any(grepl("Writing", out, fixed = TRUE)))
  withr::local_options(list(signal.quiet = TRUE))
  expect_silent(write_list(list(a = 1), f))
})

test_that("`write_list()` restores `warn` and closes the file", {
  op   <- getOption("warn")
  n_con <- nrow(showConnections())
  f <- withr::local_tempfile(fileext = ".csv")
  suppressMessages(write_list(list(a = 1), f))
  expect_equal(getOption("warn"), op)
  expect_equal(nrow(showConnections()), n_con)
})
