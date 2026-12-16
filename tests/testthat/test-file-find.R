
# Setup ----
root <- withr::local_tempdir(.local_envir = teardown_env())
file.create(file.path(root, c("a.R", "b.csv", ".hidden.R")))
dir.create(file.path(root, "sub"))
file.create(file.path(root, "sub", c("c.R", "d.txt")))

# Testing ----
test_that("`file_find()` searches recursively and returns full paths", {
  x <- file_find("[.]R$", root)
  expect_s3_class(x, "helpr_path")
  expect_equal(
    sort(basename(x)), c("a.R", "c.R")
  )
  # `helpr_path` collapses the "//" that `tempdir()` can contain
  expect_true(all(startsWith(unclass(x), as_helpr_path(root))))
})

test_that("`file_find()` matches directories too", {
  x <- file_find("^sub$", root)
  expect_equal(basename(x), "sub")
  expect_true(all(is.dir(x)))
})

test_that("`file_find()` returns a zero-length path when nothing matches", {
  x <- file_find("no-such-file", root)
  expect_s3_class(x, "helpr_path")
  expect_length(x, 0L)
})

test_that("`file_find()` takes a regular expression, case sensitive", {
  expect_equal(basename(file_find("^a[.]R$", root)), "a.R")
  expect_length(file_find("^A[.]R$", root), 0L)
})
