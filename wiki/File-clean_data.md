# `clean_data.R`

Source: [`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R)

Step 1: cleans a sample, has an LLM rewrite each review, and saves the clean dataset.

## Functions

| Function | Description |
|---|---|
| [`clean_reviews`](clean_reviews) | Keeps and renames the useful columns and tidies the review text. |
| [`add_rating_class`](add_rating_class) | Adds a `rating_class` column: `"high"` or `"low"`. |
| [`.rewrite_batch`](rewrite_batch) *(internal)* | Asks the model to rewrite one batch of reviews in a single JSON request. |
| [`rewrite_reviews`](rewrite_reviews) | Rewrites every `review` into a new `transformed_review` column, several reviews per request, and can resume after a stop. |
| [`build_dataset`](build_dataset) | Step 1 in one call: downloads, samples, cleans, rewrites and saves one dataset. |
| [`.rewrite_and_save`](rewrite_and_save) *(internal)* | Rewrites the reviews (if a provider is given) and saves the clean dataset. Shared by [`build_dataset`](build_dataset) and [`build_stratified_dataset`](build_stratified_dataset). |
