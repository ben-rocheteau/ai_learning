# Shared paths and dataset settings.
# Loaded with source() by the scripts in 1_Data_Cleaning/ (or your own scripts).

# This file lives in <repo>/1_Data_Cleaning/1_Functions/, so the repo root is two
# folders up. source() records the file being read as `ofile`; take the innermost.
REPO_ROOT <- local({
  files <- Filter(Negate(is.null), lapply(rev(sys.frames()), function(f) f$ofile))
  if (!length(files)) stop("config.R must be loaded with source(), not run line by line.", call. = FALSE)
  normalizePath(file.path(dirname(files[[1]]), "..", ".."), winslash = "/")
})
DATA_DIR <- Sys.getenv("AI_LEARNING_DATA_DIR", file.path(REPO_ROOT, "0_Data"))

RAW_DIR <- file.path(DATA_DIR, "0_Raw_Data")      # downloads, as published: {dataset}.{extension}
CLEAN_DIR <- file.path(DATA_DIR, "1_Clean_Data")  # cleaned + rewritten: {dataset}.arrow

# Dataset definitions (columns to keep, sample size, seed) live in config/datasets.R.
source(file.path(REPO_ROOT, "config", "datasets.R"))

# ---------------------------------------------------------------------------
# Amazon Reviews 2023 (https://amazon-reviews-2023.github.io/)
# ---------------------------------------------------------------------------
AMAZON_BASE_URL <- Sys.getenv(
  "AMAZON_2023_BASE_URL",
  "https://mcauleylab.ucsd.edu/public_datasets/data/amazon_2023/raw"
)

AMAZON_CATEGORIES <- c(
  "All_Beauty", "Amazon_Fashion", "Appliances", "Arts_Crafts_and_Sewing",
  "Automotive", "Baby_Products", "Beauty_and_Personal_Care", "Books",
  "CDs_and_Vinyl", "Cell_Phones_and_Accessories",
  "Clothing_Shoes_and_Jewelry", "Digital_Music", "Electronics",
  "Gift_Cards", "Grocery_and_Gourmet_Food", "Handmade_Products",
  "Health_and_Household", "Health_and_Personal_Care", "Home_and_Kitchen",
  "Industrial_and_Scientific", "Kindle_Store", "Magazine_Subscriptions",
  "Movies_and_TV", "Musical_Instruments", "Office_Products",
  "Patio_Lawn_and_Garden", "Pet_Supplies", "Software",
  "Sports_and_Outdoors", "Subscription_Boxes",
  "Tools_and_Home_Improvement", "Toys_and_Games", "Video_Games", "Unknown"
)

# Small category used when no one can be asked (e.g. run by another program).
# Some categories (Books, Clothing, Home...) are many GB.
AMAZON_DEFAULT_CATEGORIES <- c("All_Beauty")

AMAZON_PARTS <- c("reviews", "meta")

amazon_url <- function(category, part) {
  if (part == "reviews") {
    sprintf("%s/review_categories/%s.jsonl.gz", AMAZON_BASE_URL, category)
  } else {
    sprintf("%s/meta_categories/meta_%s.jsonl.gz", AMAZON_BASE_URL, category)
  }
}

# Raw files are named after the dataset: amazon_<Category>.jsonl.gz (reviews) and
# amazon_<Category>_meta.jsonl.gz (item metadata).
amazon_path <- function(category, part) {
  file.path(RAW_DIR, paste0("amazon_", category, if (part == "meta") "_meta", ".jsonl.gz"))
}

# ---------------------------------------------------------------------------
# IMDB 50K movie reviews (Kaggle)
# https://www.kaggle.com/datasets/lakshmi25npathi/imdb-dataset-of-50k-movie-reviews
# ---------------------------------------------------------------------------
IMDB_KAGGLE_HANDLE <- "lakshmi25npathi/imdb-dataset-of-50k-movie-reviews"
IMDB_KAGGLE_URL <- Sys.getenv(
  "IMDB_KAGGLE_URL",
  paste0("https://www.kaggle.com/api/v1/datasets/download/", IMDB_KAGGLE_HANDLE)
)
IMDB_CSV_NAME <- "IMDB Dataset.csv"                 # name inside Kaggle's zip
IMDB_RAW_PATH <- file.path(RAW_DIR, "imdb.csv")     # saved as dataset "imdb"
