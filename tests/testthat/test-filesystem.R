# Setup ----
# Needed to avoid checking the class of `helpr_path` objects in tests
expect_path_equal <- function(actual, expected) {
  if ( identical(class(expected), "character") ) {
    class(actual) <- NULL
  }
  names(actual) <- NULL
  names(expected) <- NULL
  expect_equal(actual, expected)
}


# Testing ----
test_that("`helpr_path()` returns correct objects", {
  x <- helpr_path("foo", "bar", "baz")
  expect_s3_class(x, "helpr_path")
  expect_s3_class(x, "character")
  expect_path_equal(x, "foo/bar/baz")
  y <- helpr_path("foo", "bar", "baz", ext = "zip")
  expect_path_equal(y, "foo/bar/baz.zip")
})

test_that("`helpr_path()` does recycles the ext= argument if possible", {
  x <- helpr_path("foo", letters[1:3], ext = "txt")
  expect_path_equal(x, c("foo/a.txt", "foo/b.txt", "foo/c.txt"))
  y <- helpr_path("foo", letters[1:3], ext = c("txt", "csv", "zip"))
  expect_path_equal(y, c("foo/a.txt", "foo/b.csv", "foo/c.zip"))
})

test_that("`helpr_path()` removes duoble '//' in paths", {
  true <- helpr_path("foo/bar")
  expect_path_equal(helpr_path("foo", "/bar"), true)
  expect_path_equal(helpr_path("foo", "/", "bar"), true)
  expect_path_equal(helpr_path("foo/", "bar"), true)
})

test_that("`helpr_path()` handles empty path edge cases", {
  expect_path_equal(helpr_path(""), "")
  expect_path_equal(helpr_path("."), ".")
  expect_path_equal(helpr_path(), character(0))
  expect_path_equal(helpr_path(character(0)), character(0))
})

test_that("`helpr_path()` does not treat 'NA' inside a path as missing", {
  expect_path_equal(helpr_path("DATA", "NAME.csv"), "DATA/NAME.csv")
  expect_path_equal(helpr_path("NA", "x"), "NA/x")
  expect_path_equal(helpr_path("a", c("NANA", "b")), c("a/NANA", "a/b"))
})

test_that("`helpr_path()` returns `NA` only for elements with a missing part", {
  expect_path_equal(helpr_path("a", c("b", NA_character_)), c("a/b", NA_character_))
  expect_path_equal(helpr_path(NA_character_, "b"), NA_character_)
})

test_that("`helpr_path()` gives zero-length output for any zero-length input", {
  expect_path_equal(helpr_path(character(0), "a"), character(0))
  expect_path_equal(helpr_path("a", character(0)), character(0))
})

test_that("`helpr_path()` correctly propogates NAs", {
  expect_path_equal(helpr_path(NA_character_), NA_character_)
  expect_path_equal(helpr_path("foo", NA_character_), NA_character_)
  expect_path_equal(helpr_path(c("foo", "bar"), c("baz", NA_character_)),
               c("foo/baz", NA_character_))
  expect_path_equal(helpr_path(c("foo", NA_character_, "bar")), c("foo", NA, "bar"))
  expect_path_equal(
    helpr_path("foo", c(NA_character_, "bar"), "baz"),
    c(NA_character_, "foo/bar/baz")
  )
  expect_path_equal(helpr_path("foo", NA_character_, "bar"), NA_character_)
})

test_that("fails with non-character inputs", {
  msg <- "All '...' must be character."
  expect_error(helpr_path(1), msg)
  expect_error(helpr_path(1L), msg)
  expect_error(helpr_path(factor("A")), msg)
  expect_error(helpr_path(TRUE), msg)
  expect_error(helpr_path(NULL), msg)
  expect_error(helpr_path("a", NULL), msg)
})

