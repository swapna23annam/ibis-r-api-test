# ================================================================
# Shared request validation helpers
# Each helper stops with a clear message; routes turn that into HTTP 400.
# ================================================================

validate_choice <- function(value, allowed, name) {

  if (length(value) != 1 || is.na(value) || !value %in% allowed) {
    stop(sprintf(
      "Invalid %s. Allowed values: %s",
      name, paste(allowed, collapse = ", ")
    ))
  }

  value
}


validate_years <- function(years, available_years) {

  years <- unique(suppressWarnings(as.numeric(unlist(years))))

  if (length(years) == 0 || anyNA(years) ||
      !all(years %in% as.numeric(available_years))) {
    stop("Invalid year selection.")
  }

  years
}


# Population filters: named list like list(age = c(1, 2), race = "all").
# population_config is the dataset's filter config (see R/prams/prams_config.R).

validate_population <- function(population, population_config) {

  if (is.null(population) || length(population) == 0) {
    return(list())
  }

  if (is.null(names(population)) || any(names(population) == "")) {
    stop("Population filters must be named.")
  }

  for (filter_name in names(population)) {

    if (!filter_name %in% names(population_config)) {
      stop(paste("Invalid population filter:", filter_name))
    }

    selected <- as.character(unlist(population[[filter_name]]))

    if (length(selected) == 0 || identical(selected, "all")) next

    if (!all(selected %in% names(population_config[[filter_name]]$values))) {
      stop(paste("Invalid values for:", filter_name))
    }
  }

  population
}
