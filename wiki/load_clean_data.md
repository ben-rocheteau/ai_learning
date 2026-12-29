# `load_clean_data`

**Main function** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L121))

Loads a clean dataset made by [build_dataset.R](Script-build_dataset). This is the usual input for the prompter.

## Usage

```r
load_clean_data(dataset)
```

## Arguments

| Argument | Description |
|---|---|
| `dataset` | `"imdb"` or `"amazon_<Category>"`. |

## Value

Data frame with `id`, the columns kept in `config/datasets.R` (always `review`, usually `rating`), `rating_class` and `transformed_review`.

## Details

Stops with a message telling you to run `build_dataset.R` if the file doesn't exist. The settings used to build it are stored in the file: see [`read_arrow_metadata`](read_arrow_metadata). A dataset built before `rating_class` existed gets it added here, with [`add_rating_class`](add_rating_class).

## Example

```r
data <- load_clean_data("amazon_All_Beauty")
View(data)
```

## Related

- **Calls:** [`check_packages`](check_packages), [`read_arrow`](read_arrow), [`.check_file`](check_file), [`clean_path`](clean_path), [`add_rating_class`](add_rating_class), [`dataset_spec`](dataset_spec)
- **Called by:** no other function (you call it directly)
