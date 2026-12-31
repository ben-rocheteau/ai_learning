# Step 1: build a clean dataset.
#   raw file -> seeded sample -> keep/rename columns -> tidy the reviews
#   -> LLM rewrite of each review into "transformed_review" -> 0_Data/1_Clean_Data/{dataset}.arrow
#
# The rewrite uses the LLM code in 2_AIPrompter/1_Functions (loaded by build_dataset.R).
# To keep it cheap, several reviews go in each request and the model answers in JSON.

# Keep and rename the columns listed in config/datasets.R; tidy the review text;
# drop empty reviews, missing ratings and duplicate reviews. With `high_rating`
# (a function of the rating), adds rating_class: "high" or "low".
clean_reviews <- function(raw, columns, high_rating = NULL) {
  missing <- setdiff(columns, names(raw))
  if (length(missing)) {
    stop("Columns not in the raw data: ", paste(missing, collapse = ", "),
         ". Available: ", paste(names(raw), collapse = ", "), call. = FALSE)
  }
  df <- raw[, c("id", unname(columns)), drop = FALSE]
  names(df) <- c("id", names(columns))
  for (col in names(df)) if (is.list(df[[col]])) df[[col]] <- NULL   # nested fields can't be kept

  review <- as.character(df$review)
  review <- gsub("<[^>]+>", " ", review)                             # HTML tags, e.g. <br />
  review <- gsub("&quot;", "\"", gsub("&#39;", "'", gsub("&amp;", "&", review)))
  df$review <- trimws(gsub("\\s+", " ", review))

  keep <- !is.na(df$review) & nzchar(df$review) & !duplicated(df$review)
  if ("rating" %in% names(df)) keep <- keep & !is.na(df$rating)
  df <- df[keep, , drop = FALSE]
  add_rating_class(df, high_rating)
}

# Add rating_class ("high" / "low") from the rating column, using the dataset's
# high_rating rule from config/datasets.R. Unchanged if either is missing.
add_rating_class <- function(df, high_rating) {
  if (is.null(high_rating) || !"rating" %in% names(df)) return(df)
  high <- high_rating(df$rating)
  df$rating_class <- ifelse(is.na(high), NA_character_, ifelse(high, "high", "low"))
  df
}

# ---------------------------------------------------------------------------
# Rewriting
# ---------------------------------------------------------------------------

REWRITE_FORMAT <- paste(
  "You will receive a JSON object with a list of items, each with an id and a text.",
  "Rewrite every text following the instructions.",
  'Reply only with JSON of the form {"rewrites": [{"id": "...", "rewrite": "..."}]},',
  "with exactly one entry per id, using the same ids."
)

# Rewrite one batch of rows. Returns a data frame (id, transformed_review, rewrite_error,
# tokens_in, tokens_out). Batches whose reply is incomplete or not valid JSON are split
# in two and retried, down to single rows.
.rewrite_batch <- function(ids, texts, provider, instructions, verbose) {
  payload <- jsonlite::toJSON(list(items = data.frame(id = ids, text = texts)), auto_unbox = TRUE)
  system <- paste(instructions, REWRITE_FORMAT, sep = "\n\n")
  r <- tryCatch(llm_chat(provider, list(list(role = "user", content = paste("Rewrite these:", payload))),
                         system = system, max_continuations = 0, verbose = verbose, json = TRUE),
                error = function(e) e)
  if (inherits(r, "llm_fatal")) stop(r)                 # out of quota, bad key...: stop the run

  problem <- NULL
  if (inherits(r, "error")) {
    problem <- conditionMessage(r)
  } else {
    json <- sub("^[^{]*", "", sub("[^}]*$", "", r$text))   # strip any text around the JSON
    parsed <- tryCatch(jsonlite::fromJSON(json, simplifyVector = FALSE)$rewrites, error = function(e) NULL)
    got <- if (is.null(parsed)) character() else
      stats::setNames(vapply(parsed, function(x) as.character(x$rewrite %||% NA), ""),
                      vapply(parsed, function(x) as.character(x$id %||% NA), ""))
    if (r$finish == "length") problem <- "reply cut off by max_tokens"
    else if (is.null(parsed)) problem <- "reply was not the expected JSON"
    else if (!all(ids %in% names(got)) || any(is.na(got[ids]) | !nzchar(got[ids]))) problem <- "some ids missing from the reply"
  }

  if (is.null(problem)) {
    share <- nchar(texts) / sum(nchar(texts))           # split token counts by text length
    return(data.frame(id = ids, transformed_review = unname(got[ids]), rewrite_error = NA_character_,
                      tokens_in = r$tokens_in * share, tokens_out = r$tokens_out * share))
  }
  if (length(ids) > 1) {
    if (verbose) message("    ", problem, "; splitting ", length(ids), " rows in two")
    half <- seq_len(length(ids) %/% 2)
    return(rbind(.rewrite_batch(ids[half], texts[half], provider, instructions, verbose),
                 .rewrite_batch(ids[-half], texts[-half], provider, instructions, verbose)))
  }
  data.frame(id = ids, transformed_review = NA_character_, rewrite_error = problem,
             tokens_in = 0, tokens_out = 0)
}

