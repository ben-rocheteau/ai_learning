# `analyze_results.R`

Source: [`3_Analysis/analyze_results.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/analyze_results.R)

**Step 3.** Analyses the results of every model in `MODELS`: how good the first guess is, and how far
the second guess moves toward what "our model" said (the true `rating_class`). Prints a summary and
saves tables and charts.

## How to run

1. Run [run_prompter.R](Script-run_prompter) first. Models whose results don't exist yet are skipped.
2. Open `3_Analysis/analyze_results.R` and click **Source** in RStudio. Don't edit the script.

From a terminal, optionally with another settings file:

```bash
Rscript 3_Analysis/analyze_results.R
```

```bash
Rscript 3_Analysis/analyze_results.R config/settings_haiku.R
```

To look at the measures afterwards: `View(analysis)`; every row: `View(attr(analysis, "rows"))`.

## Settings used (in `config/settings.R`)

| Setting | Use |
|---|---|
| `RUN_ID` and `MODELS` | which results to read: `results_{RUN_ID}_{name}.arrow` for each name in `MODELS` |
| `DATASET` | star ratings for the chart by stars, from the clean dataset |
| `SPEND` | optional: dollars spent per model, e.g. `c(sonnet = 3.22, gpt = 0.73)`, to add cost per 1,000 rows and rows per $10 |

## Files produced, in `0_Data/4_Analysis/{RUN_ID}/`

| File | Contents |
|---|---|
| `summary.csv` | one row of measures per model (see [`summarise_model`](summarise_model) for every column) |
| `rows.csv` | every row: `model`, `id`, `rating_class`, `high`, `first`, `second`, `update`, tokens, time, stars |
| `first_vs_second.png` | first guess (x) against second guess (y), one panel per model, coloured by what the model was told |
| `measures.png` | ranking (AUC), accuracy and updating of all models side by side |
| `first_guess_by_stars.png` | average first guess for each star rating, one panel per model (datasets with star ratings) |

## The measures

Probabilities are 0-100; "high" means more than 2.5 stars.

| Measure | Meaning |
|---|---|
| `auc_first` | how well the first guess ranks high reviews above low ones: 0.5 is chance, 1 is perfect ([`auc`](auc)) |
| `accuracy_first` | share of first guesses on the right side of 50. Compare with `share_high`: always saying "high" gets that accuracy |
| `brier_first`, `brier_second` | mean squared error of each guess as a probability: 0 is perfect, always answering 50 scores 0.25 |
| `update_told_high`, `update_told_low` | median share of the gap to what it was told that the second guess closed ([`update_weight`](update_weight)): 0 = ignored it, 1 = adopted it, below 0 = moved away |
| `adopted` | share of second guesses within 5 points of what it was told (100 or 0) |
| `moved_away` | share of second guesses that moved away from what it was told |

Because "our model" always gives the right answer here, the second guess's accuracy mostly measures
how much a model defers. Comparing `update_told_high` with `update_told_low` shows whether a model
accepts good news more readily than bad.

## Using the functions directly

```r
a <- analyse_runs(c(haiku = "test_haiku", gpt = "test_gpt"), name = "haiku_vs_gpt",
                  spend = c(haiku = 0.20, gpt = 0.73), stars = load_clean_data("amazon_All_Beauty"))
```

See [`analyse_runs`](analyse_runs), [`analysis_rows`](analysis_rows) and [`summarise_model`](summarise_model).
