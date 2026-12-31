# `pilot_spread`

**Main function** · defined in [stratified.R](File-stratified) ([`1_Data_Cleaning/1_Functions/stratified.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/stratified.R#L32))

Spread (standard deviation) of a measure inside each stratum, from a pilot run of step 2. Neyman allocation uses it.

## Usage

```r
pilot_spread(run_id, dataset, strata = "rating", measure = "first")
```

## Arguments

| Argument | Description |
|---|---|
| `run_id` | The pilot's run ID. Every `results_{run_id}_*.arrow` (one per model) is used, or `results_{run_id}.arrow` for a single-model run. |
| `dataset` | The clean dataset the pilot ran on; each row's stratum comes from it. |
| `strata` | Column of that dataset defining the strata. Default `"rating"`. |
| `measure` | `"first"` (default) or `"second"` guess, or `"first_error"` / `"second_error"`, the squared error of the guess as a probability. |

## Value

A data frame with `stratum`, `sd`, `n_pilot` (rows in the pilot) and `models`. `sd` pools the models: the square root of their average variance.

## Example

```r
pilot_spread("test", "amazon_All_Beauty")
#>   stratum    sd n_pilot models
#>         1 11.73     147      6
#>         3 30.49      90      6   ...
```

## Related

- **Calls:** [`results_path`](results_path), [`load_clean_data`](load_clean_data), [`read_arrow`](read_arrow), [`extract_probability`](extract_probability), [`%||%`](null-default-operator), [`.strat_label`](strat_label)
- **Called by:** [`build_stratified_dataset`](build_stratified_dataset)
