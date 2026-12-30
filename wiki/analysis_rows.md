# `analysis_rows`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L50))

Reads one run's results and tidies them for analysis.

## Usage

```r
analysis_rows(run_id, model = run_id)
```

## Arguments

| Argument | Description |
|---|---|
| `run_id` | The run, e.g. `"test_haiku"`. |
| `model` | Name to put in the `model` column; defaults to `run_id`. |

## Value

Data frame: `model`, `run_id`, `id`, `rating_class`, `high` (`TRUE`/`FALSE`), `first`, `second`, `status`, `tokens_in`, `tokens_out`, `timestamp` and `update` (from [`update_weight`](update_weight)).

## Details

Uses `extracted_1` and `extracted_2`; for runs made without `EXTRACT`, it pulls the numbers out of the replies with [`extract_probability`](extract_probability). Stops if the results have no `rating_class` column, since the right answers are then unknown.

## Example

```r
rows <- analysis_rows("test_haiku", "haiku")
table(rows$high, rows$first > 50)
```

## Related

- **Calls:** [`read_results`](read_results), [`extract_probability`](extract_probability), [`%||%`](null-default-operator), [`update_weight`](update_weight)
- **Called by:** [`analyse_runs`](analyse_runs)