test_that("`colorize_paths()` returns the correct coloring", {
  withr::defer({
    unlink("foo", recursive = TRUE, force = TRUE)
    unlink("bar", force = TRUE)
  })
  expect_snapshot(colorize_paths("foo.txt"))
  expect_snapshot(colorize_paths("foo.R"))
  expect_snapshot(colorize_paths("foo.zip"))
  expect_snapshot(colorize_paths("foo.Rmd"))
  expect_snapshot(colorize_paths("foo.md"))
  expect_snapshot(colorize_paths("foo.yml"))
  expect_snapshot(colorize_paths(".foo"))
  expect_snapshot(colorize_paths("foo.sh"))
  expect_snapshot(colorize_paths("foo.py"))
  expect_snapshot(colorize_paths("foo.json"))
  expect_snapshot(colorize_paths("foo.jpeg"))
  expect_snapshot(colorize_paths("foo.png"))
  expect_snapshot(colorize_paths("foo.adat"))
  expect_snapshot(colorize_paths("foo.tar.gz"))
  # directories and symlinks
  system2("mkdir", "foo", stdout = FALSE, stderr = FALSE)
  system2("ln", "-s foo bar", stdout = FALSE, stderr = FALSE)
  expect_snapshot(colorize_paths("foo"))
  expect_snapshot(colorize_paths("bar"))
})

test_that("preserves the class with both subset and subset2", {
  expect_s3_class(helpr_path("foo")[1L], "helpr_path")
  expect_s3_class(helpr_path("foo")[[1L]], "helpr_path")
})

test_that("S3 `+` builds paths correctly", {
  expect_path_equal(helpr_path("foo") + "bar", "foo/bar")
  expect_s3_class(helpr_path("foo") + "bar", "helpr_path")
  expect_path_equal(helpr_path("foo") + "bar/baz", "foo/bar/baz")
  expect_s3_class(helpr_path("foo") + "bar/baz", "helpr_path")
})

test_that("S3 `/` builds paths correctly", {
  expect_path_equal(helpr_path("foo") / "bar", "foo/bar")
  expect_s3_class(helpr_path("foo") / "bar", "helpr_path")
  expect_path_equal(helpr_path("foo") / "bar/baz", "foo/bar/baz")
  expect_s3_class(helpr_path("foo") / "bar/baz", "helpr_path")
})

test_that("S3 `/` and `+` are the same path building", {
  expect_path_equal(helpr_path("foo") + "bar", helpr_path("foo") / "bar")
})

test_that("path permissions conversions are correctly mapped", {
  expect_equal(oct2sym(7), "rwx")
  expect_equal(oct2sym(7), oct2sym("7"))    # converted to octmode inside
  expect_equal(oct2sym("6"), "rw-")
  expect_equal(oct2sym(0), "---")
  expect_error(oct2sym("8"), "s >= 0 && s <= 7 is not TRUE", fixed = TRUE)
  # as_symperm
  expect_equal(as_symperm(as.octmode("755")), "rwxr-xr-x")
  expect_equal(as_symperm(as.octmode("2755")), "rwxr-xr-x")
  expect_equal(as_symperm(as.octmode("775")), "rwxrwxr-x")
  expect_equal(as_symperm(as.octmode("2775")), "rwxrwxr-x")
  expect_equal(as_symperm(as.octmode("644")), "rw-r--r--")
  expect_equal(as_symperm(as.octmode(c("755", "644"))), c("rwxr-xr-x", "rw-r--r--"))
})

test_that("`is.dir()` identifies directories", {
  test <- c(".", NA_character_, "DESCRIPTION",
            test_path("test-filesystem.R"), test_path("_snaps"))
  bool <- is.dir(test)
  expect_type(bool, "logical")
  expect_named(bool, test)
  expect_equal(unname(bool), c(TRUE, FALSE, FALSE, FALSE, TRUE))
})

test_that("`is.dir()` identifies directories", {
  nms <- c("path", "type", "size", "permissions", "modified",
           "user", "group", "changed", "accessed")
  ls <- info_dir()
  expect_named(ls, nms)
  expect_equal(dim(ls), c(length(ls_dir()), 9L))
  liter(ls, c("helpr_path", "character", "helpr_bytes",
              "character", "POSIXct", "character",
              "character", "POSIXct", "POSIXct"),
        function(.x, .y) expect_true(inherits(.x, .y))) |> invisible()
})

