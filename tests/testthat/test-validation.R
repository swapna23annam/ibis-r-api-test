test_that("validate_choice accepts allowed values and rejects others", {
  expect_equal(validate_choice("private", names(prams_insurance_map), "x"), "private")
  expect_error(validate_choice("gold", names(prams_insurance_map), "x"), "Invalid x")
  expect_error(validate_choice(c("a", "b"), c("a", "b"), "x"))
})

test_that("validate_years checks against available years", {
  expect_equal(validate_years(list(2018, 2019), c(2017, 2018, 2019)), c(2018, 2019))
  expect_error(validate_years(c(2010), c(2017, 2018)), "Invalid year")
  expect_error(validate_years(c("abc"), c(2017)), "Invalid year")
})

test_that("validate_population checks filter names and codes", {
  expect_equal(validate_population(NULL, prams_population_config), list())
  expect_silent(validate_population(list(age = c(1, 2)), prams_population_config))
  expect_silent(validate_population(list(race = "all"), prams_population_config))
  expect_error(validate_population(list(shoe = 1), prams_population_config), "Invalid population filter")
  expect_error(validate_population(list(age = 9), prams_population_config), "Invalid values")
})

test_that("apply_population_filters keeps only selected codes", {
  d <- data.frame(MAGECAT = c(1, 2, 3, 4), WTANAL = 1)
  out <- apply_population_filters(d, list(age = c(2, 3)), prams_population_config)
  expect_equal(out$MAGECAT, c(2, 3))
})
