# `allocate_strata`

**Main function** · defined in [stratified.R](File-stratified) ([`1_Data_Cleaning/1_Functions/stratified.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/stratified.R#L86))

Splits a sample of `n` rows between strata.

## Usage

```r
allocate_strata(
  share,
  n,
  method = "neyman",
  sd = NULL,
  min_n = 30,
  max_n = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `share` | Named numeric: each stratum's share of the population. |
| `n` | Total rows. |
| `method` | `"neyman"` (rows proportional to share × sd), `"proportional"`, `"equal"`, or named counts such as ``c(`2` = 400, `3` = 600)``. |
| `sd` | Named numeric: the spread in each stratum, for `"neyman"` (from [`pilot_spread`](pilot_spread)). |
| `min_n` | At least this many rows per stratum, or all it has if fewer. Default 30. |
| `max_n` | Named numeric: rows available in each stratum. A stratum that reaches it keeps it, and the others share the rest in the same proportions. |

## Value

Named integer counts that add up to `n` (except for your own counts, which are used as given). Stops if there aren't enough rows.

## Example

```r
allocate_strata(c(`1` = .147, `2` = .05, `3` = .09, `4` = .115, `5` = .598), 1000, "neyman",
                sd = c(`1` = 11.7, `2` = 19.5, `3` = 30.5, `4` = 19.1, `5` = 11.2))
#>   1   2   3   4   5
#> 120  68 192 153 467
```

## Related

- **Calls:** [`.strat_label`](strat_label)
- **Called by:** [`build_stratified_dataset`](build_stratified_dataset)
