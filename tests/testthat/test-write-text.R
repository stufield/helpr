# Setup ----
content <- c(LETTERS, letters)
withr::defer({
  unlink("out.txt", force = TRUE)
  unlink("content.txt", force = TRUE)
})

# Testing ----
test_that("`write_text()` writes correct text out to file", {
  expect_snapshot(
    write_text(path = "content.txt", lines = content)
  )
  expect_true(file.exists("content.txt"))
  new_content <- read_text("content.txt")
  expect_equal(content, new_content) # same as the original text
})

test_that("`write_text()` creates file when it isn't already present", {
  before <- ls_dir() # getting list of files prior to writing out the content
  expect_snapshot(
    write_text(path = "out.txt", lines = content)
  )
  after <- ls_dir() # obtaining an updated file list

  # this should only include the name of the text file
  diff <- setdiff(after, before)
  expect_equal(diff, "out.txt")
})

test_that("`write_text()` does not overwrite when 'overwrite' != TRUE", {
  suppressMessages(write_text(path = "out.txt", lines = content))
  # this file already exists
  expect_snapshot(
    write_text(path = "out.txt", lines = content, overwrite = FALSE)
  )
})

test_that("`write_text()` overwrites pre-existing files when asked to", {
  to_overwrite <- paste0(50:60, content)
  expect_snapshot(
    write_text(path = "out.txt", lines = to_overwrite, overwrite = TRUE)
  )
  # these should be equivalent if the file was successfully overwritten
  expect_equal(to_overwrite, read_text("out.txt"))
})

test_that("`write_text()` errors clearly if the directory does not exist", {
  # it said "Writing ...", then "cannot open the connection" and a warning
  path <- file.path(withr::local_tempdir(), "nodir", "x.txt")
  expect_error(write_text(path, "a"), "does not exist", fixed = TRUE)
  expect_false(file.exists(path))
  expect_no_warning(try(write_text(path, "a"), silent = TRUE))
})

test_that("`write_text()` requires a single path", {
  msg <- "`path` must be a character path to a file."
  expect_error(write_text(c("a", "b"), "x"), msg, fixed = TRUE)
  expect_error(write_text(NA_character_, "x"), msg, fixed = TRUE)
  expect_error(write_text(1, "x"), msg, fixed = TRUE)
})

test_that("`write_text()` does not overwrite unless asked, and returns a flag", {
  withr::local_options(list(signal.quiet = TRUE))
  path <- withr::local_tempfile(fileext = ".txt")
  expect_true(write_text(path, c("a", "b")))
  expect_equal(read_text(path), c("a", "b"))
  expect_false(write_text(path, "new"))                 # exists; left as is
  expect_equal(read_text(path), c("a", "b"))
  expect_true(write_text(path, "new", overwrite = TRUE))
  expect_equal(read_text(path), "new")
})
