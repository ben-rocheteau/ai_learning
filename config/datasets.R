# Dataset definitions used by 1_Data_Cleaning/build_dataset.R.
#
# Dataset names:
#   "imdb"                 IMDB 50K movie reviews
#   "amazon_<Category>"    one Amazon Reviews 2023 category, e.g. "amazon_All_Beauty"
#                          (all categories share the "amazon" entry below)
#
# For each kind of dataset:
#   columns  columns to keep, as new_name = "column in the raw data". Every dataset
#            must keep a "review" column (rewritten by Gemini) and should keep "rating"
#            (used as [rating] in prompts). Anything not listed is dropped.
#   n_rows   size of the seeded random sample (NULL = every row; slow and costly
#            for large Amazon categories).
#   seed     random seed for the sample, so the same rows are picked every time.

DATASETS <- list(
  amazon = list(
    columns = c(
      review            = "text",
      rating            = "rating",
      title             = "title",
      product_id        = "parent_asin",
      verified_purchase = "verified_purchase",
      helpful_vote      = "helpful_vote"
    ),
    n_rows = 1000,
    seed = 42
  ),
  imdb = list(
    columns = c(
      review = "review",
      rating = "sentiment"   # IMDB has no star rating: "positive" / "negative"
    ),
    n_rows = 1000,
    seed = 42
  )
)
