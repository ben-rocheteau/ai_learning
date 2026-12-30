# The prompting workflow (Step 2):
#   send the priming (setup) message, then for each row:
#     prompt 1 (e.g. with [review])  -> response 1
#     prompt 2 (e.g. with [rating])  -> response 2
#
# Two modes:
#   "single"  every row is its own conversation: priming -> prompt 1 -> prompt 2,
#             no history between rows.
#   "batch"   one conversation: priming, then prompt 1 -> prompt 2 for every row,
#             with the history of earlier rows. When it gets longer than the model
#             allows, the oldest rows are dropped from it.
#
# Results are saved after every row; rerunning with the same run_id resumes.

# Bundle the three prompts. Write [column_name] where a value from the row should go,
# e.g. "The review is [review]". Brackets that don't name a column are left as written.
prompter_prompts <- function(priming = NULL, prompt_1, prompt_2) {
  structure(list(priming = priming, prompt_1 = prompt_1, prompt_2 = prompt_2),
            class = "prompter_prompts")
}

# Column names used as [placeholders] in a prompt.
.ap_placeholders <- function(prompt) {
  if (is.null(prompt)) return(character())
  m <- regmatches(prompt, gregexpr("\\[[A-Za-z0-9_.]+\\]", prompt))[[1]]
  unique(gsub("^\\[|\\]$", "", m))
}

# Replace [column] with that column's value from `row` (a named list of strings).
.ap_fill <- function(prompt, row) {
  for (col in intersect(.ap_placeholders(prompt), names(row))) {
    prompt <- gsub(paste0("[", col, "]"), row[[col]], prompt, fixed = TRUE)
  }
  prompt
}

.ap_msg <- function(role, content) list(role = role, content = content)

# The first number from 0 to 100 in each text, e.g. "70", "70%" or "Probability: 72.5".
# NA when there is none. Use it as run_prompter(extract = extract_probability).
extract_probability <- function(text) {
  vapply(as.character(text), function(t) {
    if (is.na(t)) return(NA_real_)
    nums <- suppressWarnings(as.numeric(regmatches(t, gregexpr("[0-9]+(\\.[0-9]+)?", t))[[1]]))
    nums <- nums[!is.na(nums) & nums >= 0 & nums <= 100]
    if (length(nums)) nums[[1]] else NA_real_
  }, numeric(1), USE.NAMES = FALSE)
}

# rbind() that tolerates different columns (e.g. results saved by an older version).
.ap_bind <- function(a, b) {
  for (col in setdiff(names(b), names(a))) a[[col]] <- rep(NA, nrow(a))
  for (col in setdiff(names(a), names(b))) b[[col]] <- rep(NA, nrow(b))
  rbind(a, b[, names(a), drop = FALSE])
}

