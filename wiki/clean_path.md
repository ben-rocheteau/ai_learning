# `clean_path`

**Internal helper** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L118))

Path of a dataset's clean file.

## Usage

```r
clean_path(dataset)
```

## Arguments

| Argument | Description |
|---|---|
| `dataset` | `"imdb"` or `"amazon_<Category>"`. |

## Value

`0_Data/1_Clean_Data/{dataset}.arrow`.

## Example

```r
clean_path("imdb")
```

## Related

- **Calls:** none
- **Called by:** [`build_dataset`](build_dataset), [`load_clean_data`](load_clean_data)
