# Step 3: analysis of the prompter's results.
# Reads each model's results (0_Data/2_Outputs/results_{run_id}.arrow), measures how
# good the first probability is and how far the second one moves toward what the
# model was told, and saves a summary table and charts in 0_Data/4_Analysis/{RUN_ID}/.
#
# Measures, per model (probabilities are 0-100; "high" = more than 2.5 stars):
#   auc_first       chance that a random high review gets a higher first guess than a
#                   random low one (0.5 = no better than chance, 1 = perfect ranking)
#   accuracy_first  share of first guesses on the right side of 50 (a guess of 50 counts half)
#   brier_first / brier_second   mean squared error of the guess as a probability
#                   (0 = perfect; always answering 50 scores 0.25)
#   update_told_high / update_told_low   median share of the distance to what "our
#                   model" said that the second guess covers: 0 = didn't move,
#                   1 = adopted it fully, below 0 = moved away
#   adopted         share of second guesses within 5 points of what it was told (100 or 0)
#   moved_away      share of second guesses that moved away from what it was told

AN_DIR <- file.path(AP_DATA_DIR, "4_Analysis")

# The categorical colours for "told high" and "told low" (validated colour-blind-safe pair).
AN_COLORS <- c(high = "#257de0", low = "#f47230")
AN_INK <- "#191919"
AN_INK_2 <- "#666666"
AN_GRID <- "#e6e6e6"

# Area under the ROC curve: chance that a random positive scores above a random
# negative, ties counting half. NA if either group is empty. With weights, each
# pair counts by the product of its weights.
auc <- function(score, positive, weight = NULL) {
  if (is.null(weight)) weight <- rep(1, length(score))
  ok <- !is.na(score) & !is.na(positive) & !is.na(weight)
  score <- score[ok]; positive <- as.logical(positive[ok]); weight <- weight[ok]
  w_pos <- sum(weight[positive]); w_neg <- sum(weight[!positive])
  if (w_pos == 0 || w_neg == 0) return(NA_real_)
  # For each positive: weight of negatives scored lower, plus half those tied.
  neg_s <- score[!positive]; neg_w <- weight[!positive]
  o <- order(neg_s); neg_s <- neg_s[o]; cum <- c(0, cumsum(neg_w[o]))
  p_s <- score[positive]
  below <- cum[findInterval(p_s, neg_s, left.open = TRUE) + 1]
  upto <- cum[findInterval(p_s, neg_s) + 1]
  sum(weight[positive] * (below + (upto - below) / 2)) / (w_pos * w_neg)
}

# Weighted mean and median, ignoring NAs.
.wmean <- function(x, w) { ok <- !is.na(x) & !is.na(w); if (!any(ok)) NA_real_ else sum(x[ok] * w[ok]) / sum(w[ok]) }
.wmedian <- function(x, w) {
  ok <- !is.na(x) & !is.na(w)
  if (!any(ok)) return(NA_real_)
  x <- x[ok]; w <- w[ok]; o <- order(x); x <- x[o]; cw <- cumsum(w[o]) / sum(w)
  i <- which(cw >= 0.5)[1]
  if (isTRUE(all.equal(cw[i], 0.5)) && i < length(x)) (x[i] + x[i + 1]) / 2 else x[i]
}

# Share of the distance from the first guess to what the model was told (100 for
# high, 0 for low) that the second guess covers. NA where the first guess already
# equals what it was told, or a guess is missing.
update_weight <- function(first, second, told_high) {
  target <- ifelse(told_high, 100, 0)
  w <- (second - first) / (target - first)
  w[!is.finite(w)] <- NA
  w
}

