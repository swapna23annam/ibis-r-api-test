# IBIS R API: context for Claude Code

R Plumber API for NM-IBIS. The React website sends filter selections through a
.NET API to this service. It reads PRAMS data from SQL Server, runs weighted
survey statistics and returns JSON. Full history: see `PROJECT_LOG.md`.

## User preferences (follow these always)
- **Never add Claude attribution to git commits or pull requests.** No `Co-Authored-By: Claude`
  line, no "Generated with Claude Code" line. Commits are authored only by the user.
- Git identity for this repo: name `swapna23annam`, email `swapna.annam2023@gmail.com`.
  Do not use any other email.
- The user is new to Git, GitHub and code-base tooling. Do the steps yourself, and explain in
  plain language what each step does and why. Avoid jargon without a short definition.
- Never push to GitHub without the user's explicit OK.
- GitHub remote: `https://github.com/swapna23annam/ibis-r-api-test.git` (keep it private).

## Architecture
React -> .NET API (gateway) -> **R Plumber (this repo)** -> SQL Server (`IBIS.dbo.HEALTH_PRAMS`)

## Layout
- `entrypoint.R`: builds the API, mounts `routes/*`, starts the server (replaces old `run.R`)
- `config.yml`: host/port/docs per environment (`default`, `test`, `production`)
- `.Renviron.example`: copy to `.Renviron`, set `DB_SERVER`, `DB_NAME` (git-ignored)
- `routes/`: thin HTTP layer, one file per dataset (`health.R`, `prams.R`)
- `R/`: logic with no HTTP code: `db.R`, `validation.R`, `survey_helpers.R`, `prams/*`
- `tests/testthat/`: unit tests (no database needed). Run: `Rscript tests/run_tests.R`
- `.github/workflows/tests.yml`: CI runs the tests on push and PR

## Conventions
- Keep `routes/*` thin: parse the request, call `R/`, return JSON. Errors give HTTP 400.
- New dataset: logic in `R/<dataset>/`, route in `routes/<dataset>.R`, mount in `entrypoint.R`
  with `pr_mount("/<dataset>", pr("routes/<dataset>.R"))`, tests in `tests/testthat/`.
- Reuse `calc_row()`, `apply_year_weights()`, `apply_population_filters()` and the validators.
- No server names or credentials in code. They go in `.Renviron`.
- Never commit `.RData`, `.Rhistory`, `.Renviron` or data extracts (see `.gitignore`).

## Current status
- Scaffold is written. 23 unit tests pass (R at `C:\Program Files\R\<version>\bin\Rscript.exe`).
- Git repo is initialized with one local commit on `main`; remote `origin` is set. **Nothing is pushed yet.**
- The API has **not** been run live: `plumber` and `config` R packages were not installed
  in the R tested, and the SQL connection has not been tested from this scaffold.

## Open TODOs (in priority order)
1. Push to GitHub (`ibis-r-api-test`; the real target may later be a private `ibis-r-api`).
   `git init` and the first commit are done. Do not push without the user's OK.
2. Install packages and run `Rscript entrypoint.R`. Test `/health`, `/prams/filters`
   and `/prams/executeQuery` (Swagger: `http://127.0.0.1:8000/__docs__/`).
3. **Add PRAMS strata to `svydesign()`** in `calc_row()` in `R/survey_helpers.R`
   (`strata = ~STRATUMC`, `fpc = ~TOTCNT`) so CIs match SAS.
   The query already pulls these columns. Compare against SAS output.
4. Confirm urban/rural codes (only 1 and 2 are labelled).
5. Use RSE to flag or suppress unreliable estimates (calculated, not returned).
6. Optional: `renv::init()` and commit `renv.lock`.
7. Agree the JSON contract with the React and .NET developers.
