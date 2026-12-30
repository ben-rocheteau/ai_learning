# `.wmedian`

**Internal helper** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L46))

Weighted median, ignoring NAs.

## Usage

```r
.wmedian(x, w)
```

## Arguments

| Argument | Description |
|---|---|
| `x` | Values. |
| `w` | Weights. |

## Value

A number, or NA.

## Related

- **Calls:** none
- **Called by:** [`summarise_model`](summarise_model)