# One model's results, tidied: id, review, rating_class, high (TRUE/FALSE), first,
# second, update, plus tokens and timestamps. Extracts the probabilities from the
# replies when the results file has none (runs without EXTRACT).
analysis_rows <- function(run_id, model = run_id) {
  r <- read_results(run_id)
  if (!"rating_class" %in% names(r)) {
    stop("results_", run_id, " has no rating_class column, so the right answers are unknown. ",
         "Its prompts didn't use [rating_class].", call. = FALSE)
  }
  num <- function(col, reply) {
    x <- if (col %in% names(r)) suppressWarnings(as.numeric(r[[col]])) else rep(NA_real_, nrow(r))
    if (all(is.na(x)) && reply %in% names(r)) x <- vapply(r[[reply]], extract_probability, numeric(1))
    x
  }
  high <- tolower(as.character(r$rating_class)) == "high"
  out <- data.frame(model = model, run_id = run_id, id = as.character(r$id),
                    rating_class = r$rating_class, high = high,
                    first = num("extracted_1", "response_1"), second = num("extracted_2", "response_2"),
                    status = r$status %||% NA_character_,
                    tokens_in = r$tokens_in %||% NA_real_, tokens_out = r$tokens_out %||% NA_real_,
                    timestamp = r$timestamp %||% NA_character_, stringsAsFactors = FALSE)
  out$update <- update_weight(out$first, out$second, out$high)
  out
}

# Summary measures for one model's tidy rows (from analysis_rows), one row.
# spend: dollars spent on this model's run, optional.
# With a weight column (stratified datasets), the quality measures are weighted so
# they describe the population; counts, tokens and cost are not.
summarise_model <- function(rows, spend = NA_real_) {
  y <- rows$high
  p1 <- rows$first; p2 <- rows$second
  w <- if ("weight" %in% names(rows)) rows$weight else rep(1, nrow(rows))
  w[is.na(w)] <- 1
  wm <- function(x) .wmean(as.numeric(x), w)
  brier <- function(p) wm((p / 100 - y)^2)
  right_side <- ifelse(p1 == 50, 0.5, as.numeric((p1 > 50) == y))
  target <- ifelse(y, 100, 0)
  moved <- !is.na(p1) & !is.na(p2) & p1 != target
  ts <- suppressWarnings(as.POSIXct(rows$timestamp))
  minutes <- if (sum(!is.na(ts)) > 1) as.numeric(difftime(max(ts, na.rm = TRUE), min(ts, na.rm = TRUE), units = "mins")) else NA
  n <- nrow(rows)
  data.frame(
    model = rows$model[1], run_id = rows$run_id[1], rows = n,
    parsed_first = mean(!is.na(p1)), parsed_second = mean(!is.na(p2)),
    share_high = wm(y),
    mean_first_high = .wmean(p1[y], w[y]), mean_first_low = .wmean(p1[!y], w[!y]),
    auc_first = auc(p1, y, w), accuracy_first = wm(right_side),
    brier_first = brier(p1), brier_second = brier(p2),
    update_told_high = .wmedian(rows$update[y], w[y]),
    update_told_low = .wmedian(rows$update[!y], w[!y]),
    adopted = wm(abs(p2 - target) <= 5),
    moved_away = if (any(moved)) .wmean(as.numeric((p2 - p1) * (target - p1) < 0)[moved], w[moved]) else NA_real_,
    tokens_in_per_row = mean(rows$tokens_in, na.rm = TRUE),
    tokens_out_per_row = mean(rows$tokens_out, na.rm = TRUE),
    minutes = minutes,
    spend = spend, cost_per_1000_rows = spend / n * 1000, rows_per_10_dollars = 10 / spend * n,
    stringsAsFactors = FALSE)
}

