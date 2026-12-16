
# Setup wrapper ----
# cols chosen to expose vector types
tbl <- head(mtcars)[, c("mpg", "cyl", "wt", "vs", "gear", "carb")]
tbl$gear <- factor(tbl$gear)
tbl$carb <- as.character(tbl$carb)

# https://testthat.r-lib.org/reference/expect_snapshot_file.html
expect_snapshot_tex <- function(data, file, ...) {
  # Announce the file before touching `code`. If `code`
  # fails or skips, testthat will not clean up the
  # corresponding snapshot file.
  withr::defer(unlink(path, force = TRUE))
  announce_snapshot_file(name = file)
  path <- write_latex_tbl(data, path = file, ...)
  expect_snapshot_file(path, file)
}


# Testing ----
test_that("`write_latex_tbl()` generates the correct tables in LaTeX format", {
  expect_snapshot_tex(tbl, "defaults.tex")
})

test_that("`write_latex_tbl()` generates a proper rownames title column", {
  expect_snapshot_tex(tbl, "label-rownames-column.tex", rn_label = "Car Model")
})

test_that("`write_latex_tbl()` generates the correct table without rownames", {
  expect_snapshot_tex(tbl, "no-rownames.tex", include_rn = FALSE)
})

test_that("`write_latex_tbl()` adds a caption collrectly to LaTeX format", {
  expect_snapshot_tex(tbl, "table-with-caption.tex",
                      caption = "This is a really important table.")
})

test_that("`write_latex_tbl()` long table format written to LaTeX format", {
  expect_snapshot_tex(mtcars[, 1:4L], "long-table-format.tex", long = TRUE)
})

test_that("`write_latex_tbl()` correctly appends LaTeX table to an existing file", {
  desc <- get("desc", envir = parent.frame(3))
  texfile <- "append-true.tex"
  expect_snapshot_tex({
    cat(file = test_path(texfile),
        paste("%", desc),
        "%",
        "% This is the snapshot output for `write_latex_tbl()`",
        "%   when `append = TRUE`.",
        "%",
        "% The LaTeX table should begin below this double line.", sep = "\n",
        "======================================================")
    tbl
    }, texfile, append = TRUE)
})

test_that("`tex_escape()` escapes all special characters in one pass", {
  expect_equal(tex_escape("a_b"), "a\\_b")
  expect_equal(tex_escape("a&b"), "a\\&b")
  expect_equal(tex_escape("50%"), "50\\%")
  expect_equal(tex_escape("$5 #1"), "\\$5 \\#1")
  expect_equal(tex_escape("{x}"), "\\{x\\}")
  expect_equal(tex_escape("~^"), "\\textasciitilde{}\\textasciicircum{}")
  # the braces in `\textbackslash{}` must *not* be escaped again
  expect_equal(tex_escape("a\\b"), "a\\textbackslash{}b")
  expect_equal(tex_escape(c("plain", "", NA)), c("plain", "", NA))
  expect_equal(tex_escape(character(0)), character(0))
})

test_that("`write_latex_tbl()` escapes special characters in all places", {
  df <- data.frame(`a_b` = c("x_y", "a&b"), v = c("50%", "$1"),
                   check.names = FALSE)
  rownames(df) <- c("r_1", "r#2")
  path <- withr::local_tempfile(fileext = ".tex")
  write_latex_tbl(df, path)
  out <- readLines(path)
  expect_true(any(grepl("a\\_b", out, fixed = TRUE)))             # name
  expect_true(any(grepl("r\\_1 & x\\_y & 50\\%", out, fixed = TRUE)))
  expect_true(any(grepl("r\\#2 & a\\&b & \\$1", out, fixed = TRUE)))
})

test_that("`write_latex_tbl()` leaves no sink open, also after an error", {
  n <- sink.number()
  path <- withr::local_tempfile(fileext = ".tex")
  expect_error(write_latex_tbl("not a data frame", path))
  write_latex_tbl(mtcars[1:2, 1:3], path)
  expect_equal(sink.number(), n)
  # an error *after* the sink is opened must also close it
  expect_error(write_latex_tbl(mtcars[1:2, 1:3], path, nonexistent_arg = 1))
  expect_equal(sink.number(), n)
})
