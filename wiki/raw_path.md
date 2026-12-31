# `raw_path`

**Internal helper** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L71))

Path of a dataset's raw file in `0_Data/0_Raw_Data/`.

## Usage

```r
raw_path(dataset)
```

## Arguments

| Argument | Description |
|---|---|
| `dataset` | `"imdb"` or `"amazon_<Category>"`. |

## Value

`imdb.csv`, or the category's reviews file (`amazon_<Category>.jsonl.gz`).

## Example

```r
raw_path("imdb")
```

## Related

- **Calls:** [`dataset_spec`](dataset_spec), [`amazon_path`](amazon_path)
- **Called by:** [`build_dataset`](build_dataset), [`load_raw_dataset`](load_raw_dataset), [`build_stratified_dataset`](build_stratified_dataset)
