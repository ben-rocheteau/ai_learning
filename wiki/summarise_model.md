# `summarise_model`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L93))

One row of measures for one model.

## Usage

```r
summarise_model(rows, spend = NA_real_)
```

## Arguments

| Argument | Description |
|---|---|
| `rows` | One model's rows from [`analysis_rows`](analysis_rows). |
| `spend` | Dollars spent on the run, optional; adds cost per 1,000 rows and rows per $10. |

## Value

One-row data frame. If `rows` has a `weight` column (a [stratified dataset](Script-build_stratified_dataset)), the quality measures are weighted so they describe the population; counts, tokens, time and cost are not. Columns:

| Column | Meaning |
|---|---|
| `rows`, `parsed_first`, `parsed_second` | rows, and the share with a number found in each reply |
| `share_high` | share of reviews that were high: the accuracy you'd get by always saying high |
| `mean_first_high`, `mean_first_low` | average first guess for high and for low reviews |
| `auc_first` | how well the first guess ranks high above low reviews ([`auc`](auc)) |
| `accuracy_first` | share of first guesses on the right side of 50 (50 counts half) |
| `brier_first`, `brier_second` | mean squared error of each guess as a probability; 0 is perfect, always answering 50 scores 0.25 |
| `update_told_high`, `update_told_low` | median [`update_weight`](update_weight) when told high and when told low |
| `adopted` | share of second guesses within 5 points of what it was told (100 or 0) |
| `moved_away` | share of second guesses that moved away from what it was told |
| `tokens_in_per_row`, `tokens_out_per_row` | average tokens per row |
| `minutes` | time from the first row's timestamp to the last |
| `spend`, `cost_per_1000_rows`, `rows_per_10_dollars` | when `spend` is given |

## Example

```r
summarise_model(analysis_rows("test_haiku", "haiku"), spend = 0.20)
```

## Related

- **Calls:** [`.wmean`](wmean), [`auc`](auc), [`.wmedian`](wmedian)
- **Called by:** [`analyse_runs`](analyse_runs)