test_that("`file_ext()` pulls the correct extension", {
  expect_equal(file_ext("foo.txt"), "txt")
  expect_equal(file_ext(c("foo.txt", "bar.csv")), c("txt", "csv"))  # vectorized
  expect_equal(file_ext("foo/bar/baz.txt"), "txt")    # as a path
  expect_equal(file_ext(character()), character(0))
  expect_equal(file_ext(""), "")
  expect_equal(file_ext("foo/bar"), "")
  expect_equal(file_ext(NULL), character(0))
  expect_equal(file_ext(NA_character_), "")
  expect_error(file_ext(1L), "is.character(text) is not TRUE", fixed = TRUE)
})

test_that("`rm_file_ext()` removes the correct extension", {
  expect_equal(rm_file_ext("foo/bar.txt"), "foo/bar")
  expect_equal(rm_file_ext(c("foo.txt", "bar.csv")), c("foo", "bar"))  # vectorized
  expect_equal(rm_file_ext(c("foo/bar.txt", "bar/foo.csv")),
               c("foo/bar", "bar/foo"))
  expect_equal(rm_file_ext(""), "")
  expect_equal(rm_file_ext(""), "")
  expect_equal(rm_file_ext(NULL), character(0))
  expect_equal(rm_file_ext(NA_character_), NA_character_)
})

test_that("`rm_file_ext()` pulls the correct extension for compressed files", {
  expect_equal(rm_file_ext("foo.tar.gz"), "foo")
  expect_equal(rm_file_ext("foo.bz2.gz"), "foo")
  expect_equal(rm_file_ext("foo.bz2"), "foo")
  expect_equal(rm_file_ext("foo.xz.gz"), "foo")
  expect_equal(rm_file_ext("foo.xz"), "foo")
})

test_that("`set_file_ext()` adds the correct extension", {
  x <- set_file_ext("foo/bar.csv", "tsv")
  expect_path_equal(x, "foo/bar.tsv")
})

test_that("`set_file_ext()` and rm_file_ext() retrun identical if ext = ''", {
  expect_path_equal(set_file_ext("foo/bar.csv", ""), rm_file_ext("foo/bar.csv"))
})

test_that("`set_file_ext()` adds noting if ext is empty", {
  expect_path_equal(set_file_ext("foo/bar.csv", ""), "foo/bar")
})

test_that("`set_file_ext()` handles files passed as a list", {
  expect_path_equal(
    set_file_ext(list("foo.csv", "bar.csv"), "zip"),
    c("foo.zip", "bar.zip")
  )
  expect_path_equal(
    set_file_ext(list("foo.csv", NULL, "bar.csv"), "zip"),  # with NULL in list
    c("foo.zip", "bar.zip")
  )
})

test_that("`set_file_ext()` recycles ext argument if appropriate", {
  expect_s3_class(set_file_ext("foo.txt", "csv"), "helpr_path")
  expect_path_equal(
    set_file_ext(c("foo.txt", "bar.csv"), "csv"),
    c("foo.csv", "bar.csv")
  )
  # ext matched length 2 x 2
  expect_path_equal(
    set_file_ext(c("foo.txt", "bar.csv"), c("zip", "tsv")),
    c("foo.zip", "bar.tsv")
  )
})

test_that("`set_file_ext()` handles NAs correctly", {
  x <- set_file_ext(c("foo.txt", NA_character_, "bar.csv"), "R")
  expect_s3_class(x, "helpr_path")
  expect_path_equal(x, c("foo.R", NA_character_, "bar.R")
  )
})

test_that("`set_file_ext()` trips error if ext non-recyclable length", {
  expect_error(
    set_file_ext("foo.csv", c("txt", "zip")),
    "The `ext` length must match the number of files provided\\."
  )
})

test_that("`set_file_ext()` trips error bad ext argument passed", {
  expect_error(
    set_file_ext("foo.csv", NULL),
    "is.character(ext) is not TRUE", fixed = TRUE)
  expect_error(
    set_file_ext("foo.csv", NA),
    "is.character(ext) is not TRUE", fixed = TRUE)
  expect_error(
    set_file_ext("foo.csv", NA_character_),
    "!is.na(ext) is not TRUE", fixed = TRUE)
  expect_error(
    set_file_ext("foo.csv", 1),
    "is.character(ext) is not TRUE", fixed = TRUE)
})

