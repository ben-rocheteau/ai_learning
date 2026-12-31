# `dataset_spec`

**Internal helper** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L57))

Looks up the definition in `config/datasets.R` that a dataset name uses.

## Usage

```r
dataset_spec(dataset)
```

## Arguments

| Argument | Description |
|---|---|
| `dataset` | `"imdb"` or `"amazon_<Category>"`. |

## Value

The definition (`columns`, `n_rows`, `seed`) plus `kind` (`"imdb"` or `"amazon"`) and, for Amazon, `category`.

## Details

Every Amazon category shares the `amazon` definition. Unknown names or categories stop with a list of valid ones.

## Example

```r
dataset_spec("amazon_All_Beauty")$category   # "All_Beauty"
```

## Related

- **Calls:** none
- **Called by:** [`build_dataset`](build_dataset), [`raw_path`](raw_path), [`load_raw_dataset`](load_raw_dataset), [`load_clean_data`](load_clean_data), [`build_stratified_dataset`](build_stratified_dataset)
