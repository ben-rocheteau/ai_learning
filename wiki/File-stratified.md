# `stratified.R`

Source: [`1_Data_Cleaning/1_Functions/stratified.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/stratified.R)

Step 1, stratified alternative: pilot spreads, Neyman and other allocations, and the stratified build.

## Functions

| Function | Description |
|---|---|
| [`pilot_spread`](pilot_spread) | Spread (standard deviation) of a measure inside each stratum, from a pilot run of step 2. Neyman allocation uses it. |
| [`.strat_label`](strat_label) *(internal)* | Stratum labels as text, with numbers written without trailing zeros (`5.0` becomes `"5"`), so ratings match across files. |
| [`allocate_strata`](allocate_strata) | Splits a sample of `n` rows between strata. |
| [`build_stratified_dataset`](build_stratified_dataset) | Builds a stratified clean dataset from one or more raw datasets, and saves it as `0_Data/1_Clean_Data/{name}.arrow` with `source`, `stratum` and `weight` columns. What [build_stratified_dataset.R](Script-build_stratified_dataset) runs. |
