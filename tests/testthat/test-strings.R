
test_that("`trim()` removes white space on both sides by default", {
  expect_equal(trim("  abcd   efgh   "), "abcd   efgh")
  expect_equal(trim("\t\n abc \r\n"), "abc")
  expect_equal(trim(c("  a", "b  ", " c ")), c("a", "b", "c"))
})

test_that("`trim()` can trim one side only", {
  expect_equal(trim("  abc  ", "left"), "abc  ")
  expect_equal(trim("  abc  ", "right"), "  abc")
  expect_equal(trim("  abc  ", side = "both"), "abc")
  expect_error(trim("a", "top"), "should be one of")
})

test_that("`trim()` uses a custom `whitespace` regex", {
  expect_equal(trim("xxabcxx", whitespace = "x"), "abc")
  # the default is space, tab, return, newline, so not a non-breaking space
  expect_equal(trim("\u00a0abc"), "\u00a0abc")
})

test_that("`trim()` keeps `NA`, empty input, and handles `NULL` and factors", {
  expect_equal(trim(c(" a ", NA)), c("a", NA))
  expect_equal(trim(character(0)), character(0))
  expect_equal(trim(NULL), character(0))
  expect_equal(trim(factor(" a ")), "a")
  expect_equal(trim("   "), "")
})

test_that("`squish()` trims and collapses internal white space", {
  expect_equal(squish("  abcd   efgh   "), "abcd efgh")
  expect_equal(squish("a\t\tb\n\nc"), "a b c")
  expect_equal(squish(c(" a  b ", "c   d")), c("a b", "c d"))
  expect_equal(squish("a b"), "a b")           # nothing to do
})

test_that("`squish()` keeps `NA` and empty input", {
  expect_equal(squish(c("a  b", NA)), c("a b", NA))
  expect_equal(squish(character(0)), character(0))
  expect_equal(squish("   "), "")
  expect_equal(squish(NULL), character(0))
})
