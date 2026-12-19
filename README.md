# IBIS R API

R Plumber API that serves NM-IBIS indicator calculations (weighted survey
percentages, confidence intervals and counts) to the IBIS front end.

The first dataset is **PRAMS: Insurance Coverage Before Pregnancy**.

## Project layout

```
ibis-r-api/
├── entrypoint.R            # Builds the API, mounts routes, starts the server
├── config.yml              # Settings per environment (default / test / production)
├── .Renviron.example       # Template for secrets: copy to .Renviron
├── routes/                 # HTTP layer only: one file per dataset
│   ├── health.R            #   GET  /health
│   └── prams.R             #   GET  /prams/filters, POST /prams/executeQuery
├── R/                      # Logic (no HTTP code)
│   ├── db.R                #   get_connection(), run_query()
│   ├── validation.R        #   shared input checks
│   ├── survey_helpers.R    #   calc_row(), year weights, population filters
│   └── prams/              #   PRAMS config, data access, filters, calculation
├── tests/                  # testthat unit tests (no database needed)
└── .github/workflows/      # Runs the tests on every push and pull request
```

## Setup

1. Install R (4.1 or newer) and the Microsoft **ODBC Driver 18 for SQL Server**.
2. Install packages:
   ```r
   install.packages(c("plumber", "dplyr", "survey", "DBI", "odbc",
                      "config", "testthat", "renv"))
   ```
3. Copy `.Renviron.example` to `.Renviron` and set `DB_SERVER` and `DB_NAME`.
4. Restart R so `.Renviron` is read.
5. Optional: pin package versions with `renv::init()`, then commit `renv.lock`.

## Run

From the project root:

```
Rscript entrypoint.R
```

- Health check: http://127.0.0.1:8000/health
- Swagger docs: http://127.0.0.1:8000/__docs__/

Example request to `POST /prams/executeQuery`:

```json
{
  "insurance_type": "private",
  "years": [2017, 2018, 2019],
  "population": { "age": [2] },
  "display_by": "year",
  "group_by": "none"
}
```

## Tests

```
Rscript tests/run_tests.R
```

## Adding a new dataset or endpoint

1. Put the logic in `R/<dataset>/` (config, data access, calculation).
2. Reuse `calc_row()`, `apply_year_weights()` and the validation helpers.
3. Add `routes/<dataset>.R` with the endpoints (keep it thin).
4. Mount it in `entrypoint.R`:
   ```r
   pr_mount("/<dataset>", pr("routes/<dataset>.R"))
   ```
5. Add tests in `tests/testthat/`.

## Known TODOs

- Add PRAMS strata (`STRATUMC`) and FPC (`TOTCNT`) to `svydesign()` so the
  confidence intervals match SAS.
- Confirm the urban/rural codes (only 1 and 2 have labels).
- Use RSE to flag or suppress unreliable estimates.

## Never commit

`.Renviron`, `.RData`, `.Rhistory` or any data extract. They are in `.gitignore`.