# Analyse several runs and save the results.
#   runs   named character vector: model name -> run_id, e.g. c(haiku = "test_haiku")
#   name   folder for the outputs: 0_Data/4_Analysis/{name}/
#   spend  optional named numeric: dollars spent per model, e.g. c(haiku = 0.20)
#   stars  optional data frame with id and rating (e.g. load_clean_data(DATASET)),
#          for the chart of first guesses by star rating and the per-star summary.
#          If it has a weight column (a stratified dataset), the summary measures
#          are weighted, so they describe the population, not the rebalanced sample.
# Saves summary.csv, by_stars.csv (one row per model and star rating), rows.csv and
# the charts; returns the summary (invisibly with the tidy rows in attr(, "rows")).
# Runs without a results file are skipped.
analyse_runs <- function(runs, name, spend = NULL, stars = NULL, charts = TRUE, verbose = TRUE) {
  if (is.null(names(runs))) names(runs) <- runs
  found <- file.exists(vapply(runs, results_path, ""))
  if (any(!found)) message("No results yet for: ", paste(runs[!found], collapse = ", "), " (skipped)")
  runs <- runs[found]
  if (!length(runs)) stop("None of these runs has results to analyse.", call. = FALSE)

  rows <- do.call(rbind, lapply(names(runs), function(m) analysis_rows(runs[[m]], m)))
  rows$model <- factor(rows$model, levels = names(runs))
  if (!is.null(stars) && all(c("id", "rating") %in% names(stars))) {
    rows$stars <- suppressWarnings(as.numeric(stars$rating[match(rows$id, as.character(stars$id))]))
  }
  if (!is.null(stars) && all(c("id", "weight") %in% names(stars))) {
    rows$weight <- as.numeric(stars$weight[match(rows$id, as.character(stars$id))])
  }
  summary <- do.call(rbind, lapply(names(runs), function(m) {
    summarise_model(rows[rows$model == m, ], spend = if (m %in% names(spend)) spend[[m]] else NA_real_)
  }))

  out_dir <- file.path(AN_DIR, name)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(summary, file.path(out_dir, "summary.csv"), row.names = FALSE)
  if ("stars" %in% names(rows) && any(!is.na(rows$stars))) {
    by_stars <- do.call(rbind, lapply(names(runs), function(m) {
      d <- rows[rows$model == m & !is.na(rows$stars), ]
      do.call(rbind, lapply(split(d, d$stars), function(g) {
        g$weight <- NULL                                    # one star: weights are all equal
        cbind(stars = g$stars[1], summarise_model(g)[, c("model", "rows", "share_high", "accuracy_first",
              "brier_first", "brier_second", "update_told_high", "update_told_low", "adopted", "moved_away")])
      }))
    }))
    utils::write.csv(by_stars[, c(2, 1, 3:ncol(by_stars))], file.path(out_dir, "by_stars.csv"), row.names = FALSE)
  }
  utils::write.csv(rows, file.path(out_dir, "rows.csv"), row.names = FALSE)
  if (charts) {
    plot_first_vs_second(rows, file.path(out_dir, "first_vs_second.png"))
    plot_measures(summary, file.path(out_dir, "measures.png"))
    if ("stars" %in% names(rows) && any(!is.na(rows$stars))) {
      plot_by_stars(rows, file.path(out_dir, "first_guess_by_stars.png"))
    }
  }
  if (verbose) {
    show <- summary[, c("model", "rows", "auc_first", "accuracy_first", "brier_first", "brier_second",
                        "update_told_high", "update_told_low", "adopted", "moved_away")]
    show[-(1:2)] <- lapply(show[-(1:2)], round, 2)
    weighted <- "weight" %in% names(rows) && any(!is.na(rows$weight))
    message(sprintf("\n%d rows; %.0f%% of reviews were high (more than 2.5 stars)%s.",
                    nrow(rows), 100 * summary$share_high[1],
                    if (weighted) ", weighted to the population. Measures are weighted" else ""))
    print(show, row.names = FALSE)
    message("\nSaved to ", normalizePath(out_dir, winslash = "/"))
  }
  invisible(structure(summary, rows = rows))
}

# ---- Charts (base R graphics, PNG) ------------------------------------------

.an_png <- function(file, width, height) {
  grDevices::png(file, width = width, height = height, units = "in", res = 200, type = "cairo")
  graphics::par(family = "sans", col.axis = AN_INK_2, col.lab = AN_INK, col.main = AN_INK,
                fg = AN_INK_2, las = 1, mgp = c(2.2, 0.6, 0), tcl = -0.25)
}

.an_grid <- function(at_x = NULL, at_y = NULL) {
  if (length(at_x)) graphics::abline(v = at_x, col = AN_GRID, lwd = 1)
  if (length(at_y)) graphics::abline(h = at_y, col = AN_GRID, lwd = 1)
}

