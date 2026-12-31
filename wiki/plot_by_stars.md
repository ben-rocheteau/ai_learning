# `plot_by_stars`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L283))

Chart: each model's average first guess for each star rating.

## Usage

```r
plot_by_stars(rows, file)
```

## Arguments

| Argument | Description |
|---|---|
| `rows` | Tidy rows with a `stars` column, as [`analyse_runs`](analyse_runs) adds. |
| `file` | PNG file to write. |

## Value

Nothing; writes the PNG.

## Details

One panel per model, with a dashed line between 2 and 3 stars, where "high" starts, and the number of reviews at each rating. Shows whether a model separates 2- from 3-star reviews, where the high/low line falls.

## Example

```r
plot_by_stars(attr(a, "rows"), "first_guess_by_stars.png")
```

## Related

- **Calls:** [`.an_png`](an_png), [`.an_grid`](an_grid)
- **Called by:** [`analyse_runs`](analyse_runs)