test_that("`file_ext<-()` sets extension via assignment", {
  x <- "foo.txt"
  file_ext(x) <- "tar"
  expect_path_equal(x, "foo.tar")
  expect_error(
    file_ext(x) <- c("tar", "zip"),
    "The `ext` length must match the number of files provided\\."
  )
})

# Bytes ----
x <- 10^(0:9)

test_that("`as_helpr_bytes()` converts class", {
  expect_s3_class(as_helpr_bytes(x), "helpr_bytes")
})

test_that("`as_helpr_bytes()` accepts numerics and returns them unchanged", {
  expect_equal(unclass(as_helpr_bytes(123)), 123)
  expect_equal(unclass(as_helpr_bytes(123L)), 123)
})

test_that("`as_helpr_bytes()` converts character values to numeics", {
  expect_equal(unclass(as_helpr_bytes("1")), 1)
  expect_equal(unclass(as_helpr_bytes("1000")), 1000)
  expect_equal(unclass(as_helpr_bytes("1000000")), 1e+06)
})

test_that("`format.helpr_bytes()` formats values < 1024 to their identity values", {
  expect_equal(format(as_helpr_bytes(0)), "0")
  expect_equal(format(as_helpr_bytes(1)), "1B")
  expect_equal(format(as_helpr_bytes(1023)), "1023B")
})

test_that("`format.helpr_bytes()` formats values > 1024 to group and colors", {
  expect_snapshot(format(as_helpr_bytes(1024)))
  expect_snapshot(format(as_helpr_bytes(1025)))
  expect_snapshot(format(as_helpr_bytes(1024 * 1024)))
  expect_snapshot(format(as_helpr_bytes(2^16)))
  expect_snapshot(format(as_helpr_bytes(2^24)))
  expect_snapshot(format(as_helpr_bytes(2^24 + 555555)))
  expect_snapshot(format(as_helpr_bytes(2^32)))
  expect_snapshot(format(as_helpr_bytes(2^48)))
  expect_snapshot(format(as_helpr_bytes(2^64))) # 'E' is not colored
})

test_that("`format.helpr_bytes()` is vectorized and colored", {
  expect_snapshot(format(as_helpr_bytes(x)))
})

test_that("`format.helpr_bytes()` handles edge cases", {
  expect_equal(unclass(as_helpr_bytes(NA)), NA_real_)
  expect_equal(format(as_helpr_bytes(NA)), "NA")
  expect_equal(unclass(as_helpr_bytes(NaN)), NaN)
  expect_equal(format(as_helpr_bytes(NaN)), "NaN")
  expect_equal(unclass(as_helpr_bytes(NULL)), numeric(0))
  expect_equal(format(as_helpr_bytes(NULL)), character(0))
})

test_that("`helpr_bytes()` sum method is dispatched", {
  expect_equal(sum(as_helpr_bytes(0)), as_helpr_bytes(sum(0)))
  expect_equal(sum(as_helpr_bytes(1:10)), as_helpr_bytes(sum(1:10)))
  expect_equal(sum(as_helpr_bytes(c(1, NA))), as_helpr_bytes(NA_real_))
  expect_equal(unclass(sum(as_helpr_bytes(x))), sum(x))
  expect_snapshot(format(sum(as_helpr_bytes(x))))
})

test_that("`helpr_bytes()` min method is dispatched", {
  expect_equal(min(as_helpr_bytes(0)), as_helpr_bytes(0))
  expect_equal(min(as_helpr_bytes(c(1, 2))), as_helpr_bytes(1))
  expect_equal(min(as_helpr_bytes(c(1, NA))), as_helpr_bytes(NA_real_))
  expect_equal(unclass(min(as_helpr_bytes(x))), 1)
  expect_equal(format(min(as_helpr_bytes(x))), "1B")
})

