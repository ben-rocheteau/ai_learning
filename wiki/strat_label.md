# `.strat_label`

**Internal helper** · defined in [stratified.R](File-stratified) ([`1_Data_Cleaning/1_Functions/stratified.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/stratified.R#L70))

Stratum labels as text, with numbers written without trailing zeros (`5.0` becomes `"5"`), so ratings match across files.

## Usage

```r
.strat_label(x)
```

## Arguments

| Argument | Description |
|---|---|
| `x` | Values of the strata column. |

## Value

Character vector.

## Related

- **Calls:** none
- **Called by:** [`pilot_spread`](pilot_spread), [`allocate_strata`](allocate_strata), [`build_stratified_dataset`](build_stratified_dataset)
