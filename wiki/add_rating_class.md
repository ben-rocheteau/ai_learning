# `add_rating_class`

**Main function** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L34))

Adds a `rating_class` column: `"high"` or `"low"`.

## Usage

```r
add_rating_class(df, high_rating)
```

## Arguments

| Argument | Description |
|---|---|
| `df` | Data frame with a `rating` column. |
| `high_rating` | Function of the rating, `TRUE` when it counts as high. For Amazon, `config/datasets.R` uses more than 2.5 stars; for IMDB, a positive sentiment. |

## Value

`df` with `rating_class` added. Unchanged if `high_rating` is `NULL` or there is no `rating` column.

## Details

Used in prompts as `[rating_class]`, e.g. "Our model thinks this customer's rating was [rating_class]."

## Example

```r
add_rating_class(data.frame(rating = c(1, 3, 5)), function(r) r > 2.5)$rating_class
#> "low" "high" "high"
```

## Related

- **Calls:** none
- **Called by:** [`clean_reviews`](clean_reviews), [`load_clean_data`](load_clean_data)