test_that("`helpr_bytes()` max method is dispatched", {
  expect_equal(max(as_helpr_bytes(0)), as_helpr_bytes(0))
  expect_equal(max(as_helpr_bytes(c(1, 2))), as_helpr_bytes(2))
  expect_equal(max(as_helpr_bytes(c(1, NA))), as_helpr_bytes(NA_real_))
  expect_equal(unclass(max(as_helpr_bytes(x))), 1e+09)
  expect_snapshot(format(max(as_helpr_bytes(x))))
})

test_that("`[.as_helpr_bytes`", {
  x <- as_helpr_bytes(x)
  expect_equal(x[], x)
  expect_equal(x[5], as_helpr_bytes(10000))
  expect_equal(unclass(x[5]), 10000)
  expect_snapshot(format(x[5]))
  expect_equal(x[c(3, 6, 9)], as_helpr_bytes(c(1e+02, 1e+05, 1e+08)))
  expect_equal(unclass(x[c(3, 6, 9)]), c(1e+02, 1e+05, 1e+08))
  expect_snapshot(format(x[c(3, 6, 9)]))
})

test_that("`[[.as_helpr_bytes` retains the fs_bytes class", {
  x <- as_helpr_bytes(c(100, 200, 300))
  expect_equal(x[[1L]], as_helpr_bytes(100))
  expect_equal(x[[2L]], as_helpr_bytes(200))
  expect_equal(x[[3L]], as_helpr_bytes(300))
})

test_that("`format.helpr_bytes()` handles fractional and negative sizes", {
  # 0.5 gave "512NA" (unit `NA`); -5 gave "NaNNA" with a warning
  expect_no_warning(out <- format(as_helpr_bytes(c(0.5, -5, 0, 1))))
  expect_equal(trimws(out), c("0.5B", "-5B", "0", "1B"))
  expect_equal(trimws(format(as_helpr_bytes(-1536))),
               paste0("\033[01;34m-1.5K\033[0m"))
})

test_that("`format.helpr_bytes()` keeps `NA` and the largest unit", {
  expect_equal(trimws(format(as_helpr_bytes(NA))), "NA")
  expect_equal(trimws(format(as_helpr_bytes(c(NA, 1)))), c("NA", "1B"))
  expect_match(format(as_helpr_bytes(2^90)), "1024Y")   # capped at the last unit
})

test_that("`byte_units` does not mask `base::units()`", {
  expect_false(exists("units", envir = asNamespace("helpr"), inherits = FALSE))
  expect_true(exists("byte_units", envir = asNamespace("helpr"), inherits = FALSE))
})

test_that("the `/` and `+` operators give `NA` for a missing part", {
  # was "a/NA" and "NA/b"
  p <- as_helpr_path("a")
  expect_path_equal(p / NA_character_, NA_character_)
  expect_path_equal(p + NA_character_, NA_character_)
  expect_path_equal(as_helpr_path(NA_character_) / "b", NA_character_)
  expect_path_equal(p / c("b", NA), c("a/b", NA))
  expect_path_equal(as_helpr_path(c("a", NA)) / "b", c("a/b", NA))
})

test_that("the `/` and `+` operators give a zero-length path for empty input", {
  p <- as_helpr_path("a")
  expect_path_equal(p / character(0), character(0))
  expect_path_equal(as_helpr_path(character(0)) / "b", character(0))
  expect_s3_class(p / character(0), "helpr_path")
})

test_that("the `/` and `+` operators join, recycle, and expand `~`", {
  p <- as_helpr_path("a")
  expect_path_equal(p / "b" / "c", "a/b/c")
  expect_path_equal(p + "b", "a/b")
  expect_path_equal(p / c("b", "c"), c("a/b", "a/c"))
  expect_path_equal(as_helpr_path("~") / "x", file.path(path.expand("~"), "x"))
})

test_that("`info_dir()` of an empty directory is a zero-row tibble", {
  # was `character(0)`, unlike a non-empty directory
  empty <- withr::local_tempdir()
  out   <- info_dir(empty)
  full  <- info_dir()
  expect_s3_class(out, "tbl_df")
  expect_equal(dim(out), c(0L, 9L))
  expect_named(out, names(full))
  expect_equal(unname(lapply(out, class)), unname(lapply(full, class)))
  expect_equal(nrow(out), 0L)
  expect_length(out$size, 0L)
})

