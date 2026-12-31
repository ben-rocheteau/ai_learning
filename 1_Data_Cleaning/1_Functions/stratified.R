# Step 1, alternative: a stratified sample (e.g. by star rating) instead of a simple
# random one, drawn from one or more raw datasets.
#
#   1. read a seeded pool of rows from each raw dataset and clean it
#   2. estimate each stratum's share of the population from the pools
#   3. allocate the sample to the strata: Neyman (default), proportional, equal, or
#      your own counts
#   4. draw a seeded sample in each stratum, rewrite it, save it with a weight column
#
# Neyman allocation gives stratum h a sample proportional to W_h * S_h, where W_h is
# its share of the population and S_h the spread (standard deviation) of a measure
# inside it. The spreads come from a pilot run: the results of step 2 on an earlier
# dataset. Strata where the models' answers vary more get more rows.
#
# The weight of a row is W_h / (n_h / n): how many population rows each sampled row
# stands for (scaled to average 1). Step 3 uses it, so overall figures describe the
# population, not the rebalanced sample.

STRAT_MEASURES <- c(first = "first guess (0-100)",
                    first_error = "squared error of the first guess",
                    second = "second guess (0-100)",
                    second_error = "squared error of the second guess")

# Spread of a measure inside each stratum, from a pilot run.
#   run_id    the pilot's run ID: every results_{run_id}_*.arrow (one per model) is
#             used, or results_{run_id}.arrow for a single-model run
#   dataset   the clean dataset the pilot ran on, for each row's stratum
#   strata    column of that dataset defining the strata (e.g. "rating")
#   measure   one of names(STRAT_MEASURES)
# Returns data.frame(stratum, sd, n_pilot, models): sd pools the models' variances
# (square root of their average variance).
pilot_spread <- function(run_id, dataset, strata = "rating", measure = "first") {
  measure <- match.arg(measure, names(STRAT_MEASURES))
  files <- Sys.glob(file.path(AP_OUTPUT_DIR, paste0("results_", run_id, "_*.arrow")))
  if (!length(files) && file.exists(results_path(run_id))) files <- results_path(run_id)
  if (!length(files)) {
    stop("No pilot results for run '", run_id, "' in ", AP_OUTPUT_DIR,
         ". Set the pilot run ID, or use another allocation (e.g. \"proportional\").", call. = FALSE)
  }
  clean <- load_clean_data(dataset)
  if (!strata %in% names(clean)) stop("The pilot dataset has no column '", strata, "'", call. = FALSE)

  per_model <- lapply(files, function(f) {
    r <- read_arrow(f)
    num <- function(col, reply) {
      x <- if (col %in% names(r)) suppressWarnings(as.numeric(r[[col]])) else rep(NA_real_, nrow(r))
      if (all(is.na(x)) && reply %in% names(r)) x <- vapply(r[[reply]], extract_probability, numeric(1))
      x
    }
    y <- as.numeric(tolower(as.character(r$rating_class %||% NA)) == "high")
    p1 <- num("extracted_1", "response_1"); p2 <- num("extracted_2", "response_2")
    value <- switch(measure, first = p1, second = p2,
                    first_error = (p1 / 100 - y)^2, second_error = (p2 / 100 - y)^2)
    h <- .strat_label(clean[[strata]][match(as.character(r$id), as.character(clean$id))])
    ok <- !is.na(value) & !is.na(h)
    v <- tapply(value[ok], h[ok], stats::var)
    n <- tapply(value[ok], h[ok], length)
    data.frame(stratum = names(v), var = as.numeric(v), n = as.numeric(n[names(v)]), stringsAsFactors = FALSE)
  })
  all <- do.call(rbind, per_model)
  out <- do.call(rbind, lapply(split(all, all$stratum), function(d) {
    data.frame(stratum = d$stratum[1], sd = sqrt(mean(d$var, na.rm = TRUE)), n_pilot = max(d$n),
               models = length(files), stringsAsFactors = FALSE)
  }))
  rownames(out) <- NULL
  out[order(suppressWarnings(as.numeric(out$stratum)), out$stratum), ]
}

# Stratum labels as text: numbers without trailing zeros (5.0 -> "5").
.strat_label <- function(x) {
  num <- suppressWarnings(as.numeric(as.character(x)))
  out <- as.character(x)
  is_num <- !is.na(num)
  out[is_num] <- format(num[is_num], trim = TRUE, drop0trailing = TRUE)
  out
}

