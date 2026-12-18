# Convert R Objects to a Tibble

Attempt to "smartly" convert an arbitrary object into a `tibble`
(`tbl_df`) object while keeping the dimensions of the same style.
Formerly `convert2df()`, which returned a `data.frame`.

## Usage

``` r
convert_to_tbl(x)
```

## Arguments

- x:

  One of the following classes:

  - `data.frame`

  - `list`

  - `table`

  - `matrix`

  - `numeric`

  - `integer`

  - `factor`

  - `character`

## Value

`x`, converted into a `tibble`. Row names of a matrix or table (and of a
`data.frame`) are kept as row names.

## See also

[`tibble::as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html),
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)

## Author

Stu Field

## Examples

``` r
# Compare outputs:

# Character
char <- head(letters, 10)
char
#>  [1] "a" "b" "c" "d" "e" "f" "g" "h" "i" "j"

as.data.frame(char)
#>    char
#> 1     a
#> 2     b
#> 3     c
#> 4     d
#> 5     e
#> 6     f
#> 7     g
#> 8     h
#> 9     i
#> 10    j
convert_to_tbl(char)
#> # A tibble: 1 × 10
#>   v1    v2    v3    v4    v5    v6    v7    v8    v9    v10  
#>   <chr> <chr> <chr> <chr> <chr> <chr> <chr> <chr> <chr> <chr>
#> 1 a     b     c     d     e     f     g     h     i     j    

# table
tab <- table(sample(c("A", "B"), 30, replace = TRUE))
tab
#> 
#>  A  B 
#> 17 13 

as.data.frame(tab)
#>   Var1 Freq
#> 1    A   17
#> 2    B   13
convert_to_tbl(tab)
#> # A tibble: 1 × 2
#>       A     B
#>   <int> <int>
#> 1    17    13

# matrix
mat <- matrix(1:9, ncol = 3L)
mat
#>      [,1] [,2] [,3]
#> [1,]    1    4    7
#> [2,]    2    5    8
#> [3,]    3    6    9

as.data.frame(mat)
#>   V1 V2 V3
#> 1  1  4  7
#> 2  2  5  8
#> 3  3  6  9
convert_to_tbl(mat)
#> # A tibble: 3 × 3
#>      V1    V2    V3
#>   <int> <int> <int>
#> 1     1     4     7
#> 2     2     5     8
#> 3     3     6     9
```
