# ================================================================
# PRAMS data access
# ================================================================

get_prams_years <- function() {

  result <- run_query("
    SELECT DISTINCT YY4_DOB AS [Year]
    FROM IBIS.dbo.HEALTH_PRAMS
    WHERE ACTIVE = 1
      AND insbefpreg IN (1, 2, 3, 4)
      AND YY4_DOB IS NOT NULL
    ORDER BY YY4_DOB DESC
  ")

  as.integer(result$Year)
}


# Only the selected years are pulled, so each request reads less data.

get_prams_data <- function(years) {

  years <- as.integer(years)
  placeholders <- paste(rep("?", length(years)), collapse = ", ")

  sql <- paste0("
    SELECT
        YY4_DOB AS [Year],
        insbefpreg, WTANAL,
        STRATUMC, NEST_YR, NSTRATA, TOTCNT, SAMCNT,
        MAGECAT, RACETH, HISP_BC, MEDCAT, MARRIED, plural2, URB_RUR
    FROM IBIS.dbo.HEALTH_PRAMS
    WHERE ACTIVE = 1
      AND YY4_DOB IN (", placeholders, ")
  ")

  run_query(sql, params = as.list(years))
}
