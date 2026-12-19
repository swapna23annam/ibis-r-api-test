# ================================================================
# PRAMS configuration
# Codes and labels for insurance, population filters and grouping.
# To add a filter: add an entry to prams_population_config.
# ================================================================

prams_insurance_map <- c(
  medicaid = 1,
  private = 2,
  other = 3,
  none = 4
)


prams_population_config <- list(

  age = list(
    label = "Age",
    group_label = "Mother_Age",
    variable = "MAGECAT",
    values = c("1" = "15-19 years", "2" = "20-24 years",
               "3" = "25-34 years", "4" = "35+ years")
  ),

  race = list(
    label = "Race",
    group_label = "Mother_Race",
    variable = "RACETH",
    values = c("1" = "Non-Hispanic White", "2" = "Native American",
               "3" = "Hispanic", "4" = "Other")
  ),

  hispanic_status = list(
    label = "Hispanic status",
    group_label = "Hispanic_Ethnicity",
    variable = "HISP_BC",
    values = c("1" = "Hispanic", "2" = "Non-Hispanic")
  ),

  education = list(
    label = "Education",
    group_label = "Mother_Education",
    variable = "MEDCAT",
    values = c("1" = "0-12 years", "2" = "12 years",
               "3" = "13 years and more")
  ),

  marital_status = list(
    label = "Marital status",
    group_label = "Mother_Marital_Status",
    variable = "MARRIED",
    values = c("1" = "Married", "2" = "Unmarried")
  ),

  birth_type = list(
    label = "Birth type",
    group_label = "Birth_Type",
    variable = "plural2",
    values = c("1" = "Single", "2" = "Multiple")
  ),

  # Filter only - not offered in Display By / Group By
  # TODO: confirm whether rural codes exist beyond 1 and 2
  urban_rural = list(
    label = "Urban/rural residence",
    group_label = "Urban_Rural",
    variable = "URB_RUR",
    values = c("1" = "Metropolitan Counties", "2" = "Small Metro Counties"),
    filter_only = TRUE
  )
)


# Display By / Group By choices (year + every non-filter-only dimension)

prams_display_options <- c(
  year = "Year(s) (selected above)",
  age = "Mother's Age",
  race = "Mother's Race",
  hispanic_status = "Mother's Hispanic Ethnicity",
  education = "Mother's Education",
  marital_status = "Mother's Marital Status",
  birth_type = "Single or Multiple Birth"
)