# Split n rows between strata.
#   share    named numeric: each stratum's share of the population
#   method   "neyman", "proportional", "equal", or named counts (e.g. c(`1` = 100, ...))
#   sd       named numeric: spread in each stratum, for "neyman"
#   min_n    at least this many per stratum (or all it has, if fewer)
#   max_n    named numeric: rows available in each stratum (default: no limit)
# Returns named integer counts adding up to n. A stratum that reaches its limit keeps
# it, and the others share the rest in the same proportions.
allocate_strata <- function(share, n, method = "neyman", sd = NULL, min_n = 30, max_n = NULL) {
  h <- names(share)
  hi <- if (is.null(max_n)) stats::setNames(rep(Inf, length(h)), h) else max_n[h]
  hi[is.na(hi)] <- 0
  if (is.numeric(method)) {
    if (is.null(names(method))) stop("Give the counts with stratum names, e.g. c(`1` = 100, `2` = 300)", call. = FALSE)
    names(method) <- .strat_label(names(method))
    unknown <- setdiff(names(method), h)
    if (length(unknown)) stop("Unknown strata in the allocation: ", paste(unknown, collapse = ", "),
                              ". Strata: ", paste(h, collapse = ", "), call. = FALSE)
    counts <- stats::setNames(rep(0L, length(h)), h)
    counts[names(method)] <- as.integer(round(method))
    over <- counts > hi
    if (any(over)) stop("Not enough rows for: ", paste(sprintf("%s (%d asked, %d available)",
         h[over], counts[over], as.integer(hi[over])), collapse = ", "), call. = FALSE)
    return(counts)
  }
  method <- match.arg(method, c("neyman", "proportional", "equal"))
  b <- switch(method,
    proportional = share,
    equal = stats::setNames(rep(1, length(h)), h),
    neyman = {
      if (is.null(sd)) stop("Neyman allocation needs the spread in each stratum (sd)", call. = FALSE)
      s <- sd[h]
      if (anyNA(s)) stop("The pilot has no rows for strata: ", paste(h[is.na(s)], collapse = ", "),
                         ". Use another allocation, or a pilot that covers them.", call. = FALSE)
      share * s
    })
  if (sum(hi) < n) stop(sprintf("Only %d rows available, fewer than the %d asked. Raise the pool size.",
                                as.integer(sum(hi)), as.integer(n)), call. = FALSE)
  lo <- pmin(min_n, hi)
  if (sum(lo) > n) stop("min_n is too large for n: ", length(h), " strata x ", min_n, " > ", n, call. = FALSE)
  fill <- function(c) pmin(hi, pmax(lo, c * b))
  top <- n / max(min(b[b > 0]), 1e-12) * 10
  c <- if (sum(fill(top)) <= n) top else stats::uniroot(function(c) sum(fill(c)) - n, c(0, top), tol = 1e-9)$root
  x <- fill(c)
  # Round, keeping the total: largest remainders first, within the limits.
  counts <- floor(x)
  for (i in order(x - counts, decreasing = TRUE)) {
    if (sum(counts) >= n) break
    if (counts[i] < hi[i]) counts[i] <- counts[i] + 1
  }
  stats::setNames(as.integer(counts), h)
}

