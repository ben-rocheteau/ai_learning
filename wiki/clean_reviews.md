# `clean_reviews`

**Main function** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L11))

Keeps and renames the useful columns and tidies the review text.

## Usage

```r
clean_reviews(raw, columns, high_rating = NULL)
```

## Arguments

| Argument | Description |
|---|---|
| `raw` | Raw data with an `id` column, from [`load_raw_dataset`](load_raw_dataset). |
| `columns` | Named vector `new_name = "raw column"`, e.g. the `columns` entry of `config/datasets.R`. |
| `high_rating` | Optional function of the rating, `TRUE` when it counts as high, e.g. the `high_rating` entry of `config/datasets.R`. Adds `rating_class`. |

## Value

Data frame with `id`, the renamed columns, and `rating_class` when `high_rating` is given.

## Details

- Stops, listing the available columns, if a raw column doesn't exist.
- Drops nested (list) columns, which can't be saved as plain columns.
- In `review`: removes HTML tags such as `<br />`, decodes `&amp;`, `&quot;` and `&#39;`, and collapses whitespace.
- Drops rows with an empty review, a missing `rating`, or a review that already appeared.
- Adds `rating_class` with [`add_rating_class`](add_rating_class).

## Example

```r
raw <- load_raw_dataset("imdb", n = 200)
clean <- clean_reviews(raw, c(review = "review", rating = "sentiment"),
                       high_rating = function(r) r == "positive")
```

## Related

- **Calls:** [`add_rating_class`](add_rating_class)
- **Called by:** [`build_dataset`](build_dataset), [`build_stratified_dataset`](build_stratified_dataset)
