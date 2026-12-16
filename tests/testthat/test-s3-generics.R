
test_that("S3 generics are set up properly and available for method dispatch", {
  skip_on_covr()     # don't run if in 'covr'
  expect_true(isS3stdGeneric(fit))
  expect_true(isS3stdGeneric(tune))
  expect_true(isS3stdGeneric(get_model_classes))
  expect_true(isS3stdGeneric(get_model_features))
  expect_true(isS3stdGeneric(get_model_coef))
  expect_true(isS3stdGeneric(get_model_type))
  expect_true(isS3stdGeneric(get_pos_class))
  expect_true(isS3stdGeneric(calc_model_metrics))
  expect_true(isS3stdGeneric(calc_predictions))
})

test_that("`cross_validate()` is an S3 generic", {
  skip_on_covr()
  expect_true(isS3stdGeneric(cross_validate))
})

test_that("each default method errors naming its own generic", {
  obj <- structure(list(), class = "not_a_model")
  gens <- list(
    fit = fit, tune = tune, get_pos_class = get_pos_class,
    get_model_classes = get_model_classes,
    get_model_features = get_model_features,
    get_model_coef = get_model_coef, get_model_type = get_model_type,
    get_model_params = get_model_params,
    calc_model_metrics = calc_model_metrics,
    cross_validate = cross_validate, calc_predictions = calc_predictions
  )
  for ( nm in names(gens) ) {
    expect_error(
      gens[[nm]](obj),
      sprintf("Could not find a `%s()` S3 method", nm),
      fixed = TRUE
    )
  }
})

test_that("the error names the model class", {
  expect_error(fit(lm(mpg ~ wt, mtcars)), "'lm'", fixed = TRUE)
  expect_error(fit(1L), "'integer'", fixed = TRUE)
})

test_that("the error message is intact for a long call or a '.' in the call", {
  # `deparse()` of a long call returns >1 string, and the old code cut
  # the call at the first "."
  long <- 1:40
  expect_error(
    fit(c(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
          21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37)),
    "^Could not find a `fit\\(\\)` S3 method for this model type",
    perl = TRUE
  )
  df.1 <- 1.5
  expect_error(fit(df.1), "^Could not find a `fit\\(\\)` S3 method", perl = TRUE)
  expect_error(long |> fit(), "^Could not find a `fit\\(\\)` S3 method", perl = TRUE)
})

test_that("the generic is found when called as `helpr::fit()` or `do.call()`", {
  expect_error(helpr::fit(1), "Could not find a `fit()` S3 method", fixed = TRUE)
  expect_error(do.call(fit, list(1)), "Could not find a `fit()` S3 method",
               fixed = TRUE)
  expect_error(do.call("fit", list(1)), "Could not find a `fit()` S3 method",
               fixed = TRUE)
})
