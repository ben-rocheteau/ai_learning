# `plot_first_vs_second`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L164))

Chart: each model's first guess against its second, coloured by what it was told.

## Usage

```r
plot_first_vs_second(rows, file)
```

## Arguments

| Argument | Description |
|---|---|
| `rows` | Tidy rows from [`analysis_rows`](analysis_rows), for one or more models. |
| `file` | PNG file to write. |

## Value

Nothing; writes the PNG.

## Details

One panel per model. Points on the dashed diagonal didn't move; blue points (told high) above it and orange points (told low) below it moved toward what they were told. Points are jittered slightly so identical answers don't hide each other.

## Example

```r
plot_first_vs_second(attr(a, "rows"), "first_vs_second.png")
```

## Related

- **Calls:** [`.an_png`](an_png), [`.an_grid`](an_grid)
- **Called by:** [`analyse_runs`](analyse_runs)
