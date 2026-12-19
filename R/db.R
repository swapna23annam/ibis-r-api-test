# ================================================================
# Shared database access
# Connection settings: config.yml (driver) + .Renviron (server, db)
# ================================================================

get_connection <- function() {

  cfg <- config::get("db")

  server <- Sys.getenv("DB_SERVER")
  database <- Sys.getenv("DB_NAME", "IBIS")

  if (server == "") {
    stop("DB_SERVER is not set. Copy .Renviron.example to .Renviron and fill it in.")
  }

  DBI::dbConnect(
    odbc::odbc(),
    Driver = cfg$driver,
    Server = server,
    Database = database,
    Trusted_Connection = cfg$trusted_connection,
    TrustServerCertificate = cfg$trust_server_certificate
  )
}


# Run a query and always close the connection afterwards.
# Use params (with ? placeholders) for any value that comes from a request.

run_query <- function(sql, params = NULL) {

  con <- get_connection()
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  if (is.null(params)) {
    DBI::dbGetQuery(con, sql)
  } else {
    DBI::dbGetQuery(con, sql, params = params)
  }
}
