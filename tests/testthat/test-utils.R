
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

# Other packages import these internal helpers with `getFromNamespace()`, so
# they must keep existing and keep their behavior (see the comment in utils.R).
test_that("the helpers other packages import still exist", {
  for ( fn in c("is_seq", "add_seq", "get_analytes", "get_meta", "is_soma_adat") ) {
    expect_true(exists(fn, envir = asNamespace("helpr"), inherits = FALSE),
                info = fn)
    expect_true(is.function(utils::getFromNamespace(fn, "helpr")), info = fn)
  }
})

test_that("`add_seq()` turns SeqIds into feature names", {
  expect_equal(add_seq(c("1234-56", "12345-6_7")), c("seq.1234.56", "seq.12345.6"))
  expect_error(add_seq(1234), "inherits")
})

test_that("`get_analytes()` and `get_meta()` split feature from meta names", {
  df <- data.frame(id = 1:2, seq.1234.56 = 1:2, seq.9999.1 = 3:4, grp = "a")
  expect_equal(get_analytes(df), c("seq.1234.56", "seq.9999.1"))
  expect_equal(get_meta(df), c("id", "grp"))
  nms <- c("a", "seq.1234.56", "b")
  expect_equal(get_analytes(nms), "seq.1234.56")
  expect_equal(get_meta(nms), c("a", "b"))
  expect_equal(get_analytes(data.frame(x = 1)), character(0))
  expect_equal(get_meta(data.frame(x = 1)), "x")
})

test_that("`is_soma_adat()` tests the class", {
  expect_false(is_soma_adat(data.frame()))
  expect_true(is_soma_adat(structure(data.frame(), class = c("soma_adat", "data.frame"))))
  expect_false(is_soma_adat(NULL))
})