# Rewrite data$review into data$transformed_review, batch_size rows per request.
# Progress is saved to `progress_file` after each request, so if the run stops
# (quota, Ctrl+C) the next run skips rows already rewritten with the same settings.
rewrite_reviews <- function(data, provider, instructions, batch_size = 20,
                            progress_file = NULL, verbose = TRUE) {
  settings_key <- paste(provider$name, provider$model, provider$seed %||% "", provider$temperature %||% "",
                        instructions, sep = "|")
  done <- NULL
  if (!is.null(progress_file) && file.exists(progress_file)) {
    done <- read_arrow(progress_file)
    done <- done[done$settings_key == settings_key & done$id %in% data$id & is.na(done$rewrite_error), ]
  }
  todo <- data[!data$id %in% done$id, , drop = FALSE]
  batches <- split(seq_len(nrow(todo)), ceiling(seq_len(nrow(todo)) / batch_size))
  if (verbose) message(sprintf("Rewriting reviews with %s (%s): %d to do, %d already done, %d requests of up to %d",
                               provider$name, provider$model, nrow(todo), NROW(done), length(batches), batch_size))

  results <- done
  save_progress <- function() if (!is.null(progress_file) && !is.null(results)) write_arrow(results, progress_file)
  on.exit(save_progress(), add = TRUE)
  stopped <- NULL
  for (b in seq_along(batches)) {
    rows <- todo[batches[[b]], , drop = FALSE]
    out <- tryCatch(.rewrite_batch(rows$id, rows$review, provider, instructions, verbose),
                    llm_fatal = function(e) e)
    if (inherits(out, "llm_fatal")) {
      stopped <- conditionMessage(out)
      break
    }
    out$settings_key <- settings_key
    results <- rbind(results, out)
    save_progress()
    if (verbose) message(sprintf("  [%d/%d] %d rewritten, %d failed", b, length(batches),
                                 sum(is.na(out$rewrite_error)), sum(!is.na(out$rewrite_error))))
  }

  m <- match(data$id, results$id)
  data$transformed_review <- results$transformed_review[m]
  attr(data, "rewrite") <- list(
    stopped = stopped,
    failed = sum(!is.na(results$rewrite_error[m])),
    missing = sum(is.na(m)),
    tokens_in = round(sum(results$tokens_in[m], na.rm = TRUE)),
    tokens_out = round(sum(results$tokens_out[m], na.rm = TRUE))
  )
  data
}

# ---------------------------------------------------------------------------
# Whole step
# ---------------------------------------------------------------------------