test_that("`ls_dir()` needs a single directory", {
  msg <- "`dir` must be a single directory path."
  expect_error(ls_dir(c(".", "R")), msg, fixed = TRUE)
  expect_error(ls_dir(character(0)), msg, fixed = TRUE)
  expect_error(ls_dir(NA_character_), msg, fixed = TRUE)
  expect_error(ls_dir(1), msg, fixed = TRUE)
})

test_that("`ls_dir()` prefixes the directory, except for '.'", {
  d <- withr::local_tempdir()
  file.create(file.path(d, c("b.txt", "A.txt", ".hid")))
  x <- ls_dir(d)
  expect_true(all(startsWith(unclass(x), as_helpr_path(d))))
  # "C" collation: upper case before lower case
  expect_equal(basename(x), c("A.txt", "b.txt"))
  expect_equal(basename(ls_dir(d, all = TRUE))[1L], ".hid")
  expect_equal(basename(ls_dir(d, regexp = "^b")), "b.txt")
  withr::with_dir(d, expect_equal(unclass(ls_dir()), c(A.txt = "A.txt", b.txt = "b.txt"),
                                  ignore_attr = TRUE))
})

test_that("`ls_dir()` restores the collation locale", {
  before <- Sys.getlocale("LC_COLLATE")
  ls_dir()
  expect_equal(Sys.getlocale("LC_COLLATE"), before)
})

test_that("`ls_dir()` errors for a missing directory or a file, as `fs::dir_ls()`", {
  # `dir()` returned an empty result for both, so a typo looked like an
  # empty directory
  d <- withr::local_tempdir()
  expect_error(ls_dir(file.path(d, "nope")), "does not exist", fixed = TRUE)
  f <- file.path(d, "a.txt")
  file.create(f)
  expect_error(ls_dir(f), "is not a directory", fixed = TRUE)
  # an existing but empty directory is fine
  expect_length(ls_dir(d, regexp = "^zzz"), 0L)
  expect_length(ls_dir(withr::local_tempdir()), 0L)
  # `~` is expanded
  expect_no_error(ls_dir("~"))
})

test_that("`info_dir()` and `file_find()` error for a missing directory", {
  nope <- file.path(withr::local_tempdir(), "nope")
  expect_error(info_dir(nope), "does not exist", fixed = TRUE)
  expect_error(file_find("a", nope), "does not exist", fixed = TRUE)
})

# Printing ----
test_that("`print()` of a `helpr_path` lists the paths, returns them invisibly", {
  x   <- helpr_path("foo", c("a.R", "b.csv", "c"))
  out <- capture.output(res <- withVisible(print(x)))
  expect_false(res$visible)
  # one row; each path is padded to the width of the longest, plus 1
  expect_equal(rm_style(out), "foo/a.R   foo/b.csv foo/c     ")
  expect_s3_class(res$value, "helpr_path")
})

test_that("`print()` of an empty or truncated `helpr_path`", {
  expect_equal(capture.output(print(as_helpr_path(character(0)))), "character(0)")
  x <- as_helpr_path(c("a", "b", "c"))
  out <- capture.output(res <- print(x, max = 2L))
  expect_equal(rm_style(trimws(out)), "a b")
  expect_length(res, 2L)
})

test_that("`multicol()` fills rows of columns that fit the console width", {
  x <- c("aa", "bb", "cc", "dd", "ee")
  withr::local_options(list(width = 80L))
  expect_equal(multicol(x), "aa bb cc dd ee \n")
  withr::local_options(list(width = 10L))          # 3 columns of width 3
  expect_equal(multicol(x), c("aa bb cc \n", "dd ee \n"))
  long <- c("a-long-name", "b-long-name")          # wider than the console
  expect_equal(multicol(long), paste0(long, "\n"))
  expect_equal(multicol(character(0)), character(0))
})

test_that("`multicol()` pads by the width without colour codes", {
  withr::local_options(list(width = 80L))
  plain  <- multicol(c("a", "bbb"))
  styled <- multicol(c(add_style$red("a"), "bbb"))
  expect_equal(rm_style(styled), plain)
})

