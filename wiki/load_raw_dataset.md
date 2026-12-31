# `load_raw_dataset`

**Main function** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L82))

Loads a dataset's raw file, optionally as a seeded random sample, with a stable `id` column.

## Usage

```r
load_raw_dataset(dataset, n = NULL, seed = 42)
```

## Arguments

| Argument | Description |
|---|---|
| `dataset` | `"imdb"` or `"amazon_<Category>"`. |
| `n` | Number of rows to sample, or `NULL` (default) for every row. |
| `seed` | Random seed for the sample. |

## Value

Data frame with the raw columns plus `id`: the row's position in the raw file, so it stays the same however you sample.

## Details

Amazon files are sampled with [`sample_lines`](sample_lines), without loading the whole file. No cleaning is done: see [`clean_reviews`](clean_reviews).

## Example

```r
raw <- load_raw_dataset("imdb", n = 500, seed = 1)
```

## Related

- **Calls:** [`dataset_spec`](dataset_spec), [`.check_file`](check_file), [`raw_path`](raw_path), [`read_jsonl_gz`](read_jsonl_gz), [`sample_lines`](sample_lines)
- **Called by:** [`build_dataset`](build_dataset), [`build_stratified_dataset`](build_stratified_dataset)