# Run the workflow over a data frame.
#
#   data         data frame, e.g. load_clean_data("amazon_All_Beauty"). Any columns:
#                the prompts pick what they need with [column] placeholders.
#   prompts      from prompter_prompts()
#   provider     from llm_provider(); set seed / temperature there
#   run_id       names the output files: results_{run_id}.arrow and log_{run_id}.txt.
#                Rerun with the same run_id to resume. NULL = nothing saved.
#   mode         "single" or "batch" (see top of file)
#   id_col       column identifying rows; NULL or missing = row numbers
#   dataset      dataset name, recorded in the log
#   resume       FALSE = start over (existing files for this run_id are renamed, not deleted)
#   max_continuations  times to ask the model to continue a reply cut off by max_tokens
#   max_consecutive_failures  stop after this many rows in a row fail
#   delay        seconds to wait between requests (helps with low rate limits)
#   extract      optional function applied to each response, e.g. extract_probability;
#                its results go in the extracted_1 and extracted_2 columns
#
# Returns the results data frame (all rows of the run so far).
run_prompter <- function(data, prompts, provider, run_id = NULL,
                         mode = c("single", "batch"), id_col = "id", dataset = NULL,
                         resume = TRUE, max_continuations = 1, max_consecutive_failures = 3,
                         max_retries = AP_MAX_RETRIES, delay = 0, extract = NULL, verbose = TRUE) {
  mode <- match.arg(mode)
  stopifnot(inherits(prompts, "prompter_prompts"), inherits(provider, "llm_provider"))
  for (p in AP_REQUIRED_PACKAGES) {
    if (!requireNamespace(p, quietly = TRUE)) stop('Install the ', p, ' package: install.packages("', p, '")', call. = FALSE)
  }
  say <- function(...) if (verbose) message(...)
  save <- !is.null(run_id)
  if (save && !grepl("^[A-Za-z0-9_.-]+$", run_id)) {
    stop("run_id may only contain letters, digits, '_', '-' and '.'", call. = FALSE)
  }

  # ---- Inputs ----
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!nrow(data)) stop("data has no rows", call. = FALSE)
  used <- unique(c(.ap_placeholders(prompts$priming), .ap_placeholders(prompts$prompt_1),
                   .ap_placeholders(prompts$prompt_2)))
  unknown <- setdiff(used, names(data))
  if (length(unknown)) {
    warning("Not columns of data, left as written in the prompts: ",
            paste0("[", unknown, "]", collapse = ", "), call. = FALSE)
  }
  used <- intersect(used, names(data))
  if (!length(intersect(used, c(.ap_placeholders(prompts$prompt_1), .ap_placeholders(prompts$prompt_2))))) {
    warning("prompt_1 and prompt_2 use no [column] placeholders: every row gets the same prompts.",
            call. = FALSE)
  }
  ids <- if (!is.null(id_col) && id_col %in% names(data)) as.character(data[[id_col]]) else as.character(seq_len(nrow(data)))
  if (anyDuplicated(ids)) stop("The values of id_col must be unique", call. = FALSE)
  values <- lapply(stats::setNames(used, used), function(col) {
    v <- as.character(data[[col]])
    ifelse(is.na(v), "", v)
  })

  settings <- list(
    run_id = run_id, dataset = dataset, mode = mode, provider = provider$name,
    model = provider$model, max_tokens = provider$max_tokens, temperature = provider$temperature,
    seed = provider$seed, effort = provider$effort,
    seed_note = if (!is.null(provider$seed) && !provider$seed_supported) "not supported by this API",
    priming = prompts$priming, prompt_1 = prompts$prompt_1, prompt_2 = prompts$prompt_2,
    columns_used = used, rows_in_data = nrow(data)
  )
  # Settings that must match to resume a run.
  key_settings <- c("dataset", "mode", "provider", "model", "max_tokens", "temperature", "seed",
                    "effort", "priming", "prompt_1", "prompt_2")

  # ---- Files and resume ----
  out_file <- if (save) results_path(run_id)
  log_file <- if (save) log_path(run_id)
  previous <- NULL
  meta <- NULL
  if (save && file.exists(out_file)) {
    if (!resume) {
      stamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
      file.rename(out_file, sub("\\.arrow$", paste0("_old_", stamp, ".arrow"), out_file))
      if (file.exists(log_file)) file.rename(log_file, sub("\\.txt$", paste0("_old_", stamp, ".txt"), log_file))
      say("Earlier results for run '", run_id, "' renamed with _old_", stamp)
    } else {
      meta <- read_arrow_metadata(out_file)
      changed <- Filter(function(k) !identical(as.character(unlist(meta$settings[[k]])),
                                               as.character(unlist(settings[[k]]))), key_settings)
      if (length(changed)) {
        stop("Run '", run_id, "' already exists with different settings (", paste(changed, collapse = ", "),
             "). Use a new run_id, or resume = FALSE to start this one over.", call. = FALSE)
      }
      previous <- read_results(out_file)
    }
  }
  done <- if (is.null(previous)) character() else previous$id[previous$status %in% c("ok", "truncated")]
  todo <- which(!ids %in% done)

  say(sprintf("%s (%s), %s mode | %d rows: %d to do, %d already done%s", provider$name, provider$model,
              mode, nrow(data), length(todo), length(done),
              if (save) paste0("\nResults: ", out_file, "\nLog:     ", log_file) else ""))
  .ap_log(log_file, if (length(done)) "== Resuming run ==" else "== New run ==", "\n",
          paste(.ap_format_settings(settings), collapse = "\n"), "\n",
          sprintf("R %s | rows to do: %d, already done: %d", getRversion(), length(todo), length(done)))
  if (!length(todo)) return(invisible(previous))

  # ---- Priming ----
  system <- NULL
  base <- list()
  priming_reply <- meta$priming_reply
  if (!is.null(prompts$priming) && nzchar(prompts$priming)) {
    if (is.null(priming_reply)) {
      say("Sending priming message...")
      r <- tryCatch(llm_chat(provider, list(.ap_msg("user", prompts$priming)), NULL, max_retries,
                             max_continuations, verbose), error = function(e) e)
      if (inherits(r, "error")) {
        message("Priming failed, nothing was run: ", conditionMessage(r))
        .ap_log(log_file, "Priming failed: ", conditionMessage(r))
        return(invisible(structure(previous %||% data.frame(), stopped = conditionMessage(r))))
      }
      priming_reply <- r$text
      .ap_log(log_file, "Priming reply (", r$tokens_in, " in / ", r$tokens_out, " out tokens):\n", priming_reply)
    }
    base <- list(.ap_msg("user", prompts$priming), .ap_msg("assistant", priming_reply))
  }

  # ---- Batch mode: rebuild the shared history from rows already done ----
  history <- list()
  exchange <- function(i, r1, r2) {
    row <- lapply(values, `[`, i)
    list(.ap_msg("user", .ap_fill(prompts$prompt_1, row)), .ap_msg("assistant", r1),
         .ap_msg("user", .ap_fill(prompts$prompt_2, row)), .ap_msg("assistant", r2))
  }
  if (mode == "batch" && length(done)) {
    for (i in which(ids %in% done)) {
      p <- previous[previous$id == ids[i], ]
      history <- c(history, exchange(i, p$response_1, p$response_2))
    }
  }

  ask_model <- function(msgs) {
    repeat {
      r <- tryCatch(llm_chat(provider, c(base, history, msgs), system, max_retries,
                             max_continuations, verbose), llm_context = function(e) e)
      if (!inherits(r, "llm_context")) return(r)
      if (mode == "batch" && length(history) >= 4) {
        history <<- history[-(1:4)]
        say("    Conversation too long for the model; dropped the oldest row from it.")
      } else {
        stop(r)
      }
    }
  }

  # ---- Saving ----
  results <- previous
  save_now <- function() {
    if (save && !is.null(results)) {
      write_arrow(results, out_file, list(settings = settings, priming_reply = priming_reply))
    }
  }
  on.exit(save_now(), add = TRUE)   # also saves if interrupted (Esc / Ctrl+C)

  # ---- Rows ----
  failures <- 0
  stopped <- NULL
  t_start <- Sys.time()
  n_new <- c(ok = 0, truncated = 0, error = 0)
  tokens <- c(0, 0)

  for (k in seq_along(todo)) {
    i <- todo[k]
    row_values <- lapply(values, `[`, i)
    row <- c(list(id = ids[i]), row_values,
             list(response_1 = NA_character_, response_2 = NA_character_,
                  extracted_1 = NA, extracted_2 = NA,
                  finish_1 = NA_character_, finish_2 = NA_character_,
                  status = "error", error = NA_character_, tokens_in = 0, tokens_out = 0,
                  model = provider$model, timestamp = format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
    t0 <- Sys.time()

    outcome <- tryCatch({
      msg1 <- .ap_msg("user", .ap_fill(prompts$prompt_1, row_values))
      r1 <- ask_model(list(msg1))
      row$response_1 <- r1$text
      row$finish_1 <- r1$finish
      if (delay > 0) Sys.sleep(delay)

      msg2 <- .ap_msg("user", .ap_fill(prompts$prompt_2, row_values))
      r2 <- ask_model(list(msg1, .ap_msg("assistant", r1$text), msg2))
      row$response_2 <- r2$text
      row$finish_2 <- r2$finish
      row$tokens_in <- r1$tokens_in + r2$tokens_in
      row$tokens_out <- r1$tokens_out + r2$tokens_out
      row$status <- if (r1$truncated || r2$truncated) "truncated" else "ok"
      if (!is.null(extract)) {
        row$extracted_1 <- extract(r1$text)
        row$extracted_2 <- extract(r2$text)
      }
      if (mode == "batch") history <- c(history, exchange(i, r1$text, r2$text))
      "ok"
    },
    llm_fatal = function(e) e,
    error = function(e) {
      row$error <<- conditionMessage(e)
      "failed"
    })

    if (inherits(outcome, "llm_fatal")) {
      stopped <- outcome
      break
    }

    new_row <- as.data.frame(row, stringsAsFactors = FALSE)
    results <- if (is.null(results)) new_row else .ap_bind(results[results$id != ids[i], , drop = FALSE], new_row)
    save_now()
    n_new[row$status] <- n_new[row$status] + 1
    tokens <- tokens + c(row$tokens_in, row$tokens_out)
    if (!is.na(row$error)) .ap_log(log_file, "Row ", ids[i], " failed: ", row$error)
    failures <- if (identical(outcome, "failed")) failures + 1 else 0
    progress <- sprintf("[%d/%d] id %s: %s (%s in / %s out tokens, %.1f s)", k, length(todo), ids[i],
                        row$status, row$tokens_in, row$tokens_out,
                        as.numeric(difftime(Sys.time(), t0, units = "secs")))
    say(progress, if (is.na(row$error)) "" else paste0("\n    ", row$error))
    .ap_log(log_file, progress)   # so progress can be followed in the log, e.g. in parallel runs

    if (failures >= max_consecutive_failures) {
      stopped <- simpleCondition(sprintf("%d rows failed in a row; the last error was: %s",
                                         failures, row$error))
      break
    }
    if (delay > 0 && k < length(todo)) Sys.sleep(delay)
  }

  # ---- Summary ----
  summary <- sprintf("Done %d of %d rows in %.0f s: %d ok, %d truncated, %d errors. Tokens: %s in / %s out.",
                     sum(n_new), length(todo), as.numeric(difftime(Sys.time(), t_start, units = "secs")),
                     n_new[["ok"]], n_new[["truncated"]], n_new[["error"]], tokens[1], tokens[2])
  say("\n", summary)
  .ap_log(log_file, summary)
  if (!is.null(stopped)) {
    message("\nSTOPPED: ", conditionMessage(stopped))
    if (identical(stopped$type, "quota")) message("You may be out of credits or over your usage limit.")
    if (save) message("Results so far are saved. Run the same call again (same run_id) to continue.")
    .ap_log(log_file, "STOPPED: ", conditionMessage(stopped))
  }
  invisible(structure(results %||% data.frame(),
                      stopped = if (!is.null(stopped)) conditionMessage(stopped)))
}

# Run the workflow for one observation: a named list (or one-row data frame) with the
# columns your prompts use, e.g. list(review = "Great value.", rating = 5).
# Nothing is saved unless you give a run_id. Returns a one-row data frame.
prompt_one <- function(row, prompts, provider, run_id = NULL, ...) {
  run_prompter(as.data.frame(row, stringsAsFactors = FALSE), prompts, provider, run_id = run_id, ...)
}

# ---------------------------------------------------------------------------
# Several models
# ---------------------------------------------------------------------------

# Run the same rows and prompts on several models, one run each, named
# {run_id}_{model name} (e.g. pilot_haiku).
#   providers named list of llm_provider(), e.g. list(haiku = llm_provider("claude", ...)).
#             A single provider also works.
#   parallel  FALSE: one model after another. TRUE: all at the same time, one R
#             process each. Progress then goes to each run's log file (and, in a
#             terminal, to the screen).
#   ...       passed to run_prompter(), e.g. mode, dataset, delay, extract.
# A model that stops (out of credits, bad key) doesn't stop the others.
# Returns, invisibly, a named list of results data frames, with a summary table in
# attr(, "summary"), which is also printed.
run_models <- function(data, prompts, providers, run_id, parallel = FALSE, verbose = TRUE, ...) {
  # (Not called "models": R would match a `mode =` argument to it.)
  models <- providers
  if (inherits(models, "llm_provider")) models <- stats::setNames(list(models), models$name)
  if (!is.list(models) || !length(models)) stop("models must be a named list of llm_provider()", call. = FALSE)
  nm <- names(models)
  if (is.null(nm) || any(!nzchar(nm)) || anyDuplicated(nm)) {
    stop("Give every model a different name, e.g. MODELS <- list(haiku = llm_provider(...), gpt = ...)",
         call. = FALSE)
  }
  bad <- nm[!grepl("^[A-Za-z0-9_.-]+$", nm)]
  if (length(bad)) stop("Model names may only contain letters, digits, '_', '-' and '.': ",
                        paste(bad, collapse = ", "), call. = FALSE)
  not_provider <- nm[!vapply(models, inherits, logical(1), "llm_provider")]
  if (length(not_provider)) stop("Not made with llm_provider(): ", paste(not_provider, collapse = ", "),
                                 call. = FALSE)

  jobs <- lapply(nm, function(n) list(name = n, data = data, prompts = prompts, provider = models[[n]],
                                      run_id = paste0(run_id, "_", n), args = list(...)))
  parallel <- isTRUE(parallel) && length(jobs) > 1
  if (parallel) {
    message(sprintf("Running %d models at the same time: %s\nProgress is written to each log: %s",
                    length(jobs), paste(nm, collapse = ", "),
                    file.path(AP_LOG_DIR, paste0("log_", run_id, "_<model>.txt"))))
    cl <- parallel::makeCluster(length(jobs), outfile = "")
    on.exit(parallel::stopCluster(cl), add = TRUE)
    parallel::clusterCall(cl, function(root, data_dir) {
      if (nzchar(data_dir)) Sys.setenv(AI_LEARNING_DATA_DIR = data_dir)
      for (sub in c("1_Data_Cleaning", "2_AIPrompter")) {
        for (f in list.files(file.path(root, sub, "1_Functions"), "\\.R$", full.names = TRUE)) source(f)
      }
      NULL
    }, AP_REPO_ROOT, Sys.getenv("AI_LEARNING_DATA_DIR"))
    results <- parallel::parLapply(cl, jobs, .ap_run_job, verbose = verbose)
  } else {
    results <- lapply(jobs, function(j) {
      if (verbose && length(jobs) > 1) message("\n===== ", j$name, " (", j$provider$name, ", ",
                                               j$provider$model, ") =====")
      .ap_run_job(j, verbose = verbose)
    })
  }
  names(results) <- nm

  summary <- do.call(rbind, lapply(nm, function(n) {
    r <- results[[n]]
    st <- if ("status" %in% names(r)) r$status else character()
    num <- function(col) if (col %in% names(r)) sum(r[[col]], na.rm = TRUE) else 0
    data.frame(model = n, run_id = paste0(run_id, "_", n), ok = sum(st == "ok"),
               truncated = sum(st == "truncated"), error = sum(st == "error"),
               tokens_in = num("tokens_in"), tokens_out = num("tokens_out"),
               stopped = attr(r, "stopped") %||% "", stringsAsFactors = FALSE)
  }))
  if (verbose) {
    message("\n===== Summary =====")
    print(summary[, names(summary) != "stopped"], row.names = FALSE)
    for (k in which(nzchar(summary$stopped))) message("\n", summary$model[k], " stopped: ", summary$stopped[k])
  }
  invisible(structure(results, summary = summary))
}

# One model's run for run_models(); an unexpected error is returned, not raised,
# so the other models carry on.
.ap_run_job <- function(job, verbose = TRUE) {
  tryCatch(do.call(run_prompter, c(list(job$data, job$prompts, job$provider, run_id = job$run_id,
                                        verbose = verbose), job$args)),
           error = function(e) structure(data.frame(), stopped = conditionMessage(e)))
}
