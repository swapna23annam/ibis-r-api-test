# Project log: IBIS R API (PRAMS)

Log of the work so far (sessions of 2026-12-18 and 2026-12-19), so work can
continue in Claude Code. Short context is in `CLAUDE.md`.

## 1. Goal
NM-IBIS PRAMS data lives in SQL Server (previously analysed with SAS). The
manager wants:
1. A React front end where users choose "Insurance coverage before pregnancy"
   filters.
2. A .NET API that passes the selections to R Plumber.
3. R Plumber filters the data, runs the weighted survey statistics and returns JSON.
4. A GitHub repo for the Plumber project with a standard layout.

## 2. Starting point: the POC
Location: `SAS Pradeep\New folder\` (project `PRAMS_Plumber_POC.Rproj`). Not modified.

| File | Role |
|---|---|
| `run.R` | Loads `plumber.R`, adds a Swagger example, runs on 127.0.0.1:8000 |
| `plumber.R` | `GET /health`, `GET /prams/filters`, `POST /prams/executeQuery` |
| `database.R` | SQL Server connection (ODBC Driver 18, Windows auth), `get_prams_years()`, `get_prams_data()` |
| `filters.R` | `insurance_map`, `population_config`, filter and display option builders |
| `calculations.R` | `calculate_insbefpreg()`: validate, filter, indicator, pooled-year weights, `calc_row()` |
| `.Rhistory`, `.RData` | Session leftovers. **Do not commit** (`.RData` may hold data) |

Statistics in the POC (preserved in the new repo):
- Indicator = 1 if `insbefpreg` equals the chosen insurance code (medicaid 1, private 2, other 3, none 4), else 0.
- Base rows: selected years, `insbefpreg` in 1-4, `WTANAL` positive and finite.
- Pooled-year weight: `WTANAL_ADJ = WTANAL x (year's share of rows)`, applied after population filters.
- Weighted % with `survey::svymean`; 95% logit confidence interval; unweighted counts; RSE = SE/p x 100 (calculated, removed from the API response).
- Each table has an "Overall" row; Group By produces Display By x Group By rows.

## 3. What was built (new repo `ibis-r-api/`)
Created at `C:\Users\swapn\Raju Projects\SAS Pradeep\ibis-r-api`.

```
entrypoint.R  config.yml  .Renviron.example  .gitignore  ibis-r-api.Rproj  README.md
CLAUDE.md  PROJECT_LOG.md
routes/health.R  routes/prams.R
R/db.R  R/validation.R  R/survey_helpers.R
R/prams/prams_config.R  prams_data.R  prams_filters.R  prams_calc.R
tests/run_tests.R  tests/testthat/{helper-source.R, test-survey_helpers.R, test-validation.R}
.github/workflows/tests.yml
```

### Changes from the POC
- Split HTTP (`routes/`) from logic (`R/`). `run.R` became `entrypoint.R` with `pr_mount()` per dataset.
- Server name moved out of code: `DB_SERVER` and `DB_NAME` come from `.Renviron`; driver and trust settings from `config.yml`.
- `get_prams_data(years)` now pulls only the selected years, using a parameterized query (`?` placeholders).
- Shared helpers (`calc_row`, `apply_year_weights`, `apply_population_filters`, validators) are reusable by future datasets.
- Config consolidated: `prams_population_config` holds both filter labels and group labels (replaces `population_config` + `group_config`).
- Statistics are unchanged from the POC.
- Added the `time` field to the `/health` response.
- Added a 500 response for errors in `/prams/filters` (POC had none).
- Dropped the POC's backward-compatibility branch where `display_by` was NULL.

### Endpoints
- `GET /health`
- `GET /prams/filters`: years, insurance type, population filters, Display By, Group By
- `POST /prams/executeQuery`, example body:
  ```json
  {"insurance_type":"private","years":[2017,2018,2019],
   "population":{"age":[2]},"display_by":"year","group_by":"none"}
  ```
  Success: `{status, dataset, indicator, display_by, group_by, row_count, data[]}`; errors return HTTP 400 `{status:"error", message}`.

## 4. Verification done
- `Rscript tests/run_tests.R`: **23 passed, 0 failed** (weights, CI, empty data, validation, filters).
- All `.R` files in `entrypoint.R`, `R/` and `routes/` parse without error.
- **Not done:** the API was not started and no SQL query was run from the new repo. `plumber` and `config` were not installed in the R used for checks.

## 5. Architecture explained to the user
React -> .NET API (security, logging, caching; only public layer) -> R Plumber (internal) -> SQL Server.
Flow: React loads filters -> user picks options -> POST to .NET -> .NET calls `/prams/executeQuery` -> R validates, queries SQL, calculates -> JSON back -> React shows table and chart.

## 6. Git and GitHub status
- Git for Windows 2.56.1.2 installed via `winget install --id Git.Git -e` (terminal tab 0). A second parallel install attempt failed with a file-lock error and can be ignored. **Open a new PowerShell window so `git` is on PATH.**
- Repo is **not initialized**: no `.git` folder, no commit, no push, no remote.
- User's test repo URL: `https://github.com/swapna23annam/swapnatest`. The manager's intended repo is likely a new private `ibis-r-api`; confirm name and org with the manager.
- Nothing was pushed. Pushing needs the user's explicit OK.

### Commands to finish (run in the `ibis-r-api` folder)
```powershell
git --version
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git init
git add .
git status        # confirm no .RData / .Rhistory / .Renviron are listed
git commit -m "Initial Plumber API scaffold with PRAMS insurance endpoints"
git branch -M main
git remote add origin <REPO_URL>
git push -u origin main
```
If the GitHub repo already has a README or commits: `git pull origin main --allow-unrelated-histories` before the push.
Create the GitHub repo **private** and without README, .gitignore or license.

## 7. Known issues and TODOs
1. **Survey design ignores strata and FPC.** `svydesign(ids = ~1, weights = ~WTANAL_ADJ)`. PRAMS needs `strata = ~STRATUMC` and `fpc = ~TOTCNT`; without them, CIs will not match SAS. The columns are already queried. Validate against SAS output.
2. Urban/rural: only codes 1 and 2 are labelled. Check for rural codes.
3. RSE is calculated but never used. Decide on a suppression or flag rule (for example RSE > 30%).
4. Run the API live and test all three endpoints with the real database.
5. Add `renv` for reproducible package versions.
6. Agree the JSON contract with the React and .NET developers; consider CORS and API authentication. Keep R internal and expose only .NET.
7. Deployment target is unknown (Posit Connect, Docker or Windows server). Ask the manager.
8. Optional: pin the GitHub Actions workflow with `renv` once it exists.

## 8. Reply drafted for the manager
> I'll set up the repo with a standard Plumber layout: routes by dataset, config.yml for dev/test/prod, shared DB and survey helpers, tests, and the PRAMS insurance POC moved in as the template for other indicators. Credentials stay in environment variables, not the repo.
> Please confirm: repo name and org (private), deployment target, and who reviews pull requests.

## 9. Suggested prompt to resume in Claude Code
> Open `C:\Users\swapn\Raju Projects\SAS Pradeep\ibis-r-api`, read `CLAUDE.md` and `PROJECT_LOG.md`.
> Next: (1) initialize git and make the first commit (do not push until I say), (2) install plumber and config and run the API,
> (3) add STRATUMC and TOTCNT to the survey design and compare with SAS.
