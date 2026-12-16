
test_that("`is_seq()` identifies SomaScan-style feature names", {
  x <- c("seq.1234.56", "seq.12345.6", "1234-56", "seq.1234.56.2", "1234.5_1")
  expect_equal(is_seq(x), rep(TRUE, 5L))
  expect_equal(
    is_seq(c("mpg", "seq", "123.4", "seq.1234", "ft_1234.56a", NA)),
    c(FALSE, FALSE, FALSE, FALSE, FALSE, FALSE)
  )
})

test_that("`is_dark_theme()` is FALSE outside of RStudio", {
  skip_if(identical(.Platform$GUI, "RStudio"))
  expect_false(is_dark_theme())
})

test_that("`is_interactive()` is `interactive()`, and can be mocked", {
  expect_equal(is_interactive(), interactive())
  testthat::local_mocked_bindings(is_interactive = function() TRUE)
  expect_true(is_interactive())
})
