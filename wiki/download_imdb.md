# `download_imdb`

**Main function** · defined in [download_imdb.R](File-download_imdb) ([`1_Data_Cleaning/1_Functions/download_imdb.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/download_imdb.R#L41))

Downloads the IMDB 50K movie reviews from Kaggle to `0_Data/0_Raw_Data/imdb.csv`.

## Usage

```r
download_imdb(overwrite = FALSE)
```

## Arguments

| Argument | Description |
|---|---|
| `overwrite` | `TRUE` to download again even if the CSV exists. |

## Value

`TRUE` on success or if the CSV already exists, `FALSE` otherwise.

## Details

Downloads the dataset zip from the Kaggle API (with [`kaggle_handle`](kaggle_handle)), extracts `IMDB Dataset.csv`, saves it as `imdb.csv` and deletes the zip. Kaggle credentials can go in `config/api_keys.env` (`KAGGLE_USERNAME`, `KAGGLE_KEY`) or `~/.kaggle/kaggle.json`. On failure it prints how to set credentials, or where to download the file by hand.

## Example

```r
download_imdb()
```

## Related

- **Calls:** [`check_packages`](check_packages), [`kaggle_handle`](kaggle_handle), [`download_file`](download_file)
- **Called by:** [`build_dataset`](build_dataset), [`build_stratified_dataset`](build_stratified_dataset), [`setup_data`](setup_data)
