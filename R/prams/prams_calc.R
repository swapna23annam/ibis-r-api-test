# ================================================================
# PRAMS - Insurance Coverage Before Pregnancy
# Calculation for POST /prams/executeQuery
# Ported from the POC calculations.R (same statistics).
# ================================================================

# ---- grouping helpers ------------------------------------------

prams_group_variable <- function(dimension) {
  if (dimension == "year") "Year" else prams_population_config[[dimension]]$variable
}

prams_group_label_name <- function(dimension) {
  if (dimension == "year") "Year" else prams_population_config[[dimension]]$group_label
}

prams_group_values <- function(data_obj, dimension) {

  if (dimension == "year") {
    return(as.character(sort(unique(data_obj$Year))))
  }

  cfg <- prams_population_config[[dimension]]
  valid <- names(cfg$values)
  valid[valid %in% unique(as.character(data_obj[[cfg$variable]]))]
}

prams_value_label <- function(dimension, value) {
  if (value == "Overall") return("Overall")
  if (dimension == "year") return(as.character(value))
  unname(prams_population_config[[dimension]]$values[as.character(value)])
}

prams_filter_group <- function(data_obj, dimension, value) {
  if (value == "Overall") return(data_obj)
  variable_name <- prams_group_variable(dimension)
  data_obj |>
    dplyr::filter(as.character(.data[[variable_name]]) == as.character(value))
}

# Drop rows whose grouping code is unknown (not in the config)
prams_drop_unknown <- function(data_obj, dimension) {
  if (dimension %in% c("year", "none")) return(data_obj)
  cfg <- prams_population_config[[dimension]]
  data_obj |>
    dplyr::filter(as.character(.data[[cfg$variable]]) %in% names(cfg$values))
}


# ---- table builders --------------------------------------------

prams_calc_single <- function(data_obj, display_by) {

  values <- c(prams_group_values(data_obj, display_by), "Overall")

  out <- dplyr::bind_rows(lapply(values, function(v) {
    calc_row(
      prams_filter_group(data_obj, display_by, v),
      prams_value_label(display_by, v)
    )
  }))

  names(out)[names(out) == "Category"] <- prams_group_label_name(display_by)
  out
}


prams_calc_two <- function(data_obj, display_by, group_by) {

  display_values <- c(prams_group_values(data_obj, display_by), "Overall")
  group_values <- c(prams_group_values(data_obj, group_by), "Overall")

  rows <- list()

  for (dv in display_values) {
    for (gv in group_values) {

      subset_data <- data_obj |>
        prams_filter_group(display_by, dv) |>
        prams_filter_group(group_by, gv)

      row <- calc_row(subset_data, prams_value_label(display_by, dv))
      row$Series <- prams_value_label(group_by, gv)
      rows[[length(rows) + 1]] <- row
    }
  }

  out <- dplyr::bind_rows(rows)

  display_name <- prams_group_label_name(display_by)
  group_name <- prams_group_label_name(group_by)

  names(out)[names(out) == "Category"] <- display_name
  names(out)[names(out) == "Series"] <- group_name

  out |>
    dplyr::select(dplyr::all_of(c(display_name, group_name)), dplyr::everything())
}


# ---- main entry point ------------------------------------------

calculate_insbefpreg <- function(
    insurance_type = "private",
    years = c(2017, 2018, 2019),
    population = list(),
    display_by = "year",
    group_by = "none"
) {

  # Validate
  insurance_type <- validate_choice(
    insurance_type, names(prams_insurance_map), "insurance_type"
  )
  display_by <- validate_choice(
    display_by, names(prams_display_options), "display_by"
  )
  group_by <- validate_choice(
    group_by, c("none", names(prams_display_options)), "group_by"
  )

  if (display_by == group_by) {
    stop("Display By and Group By must be different.")
  }

  years <- validate_years(years, get_prams_years())
  population <- validate_population(population, prams_population_config)

  indicator_code <- unname(prams_insurance_map[[insurance_type]])

  # Data
  prams_base <- get_prams_data(years) |>
    dplyr::filter(
      insbefpreg %in% c(1, 2, 3, 4),
      !is.na(WTANAL),
      is.finite(WTANAL),
      WTANAL > 0
    ) |>
    dplyr::mutate(Indicator = ifelse(insbefpreg == indicator_code, 1, 0))

  # Filters, unknown codes, pooled-year weights
  prams_base <- prams_base |>
    apply_population_filters(population, prams_population_config) |>
    prams_drop_unknown(display_by) |>
    prams_drop_unknown(group_by) |>
    apply_year_weights()

  # Tables
  if (group_by == "none") {
    prams_calc_single(prams_base, display_by)
  } else {
    prams_calc_two(prams_base, display_by, group_by)
  }
}
