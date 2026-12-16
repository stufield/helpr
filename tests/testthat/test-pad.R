
test_that("long strings are unchanged", {
  lengths <- sample(40:100, 10)
  strings <- vapply(
    lengths,
    function(.x) paste(letters[sample(26, .x, replace = TRUE)], collapse = ""),
    ""
  )
  padded <- pad(strings, width = 30)
  expect_equal(nchar(padded), nchar(strings))
})

test_that("padding right gives proper string", {
  expect_equal(pad("foo", 4), "foo ")
  expect_equal(pad("foo", 4, side = "l"), " foo")
  x <- "this is a test"
  expect_equal(pad(x, nchar(x)), x)           # does nothing b/c width => pad
  expect_equal(pad(x, nchar(x), "l"), x)   # does nothing b/c width => pad
  # expanded
  expect_equal(pad(x, 25), "this is a test           ")
  expect_equal(pad(x, 25, "l"), "           this is a test")
  # length greater than 1
  expect_equal(pad(letters, 5), paste(letters, "   "))
  expect_equal(pad(letters, 5, "l"), paste("   ", letters))
})

test_that("directions work for simple case", {
  w <- 10
  pad2 <- function(x) pad("stu", width = w, side = x)
  expect_equal(pad2("right"),  "stu       ")
  expect_equal(pad2("left"),   "       stu")
  expect_equal(pad2("both"),   "   stu    ")
  # nchar is same
  expect_equal(nchar(pad2("right")), w)
  expect_equal(nchar(pad2("left")), w)
  expect_equal(nchar(pad2("both")), w)
})

test_that("padding based of length works", {
  # \u4e2d is a 2-characters-wide Chinese character
  tmp <- function(...) pad("\u4e2d", ..., side = "both")
  expect_equal(tmp(width = 6), "  \u4e2d  ")
  expect_equal(tmp(width = 5), " \u4e2d  ")   # unequal padding to the right
})

test_that("pad() does not escape the string", {
  # `encodeString()` turned a newline into the 2 characters `\n` and doubled a
  # backslash; `show_symbols()` printed the `/\/` mustache as `/\\/`
  # control characters have no display width, so only the content is checked
  expect_true(startsWith(pad("a\nb", 5), "a\nb"))
  expect_false(grepl("\\n", pad("a\nb", 5), fixed = TRUE))
  expect_equal(pad("a\\b", 5), "a\\b  ")
  expect_equal(pad("/\\/", 5, "left"), "  /\\/")
  expect_true(startsWith(pad("tab\there", 10), "tab\there"))
})

test_that("pad() keeps `NA`, and handles empty and non-character input", {
  expect_equal(pad(c("a", NA), 3), c("a  ", NA))
  expect_equal(pad(NA_character_, 3, "both"), NA_character_)
  expect_equal(pad(character(0), 3), character(0))
  expect_equal(pad("", 3), "   ")
  expect_equal(pad(1:2, 3), c("1  ", "2  "))
  expect_equal(pad(factor("a"), 3), "a  ")
  expect_error(pad("a", 3, "top"), "should be one of")
})

test_that("pad() pads each string to `width`, not to the longest", {
  expect_equal(pad(c("a", "bbb"), 2), c("a ", "bbb"))
  expect_equal(nchar(pad(c("a", "bbb"), 5)), c(5L, 5L))
})
