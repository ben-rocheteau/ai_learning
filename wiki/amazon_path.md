# `amazon_path`

**Main function** · defined in [config.R](File-config) ([`1_Data_Cleaning/1_Functions/config.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/config.R#L57))

Local path where one raw Amazon Reviews 2023 file is (or will be) stored.

## Usage

```r
amazon_path(category, part)
```

## Arguments

| Argument | Description |
|---|---|
| `category` | Category name, e.g. `"All_Beauty"`. |
| `part` | `"reviews"` or `"meta"`. |

## Value

`0_Data/0_Raw_Data/amazon_<Category>.jsonl.gz` for reviews, `0_Data/0_Raw_Data/amazon_<Category>_meta.jsonl.gz` for item metadata.

## Details

Raw files are named after the dataset they belong to (`amazon_<Category>`), so every raw file sits in one folder.

## Example

```r
file.exists(amazon_path("Software", "reviews"))
```

## Related

- **Calls:** none
- **Called by:** [`download_amazon`](download_amazon), [`amazon_status`](amazon_status), [`raw_path`](raw_path), [`load_amazon_reviews`](load_amazon_reviews), [`load_amazon_meta`](load_amazon_meta)
