
# Sets with no intersection
withr::with_seed(101, {
  a <- sample(LETTERS, 10L)
  b <- sample(letters, 10L)
})
diffs <- diff_vecs(a, b)

# Sets with an intersection
c <- LETTERS[1:10L]
d <- LETTERS[5:15L]
diffs2 <- diff_vecs(c, d)

test_that("diff_vecs() identifies intersections as expected", {
  expect_length(diffs$unique_a, 10L)
  expect_length(diffs$unique_b, 10L)
  expect_length(diffs2$inter, 6L) # There should be shared values
})

test_that("diff_vecs() identifies differences as expected", {
  expect_length(diffs$inter, 0L) # There should be no shared values
})

test_that("diff_vecs() produces similar output to setdiff()", {
  # unique_a is calc w/ setdiff(), so these outputs should be the same
  expect_setequal(setdiff(a, b), diffs$unique_a)
})

test_that("diff_vecs() prints summary to the console when 'verbose = TRUE'", {
  expect_snapshot_output(diff_vecs(a, b, verbose = TRUE))
})

test_that("diff_vecs() accepts long inline calls as arguments", {
  # `deparse()` of a long call has several strings; made the `names<-` fail
  out <- diff_vecs(
    c("aaaaaaaaaa", "bbbbbbbbbb", "cccccccccc", "dddddddddd", "eeeeeeeeee",
      "ffffffffff", "gggggggggg", "hhhhhhhhhh"),
    c("a", "aaaaaaaaaa"),
    verbose = FALSE
  )
  expect_length(out, 4L)
  expect_match(names(out)[1L], "^unique_c\\(\"aaaaaaaaaa\"")
  expect_equal(names(out)[2:4], c("unique_c(\"a\", \"aaaaaaaaaa\")", "inter", "unique"))
  expect_equal(out$inter, "aaaaaaaaaa")
  expect_length(out[[1L]], 7L)
})