# Download (if needed), sample, clean, rewrite and save one dataset.
#   dataset       "imdb" or "amazon_<Category>"
#   provider      llm_provider() used to rewrite; NULL = skip the rewrite
#   instructions  what the model should do to each review
#   n_rows        sample size; NULL = the dataset's n_rows in config/datasets.R
# Returns the clean data frame (also saved to 0_Data/1_Clean_Data/{dataset}.arrow).
build_dataset <- function(dataset, provider = NULL, instructions = NULL, batch_size = 20,
                          n_rows = NULL, verbose = TRUE) {
  check_packages(c("curl", "jsonlite", "arrow"))
  spec <- dataset_spec(dataset)
  if (!is.null(n_rows)) spec$n_rows <- n_rows
  say <- function(...) if (verbose) message(...)
  log_file <- file.path(DATA_DIR, "3_Logs", paste0("log_build_", dataset, ".txt"))

  # 1. Raw data
  if (!file.exists(raw_path(dataset))) {
    say("== Downloading raw data ==")
    ok <- switch(spec$kind,
                 amazon = download_amazon(spec$category, parts = "reviews"),
                 imdb = download_imdb())
    if (!isTRUE(ok)) stop("Download failed; see the messages above.", call. = FALSE)
  }

  # 2. Sample and clean. Oversample a little, since cleaning drops some rows.
  say("== Sampling and cleaning ", dataset, " ==")
  n <- spec$n_rows
  raw <- load_raw_dataset(dataset, n = if (is.null(n)) NULL else ceiling(n * 1.2) + 20, seed = spec$seed)
  clean <- clean_reviews(raw, spec$columns, spec$high_rating)
  if (!is.null(n) && nrow(clean) > n) {
    set.seed(spec$seed)
    clean <- clean[sort(sample.int(nrow(clean), n)), , drop = FALSE]
  }
  rownames(clean) <- NULL
  say(sprintf("  %d rows sampled, %d after cleaning", nrow(raw), nrow(clean)))

  # 3. Rewrite, 4. Save
  if (!is.null(provider)) {
    .ap_log(log_file, "== Build ", dataset, " ==\n",
            paste(.ap_format_settings(list(n_rows = n, seed = spec$seed, columns = names(spec$columns))),
                  collapse = "\n"))
  }
  .rewrite_and_save(clean, dataset, provider, instructions, batch_size, log_file,
                    meta = list(dataset = dataset, n_rows = n, seed = spec$seed), verbose = verbose)
}

# Rewrite the reviews with an LLM (if provider is given) and save the clean dataset
# as 0_Data/1_Clean_Data/{name}.arrow, with `meta` stored in the file. Shared by
# build_dataset() and build_stratified_dataset(). If the rewrite stops (quota, Ctrl+C),
# progress is kept and nothing is saved yet: running again continues it.
.rewrite_and_save <- function(clean, name, provider, instructions, batch_size, log_file, meta = list(),
                              verbose = TRUE) {
  say <- function(...) if (verbose) message(...)
  info <- NULL
  if (!is.null(provider)) {
    if (is.null(instructions)) stop("Give rewrite instructions", call. = FALSE)
    progress <- file.path(CLEAN_DIR, paste0(name, "_rewrite_progress.arrow"))
    .ap_log(log_file, paste(.ap_format_settings(list(
      provider = provider$name, model = provider$model, temperature = provider$temperature,
      llm_seed = provider$seed, batch_size = batch_size, instructions = instructions)), collapse = "\n"))
    clean <- rewrite_reviews(clean, provider, instructions, batch_size, progress, verbose)
    info <- attr(clean, "rewrite")
    summary <- sprintf("Rewrite: %d of %d rows done, %d failed. Tokens: %s in / %s out.",
                       sum(!is.na(clean$transformed_review)), nrow(clean), info$failed,
                       info$tokens_in, info$tokens_out)
    say(summary)
    .ap_log(log_file, summary, if (!is.null(info$stopped)) paste("\nSTOPPED:", info$stopped))
    if (!is.null(info$stopped)) {
      message("\nSTOPPED: ", info$stopped, "\nProgress is saved; run the script again to continue.")
      return(invisible(clean))
    }
    if (info$failed == 0 && info$missing == 0) unlink(progress)
    else message(info$failed + info$missing, " rows were not rewritten (left empty); ",
                 "run the script again to retry them.")
  }

  out <- clean_path(name)
  attr(clean, "rewrite") <- NULL
  write_arrow(clean, out, c(meta, list(rewrite_model = provider$model, instructions = instructions,
                                       created = format(Sys.time()))))
  say("Saved ", nrow(clean), " rows to ", out)
  invisible(clean)
}
