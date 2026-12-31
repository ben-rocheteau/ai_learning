# `.an_grid`

**Internal helper** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L198))

Draws light grid lines.

## Usage

```r
.an_grid(at_x = NULL, at_y = NULL)
```

## Arguments

| Argument | Description |
|---|---|
| `at_x` | Positions of vertical lines. |
| `at_y` | Positions of horizontal lines. |

## Value

Nothing; draws on the current plot.

## Example

```r
plot(NA, xlim = c(0, 100), ylim = c(0, 100)); .an_grid(seq(0, 100, 25), seq(0, 100, 25))
```

## Related

- **Calls:** none
- **Called by:** [`plot_first_vs_second`](plot_first_vs_second), [`plot_measures`](plot_measures), [`plot_by_stars`](plot_by_stars)
