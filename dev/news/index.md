# Changelog

## helpr (development version)

### Breaking changes

- [`expect_snapshot_plot()`](https://stufield.github.io/helpr/dev/reference/unit-help.md)
  is now superseded. It stops with a message to use
  `vdiffr::expect_doppelganger()` instead, which takes a title followed
  by a plot param. This change makes figure snapshots more platform
  stable between macOS and Linux.
  - the internal `save_fig()` was also removed.

### Minor improvements and fixes

- Fix the spelling of “superseded” in the message of
  [`expect_error_free()`](https://stufield.github.io/helpr/dev/reference/unit-help.md).

## helpr 0.0.4

### Breaking changes

- `%[[%` now errors if `y` does not select exactly 1 value of the same
  type from each element of a list, and returns `NULL` for an empty
  list. It dropped missing elements, spliced longer values, and coerced
  mixed types, so the result was out of line with `x`. Check that every
  element has `y` (and that the values have one type) before the call.

- [`calc_qvalue()`](https://stufield.github.io/helpr/dev/reference/calc_qvalue.md)
  now errors for input that gave `NA` q-values or an obscure message:
  fewer than 2 p-values, missing or out-of-range p-values, a `lambda`
  vector with fewer than 4 unique values or any value outside \[0, 1),
  and an estimated `pi0` of 0 or less. Remove missing p-values before
  the call.

- [`col2rn()`](https://stufield.github.io/helpr/dev/reference/rownames.md)
  now errors if the column `name` is not in `data`. It silently removed
  the row names and returned the data. Check the column name.

- `convert2df()` is renamed
  [`convert_to_tbl()`](https://stufield.github.io/helpr/dev/reference/convert_to_tbl.md)
  and now returns a `tibble` (`tbl_df`) in place of a `data.frame`.
  Replace `convert2df(x)` with `convert_to_tbl(x)`, and call
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) on the
  result if you need a plain data frame. Row names of a matrix, table,
  or data frame are kept. A `data.frame` is converted without a warning
  (a `tibble` still gives the “already a” warning). Blank names of a
  partly named vector, and of an unnamed factor, become `v1`, `v2`, …; a
  matrix without column names gets `V1`, `V2`, …; and zero-length input
  returns an empty tibble, in place of an error.

- [`ls_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  now errors if `dir` does not exist (“The directory … does not exist.”)
  or is a file (“… is not a directory.”), as
  [`fs::dir_ls()`](https://fs.r-lib.org/reference/dir_ls.html) does, and
  if `dir` is not a single path. It returned an empty result for a
  missing directory or a file, so a misspelled directory looked empty,
  and a vector of directories returned only the first one’s paths with
  their prefix.
  [`info_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  and
  [`file_find()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  call
  [`ls_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md),
  so they error too. Check the path first with
  [`dir.exists()`](https://rdrr.io/r/base/files2.html) if you relied on
  an empty result.

- [`p_value_FDR()`](https://stufield.github.io/helpr/dev/reference/p_value_FDR.md)
  now returns `fdr_p` in the original order of `p`. For unsorted `p` the
  adjusted values were attached to the wrong p-values, e.g.
  `p_value_FDR(c(0.04, 0.001, 0.03, 0.02, 0.5))$fdr_p` differed from
  `p.adjust(p, "fdr")`. Re-run any analysis that used `fdr_p` from
  unsorted input.

### Dependencies

- **tibble** is now in `Imports`; it is used by
  [`enrich_test()`](https://stufield.github.io/helpr/dev/reference/enrich_test.md),
  [`info_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md),
  [`jagged_tbl()`](https://stufield.github.io/helpr/dev/reference/jagged_tbl.md),
  [`convert_to_tbl()`](https://stufield.github.io/helpr/dev/reference/convert_to_tbl.md),
  and
  [`p_value_FDR()`](https://stufield.github.io/helpr/dev/reference/p_value_FDR.md),
  which failed when it was not installed. It is loaded on first use, not
  at [`library(helpr)`](https://stufield.github.io/helpr).
- **withr** is no longer used at run time, except by the unit test
  helper
  [`expect_snapshot_plot()`](https://stufield.github.io/helpr/dev/reference/unit-help.md);
  [`ls_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md),
  [`write_list()`](https://stufield.github.io/helpr/dev/reference/write_list.md),
  [`write_latex_tbl()`](https://stufield.github.io/helpr/dev/reference/write_text.md),
  and the [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
  methods for `fdr`, `q_value`, and `mix_k2` objects now use base R and
  restore the original settings on exit, including after an error. It
  stays in `Suggests` for tests and examples.

### Minor improvements and fixes

- The `/` and `+` operators on `helpr_path` objects now give `NA` for a
  missing part (`"a/NA"` before) and a zero-length path for a
  zero-length part (`"a/"` before), as
  [`helpr_path()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  does.
- `add_class(x, NULL)` now returns `x` unchanged, with the warning as
  before; it also set the implicit class as an explicit `class`
  attribute.
- [`add_color()`](https://stufield.github.io/helpr/dev/reference/signal.md)
  and the `add_style` functions now error with a clear message if `col`
  is not a single string.
  [`rm_style()`](https://stufield.github.io/helpr/dev/reference/signal.md)
  no longer treats a literal `|` as part of a color code.
- [`add_rowid()`](https://stufield.github.io/helpr/dev/reference/rownames.md)
  and
  [`rn2col()`](https://stufield.github.io/helpr/dev/reference/rownames.md)
  now error with a clear message if the new column already exists;
  before, the call failed with “undefined columns selected”.
- `add_style` functions now print “helpr styling function”; they printed
  “megaverse”.
- [`be_hard()`](https://stufield.github.io/helpr/dev/reference/handlers.md)
  functions now print without failing for a function argument, unnamed
  arguments, or no arguments, and an inline function is shown as
  `<anonymous>`.
- [`be_safe()`](https://stufield.github.io/helpr/dev/reference/handlers.md)
  and
  [`be_quiet()`](https://stufield.github.io/helpr/dev/reference/handlers.md)
  now error at once if `.f` is not a function, as
  [`be_hard()`](https://stufield.github.io/helpr/dev/reference/handlers.md)
  does.
- [`calc_ccc()`](https://stufield.github.io/helpr/dev/reference/calc_ccc.md)
  now errors for missing values and for fewer than 3 pairs; it returned
  `NA` for every element, or `NaN` limits.
- [`create_form()`](https://stufield.github.io/helpr/dev/reference/create_form.md)
  now wraps names that are not valid R syntax in backticks, e.g.
  `"my var"` or `"2x"`; these gave a syntax error. Terms that parse,
  such as `"log(y)"` or `"x:z"`, are left as written.
- [`cross_tab()`](https://stufield.github.io/helpr/dev/reference/cross_tab.md)
  no longer errors when a variable with the same name as a column exists
  in the calling environment, e.g. `cyl <- "x"; cross_tab(mtcars, cyl)`.
  It still errors for quoted names and for variables that hold a column
  name. It now also evaluates expressions in the caller’s environment,
  so `cross_tab(df, x > cutoff)` finds a local `cutoff`.
- [`diff_vecs()`](https://stufield.github.io/helpr/dev/reference/diff_vecs.md)
  no longer errors when an argument is a long inline call, e.g.
  `diff_vecs(c("a", "b", ...), y)`; the list names are now built with
  [`deparse1()`](https://rdrr.io/r/base/deparse.html).
- [`dots_list2()`](https://stufield.github.io/helpr/dev/reference/dots_list2.md)
  now keeps every argument when `!!!` is used, e.g.
  `f(!!!list(a = 1), b = 2)` returned only `a`; `!!!` can also be used
  more than once.
- [`enrich_test()`](https://stufield.github.io/helpr/dev/reference/enrich_test.md)
  now requires its list input to have exactly the names `n11`, `n1_`,
  `n_1`, and `n`, and its counts to be non-negative whole numbers
  without missing values. A misspelled list name was silently treated as
  missing and the other values were recycled, giving a wrong table; bad
  counts gave obscure errors.
- `expect_snapshot_plot(type = "pdf")` now saves the plot to a `*.pdf`
  file; the temporary file always had a `.png` extension.
- [`fit()`](https://stufield.github.io/helpr/dev/reference/s3-generics.md),
  [`tune()`](https://stufield.github.io/helpr/dev/reference/s3-generics.md),
  [`get_model_coef()`](https://stufield.github.io/helpr/dev/reference/s3-generics.md),
  and the other default methods of the S3 generics now name the generic
  correctly in their error message when the call is long or contains a
  `.`; the message was garbled.
- [`fit_gauss()`](https://stufield.github.io/helpr/dev/reference/fit_gauss.md)
  now errors with a clear message for non-numeric `x`, no non-missing
  values, fewer than 3 values (robust fit), and `x` with no spread (MAD
  and IQR of 0); these gave obscure errors from
  [`nls()`](https://rdrr.io/r/stats/nls.html). Use `mad = TRUE` for
  estimates with no spread.
- [`format()`](https://rdrr.io/r/base/format.html) and
  [`print()`](https://rdrr.io/r/base/print.html) of `helpr_bytes` no
  longer give `"512NA"` for a size below 1 or `"NaNNA"` (with a warning)
  for a negative size.
- [`get_compression()`](https://stufield.github.io/helpr/dev/reference/save_rds.md)
  now errors with “File not found” for a missing file or directory (a
  warning and “cannot open the connection” before), and returns `"none"`
  for an uncompressed `*.rds` file; it returned `"unknown"`.
- [`get_outliers()`](https://stufield.github.io/helpr/dev/reference/get_outliers.md)
  now returns outliers for non-parametric detection when `x` has missing
  values; it returned none at all, as
  [`mad()`](https://rdrr.io/r/stats/mad.html) was `NA`. The parametric
  limits are now strict, so a value exactly on a limit is not an
  outlier, and a sample with no spread flags only the values that differ
  from it (all values were flagged). The docs now state that the
  fold-change criterion assumes positive values.
- [`helpr_path()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  now returns `NA` only for elements with a missing input; a path that
  contains “NA”, such as `DATA/NAME.csv`, was returned as `NA`. It also
  returns a zero-length path when any input has length zero;
  `helpr_path(character(0), "a")` returned `"/a"`.
- [`info_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  now returns a zero-row `tibble` with the usual columns for an empty
  directory; it returned `character(0)`.
- [`is_logspace()`](https://stufield.github.io/helpr/dev/reference/logicals.md)
  now errors if `x` has no non-missing values; it returned `NA`, which
  failed in `if()` calls. The docs and tests for
  [`is_monotonic()`](https://stufield.github.io/helpr/dev/reference/logicals.md)
  and
  [`is_int_vec()`](https://stufield.github.io/helpr/dev/reference/logicals.md)
  now state how ties, `NA`, and infinite values are handled; their
  behavior is unchanged.
- [`jagged_tbl()`](https://stufield.github.io/helpr/dev/reference/jagged_tbl.md)
  now errors with its own message when any name of the list is blank or
  `NA`; a partly named list gave a `tibble` error about
  `repaired_names()`.
- [`keep_it()`](https://stufield.github.io/helpr/dev/reference/elements.md)
  and
  [`discard_it()`](https://stufield.github.io/helpr/dev/reference/elements.md)
  now pass unnamed `...` arguments to `lgl`. They were matched to
  `FUN.VALUE` of [`vapply()`](https://rdrr.io/r/base/lapply.html), so
  `keep_it(1:5, f, 2)` returned the wrong result without an error.
- [`logit()`](https://stufield.github.io/helpr/dev/reference/logit.md)
  now accepts a numeric matrix or array and keeps its dimensions; it
  gave an error before. Integer input still gives an error.
  [`logit()`](https://stufield.github.io/helpr/dev/reference/logit.md)
  and
  [`expit()`](https://stufield.github.io/helpr/dev/reference/logit.md)
  are also about 30 times faster for a single value, as they no longer
  open a [`sink()`](https://rdrr.io/r/base/sink.html) and a connection
  on every call.
- [`normal_k2_mixture()`](https://stufield.github.io/helpr/dev/reference/normal_k2_mixture.md)
  no longer ignores a supplied `start_mu`, `start_sd`, or `start_pi`
  when another entry of `pars` is `NULL` or absent; all of them were
  replaced by random starts. A `pars` list with only some entries (e.g.
  `list(start_mu = c(2, 10))`) now works; it was an error.
- [`normal_k2_mixture()`](https://stufield.github.io/helpr/dev/reference/normal_k2_mixture.md)
  now gives clear errors for bad `data` (not numeric, missing or
  infinite values, fewer than 4 values, or all equal) and bad `pars`
  (wrong length, a non-positive `start_sd`, a `start_pi` outside (0,
  1)). Before, these gave “missing value where TRUE/FALSE needed” or
  were accepted. Small samples no longer fail in the random starting
  values.
- [`normal_k2_mixture()`](https://stufield.github.io/helpr/dev/reference/normal_k2_mixture.md)
  now takes the variances of each component about the updated means in
  its EM step, as in the cited reference (Hastie, Tibshirani and
  Friedman, Algorithm 8.1). It was about the previous means; results
  agree to the convergence tolerance, but the first iterations are
  faster and the log-likelihood is guaranteed not to decrease.
- [`p_value_FDR()`](https://stufield.github.io/helpr/dev/reference/p_value_FDR.md)
  now checks `alpha` is a number in \[0, 1\] (`alpha = 1L` was rejected
  and `alpha = 5` accepted), checks `p` is in \[0, 1\], and removes
  missing p-values with a warning as
  [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) does. Empty or
  all-`NA` input gives a clear error.
- [`pad()`](https://stufield.github.io/helpr/dev/reference/strings.md)
  no longer escapes its input (a newline became the 2 characters `\n`
  and a backslash was doubled) and keeps `NA` as `NA` (was `"<NA>"`).
  [`show_symbols()`](https://stufield.github.io/helpr/dev/reference/symbl.md)
  therefore prints the ASCII mustache correctly as `/\/`, not `/\\/`.
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) for `mix_k2`
  objects now draws the line where the 2 weighted densities are equal
  when the 2 standard deviations are equal (it was left out), and no
  longer warns “NaNs produced” when the densities never cross.
- [`rep_lgl()`](https://stufield.github.io/helpr/dev/reference/rep_lgl.md)
  no longer warns for an empty or all-`NA` numeric vector (still
  `FALSE`), is now `TRUE` for `c(Inf, Inf)`, and is `FALSE` for
  `character(0)`, which was `TRUE`, unlike the other classes. The docs
  now state how `NA` is handled.
- [`save_rds()`](https://stufield.github.io/helpr/dev/reference/save_rds.md)
  and
  [`save_rda()`](https://stufield.github.io/helpr/dev/reference/save_rds.md)
  now error clearly if `file` is not a single path; a vector `file` gave
  “the condition has length \> 1”.
- [`set_Names()`](https://stufield.github.io/helpr/dev/reference/set_Names.md)
  now errors for zero-length `nms` (it gave all-`NA` names); use
  `nms = NULL` to remove names.
- [`signal_rule()`](https://stufield.github.io/helpr/dev/reference/signal.md)
  now gives a clear error if `text` is not a single string, and sizes
  the rule correctly when `text` contains color codes.
- [`value()`](https://stufield.github.io/helpr/dev/reference/signal.md)
  now returns an empty string for zero-length input;
  `value(character(0))` returned `"/"`.
- [`write_latex_tbl()`](https://stufield.github.io/helpr/dev/reference/write_text.md)
  now escapes all LaTeX special characters (`\ & % $ # _ { } ~ ^`) in
  column names, row names, and character cells. Before only `_` in names
  and `%` in cells were escaped, so a cell like `a&b` gave a table that
  failed to compile.
- [`write_text()`](https://stufield.github.io/helpr/dev/reference/write_text.md)
  now errors with “The directory … does not exist” before it reports
  writing (a message, a warning, and “cannot open the connection”
  before), and `path` must be a single string.

### Maintenance

- Added unit tests for most of the package, which had a coverage of 63%;
  it is now above 99%. New test files cover
  [`liter()`](https://stufield.github.io/helpr/dev/reference/liter.md),
  [`piter()`](https://stufield.github.io/helpr/dev/reference/liter.md),
  [`file_find()`](https://stufield.github.io/helpr/dev/reference/filesystem.md),
  [`dots_list2()`](https://stufield.github.io/helpr/dev/reference/dots_list2.md),
  [`normal_k2_mixture()`](https://stufield.github.io/helpr/dev/reference/normal_k2_mixture.md),
  [`p_value_FDR()`](https://stufield.github.io/helpr/dev/reference/p_value_FDR.md),
  [`trim()`](https://stufield.github.io/helpr/dev/reference/strings.md),
  [`squish()`](https://stufield.github.io/helpr/dev/reference/strings.md),
  the unit test helpers, the color and style helpers, the printing of
  paths and byte sizes, and the
  [`get_pos_class()`](https://stufield.github.io/helpr/dev/reference/s3-generics.md)
  and S3 generic default methods.

### Known issues

- [`value()`](https://stufield.github.io/helpr/dev/reference/signal.md)
  formats a string as a directory (trailing `/`, no quotes) when it
  matches an existing directory, so its output depends on the working
  directory.

## helpr 0.0.3

### Breaking changes

- [`create_form()`](https://stufield.github.io/helpr/dev/reference/create_form.md)
  now takes the features in `...` in place of the `features` argument.
  You must now name `collapse`. Replace `create_form("y", feats, "*")`
  with `create_form("y", feats, collapse = "*")`, and remove
  `features =` from your calls.

- [`cross_tab()`](https://stufield.github.io/helpr/dev/reference/cross_tab.md)
  now takes only unquoted column names in `...`, and gives an error for
  quoted strings or variables that hold column names. Replace
  `cross_tab(df, "cyl")` with `cross_tab(df, cyl)`. The first argument
  is now `data` in place of `x`.

### Minor improvements and fixes

- [`create_form()`](https://stufield.github.io/helpr/dev/reference/create_form.md)
  now takes one or more features in `...`, for example
  `create_form("y", "a", "b")`. A character vector, as in
  `create_form("y", c("a", "b"))`, also works.
- [`cross_tab()`](https://stufield.github.io/helpr/dev/reference/cross_tab.md)
  now takes only unquoted column names in `...`, and its first argument
  is now `data`.

## helpr 0.0.2

### Fixes

- Fixed clobbering pkg functions with indexing objects
  - doubled up on things like `is_dbl` which is bad form
  - just renamed the indexing vectors not to double use the functions
    with the same name
  - not necessary, R is smart, but was ugly

### Maintenance

- Added a namespace test in ‘inst’
  - simple script to ensure that namespaces are kept low (or to a
    minimum)
  - usage: `Rscript --vanilla inst/test-ns.R`
- Improvements to
  [`enrich_test()`](https://stufield.github.io/helpr/dev/reference/enrich_test.md)
  - general simplifications
  - separate out into S3 methods: `matrix`, `list`, and `data.frame`
  - gets a new print method and new unit tests
  - the alternative param is now simply passed direction to
    [`fisher.test()`](https://rdrr.io/r/stats/fisher.test.html) via the
    new `...` which allows further extensibility
  - simplifies internal logic and params
  - user is asked to consult
    [`fisher.test()`](https://rdrr.io/r/stats/fisher.test.html) for
    further information

### Added

- New unit testing helpers

- New
  [`jagged_tbl()`](https://stufield.github.io/helpr/dev/reference/jagged_tbl.md)
  function

  - new function from old code base which is useful here
  - adds tibble package so not sure if I want to keep the dependency

- New
  [`file_find()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)
  wrapper

  - documented in filesystem docs
  - thin wrapper around
    [`ls_dir()`](https://stufield.github.io/helpr/dev/reference/filesystem.md)

- New function
  [`write_latex_tbl()`](https://stufield.github.io/helpr/dev/reference/write_text.md)

  - from old code but good one to have in the back pocket

- New
  [`piter()`](https://stufield.github.io/helpr/dev/reference/liter.md)
  function

  - analogue for
    [`purrr::pmap()`](https://purrr.tidyverse.org/reference/pmap.html)
    allowing for extensible list iteration
  - allows for `~formula` syntax
  - also added `~formula` syntax for
    [`liter()`](https://stufield.github.io/helpr/dev/reference/liter.md)
    also

### Removed

- Removed `calc_brier()` from package
  - now lives in `libml` package
- Removed `skip_on_jenkins()`

### Documentation

- cleaned up and improvement
  - minor param changes to `snake_case`, so downstream effects are
    possible
- Fixed broken http-links in p-value FDR
  - multi-line `\url` does not work with `pkgdown` parser

## helpr 0.0.1 🎉

- Initial release! 🥳
