# `update_weight`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L57))

How much of the way toward what it was told the second guess moved.

## Usage

```r
update_weight(first, second, told_high)
```

## Arguments

| Argument | Description |
|---|---|
| `first` | First guesses, 0-100. |
| `second` | Second guesses, 0-100. |
| `told_high` | `TRUE` where "our model" said high (target 100), `FALSE` where it said low (target 0). |

## Value

`(second - first) / (target - first)`: 0 = didn't move, 1 = moved all the way, 0.5 = halfway, below 0 = moved away. `NA` where the first guess already equals the target or a guess is missing.

## Example

```r
update_weight(first = c(60, 60, 30), second = c(80, 100, 40), told_high = c(TRUE, TRUE, FALSE))
#> 0.5000000 1.0000000 -0.3333333
```

## Related

- **Calls:** none
- **Called by:** [`analysis_rows`](analysis_rows)
