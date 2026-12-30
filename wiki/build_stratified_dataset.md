# `build_stratified_dataset`

**Main function** · defined in [stratified.R](File-stratified) ([`1_Data_Cleaning/1_Functions/stratified.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/stratified.R#L146))

Builds a stratified clean dataset from one or more raw datasets, and saves it as `0_Data/1_Clean_Data/{name}.arrow` with `source`, `stratum` and `weight` columns. What [build_stratified_dataset.R](Script-build_stratified_dataset) runs.

## Usage

```r
build_stratified_dataset(
  name,
  sources,
  provider = NULL,
  instructions = NULL,
  batch_size = 20,
  n = 1000,
  allocation = "neyman",
  pilot = NULL,
  measure = "first",
  strata = "rating",
  by_source = FALSE,
  pool = 20000,
  min_n = 30,
  seed = 42,
  verbose = TRUE
)
```

## Arguments

| Argument | Description |
|---|---|
| `name` | Name of the new dataset; not the name of a raw dataset. |
| `sources` | One or more raw datasets, e.g. `c("amazon_All_Beauty", "amazon_Software")`. |
| `provider` | Rewrite model, as in [`build_dataset`](build_dataset); `NULL` skips the rewrite. |
| `instructions` | Rewrite instructions. |
| `batch_size` | Reviews per rewrite request. |
| `n` | Rows in the sample. Default 1000. |
| `allocation` | `"neyman"` (default), `"proportional"`, `"equal"`, or named counts per stratum. See [`allocate_strata`](allocate_strata). |
| `pilot` | For Neyman: `list(run_id = ..., dataset = ...)`, the earlier step 2 run. |
| `measure` | What Neyman uses from the pilot; see [`pilot_spread`](pilot_spread). Default `"first"`. |
| `strata` | Column defining the strata, after cleaning. Default `"rating"`. |
| `by_source` | `TRUE`: separate strata for each source. Default `FALSE`. |
| `pool` | Rows read from each raw dataset to sample from. Default 20000. |
| `min_n` | At least this many rows per stratum. Default 30. |
| `seed` | For the pools and the sample. Default 42. |
| `verbose` | Print progress and the allocation. |

## Value

The clean data frame, invisibly. Ids are `{source}:{row in the raw file}`. The weight of a row is W_h / (n_h / n): its stratum's population share over its sample share, averaging 1.

## Details

Population shares come from the pools: each pool row stands for (rows in its raw file / rows read), so a bigger source counts for more. The allocation table is printed, written to the build log and stored in the file's metadata.

## Related

- **Calls:** [`check_packages`](check_packages), [`dataset_spec`](dataset_spec), [`raw_path`](raw_path), [`download_amazon`](download_amazon), [`download_imdb`](download_imdb), [`load_raw_dataset`](load_raw_dataset), [`clean_reviews`](clean_reviews), [`.ap_bind`](ap_bind), [`.strat_label`](strat_label), [`pilot_spread`](pilot_spread), [`allocate_strata`](allocate_strata), [`.ap_log`](ap_log), [`.ap_format_settings`](ap_format_settings), [`.rewrite_and_save`](rewrite_and_save)
- **Called by:** no other function (you call it directly)