# Panels per model: first guess (x) against second guess (y), coloured by what
# "our model" said. Points above the diagonal moved up.
plot_first_vs_second <- function(rows, file) {
  models <- levels(factor(rows$model))
  n <- length(models); nc <- min(3, n); nr <- ceiling(n / nc)
  .an_png(file, width = 3.2 * nc, height = 3.2 * nr + 0.9)
  on.exit(grDevices::dev.off())
  graphics::layout(rbind(matrix(seq_len(nr * nc), nr, nc, byrow = TRUE), nr * nc + 1),
                   heights = c(rep(1, nr), 0.22))
  graphics::par(mar = c(3.4, 3.4, 2, 0.8), oma = c(0, 0, 1.6, 0))
  set.seed(1)
  for (m in models) {
    d <- rows[rows$model == m & !is.na(rows$first) & !is.na(rows$second), ]
    graphics::plot(NA, xlim = c(0, 100), ylim = c(0, 100), xlab = "First guess",
                   ylab = "Second guess", axes = FALSE, main = "")
    .an_grid(seq(0, 100, 25), seq(0, 100, 25))
    graphics::abline(0, 1, col = AN_INK_2, lty = 2)
    graphics::axis(1, at = seq(0, 100, 25), lwd = 0, lwd.ticks = 0)
    graphics::axis(2, at = seq(0, 100, 25), lwd = 0, lwd.ticks = 0)
    graphics::title(main = m, adj = 0, font.main = 2, cex.main = 1.1)
    if (nrow(d)) {
      jit <- function(x) pmin(100, pmax(0, x + stats::runif(length(x), -1.2, 1.2)))
      col <- ifelse(d$high, AN_COLORS[["high"]], AN_COLORS[["low"]])
      graphics::points(jit(d$first), jit(d$second), pch = 21, cex = 0.8, lwd = 0.6,
                       bg = grDevices::adjustcolor(col, 0.55), col = "white")
    }
  }
  for (k in seq_len(nr * nc - n)) graphics::plot.new()
  graphics::par(mar = c(0, 0, 0, 0))
  graphics::plot.new()
  graphics::legend("center", horiz = TRUE, bty = "n", pch = 21, pt.cex = 1.4, col = "white",
                   pt.bg = AN_COLORS, text.col = AN_INK,
                   legend = c("Told the rating was high", "Told the rating was low"))
  graphics::mtext("How each model changed its guess after hearing what \"our model\" thinks",
                  outer = TRUE, adj = 0.01, font = 2, col = AN_INK, line = 0.2)
}

