# `analyse_runs`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L135))

Analyses several runs, prints a summary and saves tables and charts.

## Usage

```r
analyse_runs(
  runs,
  name,
  spend = NULL,
  stars = NULL,
  charts = TRUE,
  verbose = TRUE
)
```

## Arguments

| Argument | Description |
|---|---|
| `runs` | Named character vector, model name to run ID, e.g. `c(haiku = "test_haiku", gpt = "test_gpt")`. |
| `name` | Output folder: `0_Data/4_Analysis/{name}/`. |
| `spend` | Optional named numeric vector of dollars spent per model, e.g. `c(haiku = 0.20)`. |
| `stars` | Optional data frame with `id` and `rating`, usually `load_clean_data(DATASET)`, for the per-star table and chart. If it has a `weight` column (a [stratified dataset](Script-build_stratified_dataset)), the summary is weighted. |
| `charts` | Save the charts. |
| `verbose` | Print the summary. |

## Value

Invisibly, the summary from [`summarise_model`](summarise_model), one row per model, with every tidy row in `attr(, "rows")`.

## Details

Runs without a results file are skipped with a message. Saves `summary.csv`, `by_stars.csv` (the measures for each star rating, when star ratings are available), `rows.csv`, `first_vs_second.png` ([`plot_first_vs_second`](plot_first_vs_second)), `measures.png` ([`plot_measures`](plot_measures)) and, when star ratings are available, `first_guess_by_stars.png` ([`plot_by_stars`](plot_by_stars)).

## Example

```r
a <- analyse_runs(c(haiku = "test_haiku", gpt = "test_gpt"), name = "test",
                  spend = c(haiku = 0.20, gpt = 0.73), stars = load_clean_data("amazon_All_Beauty"))
View(a)
```

## Related

- **Calls:** [`results_path`](results_path), [`analysis_rows`](analysis_rows), [`summarise_model`](summarise_model), [`plot_first_vs_second`](plot_first_vs_second), [`plot_measures`](plot_measures), [`plot_by_stars`](plot_by_stars)
- **Called by:** no other function (you call it directly)
