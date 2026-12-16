
# determine of RStudio is using a dark theme
# RStudio must be available; otherwise FALSE
is_dark_theme <- function() {
  identical(.Platform$GUI, "RStudio") && .rs.readUserState("theme")$isDark
}

is_seq <- function(x) {
  grepl("[0-9]{4,5}[-.][0-9]{1,3}([._][0-9]{1,3})?$", x)
}
