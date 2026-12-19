# ================================================================
# IBIS R API - entry point
#
# Run from the project root:
#   Rscript entrypoint.R
# or in RStudio:
#   source("entrypoint.R")
# ================================================================

library(plumber)
library(dplyr)
library(survey)

cfg <- config::get()

options(survey.lonely.psu = cfg$survey$lonely_psu)


# ----------------------------------------------------------------
# 1. Load shared code and dataset logic from R/
# ----------------------------------------------------------------

r_files <- sort(
  list.files("R", pattern = "\\.[Rr]$", recursive = TRUE, full.names = TRUE)
)

for (f in r_files) source(f)


# ----------------------------------------------------------------
# 2. Build the API: one router per dataset, mounted under its path
#    To add a dataset: create routes/<name>.R and add a pr_mount line.
# ----------------------------------------------------------------

api <- pr("routes/health.R") |>
  pr_mount("/prams", pr("routes/prams.R"))


# ----------------------------------------------------------------
# 3. Swagger example body for POST /prams/executeQuery
# ----------------------------------------------------------------

api <- pr_set_api_spec(api, function(spec) {

  path <- "/prams/executeQuery"

  if (!is.null(spec$paths[[path]]$post)) {
    spec$paths[[path]]$post$requestBody <- list(
      required = TRUE,
      content = list(
        "application/json" = list(
          schema = list(type = "object"),
          example = list(
            insurance_type = "private",
            years = c(2017, 2018, 2019),
            population = list(age = c(2)),
            display_by = "year",
            group_by = "none"
          )
        )
      )
    )
  }

  spec
})

api <- pr_set_docs(api, if (isTRUE(cfg$api$docs)) "swagger" else FALSE)


# ----------------------------------------------------------------
# 4. Run
# ----------------------------------------------------------------

pr_run(api, host = cfg$api$host, port = cfg$api$port)
