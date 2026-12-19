# ================================================================
# Shared survey statistics, reused by every indicator
#
#   calc_row()                 weighted %, logit CI, counts, RSE
#   apply_year_weights()       pooled-year weight adjustment
#   apply_population_filters() filter rows by selected codes
#
# Data passed in must have:
#   Indicator   0/1 outcome
#   WTANAL_ADJ  analysis weight (after apply_year_weights)
#
# TODO: PRAMS design uses strata (STRATUMC) and FPC (TOTCNT).
#       Add them to svydesign() so CIs match SAS PROC SURVEYFREQ.
# ================================================================

calc_row <- function(data_obj, label = NULL, z = 1.96) {

  empty_row <- data.frame(
    Category = as.character(label),
    Percentage = NA_real_,
    Lower_CI = NA_real_,
    Upper_CI = NA_real_,
    Number_in_Category = 0,
    Total_Survey_Respondents = 0,
    RSE = NA_real_
  )

  if (nrow(data_obj) == 0) return(empty_row)

  design_obj <- survey::svydesign(
    ids = ~1,
    weights = ~WTANAL_ADJ,
    data = data_obj
  )

  m <- survey::svymean(~Indicator, design_obj, na.rm = TRUE)

  p <- as.numeric(stats::coef(m))
  se <- as.numeric(survey::SE(m))

  lower <- NA_real_
  upper <- NA_real_
  rse <- NA_real_

  # Logit-transformed confidence interval (stays within 0-100%)
  if (is.finite(p) && is.finite(se) && p > 0 && p < 1) {
    f <- log(p / (1 - p))
    s <- se / (p * (1 - p))
    lower <- stats::plogis(f - z * s) * 100
    upper <- stats::plogis(f + z * s) * 100
  }

  if (is.finite(p) && is.finite(se) && p > 0) {
    rse <- (se / p) * 100
  }

  data.frame(
    Category = as.character(label),
    Percentage = round(p * 100, 1),
    Lower_CI = round(lower, 1),
    Upper_CI = round(upper, 1),
    Number_in_Category = sum(data_obj$Indicator == 1, na.rm = TRUE),
    Total_Survey_Respondents = nrow(data_obj),
    RSE = rse
  )
}


# Pooled-year adjustment: WTANAL x (year's share of rows).
# Apply AFTER population filtering.

apply_year_weights <- function(data_obj) {

  year_wgt <- data_obj |>
    dplyr::count(Year) |>
    dplyr::mutate(wpercent = n / sum(n)) |>
    dplyr::select(Year, wpercent)

  data_obj |>
    dplyr::left_join(year_wgt, by = "Year") |>
    dplyr::mutate(WTANAL_ADJ = WTANAL * wpercent)
}


# Keep rows whose code is in the selected values.
# Assumes population was checked with validate_population().

apply_population_filters <- function(data_obj, population, population_config) {

  for (filter_name in names(population)) {

    selected <- as.character(unlist(population[[filter_name]]))

    if (length(selected) == 0 || identical(selected, "all")) next

    variable_name <- population_config[[filter_name]]$variable

    data_obj <- data_obj |>
      dplyr::filter(as.character(.data[[variable_name]]) %in% selected)
  }

  data_obj
}
