# ================================================================
# PRAMS endpoints - mounted at /prams in entrypoint.R
#
#   GET  /prams/filters
#   POST /prams/executeQuery
#
# Keep this file thin: parse the request, call R/prams/*, return JSON.
# ================================================================

#* Get PRAMS insurance-before-pregnancy filters
#* @get /filters
#* @serializer unboxedJSON
function(res) {

  tryCatch(
    get_insbefpreg_filters(),
    error = function(e) {
      res$status <- 500
      list(status = "error", message = conditionMessage(e))
    }
  )
}


#* Run the PRAMS insurance-before-pregnancy calculation
#* @post /executeQuery
#* @parser json
#* @serializer unboxedJSON
function(req, res) {

  tryCatch({

    body <- req$body

    if (is.null(body$insurance_type)) stop("insurance_type is required")
    if (is.null(body$years)) stop("years is required")

    display_by <- if (is.null(body$display_by)) "year" else body$display_by
    group_by <- if (is.null(body$group_by)) "none" else body$group_by
    population <- if (is.null(body$population)) list() else body$population

    results <- calculate_insbefpreg(
      insurance_type = body$insurance_type,
      years = unlist(body$years),
      population = population,
      display_by = display_by,
      group_by = group_by
    )

    # RSE is kept internally (for future suppression rules) but not returned
    results <- dplyr::select(results, -dplyr::any_of("RSE"))

    list(
      status = "success",
      dataset = "PRAMS",
      indicator = "InsBefPreg",
      display_by = display_by,
      group_by = group_by,
      row_count = nrow(results),
      data = results
    )

  }, error = function(e) {

    res$status <- 400
    list(status = "error", message = conditionMessage(e))
  })
}
