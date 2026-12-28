# `clean_reviews`

**Main function** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L10))

Keeps and renames the useful columns and tidies the review text.

## Usage

```r
clean_reviews(raw, columns)
```

## Arguments

| Argument | Description |
|---|---|
| `raw` | Raw data with an `id` column, from [`load_raw_dataset`](load_raw_dataset). |
| `columns` | Named vector `new_name = "raw column"`, e.g. the `columns` entry of `config/datasets.R`. |

## Value

Data frame with `id` and the renamed columns.

## Details

- Stops, listing the available columns, if a raw column doesn't exist.
- Drops nested (list) columns, which can't be saved as plain columns.
- In `review`: removes HTML tags such as `<br />`, decodes `&amp;`, `&quot;` and `&#39;`, and collapses whitespace.
- Drops rows with an empty review, a missing `rating`, or a review that already appeared.

## Example

```r
raw <- load_raw_dataset("imdb", n = 200)
clean <- clean_reviews(raw, c(review = "review", rating = "sentiment"))
```

## Related

- **Calls:** none
- **Called by:** [`build_dataset`](build_dataset)
