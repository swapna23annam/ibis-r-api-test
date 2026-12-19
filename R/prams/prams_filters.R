# ================================================================
# PRAMS - Insurance Coverage Before Pregnancy
# Builds the filter definition returned by GET /prams/filters
# ================================================================

options_list <- function(named_vec) {
  lapply(names(named_vec), function(v) {
    list(value = v, label = unname(named_vec[[v]]))
  })
}


get_prams_population_filters <- function() {

  lapply(names(prams_population_config), function(id) {

    cfg <- prams_population_config[[id]]

    list(
      id = id,
      label = cfg$label,
      selectionType = "multiple",
      required = FALSE,
      default = list(),
      values = lapply(names(cfg$values), function(code) {
        list(value = as.integer(code), label = unname(cfg$values[[code]]))
      })
    )
  })
}


get_insbefpreg_filters <- function() {

  available_years <- get_prams_years()

  list(
    dataset = "PRAMS",
    indicator = "InsBefPreg",
    title = "Insurance Coverage Before Pregnancy",

    filterGroups = list(

      # Step 1: indicator
      list(
        id = "indicator",
        label = "Insurance Coverage Before Pregnancy",
        filters = list(list(
          id = "insurance_type",
          label = "Select the percentage to calculate",
          selectionType = "single",
          required = TRUE,
          default = "private",
          values = list(
            list(value = "medicaid", label = "Medicaid"),
            list(value = "private", label = "Private"),
            list(value = "other", label = "Other"),
            list(value = "none", label = "None")
          )
        ))
      ),

      # Step 2: period
      list(
        id = "period",
        label = "Select year",
        filters = list(list(
          id = "year",
          label = "Select the year or years",
          selectionType = "multiple",
          required = TRUE,
          default = as.list(head(available_years, 3)),
          values = lapply(available_years, function(y) {
            list(value = y, label = as.character(y))
          })
        ))
      ),

      # Step 3: population
      list(
        id = "population",
        label = "Mother and Birth Characteristics",
        filters = get_prams_population_filters()
      )
    ),

    # Step 4: how to display
    displayOptions = list(
      id = "display",
      label = "How to display the data",
      displayBy = list(
        id = "displayBy",
        label = "Display By (category)",
        selectionType = "single",
        required = TRUE,
        default = "year",
        values = options_list(prams_display_options)
      ),
      groupBy = list(
        id = "groupBy",
        label = "Group By (series)",
        selectionType = "single",
        required = FALSE,
        default = "none",
        values = c(
          list(list(value = "none", label = "None")),
          options_list(prams_display_options)
        )
      )
    )
  )
}
