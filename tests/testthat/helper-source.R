# Loads the logic that does not need a database connection.
# testthat runs this before the tests (working dir = tests/testthat).

options(survey.lonely.psu = "adjust")

root <- normalizePath(file.path("..", ".."))

for (f in c(
  "R/validation.R",
  "R/survey_helpers.R",
  "R/prams/prams_config.R",
  "R/prams/prams_calc.R"
)) {
  source(file.path(root, f))
}
