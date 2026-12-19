# Unit Test Helpers

Manage whether certain tests are skipped during `devtools::check()`,
`devtools::test()`, or during a temporary automated pipeline builds.
This may be desired if certain tests are time consuming or special
environment characteristics make them undesirable. See
[`testthat::skip_if()`](https://testthat.r-lib.org/reference/skip.html)
and
[`testthat::skip_on_cran()`](https://testthat.r-lib.org/reference/skip.html)
for details.

## Usage

``` r
expect_error_free(...)

skip_on_check()

skip_on_test()

expect_snapshot_plot(...)
```

## Arguments

- ...:

  Arguments passed to
  [`testthat::expect_no_error()`](https://testthat.r-lib.org/reference/expect_no_error.html).
  `expect_snapshot_plot()` takes none: it stops with the advice to use
  `vdiffr::expect_doppelganger()`.

## References

https://testthat.r-lib.org/reference/expect_snapshot_file.html
