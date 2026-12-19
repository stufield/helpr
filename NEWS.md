# helpr (development version)

## Breaking changes

* `expect_snapshot_plot()` is now superseded. It stops with a message
  to use `vdiffr::expect_doppelganger()` instead, which takes a
  title followed by a plot param. This change makes figure snapshots
  more platform stable between macOS and Linux.
  - the internal `save_fig()` was also removed.

## Minor improvements and fixes

* Fix the spelling of "superseded" in the message of `expect_error_free()`.


# helpr 0.0.4

## Breaking changes

* `%[[%` now errors if `y` does not select exactly 1 value of the same type from
  each element of a list, and returns `NULL` for an empty list. It dropped
  missing elements, spliced longer values, and coerced mixed types, so the
  result was out of line with `x`. Check that every element has `y` (and that
  the values have one type) before the call.

* `calc_qvalue()` now errors for input that gave `NA` q-values or an obscure
  message: fewer than 2 p-values, missing or out-of-range p-values, a `lambda`
  vector with fewer than 4 unique values or any value outside [0, 1), and an
  estimated `pi0` of 0 or less. Remove missing p-values before the call.

* `col2rn()` now errors if the column `name` is not in `data`. It silently
  removed the row names and returned the data. Check the column name.

* `convert2df()` is renamed `convert_to_tbl()` and now returns a `tibble`
  (`tbl_df`) in place of a `data.frame`. Replace `convert2df(x)` with
  `convert_to_tbl(x)`, and call `as.data.frame()` on the result if you need a
  plain data frame. Row names of a matrix, table, or data frame are kept. A
  `data.frame` is converted without a warning (a `tibble` still gives the
  "already a" warning). Blank names of a partly named vector, and of an unnamed
  factor, become `v1`, `v2`, ...; a matrix without column names gets `V1`, `V2`,
  ...; and zero-length input returns an empty tibble, in place of an error.