test_that("`colorize_paths()` colours by type, hidden, and symlink", {
  skip_on_os("windows")   # symlinks
  d <- withr::local_tempdir()
  file.create(file.path(d, c("a.R", "b.zip", "c.png", "d.py", "e.txt", ".hid")))
  dir.create(file.path(d, "sub"))
  file.symlink(file.path(d, "a.R"), file.path(d, "link"))
  col <- function(f) colorize_paths(file.path(d, f))
  expect_match(col("a.R"), "^\033\\[32m")              # green: R
  expect_match(col("b.zip"), "^\033\\[01;31m")         # red: archive
  expect_match(col("c.png"), "^\033\\[01;34m")         # blue: image
  expect_match(col("d.py"), "^\033\\[33m")             # yellow: python
  expect_equal(col("e.txt"), file.path(d, "e.txt"))    # no colour
  expect_match(col("sub"), "^\033\\[01;34m")           # blue: directory
  expect_match(col("link"), "^\033\\[01;36m")          # cyan: symlink
  expect_match(colorize_paths(".hid"), "^\033\\[01;35m")   # magenta: hidden
  expect_match(col("a.R"), "\033\\[0m$")                    # closed
})

test_that("`helpr_bytes` prints formatted, and keeps its class when subset", {
  x <- as_helpr_bytes(c(1, 1024, 2^20))
  out <- capture.output(res <- withVisible(print(x)))
  expect_false(res$visible)
  expect_equal(rm_style(trimws(out)), "1B 1K 1M")
  expect_s3_class(x[2L], "helpr_bytes")
  expect_s3_class(x[[3L]], "helpr_bytes")
  expect_equal(unclass(x[2:3]), c(1024, 2^20))
})

test_that("`sum()`, `min()` and `max()` of `helpr_bytes` keep the class", {
  x <- as_helpr_bytes(c(100, 2000, 30))
  expect_s3_class(sum(x), "helpr_bytes")
  expect_equal(unclass(sum(x)), 2130)
  expect_equal(unclass(min(x)), 30)
  expect_equal(unclass(max(x)), 2000)
  expect_s3_class(min(x), "helpr_bytes")
  expect_s3_class(max(x), "helpr_bytes")
  expect_equal(unclass(sum(as_helpr_bytes(c(1, NA)), na.rm = TRUE)), 1)
})

test_that("`helpr_path` and `helpr_bytes` print inside a tibble", {
  skip_if_not_installed("pillar")
  tbl <- tibble::tibble(
    p = as_helpr_path(c("a.R", "b")), s = as_helpr_bytes(c(1024, 5))
  )
  out <- rm_style(capture.output(print(tbl)))
  expect_true(any(grepl("a.R", out, fixed = TRUE)))
  expect_true(any(grepl("1K", out, fixed = TRUE)))
  expect_true(any(grepl("5B", out, fixed = TRUE)))
})

test_that("`oct2sym()` and `as_symperm()` map every octal digit", {
  expect_equal(vapply(0:7, oct2sym, ""),
               c("---", "--x", "-w-", "-wx", "r--", "r-x", "rw-", "rwx"))
  expect_error(oct2sym(-1), "s >= 0", fixed = TRUE)
  expect_equal(as_symperm(as.octmode("700")), "rwx------")
})

test_that("`format.helpr_bytes()` colours each unit differently, 'B' and 'E' not", {
  col <- function(b) sub("^(\033\\[[0-9;]*m).*$", "\\1", format(as_helpr_bytes(b)))
  expect_equal(col(1024), "\033[01;34m")        # K
  expect_equal(col(1024^2), "\033[01;31m")      # M
  expect_equal(col(1024^3), "\033[01;35m")      # G
  expect_equal(col(1024^4), "\033[01;32m")      # T
  expect_equal(col(1024^5), "\033[01;36m")      # P
  expect_false(grepl("\033", format(as_helpr_bytes(1024^6))))   # E
  expect_false(grepl("\033", format(as_helpr_bytes(100))))      # B
})
