# `plot_measures`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L201))

Chart: ranking, accuracy and updating for all models side by side.

## Usage

```r
plot_measures(summary, file)
```

## Arguments

| Argument | Description |
|---|---|
| `summary` | Summary from [`analyse_runs`](analyse_runs). |
| `file` | PNG file to write. |

## Value

Nothing; writes the PNG.

## Details

Three panels with the models down the side: `auc_first`, `accuracy_first` (with a dashed line at the share of high reviews, the accuracy of always saying high), and `update_told_high` / `update_told_low`.

## Example

```r
plot_measures(a, "measures.png")
```

## Related

- **Calls:** [`.an_png`](an_png), [`.an_grid`](an_grid)
- **Called by:** [`analyse_runs`](analyse_runs)