# Three panels with the models down the side: how well the first guess ranks
# reviews, its accuracy, and how far the second guess moved toward what it was told.
plot_measures <- function(summary, file) {
  n <- nrow(summary)
  .an_png(file, width = 11, height = 1.5 + 0.45 * n)
  on.exit(grDevices::dev.off())
  graphics::par(mfrow = c(1, 3), mar = c(3.4, 1, 2.6, 1.2), oma = c(0, 6, 0.6, 0))
  y <- rev(seq_len(n))
  panel <- function(xlim, title, label_axis = FALSE, ref = NULL, at = NULL) {
    graphics::plot(NA, xlim = xlim, ylim = c(0.5, n + 0.9), axes = FALSE, xlab = "", ylab = "")
    .an_grid(at, NULL)
    if (!is.null(ref)) graphics::abline(v = ref, col = AN_INK_2, lty = 2)
    graphics::axis(1, at = at, lwd = 0, lwd.ticks = 0)
    if (label_axis) graphics::axis(2, at = y, labels = summary$model, lwd = 0, col.axis = AN_INK, outer = FALSE)
    graphics::title(main = title, adj = 0, font.main = 2, cex.main = 1, line = 1)
  }
  dot <- function(x, col) graphics::points(x, y, pch = 21, cex = 1.7, bg = col, col = "white", lwd = 1.2)
  label <- function(x, fmt = "%.2f") graphics::text(x, y, sprintf(fmt, x), pos = 3, offset = 0.55,
                                                     cex = 0.8, col = AN_INK)

  lo <- min(0.5, floor(min(summary$auc_first, na.rm = TRUE) * 10) / 10 - 0.1, na.rm = TRUE)
  panel(c(lo, 1.03), "First guess: ranking (AUC)", label_axis = TRUE, ref = 0.5, at = seq(lo, 1, 0.1))
  dot(summary$auc_first, AN_COLORS[["high"]]); label(summary$auc_first)
  graphics::mtext("0.5 = chance, 1 = perfect", side = 1, line = 2.2, cex = 0.7, col = AN_INK_2, adj = 0)

  panel(c(-0.03, 1.03), "First guess: right side of 50", ref = mean(summary$share_high), at = seq(0, 1, 0.25))
  dot(summary$accuracy_first, AN_COLORS[["high"]]); label(summary$accuracy_first)
  graphics::mtext("dashed: share of reviews that were high", side = 1, line = 2.2, cex = 0.7,
                  col = AN_INK_2, adj = 0)

  rng <- range(c(0, 1, summary$update_told_high, summary$update_told_low), na.rm = TRUE)
  at <- seq(floor(rng[1] * 4) / 4, ceiling(rng[2] * 4) / 4, 0.25)
  panel(range(at) + c(-0.04, 0.04), "Second guess: moved toward \"our model\"", ref = c(0, 1), at = at)
  graphics::points(summary$update_told_high, y + 0.14, pch = 21, cex = 1.7, bg = AN_COLORS[["high"]], col = "white", lwd = 1.2)
  graphics::points(summary$update_told_low, y - 0.14, pch = 24, cex = 1.5, bg = AN_COLORS[["low"]], col = "white", lwd = 1.2)
  graphics::mtext("median share of the gap closed: 0 = ignored, 1 = adopted", side = 1, line = 2.2,
                  cex = 0.7, col = AN_INK_2, adj = 0)
  graphics::legend("top", horiz = TRUE, bty = "n", pch = c(21, 24), pt.bg = AN_COLORS, col = "white",
                   pt.cex = 1.3, cex = 0.8, text.col = AN_INK, legend = c("told high", "told low"))
}

# Panels per model: the average first guess for each star rating, with the line
# between 2 and 3 stars where "high" starts.
plot_by_stars <- function(rows, file) {
  models <- levels(factor(rows$model))
  n <- length(models); nc <- min(3, n); nr <- ceiling(n / nc)
  .an_png(file, width = 3.2 * nc, height = 2.6 * nr + 0.5)
  on.exit(grDevices::dev.off())
  graphics::par(mfrow = c(nr, nc), mar = c(3.4, 3.4, 2, 0.8), oma = c(0, 0, 1.6, 0))
  for (m in models) {
    d <- rows[rows$model == m & !is.na(rows$first) & !is.na(rows$stars), ]
    graphics::plot(NA, xlim = c(0.7, 5.3), ylim = c(0, 100), axes = FALSE,
                   xlab = "Stars given", ylab = "Average first guess")
    .an_grid(NULL, seq(0, 100, 25))
    graphics::abline(v = 2.5, col = AN_INK_2, lty = 2)
    graphics::axis(1, at = 1:5, lwd = 0, lwd.ticks = 0)
    graphics::axis(2, at = seq(0, 100, 25), lwd = 0, lwd.ticks = 0)
    graphics::title(main = m, adj = 0, font.main = 2, cex.main = 1.1)
    if (nrow(d)) {
      avg <- tapply(d$first, d$stars, mean)
      cnt <- tapply(d$first, d$stars, length)
      x <- as.numeric(names(avg))
      graphics::lines(x, avg, col = AN_COLORS[["high"]], lwd = 2)
      graphics::points(x, avg, pch = 21, cex = 1.3, bg = AN_COLORS[["high"]], col = "white", lwd = 1.2)
      graphics::text(x, 4, paste0("n=", cnt), cex = 0.65, col = AN_INK_2)
    }
  }
  for (k in seq_len(nr * nc - n)) graphics::plot.new()
  graphics::mtext("Average first guess by star rating (dashed: where \"high\" starts)",
                  outer = TRUE, adj = 0.01, font = 2, col = AN_INK, line = 0.2)
}
