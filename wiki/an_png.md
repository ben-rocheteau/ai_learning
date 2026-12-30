# `.an_png`

**Internal helper** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L151))

Opens a PNG file with the charts' shared style.

## Usage

```r
.an_png(file, width, height)
```

## Arguments

| Argument | Description |
|---|---|
| `file` | PNG file. |
| `width` | Width in inches. |
| `height` | Height in inches. |

## Value

Nothing; opens the device (200 dpi) and sets colours and margins.

## Example

```r
.an_png("chart.png", 6, 4); plot(1:10); dev.off()
```

## Related

- **Calls:** none
- **Called by:** [`plot_first_vs_second`](plot_first_vs_second), [`plot_measures`](plot_measures), [`plot_by_stars`](plot_by_stars)
