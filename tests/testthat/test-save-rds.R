
# Setup ----
withr::defer({
  unlink("out.rds", force = TRUE)
  unlink("out.rda", force = TRUE)
  unlink("test.rda", force = TRUE)
})

# Testing ----
test_that("save_rda() only accepts the correct file extension(s)", {
  expect_error(save_rda(mtcars, file = "test.rds"),
               regexp = "Incorrect file extension to `*.rda` file", fixed  = TRUE)
})

test_that("file extensions are coerced properly", {
  x <- c("out.rds", "out.RDS", "out.Rds", "out.RDs")
  test <- vapply(x, function(.f) save_rds(LETTERS, .f), "")
  expect_true(rep_lgl(test))
})

test_that("compression type is 'xz' and file saved correstly", {
  expect_true(file.exists("out.rds"))
  expect_equal(get_compression("out.rds"), "xz")
})

test_that("error trips if invalid file path passed", {
  expect_error(
    save_rds(LETTERS, "out.RData"),
    "Incorrect file extension to `*.rds` file: 'RData'",
    class = "simpleError", fixed = TRUE
  )
})

test_that("`get_Compression()` returns proper compression type", {
  x <- seq(100)
  save(x, file = "test.rda")
  expect_equal(get_compression("test.rda"), "gzip")
  save(x, file = "test.rda", compress = "bzip2")
  expect_equal(get_compression("test.rda"), "bzip2")
  save(x, file = "test.rda", compress = "xz")
  expect_equal(get_compression("test.rda"), "xz")
})

test_that("save_rda() saves serialized objects properly", {
  x <- seq(100)
  y <- LETTERS
  save_rda(x, y, file = "out.rda")
  expect_true(file.exists("out.rda"))
  expect_equal(get_compression("out.rda"), "xz")
})

test_that("`get_compression()` identifies each type, and uncompressed", {
  x <- seq(100)
  f <- withr::local_tempfile(fileext = ".rds")
  saveRDS(x, f, compress = FALSE)
  expect_equal(get_compression(f), "none")
  saveRDS(x, f, compress = "gzip")
  expect_equal(get_compression(f), "gzip")
  saveRDS(x, f, compress = "bzip2")
  expect_equal(get_compression(f), "bzip2")
  saveRDS(x, f, compress = "xz")
  expect_equal(get_compression(f), "xz")
})

test_that("`get_compression()` is 'unknown' for other and very short files", {
  f <- withr::local_tempfile()
  writeBin(raw(10), f)                       # NUL bytes
  expect_equal(get_compression(f), "unknown")
  writeBin(as.raw(1:2), f)                   # < 5 bytes
  expect_equal(get_compression(f), "unknown")
  file.create(f)                             # empty
  expect_equal(get_compression(f), "unknown")
  writeLines("just some text", f)
  expect_equal(get_compression(f), "unknown")
})

test_that("`get_compression()` errors clearly for a missing file or directory", {
  # was a warning ("cannot open file") and "cannot open the connection"
  expect_error(get_compression(withr::local_tempfile()), "File not found",
               fixed = TRUE)
  expect_error(get_compression(withr::local_tempdir()), "File not found",
               fixed = TRUE)
  expect_error(get_compression(c("a", "b")), "single path", fixed = TRUE)
  expect_error(get_compression(NA_character_), "single path", fixed = TRUE)
  expect_no_warning(try(get_compression(withr::local_tempfile()), silent = TRUE))
})

test_that("`save_rds()` round trips and returns the file invisibly", {
  f <- withr::local_tempfile(fileext = ".rds")
  expect_invisible(save_rds(mtcars, f))
  expect_equal(readRDS(f), mtcars)
  expect_true(file.exists(save_rds(mtcars, f)))
})

test_that("`save_rds()` and `save_rda()` require a single `file`", {
  # a vector `file` failed with "the condition has length > 1"
  f2 <- c(withr::local_tempfile(fileext = ".rds"),
          withr::local_tempfile(fileext = ".rds"))
  expect_error(save_rds(1, f2), "`file` must be a single path.", fixed = TRUE)
  expect_error(save_rds(1, NA_character_), "`file` must be a single path.",
               fixed = TRUE)
  expect_error(save_rda(mtcars, file = c("a.rda", "b.rda")),
               "`file` must be a single path.", fixed = TRUE)
})

test_that("`save_rda()` saves several objects and they load back", {
  f <- withr::local_tempfile(fileext = ".rda")
  x1 <- 1
  x2 <- "a"
  save_rda(x1, x2, file = f)
  e <- new.env()
  load(f, envir = e)
  expect_setequal(ls(e), c("x1", "x2"))
  expect_equal(get_compression(f), "xz")
})

test_that("`get_compression()` is 'none' for an uncompressed `*.rda`", {
  x <- seq(100)
  f <- withr::local_tempfile(fileext = ".rda")
  save(x, file = f, compress = FALSE)
  expect_equal(get_compression(f), "none")
})
