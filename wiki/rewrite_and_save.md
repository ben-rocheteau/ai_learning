# `.rewrite_and_save`

**Internal helper** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L193))

Rewrites the reviews (if a provider is given) and saves the clean dataset. Shared by [`build_dataset`](build_dataset) and [`build_stratified_dataset`](build_stratified_dataset).

## Usage

```r
.rewrite_and_save(
  clean,
  name,
  provider,
  instructions,
  batch_size,
  log_file,
  meta = list(),
  verbose = TRUE
)
```

## Arguments

| Argument | Description |
|---|---|
| `clean` | The cleaned sample. |
| `name` | Dataset name, for the file names. |
| `provider` | Rewrite model or `NULL`. |
| `instructions` | Rewrite instructions. |
| `batch_size` | Reviews per request. |
| `log_file` | Build log. |
| `meta` | List stored in the file's metadata. |
| `verbose` | Print progress. |

## Value

The data frame, invisibly. If the rewrite stops early (quota, Ctrl+C), nothing is saved yet and progress is kept for the next run.

## Related

- **Calls:** [`.ap_log`](ap_log), [`.ap_format_settings`](ap_format_settings), [`rewrite_reviews`](rewrite_reviews), [`clean_path`](clean_path), [`write_arrow`](write_arrow)
- **Called by:** [`build_dataset`](build_dataset), [`build_stratified_dataset`](build_stratified_dataset)