* `ls_dir()` now errors if `dir` does not exist ("The directory ... does not
  exist.") or is a file ("... is not a directory."), as `fs::dir_ls()` does, and
  if `dir` is not a single path. It returned an empty result for a missing
  directory or a file, so a misspelled directory looked empty, and a vector of
  directories returned only the first one's paths with their prefix.
  `info_dir()` and `file_find()` call `ls_dir()`, so they error too. Check the
  path first with `dir.exists()` if you relied on an empty result.

* `p_value_FDR()` now returns `fdr_p` in the original order of `p`. For unsorted
  `p` the adjusted values were attached to the wrong p-values, e.g.
  `p_value_FDR(c(0.04, 0.001, 0.03, 0.02, 0.5))$fdr_p` differed from
  `p.adjust(p, "fdr")`. Re-run any analysis that used `fdr_p` from unsorted
  input.

## Dependencies

* **tibble** is now in `Imports`; it is used by `enrich_test()`, `info_dir()`,
  `jagged_tbl()`, `convert_to_tbl()`, and `p_value_FDR()`, which failed when it
  was not installed. It is loaded on first use, not at `library(helpr)`.
* **withr** is no longer used at run time, except by the unit test helper
  `expect_snapshot_plot()`; `ls_dir()`, `write_list()`, `write_latex_tbl()`, and
  the `plot()` methods for `fdr`, `q_value`, and `mix_k2` objects now use base R
  and restore the original settings on exit, including after an error. It stays
  in `Suggests` for tests and examples.

## Minor improvements and fixes

* The `/` and `+` operators on `helpr_path` objects now give `NA` for a missing
  part (`"a/NA"` before) and a zero-length path for a zero-length part (`"a/"`
  before), as `helpr_path()` does.
* `add_class(x, NULL)` now returns `x` unchanged, with the warning as before; it
  also set the implicit class as an explicit `class` attribute.
* `add_color()` and the `add_style` functions now error with a clear message if
  `col` is not a single string. `rm_style()` no longer treats a literal `|` as
  part of a color code.
* `add_rowid()` and `rn2col()` now error with a clear message if the new column
  already exists; before, the call failed with "undefined columns selected".
* `add_style` functions now print "helpr styling function"; they printed
  "megaverse".
* `be_hard()` functions now print without failing for a function argument,
  unnamed arguments, or no arguments, and an inline function is shown as
  `<anonymous>`.
* `be_safe()` and `be_quiet()` now error at once if `.f` is not a function, as
  `be_hard()` does.
* `calc_ccc()` now errors for missing values and for fewer than 3 pairs; it
  returned `NA` for every element, or `NaN` limits.
* `create_form()` now wraps names that are not valid R syntax in backticks, e.g.
  `"my var"` or `"2x"`; these gave a syntax error. Terms that parse, such as
  `"log(y)"` or `"x:z"`, are left as written.
* `cross_tab()` no longer errors when a variable with the same name as a column
  exists in the calling environment, e.g. `cyl <- "x"; cross_tab(mtcars, cyl)`.
  It still errors for quoted names and for variables that hold a column name. It
  now also evaluates expressions in the caller's environment, so
  `cross_tab(df, x > cutoff)` finds a local `cutoff`.
* `diff_vecs()` no longer errors when an argument is a long inline call, e.g.
  `diff_vecs(c("a", "b", ...), y)`; the list names are now built with
  `deparse1()`.
* `dots_list2()` now keeps every argument when `!!!` is used, e.g.
  `f(!!!list(a = 1), b = 2)` returned only `a`; `!!!` can also be used more than
  once.
* `enrich_test()` now requires its list input to have exactly the names `n11`,
  `n1_`, `n_1`, and `n`, and its counts to be non-negative whole numbers without
  missing values. A misspelled list name was silently treated as missing and the
  other values were recycled, giving a wrong table; bad counts gave obscure
  errors.
* `expect_snapshot_plot(type = "pdf")` now saves the plot to a `*.pdf` file; the
  temporary file always had a `.png` extension.
* `fit()`, `tune()`, `get_model_coef()`, and the other default methods of the S3
  generics now name the generic correctly in their error message when the call
  is long or contains a `.`; the message was garbled.
* `fit_gauss()` now errors with a clear message for non-numeric `x`, no
  non-missing values, fewer than 3 values (robust fit), and `x` with no spread
  (MAD and IQR of 0); these gave obscure errors from `nls()`. Use `mad = TRUE`
  for estimates with no spread.
* `format()` and `print()` of `helpr_bytes` no longer give `"512NA"` for a size
  below 1 or `"NaNNA"` (with a warning) for a negative size.
* `get_compression()` now errors with "File not found" for a missing file or
  directory (a warning and "cannot open the connection" before), and returns
  `"none"` for an uncompressed `*.rds` file; it returned `"unknown"`.
* `get_outliers()` now returns outliers for non-parametric detection when `x`
  has missing values; it returned none at all, as `mad()` was `NA`. The
  parametric limits are now strict, so a value exactly on a limit is not an
  outlier, and a sample with no spread flags only the values that differ from it
  (all values were flagged). The docs now state that the fold-change criterion
  assumes positive values.
* `helpr_path()` now returns `NA` only for elements with a missing input; a path
  that contains "NA", such as `DATA/NAME.csv`, was returned as `NA`. It also
  returns a zero-length path when any input has length zero;
  `helpr_path(character(0), "a")` returned `"/a"`.
* `info_dir()` now returns a zero-row `tibble` with the usual columns for an
  empty directory; it returned `character(0)`.
* `is_logspace()` now errors if `x` has no non-missing values; it returned `NA`,
  which failed in `if()` calls. The docs and tests for `is_monotonic()` and
  `is_int_vec()` now state how ties, `NA`, and infinite values are handled;
  their behavior is unchanged.
* `jagged_tbl()` now errors with its own message when any name of the list is
  blank or `NA`; a partly named list gave a `tibble` error about
  `repaired_names()`.
* `keep_it()` and `discard_it()` now pass unnamed `...` arguments to `lgl`. They
  were matched to `FUN.VALUE` of `vapply()`, so `keep_it(1:5, f, 2)` returned
  the wrong result without an error.
* `logit()` now accepts a numeric matrix or array and keeps its dimensions; it
  gave an error before. Integer input still gives an error. `logit()` and
  `expit()` are also about 30 times faster for a single value, as they no longer
  open a `sink()` and a connection on every call.
* `normal_k2_mixture()` no longer ignores a supplied `start_mu`, `start_sd`, or
  `start_pi` when another entry of `pars` is `NULL` or absent; all of them were
  replaced by random starts. A `pars` list with only some entries (e.g.
  `list(start_mu = c(2, 10))`) now works; it was an error.
* `normal_k2_mixture()` now gives clear errors for bad `data` (not numeric,
  missing or infinite values, fewer than 4 values, or all equal) and bad `pars`
  (wrong length, a non-positive `start_sd`, a `start_pi` outside (0, 1)).
  Before, these gave "missing value where TRUE/FALSE needed" or were accepted.
  Small samples no longer fail in the random starting values.
* `normal_k2_mixture()` now takes the variances of each component about the
  updated means in its EM step, as in the cited reference (Hastie, Tibshirani
  and Friedman, Algorithm 8.1). It was about the previous means; results agree
  to the convergence tolerance, but the first iterations are faster and the
  log-likelihood is guaranteed not to decrease.
* `p_value_FDR()` now checks `alpha` is a number in [0, 1] (`alpha = 1L` was
  rejected and `alpha = 5` accepted), checks `p` is in [0, 1], and removes
  missing p-values with a warning as `p.adjust()` does. Empty or all-`NA` input
  gives a clear error.
* `pad()` no longer escapes its input (a newline became the 2 characters `\n`
  and a backslash was doubled) and keeps `NA` as `NA` (was `"<NA>"`).
  `show_symbols()` therefore prints the ASCII mustache correctly as `/\/`, not
  `/\\/`.
* `plot()` for `mix_k2` objects now draws the line where the 2 weighted
  densities are equal when the 2 standard deviations are equal (it was left
  out), and no longer warns "NaNs produced" when the densities never cross.
* `rep_lgl()` no longer warns for an empty or all-`NA` numeric vector (still
  `FALSE`), is now `TRUE` for `c(Inf, Inf)`, and is `FALSE` for `character(0)`,
  which was `TRUE`, unlike the other classes. The docs now state how `NA` is
  handled.
* `save_rds()` and `save_rda()` now error clearly if `file` is not a single
  path; a vector `file` gave "the condition has length > 1".
* `set_Names()` now errors for zero-length `nms` (it gave all-`NA` names); use
  `nms = NULL` to remove names.
* `signal_rule()` now gives a clear error if `text` is not a single string, and
  sizes the rule correctly when `text` contains color codes.
* `value()` now returns an empty string for zero-length input;
  `value(character(0))` returned `"/"`.
* `write_latex_tbl()` now escapes all LaTeX special characters
  (`\ & % $ # _ { } ~ ^`) in column names, row names, and character cells.
  Before only `_` in names and `%` in cells were escaped, so a cell like `a&b`
  gave a table that failed to compile.
* `write_text()` now errors with "The directory ... does not exist" before it
  reports writing (a message, a warning, and "cannot open the connection"
  before), and `path` must be a single string.

## Maintenance

* Added unit tests for most of the package, which had a coverage of 63%; it is
  now above 99%. New test files cover `liter()`, `piter()`, `file_find()`,
  `dots_list2()`, `normal_k2_mixture()`, `p_value_FDR()`, `trim()`, `squish()`,
  the unit test helpers, the color and style helpers, the printing of paths and
  byte sizes, and the `get_pos_class()` and S3 generic default methods.

## Known issues

* `value()` formats a string as a directory (trailing `/`, no quotes) when it
  matches an existing directory, so its output depends on the working directory.

# helpr 0.0.3

## Breaking changes

* `create_form()` now takes the features in `...` in place
  of the `features` argument. You must now name `collapse`.
  Replace `create_form("y", feats, "*")` with
  `create_form("y", feats, collapse = "*")`, and remove
  `features =` from your calls.

* `cross_tab()` now takes only unquoted column names in
  `...`, and gives an error for quoted strings or variables
  that hold column names. Replace `cross_tab(df, "cyl")`
  with `cross_tab(df, cyl)`. The first argument is now
  `data` in place of `x`.

## Minor improvements and fixes

* `create_form()` now takes one or more features in `...`,
  for example `create_form("y", "a", "b")`. A character
  vector, as in `create_form("y", c("a", "b"))`, also works.
* `cross_tab()` now takes only unquoted column names in `...`,
  and its first argument is now `data`.


# helpr 0.0.2

## Fixes

* Fixed clobbering pkg functions with indexing objects
  - doubled up on things like `is_dbl` which is bad form
  - just renamed the indexing vectors not to
    double use the functions with the same name
  - not necessary, R is smart, but was ugly

## Maintenance

* Added a namespace test in 'inst'
  - simple script to ensure that namespaces
    are kept low (or to a minimum)
  - usage: `Rscript --vanilla inst/test-ns.R`

* Improvements to `enrich_test()`
  - general simplifications
  - separate out into S3 methods: `matrix`, `list`, and `data.frame`
  - gets a new print method and new unit tests
  - the alternative param is now simply
    passed direction to `fisher.test()`
    via the new `...` which allows further extensibility
  - simplifies internal logic and params
  - user is asked to consult `fisher.test()`
    for further information

## Added

* New unit testing helpers

* New `jagged_tbl()` function
  - new function from old code base which is useful here
  - adds tibble package so not sure if I
    want to keep the dependency

* New `file_find()` wrapper
  - documented in filesystem docs
  - thin wrapper around `ls_dir()`

* New function `write_latex_tbl()`
  - from old code but good one to have in the back pocket

* New `piter()` function
  - analogue for `purrr::pmap()` allowing
    for extensible list iteration
  - allows for `~formula` syntax
  - also added `~formula` syntax for `liter()` also

## Removed

* Removed `calc_brier()` from package
  - now lives in `libml` package
* Removed `skip_on_jenkins()`

## Documentation

* cleaned up and improvement
  - minor param changes to `snake_case`,
    so downstream effects are possible

* Fixed broken http-links in p-value FDR
  - multi-line `\url` does not work
    with `pkgdown` parser


# helpr 0.0.1 :tada:

* Initial release! :partying_face:
