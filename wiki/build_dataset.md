# `build_dataset`

**Main function** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L150))

Step 1 in one call: downloads, samples, cleans, rewrites and saves one dataset.

## Usage

```r
build_dataset(
  dataset,
  provider = NULL,
  instructions = NULL,
  batch_size = 20,
  n_rows = NULL,
  verbose = TRUE
)
```

## Arguments

| Argument | Description |
|---|---|
| `dataset` | `"imdb"` or `"amazon_<Category>"`. |
| `provider` | Model used to rewrite the reviews, from [`llm_provider`](llm_provider); `NULL` skips the rewrite. |
| `instructions` | What the model should do to each review (required with a provider). |
| `batch_size` | Reviews per request (default 20). |
| `n_rows` | Sample size; `NULL` (default) uses the dataset's `n_rows` in `config/datasets.R`. |
| `verbose` | Print progress messages. |

## Value

Invisibly, the clean data frame. It is also saved to `0_Data/1_Clean_Data/{dataset}.arrow` unless the rewrite stopped early.

## Details

1. Downloads the raw file if it is missing ([`download_amazon`](download_amazon), reviews only, or [`download_imdb`](download_imdb)).
2. Takes a seeded sample of `n_rows` (a few extra rows are read, since cleaning drops some) and cleans it with [`clean_reviews`](clean_reviews).
3. Rewrites the reviews with [`rewrite_reviews`](rewrite_reviews), saving progress to `0_Data/1_Clean_Data/{dataset}_rewrite_progress.arrow`.
4. Saves the result with the settings stored in the file, and deletes the progress file once every row is rewritten.

Settings and results are logged to `0_Data/3_Logs/log_build_{dataset}.txt`. If the rewrite stops (quota, bad key), nothing is saved yet: run it again to continue.

## Example

```r
clean <- build_dataset("imdb", llm_provider("mock"), "Paraphrase each review.")
```

## Related

- **Calls:** [`check_packages`](check_packages), [`dataset_spec`](dataset_spec), [`raw_path`](raw_path), [`download_amazon`](download_amazon), [`download_imdb`](download_imdb), [`load_raw_dataset`](load_raw_dataset), [`clean_reviews`](clean_reviews), [`.ap_log`](ap_log), [`.ap_format_settings`](ap_format_settings), [`rewrite_reviews`](rewrite_reviews), [`clean_path`](clean_path), [`write_arrow`](write_arrow)
- **Called by:** no other function (you call it directly)
