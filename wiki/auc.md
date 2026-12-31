# `auc`

**Main function** · defined in [analysis.R](File-analysis) ([`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R#L29))

Area under the ROC curve: how well a score ranks positives above negatives.

## Usage

```r
auc(score, positive, weight = NULL)
```

## Arguments

| Argument | Description |
|---|---|
| `score` | Numeric scores, e.g. the first guesses. |
| `positive` | `TRUE`/`FALSE` for each score: the right answer. |
| `weight` | Optional weight per row (stratified datasets): each positive/negative pair counts by the product of their weights. |

## Value

The chance that a random positive scores higher than a random negative, ties counting half: 0.5 is chance, 1 is a perfect ranking. `NA` if either group is empty. Rows with a missing score are left out.

## Example

```r
auc(c(90, 80, 30, 60), c(TRUE, TRUE, FALSE, FALSE))
#> 1
```

## Related

- **Calls:** none
- **Called by:** [`summarise_model`](summarise_model)
