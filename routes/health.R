# ================================================================
# Health check - mounted at the API root
# ================================================================

#* Check API status
#* @get /health
#* @serializer unboxedJSON
function() {
  list(
    status = "success",
    message = "IBIS R API is running",
    time = format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z")
  )
}
