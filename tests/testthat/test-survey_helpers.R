make_data <- function() {
  data.frame(
    Year = c(2017, 2017, 2018, 2018, 2019, 2019),
    Indicator = c(1, 0, 1, 1, 0, 0),
    WTANAL = c(10, 10, 20, 20, 30, 30)
  )
}

test_that("apply_year_weights scales weights by each year's share", {
  out <- apply_year_weights(make_data())
  expect_equal(out$wpercent, rep(1 / 3, 6))
  expect_equal(out$WTANAL_ADJ, make_data()$WTANAL / 3)
})

test_that("calc_row returns weighted percentage and counts", {
  d <- apply_year_weights(make_data())
  row <- calc_row(d, "All")

  # weighted mean = (10 + 20 + 20) / 120
  expect_equal(row$Percentage, round(50 / 120 * 100, 1))
  expect_equal(row$Number_in_Category, 3)
  expect_equal(row$Total_Survey_Respondents, 6)
  expect_true(row$Lower_CI < row$Percentage)
  expect_true(row$Upper_CI > row$Percentage)
})

test_that("calc_row handles empty data", {
  d <- apply_year_weights(make_data())[0, ]
  row <- calc_row(d, "Empty")
  expect_true(is.na(row$Percentage))
  expect_equal(row$Total_Survey_Respondents, 0)
})

test_that("calc_row gives no CI when percentage is 0 or 100", {
  d <- apply_year_weights(make_data())
  d$Indicator <- 1
  row <- calc_row(d, "All")
  expect_equal(row$Percentage, 100)
  expect_true(is.na(row$Lower_CI))
})
