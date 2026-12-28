# `.check_file`

**Internal helper** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L12))

Stops with a helpful message if a data file is missing.

## Usage

```r
.check_file(path, hint = "Rscript 1_Data_Cleaning/build_dataset.R")
```

## Arguments

| Argument | Description |
|---|---|
| `path` | Path to check. |
| `hint` | What the error message tells you to run (default: the dataset build script). |

## Value

`path`, unchanged, if the file exists.

## Example

```r
.check_file(IMDB_RAW_PATH)
```

## Related

- **Calls:** none
- **Called by:** [`read_jsonl_gz`](read_jsonl_gz), [`sample_lines`](sample_lines), [`load_raw_dataset`](load_raw_dataset), [`load_imdb`](load_imdb), [`load_clean_data`](load_clean_data)