# Build a stratified clean dataset and save it as 0_Data/1_Clean_Data/{name}.arrow.
#   name        name of the new dataset (use it as DATASET in steps 2 and 3); must not
#               be the name of a raw dataset
#   sources     one or more raw datasets, e.g. c("amazon_All_Beauty", "amazon_Software")
#   provider, instructions, batch_size   the rewrite, as in build_dataset()
#   n           rows in the sample
#   allocation  "neyman" (default), "proportional", "equal", or named counts per stratum
#   pilot       list(run_id, dataset): the pilot run for Neyman's spreads
#   measure     what Neyman uses from the pilot: names(STRAT_MEASURES); default "first"
#   strata      column defining the strata, after cleaning (default "rating")
#   by_source   TRUE: separate strata for each source ("amazon_Software | 3")
#   pool        rows read from each raw dataset to draw from
#   min_n       at least this many rows per stratum
#   seed        for the pools and the sample
# Columns added: source, stratum, weight. Ids become "{source}:{row in the raw file}".
build_stratified_dataset <- function(name, sources, provider = NULL, instructions = NULL, batch_size = 20,
                                     n = 1000, allocation = "neyman", pilot = NULL, measure = "first",
                                     strata = "rating", by_source = FALSE, pool = 20000, min_n = 30,
                                     seed = 42, verbose = TRUE) {
  check_packages(c("curl", "jsonlite", "arrow"))
  say <- function(...) if (verbose) message(...)
  if (!is.null(tryCatch(dataset_spec(name), error = function(e) NULL))) {
    stop("'", name, "' is the name of a raw dataset; choose another name for the stratified one.", call. = FALSE)
  }
  if (!length(sources)) stop("Give at least one source dataset", call. = FALSE)
  log_file <- file.path(DATA_DIR, "3_Logs", paste0("log_build_", name, ".txt"))

  # 1. Pools
  pools <- lapply(sources, function(src) {
    spec <- dataset_spec(src)
    if (!file.exists(raw_path(src))) {
      say("== Downloading ", src, " ==")
      ok <- switch(spec$kind, amazon = download_amazon(spec$category, parts = "reviews"), imdb = download_imdb())
      if (!isTRUE(ok)) stop("Download of ", src, " failed; see the messages above.", call. = FALSE)
    }
    say("== Reading a pool of up to ", pool, " rows from ", src, " ==")
    raw <- load_raw_dataset(src, n = pool, seed = seed)
    clean <- clean_reviews(raw, spec$columns, spec$high_rating)
    if (!strata %in% names(clean)) stop(src, " has no column '", strata, "' after cleaning", call. = FALSE)
    clean$id <- paste0(src, ":", clean$id)
    clean$source <- src
    # Each pool row stands for this many rows of the source (raw rows / rows read).
    clean$.represents <- attr(raw, "total_rows") / nrow(raw)
    say(sprintf("  %d of %d raw rows read, %d after cleaning", nrow(raw), attr(raw, "total_rows"), nrow(clean)))
    clean
  })
  all <- Reduce(.ap_bind, pools)
  value <- .strat_label(all[[strata]])
  all$stratum <- if (by_source) paste(all$source, value, sep = " | ") else value
  all <- all[!is.na(value), , drop = FALSE]

  # 2. Population shares and rows available per stratum
  pop <- tapply(all$.represents, all$stratum, sum)
  ord <- names(pop)[order(suppressWarnings(as.numeric(names(pop))), names(pop))]
  pop <- pop[ord]
  share <- pop / sum(pop)
  available <- table(factor(all$stratum, ord))
  available <- stats::setNames(as.numeric(available), ord)

  # 3. Allocation
  sd <- NULL
  if (identical(allocation, "neyman")) {
    if (is.null(pilot$run_id) || is.null(pilot$dataset)) {
      stop("Neyman allocation needs a pilot: list(run_id = ..., dataset = ...)", call. = FALSE)
    }
    spread <- pilot_spread(pilot$run_id, pilot$dataset, strata, measure)
    s <- stats::setNames(spread$sd, spread$stratum)
    sd <- if (by_source) stats::setNames(s[sub("^.* \\| ", "", ord)], ord) else s
  }
  counts <- allocate_strata(share, n, allocation, sd, min_n, available)

  # 4. Sample and weights
  set.seed(seed)
  pick <- unlist(lapply(ord, function(h) {
    rows <- which(all$stratum == h)
    if (counts[[h]] == 0) integer() else rows[sample.int(length(rows), counts[[h]])]
  }))
  clean <- all[sort(pick), , drop = FALSE]
  clean$weight <- as.numeric((share / (counts / sum(counts)))[clean$stratum])
  clean$.represents <- NULL
  rownames(clean) <- NULL

  plan <- data.frame(stratum = ord, population_share = round(as.numeric(share), 4),
                     sd = if (is.null(sd)) NA_real_ else round(as.numeric(sd[ord]), 3),
                     available = as.integer(available), n = as.integer(counts),
                     weight = round(as.numeric(share / (counts / sum(counts))), 3),
                     stringsAsFactors = FALSE)
  plan$weight[plan$n == 0] <- NA
  method_text <- if (is.numeric(allocation)) "your counts" else allocation
  if (identical(allocation, "neyman")) {
    method_text <- sprintf("neyman on the %s, pilot run '%s' on %s", STRAT_MEASURES[[measure]],
                           pilot$run_id, pilot$dataset)
  }
  if (verbose) {
    message("\n== Allocation (", method_text, ") ==")
    print(plan, row.names = FALSE)
  }
  settings <- list(name = name, sources = sources, n = n, allocation = method_text, strata = strata,
                   by_source = by_source, pool = pool, min_n = min_n, seed = seed)
  .ap_log(log_file, "== Build ", name, " (stratified) ==\n",
          paste(.ap_format_settings(settings), collapse = "\n"), "\n",
          paste(utils::capture.output(print(plan, row.names = FALSE)), collapse = "\n"))

  # 5. Rewrite and save
  .rewrite_and_save(clean, name, provider, instructions, batch_size, log_file,
                    meta = c(settings, list(allocation_table = plan)), verbose = verbose)
}
