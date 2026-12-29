# Results and logs.
#
#   0_Data/2_Outputs/results_{run_id}.arrow   one row per observation (zstd-compressed)
#   0_Data/3_Logs/log_{run_id}.txt            settings, priming reply, events of each session
#
# The .arrow file is rewritten after every row (to a temporary file, then renamed),
# so an interruption never leaves a half-written file. The run's settings and the
# model's reply to the priming message are stored inside it as metadata, which is
# how a run is resumed.

results_path <- function(run_id) file.path(AP_OUTPUT_DIR, paste0("results_", run_id, ".arrow"))
log_path <- function(run_id) file.path(AP_LOG_DIR, paste0("log_", run_id, ".txt"))

# Arrow renamed write_feather/read_feather to write_ipc_file/read_ipc_file (v13+).
.ap_ipc_write <- function(x, path, ...) {
  if (exists("write_ipc_file", envir = asNamespace("arrow"))) arrow::write_ipc_file(x, path, ...)
  else arrow::write_feather(x, path, ...)
}
.ap_ipc_read <- function(path, ...) {
  if (exists("read_ipc_file", envir = asNamespace("arrow"))) arrow::read_ipc_file(path, ...)
  else arrow::read_feather(path, ...)
}

# Read an .arrow file into a data frame.
read_arrow <- function(path) as.data.frame(.ap_ipc_read(path))

# Write a data frame to .arrow with optional metadata (a list, stored as JSON).
write_arrow <- function(df, path, metadata = NULL) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  tab <- arrow::arrow_table(df)
  if (!is.null(metadata)) {
    tab$metadata$ai_learning <- as.character(jsonlite::toJSON(metadata, auto_unbox = TRUE, null = "null"))
  }
  tmp <- paste0(path, ".tmp")
  .ap_ipc_write(tab, tmp, compression = "zstd")
  if (!file.rename(tmp, path)) {          # some systems won't rename over a file
    unlink(path)
    file.rename(tmp, path)
  }
  invisible(path)
}

# Metadata stored by write_arrow(), or NULL.
read_arrow_metadata <- function(path) {
  json <- .ap_ipc_read(path, as_data_frame = FALSE)$metadata$ai_learning
  if (is.null(json)) NULL else jsonlite::fromJSON(json, simplifyVector = TRUE)
}

# Results of a run, by run_id or file path.
read_results <- function(run_id_or_path) {
  path <- if (file.exists(run_id_or_path)) run_id_or_path else results_path(run_id_or_path)
  if (!file.exists(path)) stop("No results at ", path, call. = FALSE)
  read_arrow(path)
}

# Save results in another format, chosen by the file extension:
#   .csv      spreadsheet-friendly
#   .rds      R's own format (exact types)
#   .txt/.md  readable transcript, one block per row
#   .arrow / .feather / .parquet
write_results <- function(results, file) {
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  ext <- tolower(tools::file_ext(file))
  switch(ext,
    csv = utils::write.csv(results, file, row.names = FALSE, na = "", fileEncoding = "UTF-8"),
    rds = saveRDS(results, file),
    txt = , md = writeLines(.ap_transcript(results), file, useBytes = TRUE),
    arrow = , feather = .ap_ipc_write(results, file, compression = "zstd"),
    parquet = arrow::write_parquet(results, file),
    stop("Unsupported extension '.", ext, "'. Use csv, rds, txt, md, arrow, feather or parquet.", call. = FALSE)
  )
  invisible(file)
}

.ap_transcript <- function(results) {
  fixed <- c("id", "response_1", "response_2", "extracted_1", "extracted_2", "finish_1", "finish_2", "status", "error",
             "tokens_in", "tokens_out", "model", "timestamp")
  inputs <- setdiff(names(results), fixed)
  unlist(lapply(seq_len(nrow(results)), function(i) {
    r <- lapply(results[i, ], function(x) if (is.na(x)) "" else as.character(x))
    c(sprintf("==== id %s  [%s]  %s ====", r$id, r$status, r$model),
      unlist(lapply(inputs, function(col) c("", paste0("-- ", col, " --"), r[[col]]))),
      "", paste0("-- response 1 --", if (nzchar(r$extracted_1 %||% "")) paste0(" (extracted: ", r$extracted_1, ")")),
      r$response_1,
      "", paste0("-- response 2 --", if (nzchar(r$extracted_2 %||% "")) paste0(" (extracted: ", r$extracted_2, ")")),
      r$response_2,
      if (nzchar(r$error)) c("", paste("-- error --", r$error)), "", "")
  }))
}

# ---- Log -------------------------------------------------------------------

# Append lines to a log file, each prefixed with the time.
.ap_log <- function(path, ...) {
  if (is.null(path)) return(invisible())
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  lines <- unlist(strsplit(paste0(...), "\n", fixed = TRUE))
  cat(paste0("[", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "] ", lines, "\n"), file = path,
      append = TRUE, sep = "")
}

# Settings as readable "name: value" lines (multi-line values are indented).
.ap_format_settings <- function(settings) {
  unlist(lapply(names(settings), function(k) {
    v <- settings[[k]]
    v <- if (is.null(v)) "(none)" else paste(v, collapse = ", ")
    if (grepl("\n", v)) c(paste0(k, ":"), paste0("    ", strsplit(v, "\n", fixed = TRUE)[[1]]))
    else paste0(k, ": ", v)
  }))
}
