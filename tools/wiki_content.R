# Hand-written text for the wiki, merged with what tools/build_wiki.R reads from the code
# (usage, source line, which functions call which).
#
# When you add or change a function, add or edit its entry below, then run:
#   Rscript tools/build_wiki.R
# The build lists functions that have no entry here.
#
# Fields: internal (TRUE = helper you rarely call yourself), summary (one sentence),
# args (named: argument = description), value, details (optional markdown), example (R code).

FILES <- list(
  "1_Data_Cleaning/1_Functions/config.R" = r"-(Paths, URLs and dataset settings shared by the data cleaning code. Also loads the dataset definitions from `config/datasets.R`.)-",
  "1_Data_Cleaning/1_Functions/utils.R" = r"-(General helpers: package checks, downloads, size lookups, prompts and command-line parsing.)-",
  "1_Data_Cleaning/1_Functions/download_amazon_reviews.R" = r"-(Downloads Amazon Reviews 2023 files and runs the interactive menu.)-",
  "1_Data_Cleaning/1_Functions/download_imdb.R" = r"-(Downloads the IMDB 50K movie reviews dataset from Kaggle.)-",
  "1_Data_Cleaning/1_Functions/load_data.R" = r"-(Loads raw and clean datasets into data frames, including seeded random samples.)-",
  "1_Data_Cleaning/1_Functions/clean_data.R" = r"-(Step 1: cleans a sample, has an LLM rewrite each review, and saves the clean dataset.)-",
  "2_AIPrompter/1_Functions/config.R" = r"-(Settings for the LLM code: output folders, API key loading from `config/api_keys.env`, loading your settings from `config/settings.R`, default models, retry limits.)-",
  "2_AIPrompter/1_Functions/providers.R" = r"-(Claude, ChatGPT, Gemini and mock adapters: building requests, reading replies, classifying errors.)-",
  "2_AIPrompter/1_Functions/llm_call.R" = r"-(One LLM call with retries, back-off and continuation of cut-off replies.)-",
  "2_AIPrompter/1_Functions/prompter.R" = r"-(Step 2: the priming / prompt 1 / prompt 2 workflow over a data frame, in single or batch mode.)-",
  "2_AIPrompter/1_Functions/output.R" = r"-(Reading and writing `.arrow` files, results, exports and logs.)-",
  "1_Data_Cleaning/setup_data.R" = r"-(Optional script for bulk downloads with the interactive Amazon menu.)-",
  "3_Analysis/1_Functions/analysis.R" = r"-(Step 3: measures how good each model's first guess is and how far its second guess moves toward what it was told; saves a summary table and charts.)-"
)

FUNCTIONS <- list()


FUNCTIONS[["amazon_select"]] <- list(
  internal = TRUE,
  summary = r"-(Runs the interactive menu and returns the choice, without downloading.)-",
  args = c(`overwrite` = r"-(If `TRUE`, files you already have are listed as to download.)-"),
  value = r"-(`list(categories, parts)`, or `NULL` if the user cancels or already has everything selected.)-",
  details = r"-(Steps:

1. Shows the table from [`print_status_table`](print_status_table).
2. Asks for categories (Enter cancels); invalid input asks again.
3. Asks for parts: both (default), reviews only or metadata only.
4. Lists files to download (`[get]`, with sizes) and to skip (`[have]`).
5. Asks to confirm the total download size.)-",
  example = r"-(choice <- amazon_select())-"
)

FUNCTIONS[["amazon_status"]] <- list(
  internal = FALSE,
  summary = r"-(Builds a table of every Amazon file: where it comes from, where it goes, whether you have it and how big it is.)-",
  args = c(`categories` = r"-(Categories to include (default: all).)-"),
  value = r"-(Data frame with one row per category and part, and columns `category`, `part`, `url`, `path`, `have` (logical) and `size` (bytes, `NA` if unknown).)-",
  details = r"-(Sizes come from [`remote_sizes`](remote_sizes), so this needs network access.)-",
  example = r"-(status <- amazon_status()
subset(status, have))-"
)

FUNCTIONS[["amazon_url"]] <- list(
  internal = FALSE,
  summary = r"-(Builds the download URL of one Amazon Reviews 2023 file.)-",
  args = c(`category` = r"-(Category name, e.g. `"All_Beauty"` (see `AMAZON_CATEGORIES`).)-",
           `part` = r"-(`"reviews"` or `"meta"`.)-"),
  value = r"-(A single URL string under `AMAZON_BASE_URL`.)-",
  example = r"-(amazon_url("All_Beauty", "meta")
#> ".../raw/meta_categories/meta_All_Beauty.jsonl.gz")-"
)

FUNCTIONS[["ask"]] <- list(
  internal = TRUE,
  summary = r"-(Asks the user a question and returns the typed line.)-",
  args = c(`prompt` = r"-(Text shown before the input.)-"),
  value = r"-(The typed line, or `""` if nothing could be read.)-",
  details = r"-(Uses `readline()` in interactive sessions. Under `Rscript`, where `readline()` does not wait for input, it reads a line from standard input instead, keeping one connection open between calls.)-",
  example = r"-(answer <- ask("Continue? [y/N]: "))-"
)

FUNCTIONS[["can_prompt"]] <- list(
  internal = TRUE,
  summary = r"-(Tells whether a person can answer questions.)-",
  value = r"-(`TRUE` in an interactive R session (RStudio, R console) or when `Rscript` runs in a terminal; `FALSE` when run by another program with no terminal.)-",
  details = r"-(Used to decide between the interactive menu and the default download.)-",
  example = r"-(if (can_prompt()) download_amazon_interactive())-"
)

FUNCTIONS[["category_arg"]] <- list(
  internal = TRUE,
  summary = r"-(Turns a category option into a vector of category names.)-",
  args = c(`values` = r"-(Value from [`parse_args`](parse_args) (character vector, `TRUE` or `NULL`).)-",
           `all_categories` = r"-(Vector returned when the value is `"all"`.)-"),
  value = r"-(`NULL` when no categories were given; all categories for `all`; otherwise `values` unchanged.)-",
  example = r"-(category_arg("all", AMAZON_CATEGORIES)   # all 34 categories)-"
)


FUNCTIONS[["check_packages"]] <- list(
  internal = TRUE,
  summary = r"-(Stops with a ready-to-paste `install.packages()` command if required packages are missing.)-",
  args = c(`pkgs` = r"-(Package names to check. Defaults to `REQUIRED_PACKAGES` (`curl`, `jsonlite`).)-"),
  value = r"-(`NULL` invisibly when all packages are installed; otherwise an error.)-",
  example = r"-(check_packages()
#> Error: Missing R packages. Install them with:
#>   install.packages(c("curl")))-"
)

FUNCTIONS[["download_amazon"]] <- list(
  internal = FALSE,
  summary = r"-(Downloads chosen parts of chosen Amazon categories, without prompts.)-",
  args = c(`categories` = r"-(Category names (default `AMAZON_DEFAULT_CATEGORIES`).)-",
           `parts` = r"-(`"reviews"`, `"meta"` or both (default both).)-",
           `overwrite` = r"-(`TRUE` to re-download existing files.)-"),
  value = r"-(`TRUE` if every file succeeded (or was already there), `FALSE` otherwise. Unknown category names fail before anything is downloaded.)-",
  example = r"-(download_amazon(c("Software", "Video_Games"), parts = "reviews"))-"
)

FUNCTIONS[["download_amazon_interactive"]] <- list(
  internal = FALSE,
  summary = r"-(The interactive menu followed by the download.)-",
  args = c(`overwrite` = r"-(`TRUE` to re-download files you already have.)-"),
  value = r"-(`TRUE` unless a download failed (cancelling counts as `TRUE`).)-",
  example = r"-(download_amazon_interactive())-"
)

FUNCTIONS[["download_file"]] <- list(
  internal = TRUE,
  summary = r"-(Downloads one file with a progress bar, safely.)-",
  args = c(`url` = r"-(URL to download.)-",
           `dest` = r"-(Destination path. Parent folders are created.)-",
           `overwrite` = r"-(`FALSE` (default) skips the download if `dest` exists.)-",
           `handle` = r"-(A `curl` handle, e.g. one carrying credentials (see [`kaggle_handle`](kaggle_handle)).)-"),
  value = r"-(`TRUE` on success or skip, `FALSE` on error (the error is printed).)-",
  details = r"-(Writes to `<dest>.part` first and renames it when complete, so an interrupted download never looks finished. HTTP errors (404, 401, ...) count as failures, and the partial file is deleted.)-",
  example = r"-(download_file("https://example.com/file.csv", "0_Data/example/file.csv"))-"
)


FUNCTIONS[["flag"]] <- list(
  internal = TRUE,
  summary = r"-(Checks whether a value-less flag was given.)-",
  args = c(`args` = r"-(List returned by [`parse_args`](parse_args).)-",
           `name` = r"-(Flag name without dashes, e.g. `"overwrite"`.)-"),
  value = r"-(`TRUE` or `FALSE`.)-",
  example = r"-(flag(parse_args(c("--overwrite")), "overwrite")   #> TRUE)-"
)

FUNCTIONS[["human_size"]] <- list(
  internal = TRUE,
  summary = r"-(Formats a byte count for display.)-",
  args = c(`n` = r"-(Number of bytes, or `NA` / `NULL`.)-"),
  value = r"-(A string such as `"135 B"`, `"11.9 KB"` or `"2.3 GB"`; `"?"` when `n` is missing.)-",
  example = r"-(human_size(12172)   #> "11.9 KB"
human_size(NA)      #> "?")-"
)

FUNCTIONS[["kaggle_handle"]] <- list(
  internal = TRUE,
  summary = r"-(Creates a `curl` handle carrying your Kaggle credentials, if any are set.)-",
  value = r"-(A `curl` handle for [`download_file`](download_file).)-",
  details = r"-(Credentials are looked up in this order:

1. `KAGGLE_API_TOKEN` environment variable, sent as `Authorization: Bearer`.
2. `KAGGLE_USERNAME` and `KAGGLE_KEY` environment variables (basic auth).
3. `kaggle.json` in `KAGGLE_CONFIG_DIR`, or `~/.kaggle/` by default.

With none of these, a message is printed and the download is tried without login.)-",
  example = r"-(h <- kaggle_handle())-"
)

FUNCTIONS[["load_amazon_meta"]] <- list(
  internal = FALSE,
  summary = r"-(Loads one category's raw Amazon item metadata (only present if you downloaded the metadata part).)-",
  args = c(`category` = r"-(Category name (default `"All_Beauty"`).)-",
           `n_max` = r"-(Maximum number of rows, or `NULL` for all.)-"),
  value = r"-(Data frame with one row per item, e.g. `parent_asin`, `title`, `price`, `average_rating`, `rating_number`, `store`, `categories`, `features`, `details`. Nested fields are list-columns.)-",
  details = r"-(Join to reviews with `parent_asin`.)-",
  example = r"-(meta <- load_amazon_meta("All_Beauty")
merged <- merge(reviews, meta[, c("parent_asin", "title", "price")],
                by = "parent_asin", suffixes = c("", "_item")))-"
)

FUNCTIONS[["load_amazon_reviews"]] <- list(
  internal = FALSE,
  summary = r"-(Loads the first rows (or all) of one category's raw Amazon reviews file, without cleaning or sampling.)-",
  args = c(`category` = r"-(Category name (default `"All_Beauty"`).)-",
           `n_max` = r"-(Maximum number of rows, or `NULL` for all.)-"),
  value = r"-(Data frame with one row per review. Columns follow the Amazon Reviews 2023 format, e.g. `rating`, `title`, `text`, `asin`, `parent_asin`, `user_id`, `timestamp`, `helpful_vote`, `verified_purchase`, `images`.)-",
  example = r"-(reviews <- load_amazon_reviews("All_Beauty", n_max = 10000))-"
)


FUNCTIONS[["%||%"]] <- list(
  internal = TRUE,
  summary = r"-(Returns `a`, or `b` when `a` is `NULL`. Base R only has this operator from 4.4, so it is defined here for older versions.)-",
  args = c(`a` = r"-(Any value.)-",
           `b` = r"-(Fallback used when `a` is `NULL`.)-"),
  value = r"-(`a` if not `NULL`, else `b`.)-",
  example = r"-(NULL %||% "default"   #> "default"
"x" %||% "default"    #> "x")-"
)

FUNCTIONS[["parse_args"]] <- list(
  internal = TRUE,
  summary = r"-(Minimal command-line parser for `Rscript` options.)-",
  args = c(`args` = r"-(Arguments to parse (default: `commandArgs(trailingOnly = TRUE)`).)-",
           `aliases` = r"-(Named character vector renaming flags, e.g. `c(c = "categories")`.)-"),
  value = r"-(Named list: flags without values are `TRUE`; flags followed by values hold a character vector of those values.)-",
  example = r"-(parse_args(c("--amazon-categories", "A", "B", "--skip-imdb"))
#> list(`amazon-categories` = c("A", "B"), `skip-imdb` = TRUE))-"
)

FUNCTIONS[["parse_selection"]] <- list(
  internal = TRUE,
  summary = r"-(Turns what the user typed in the menu into category names.)-",
  args = c(`text` = r"-(Input such as `"1,3,5-7"`, `"All_Beauty software"` or `"all"`. Numbers, ranges and names (any case) can be mixed.)-",
           `categories` = r"-(The numbered list (default `AMAZON_CATEGORIES`).)-"),
  value = r"-(Character vector of unique category names, in the order given.)-",
  details = r"-(Raises an error for unknown names or out-of-range numbers; the menu shows it and asks again.)-",
  example = r"-(parse_selection("1, 28, video_games")
#> "All_Beauty" "Software" "Video_Games")-"
)

FUNCTIONS[["print_status_table"]] <- list(
  internal = FALSE,
  summary = r"-(Prints the category table shown by the interactive menu.)-",
  args = c(`status` = r"-(Data frame from [`amazon_status`](amazon_status).)-"),
  value = r"-(`NULL`; called for its printed output.)-",
  details = r"-(One numbered row per category with the reviews and metadata sizes; files already on disk are marked `[have]`. Ends with the total size on disk.)-",
  example = r"-(print_status_table(amazon_status())

#>   #  Category              Reviews          Metadata
#>   1  All_Beauty           x.x MB [have]    x.x MB [have]
#>   2  Amazon_Fashion       x.x MB           x.x MB)-"
)

FUNCTIONS[["read_jsonl_gz"]] <- list(
  internal = TRUE,
  summary = r"-(Reads a gzipped JSON Lines file into a data frame.)-",
  args = c(`path` = r"-(Path to a `.jsonl.gz` file.)-",
           `n_max` = r"-(Maximum number of rows, or `NULL` (default) for all.)-"),
  value = r"-(Data frame; nested JSON fields become list-columns.)-",
  details = r"-(Uses `jsonlite::stream_in()`. With `n_max`, only the first `n_max` lines are read, which is much faster on large categories.)-",
  example = r"-(read_jsonl_gz(amazon_path("All_Beauty", "reviews"), n_max = 100))-"
)

FUNCTIONS[["remote_sizes"]] <- list(
  internal = TRUE,
  summary = r"-(Asks the server how big each file is, without downloading it.)-",
  args = c(`urls` = r"-(Character vector of URLs.)-",
           `timeout` = r"-(Seconds to wait per request (default 15).)-"),
  value = r"-(Numeric vector of sizes in bytes, same order as `urls`; `NA` where the server returned an error or no size.)-",
  details = r"-(Sends `HEAD` requests in parallel (up to 8 at a time per host) using the `curl` package's multi interface, follows redirects, and reads the last `Content-Length` header.)-",
  example = r"-(remote_sizes(c(amazon_url("All_Beauty", "reviews"),
               amazon_url("All_Beauty", "meta"))))-"
)


# ---- 1_Data_Cleaning: config.R / download_imdb.R / setup_data.R ---------------

FUNCTIONS[["amazon_path"]] <- list(
  internal = FALSE,
  summary = r"-(Local path where one raw Amazon Reviews 2023 file is (or will be) stored.)-",
  args = c(category = r"-(Category name, e.g. `"All_Beauty"`.)-",
           part = r"-(`"reviews"` or `"meta"`.)-"),
  value = r"-(`0_Data/0_Raw_Data/amazon_<Category>.jsonl.gz` for reviews, `0_Data/0_Raw_Data/amazon_<Category>_meta.jsonl.gz` for item metadata.)-",
  details = r"-(Raw files are named after the dataset they belong to (`amazon_<Category>`), so every raw file sits in one folder.)-",
  example = r"-(file.exists(amazon_path("Software", "reviews")))-"
)

FUNCTIONS[["download_imdb"]] <- list(
  internal = FALSE,
  summary = r"-(Downloads the IMDB 50K movie reviews from Kaggle to `0_Data/0_Raw_Data/imdb.csv`.)-",
  args = c(overwrite = r"-(`TRUE` to download again even if the CSV exists.)-"),
  value = r"-(`TRUE` on success or if the CSV already exists, `FALSE` otherwise.)-",
  details = r"-(Downloads the dataset zip from the Kaggle API (with [`kaggle_handle`](kaggle_handle)), extracts `IMDB Dataset.csv`, saves it as `imdb.csv` and deletes the zip. Kaggle credentials can go in `config/api_keys.env` (`KAGGLE_USERNAME`, `KAGGLE_KEY`) or `~/.kaggle/kaggle.json`. On failure it prints how to set credentials, or where to download the file by hand.)-",
  example = r"-(download_imdb())-"
)

FUNCTIONS[["setup_data"]] <- list(
  internal = FALSE,
  summary = r"-(Downloads raw datasets into `0_Data/0_Raw_Data/`. This is what runs when you source or `Rscript` the setup script.)-",
  args = c(amazon_categories = r"-(Character vector of Amazon categories, or `NULL` (default). With `NULL`, the interactive menu is shown when someone can answer it, otherwise `AMAZON_DEFAULT_CATEGORIES` is downloaded.)-",
           amazon_meta = r"-(`TRUE` (default) to also download item metadata. Ignored by the menu, which asks.)-",
           skip_amazon = r"-(`TRUE` to skip the Amazon dataset.)-",
           skip_imdb = r"-(`TRUE` to skip the IMDB dataset.)-",
           overwrite = r"-(`TRUE` to re-download files that already exist.)-"),
  value = r"-(Invisibly, `TRUE` if every requested download succeeded.)-",
  details = r"-(Runs the Amazon step then the IMDB step, and prints a summary with `OK` / `FAILED` for each dataset. Cancelling the Amazon menu counts as `OK`. You don't need it for the normal workflow: [build_dataset.R](Script-build_dataset) downloads the one file it needs. Use it to fetch several categories at once or to compare their sizes.)-",
  example = r"-(source("1_Data_Cleaning/setup_data.R")   # runs setup_data() once

# later, with options:
setup_data(amazon_categories = c("Software", "Video_Games"),
           amazon_meta = FALSE, skip_imdb = TRUE))-"
)

# ---- 1_Data_Cleaning: load_data.R ------------------------------------------------

FUNCTIONS[[".check_file"]] <- list(
  internal = TRUE,
  summary = r"-(Stops with a helpful message if a data file is missing.)-",
  args = c(path = r"-(Path to check.)-",
           hint = r"-(What the error message tells you to run (default: the dataset build script).)-"),
  value = r"-(`path`, unchanged, if the file exists.)-",
  example = r"-(.check_file(IMDB_RAW_PATH))-"
)

FUNCTIONS[["sample_lines"]] <- list(
  internal = TRUE,
  summary = r"-(Seeded random sample of lines from a (gzipped) text file, without loading the whole file.)-",
  args = c(path = r"-(File to read, e.g. a `.jsonl.gz` file.)-",
           n = r"-(Number of lines to keep (all lines if the file is shorter).)-",
           seed = r"-(Random seed: the same seed and file always give the same lines.)-",
           chunk = r"-(Lines read at a time; only affects memory use.)-"),
  value = r"-(`list(lines, line_numbers)`: the chosen lines, in file order, and their line numbers (1 = first line).)-",
  details = r"-(Makes two passes over the file: the first counts the lines, the second keeps the chosen ones. Memory use stays small even for multi-GB Amazon categories.)-",
  example = r"-(s <- sample_lines(amazon_path("All_Beauty", "reviews"), n = 100, seed = 42)
length(s$lines))-"
)

FUNCTIONS[["dataset_spec"]] <- list(
  internal = TRUE,
  summary = r"-(Looks up the definition in `config/datasets.R` that a dataset name uses.)-",
  args = c(dataset = r"-(`"imdb"` or `"amazon_<Category>"`.)-"),
  value = r"-(The definition (`columns`, `n_rows`, `seed`) plus `kind` (`"imdb"` or `"amazon"`) and, for Amazon, `category`.)-",
  details = r"-(Every Amazon category shares the `amazon` definition. Unknown names or categories stop with a list of valid ones.)-",
  example = r"-(dataset_spec("amazon_All_Beauty")$category   # "All_Beauty")-"
)

FUNCTIONS[["raw_path"]] <- list(
  internal = TRUE,
  summary = r"-(Path of a dataset's raw file in `0_Data/0_Raw_Data/`.)-",
  args = c(dataset = r"-(`"imdb"` or `"amazon_<Category>"`.)-"),
  value = r"-(`imdb.csv`, or the category's reviews file (`amazon_<Category>.jsonl.gz`).)-",
  example = r"-(raw_path("imdb"))-"
)

FUNCTIONS[["load_raw_dataset"]] <- list(
  internal = FALSE,
  summary = r"-(Loads a dataset's raw file, optionally as a seeded random sample, with a stable `id` column.)-",
  args = c(dataset = r"-(`"imdb"` or `"amazon_<Category>"`.)-",
           n = r"-(Number of rows to sample, or `NULL` (default) for every row.)-",
           seed = r"-(Random seed for the sample.)-"),
  value = r"-(Data frame with the raw columns plus `id`: the row's position in the raw file, so it stays the same however you sample.)-",
  details = r"-(Amazon files are sampled with [`sample_lines`](sample_lines), without loading the whole file. No cleaning is done: see [`clean_reviews`](clean_reviews).)-",
  example = r"-(raw <- load_raw_dataset("imdb", n = 500, seed = 1))-"
)

FUNCTIONS[["load_imdb"]] <- list(
  internal = FALSE,
  summary = r"-(Loads the raw IMDB 50K movie reviews.)-",
  value = r"-(Data frame with 50,000 rows and columns `review` (text) and `sentiment` (`"positive"` / `"negative"`).)-",
  example = r"-(imdb <- load_imdb()
table(imdb$sentiment))-"
)

FUNCTIONS[["clean_path"]] <- list(
  internal = TRUE,
  summary = r"-(Path of a dataset's clean file.)-",
  args = c(dataset = r"-(`"imdb"` or `"amazon_<Category>"`.)-"),
  value = r"-(`0_Data/1_Clean_Data/{dataset}.arrow`.)-",
  example = r"-(clean_path("imdb"))-"
)

FUNCTIONS[["load_clean_data"]] <- list(
  internal = FALSE,
  summary = r"-(Loads a clean dataset made by [build_dataset.R](Script-build_dataset). This is the usual input for the prompter.)-",
  args = c(dataset = r"-(`"imdb"` or `"amazon_<Category>"`.)-"),
  value = r"-(Data frame with `id`, the columns kept in `config/datasets.R` (always `review`, usually `rating`), `rating_class` and `transformed_review`.)-",
  details = r"-(Stops with a message telling you to run `build_dataset.R` if the file doesn't exist. The settings used to build it are stored in the file: see [`read_arrow_metadata`](read_arrow_metadata). A dataset built before `rating_class` existed gets it added here, with [`add_rating_class`](add_rating_class).)-",
  example = r"-(data <- load_clean_data("amazon_All_Beauty")
View(data))-"
)

# ---- 1_Data_Cleaning: clean_data.R -------------------------------------------------

FUNCTIONS[["clean_reviews"]] <- list(
  internal = FALSE,
  summary = r"-(Keeps and renames the useful columns and tidies the review text.)-",
  args = c(raw = r"-(Raw data with an `id` column, from [`load_raw_dataset`](load_raw_dataset).)-",
           columns = r"-(Named vector `new_name = "raw column"`, e.g. the `columns` entry of `config/datasets.R`.)-",
           high_rating = r"-(Optional function of the rating, `TRUE` when it counts as high, e.g. the `high_rating` entry of `config/datasets.R`. Adds `rating_class`.)-"),
  value = r"-(Data frame with `id`, the renamed columns, and `rating_class` when `high_rating` is given.)-",
  details = r"-(- Stops, listing the available columns, if a raw column doesn't exist.
- Drops nested (list) columns, which can't be saved as plain columns.
- In `review`: removes HTML tags such as `<br />`, decodes `&amp;`, `&quot;` and `&#39;`, and collapses whitespace.
- Drops rows with an empty review, a missing `rating`, or a review that already appeared.
- Adds `rating_class` with [`add_rating_class`](add_rating_class).)-",
  example = r"-(raw <- load_raw_dataset("imdb", n = 200)
clean <- clean_reviews(raw, c(review = "review", rating = "sentiment"),
                       high_rating = function(r) r == "positive"))-"
)

FUNCTIONS[["add_rating_class"]] <- list(
  internal = FALSE,
  summary = r"-(Adds a `rating_class` column: `"high"` or `"low"`.)-",
  args = c(df = r"-(Data frame with a `rating` column.)-",
           high_rating = r"-(Function of the rating, `TRUE` when it counts as high. For Amazon, `config/datasets.R` uses more than 2.5 stars; for IMDB, a positive sentiment.)-"),
  value = r"-(`df` with `rating_class` added. Unchanged if `high_rating` is `NULL` or there is no `rating` column.)-",
  details = r"-(Used in prompts as `[rating_class]`, e.g. "Our model thinks this customer's rating was [rating_class].")-",
  example = r"-(add_rating_class(data.frame(rating = c(1, 3, 5)), function(r) r > 2.5)$rating_class
#> "low" "high" "high")-"
)

FUNCTIONS[[".rewrite_batch"]] <- list(
  internal = TRUE,
  summary = r"-(Asks the model to rewrite one batch of reviews in a single JSON request.)-",
  args = c(ids = r"-(Row ids.)-",
           texts = r"-(Reviews to rewrite, in the same order.)-",
           provider = r"-(From [`llm_provider`](llm_provider).)-",
           instructions = r"-(What to do to each review; sent as the system prompt with the JSON format rules.)-",
           verbose = r"-(Print progress messages.)-"),
  value = r"-(Data frame with `id`, `transformed_review`, `rewrite_error`, `tokens_in`, `tokens_out` (token counts are shared between rows by text length).)-",
  details = r"-(Sends `{"items": [{"id", "text"}, ...]}` and expects `{"rewrites": [{"id", "rewrite"}, ...]}` back. If the reply is cut off, isn't valid JSON or misses an id, the batch is split in half and each half retried, down to single rows; a single row that still fails gets an error message in `rewrite_error`. Out of quota or a bad key (`llm_fatal`) is not retried: it stops the run.)-",
  example = r"-(.rewrite_batch(c("1", "2"), c("Great soap.", "Too small."),
               llm_provider("mock"), "Paraphrase each review.", verbose = TRUE))-"
)

FUNCTIONS[["rewrite_reviews"]] <- list(
  internal = FALSE,
  summary = r"-(Rewrites every `review` into a new `transformed_review` column, several reviews per request, and can resume after a stop.)-",
  args = c(data = r"-(Data frame with `id` and `review`.)-",
           provider = r"-(From [`llm_provider`](llm_provider); e.g. Gemini Flash-Lite.)-",
           instructions = r"-(What to do to each review.)-",
           batch_size = r"-(Reviews per request (default 20). Larger is cheaper but each reply is longer.)-",
           progress_file = r"-(`.arrow` file where finished rows are saved after every request, or `NULL` to keep nothing.)-",
           verbose = r"-(Print progress messages.)-"),
  value = r"-(`data` with `transformed_review` added (`NA` for rows not rewritten). The attribute `"rewrite"` holds `stopped` (why it stopped, or `NULL`), `failed`, `missing`, `tokens_in` and `tokens_out`.)-",
  details = r"-(Rows already in `progress_file` with the same provider, model, seed, temperature and instructions are skipped, so running it again after a stop only sends what is left; changing any of those redoes everything. If the quota runs out or the key is wrong, it stops, saves, and reports why in `attr(result, "rewrite")$stopped`.)-",
  example = r"-(out <- rewrite_reviews(clean, llm_provider("mock"), "Paraphrase each review.",
                       progress_file = "progress.arrow")
attr(out, "rewrite")$failed)-"
)

FUNCTIONS[["build_dataset"]] <- list(
  internal = FALSE,
  summary = r"-(Step 1 in one call: downloads, samples, cleans, rewrites and saves one dataset.)-",
  args = c(dataset = r"-(`"imdb"` or `"amazon_<Category>"`.)-",
           provider = r"-(Model used to rewrite the reviews, from [`llm_provider`](llm_provider); `NULL` skips the rewrite.)-",
           instructions = r"-(What the model should do to each review (required with a provider).)-",
           batch_size = r"-(Reviews per request (default 20).)-",
           n_rows = r"-(Sample size; `NULL` (default) uses the dataset's `n_rows` in `config/datasets.R`.)-",
           verbose = r"-(Print progress messages.)-"),
  value = r"-(Invisibly, the clean data frame. It is also saved to `0_Data/1_Clean_Data/{dataset}.arrow` unless the rewrite stopped early.)-",
  details = r"-(1. Downloads the raw file if it is missing ([`download_amazon`](download_amazon), reviews only, or [`download_imdb`](download_imdb)).
2. Takes a seeded sample of `n_rows` (a few extra rows are read, since cleaning drops some) and cleans it with [`clean_reviews`](clean_reviews).
3. Rewrites the reviews with [`rewrite_reviews`](rewrite_reviews), saving progress to `0_Data/1_Clean_Data/{dataset}_rewrite_progress.arrow`.
4. Saves the result with the settings stored in the file, and deletes the progress file once every row is rewritten.

Settings and results are logged to `0_Data/3_Logs/log_build_{dataset}.txt`. If the rewrite stops (quota, bad key), nothing is saved yet: run it again to continue.)-",
  example = r"-(clean <- build_dataset("imdb", llm_provider("mock"), "Paraphrase each review."))-"
)

# ---- 2_AIPrompter: providers.R ----------------------------------------------------------

FUNCTIONS[["llm_provider"]] <- list(
  internal = FALSE,
  summary = r"-(Chooses the API, model and reply settings used for every request.)-",
  args = c(name = r"-(`"claude"`, `"chatgpt"`, `"gemini"`, `"meta"` (Meta's Muse Spark models) or `"llama"` (Llama through OpenRouter); also `"anthropic"`, `"openai"`, `"google"`, `"muse"`, `"openrouter"`. `"mock"` is a free offline dry run.)-",
           model = r"-(Model ID; `NULL` uses the default in `2_AIPrompter/1_Functions/config.R`.)-",
           api_key = r"-(`NULL` (default) reads it from `config/api_keys.env` or the environment (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`, `META_API_KEY`, `OPENROUTER_API_KEY`).)-",
           max_tokens = r"-(Maximum length of each reply, in tokens. Current models think before answering and that counts too, so the default is a generous 4096.)-",
           temperature = r"-(`NULL` (default) uses the provider's default. Leave it unset for current Claude models and some OpenAI models, which reject any other value; setting it for Claude gives a warning.)-",
           seed = r"-(Integer sent with every request where the API supports it (Gemini, OpenAI and OpenRouter, all on a best-effort basis). Claude's and Meta's APIs have no seed, so it is ignored there.)-",
           effort = r"-(How much hidden thinking the model does: `"none"`, `"minimal"`, `"low"`, `"medium"`, `"high"`, `"xhigh"` or `"max"`. `NULL` (default) leaves the model's own default. Sent as `output_config.effort` to Claude, `reasoning_effort` to ChatGPT and Meta, `reasoning.effort` to OpenRouter, and `thinkingConfig.thinkingLevel` to Gemini. A level the API doesn't take is moved to the nearest one it does, with a message: Claude takes `low` to `max` (thinking can't be turned off), Gemini `minimal` to `high`. Which levels a given model accepts can differ; Muse rejects `"none"`. Thinking is billed as output, so lower effort costs less, but may change the answers.)-",
           base_url = r"-(`NULL` uses the official API. Set it for a proxy or another OpenAI-compatible server, e.g. Llama on your own computer with Ollama: `llm_provider("llama", model = "llama3.3", base_url = "http://localhost:11434/v1", api_key = "ollama")`.)-"),
  value = r"-(An object of class `llm_provider`; printing it shows the provider, model and settings.)-",
  details = r"-(Stops if the name is unknown. A missing API key only stops things at the first request (as `llm_fatal`), with a message saying where to put the key, so a settings file can set up models for both steps without every key. Each provider's API format, default model, key name and address are set in `AP_PROVIDERS` in `2_AIPrompter/1_Functions/config.R`; `meta` and `llama` use OpenAI's request format.)-",
  example = r"-(claude <- llm_provider("claude", model = "claude-haiku-5-5")
meta   <- llm_provider("meta")
llama  <- llm_provider("llama", seed = 42)
muse   <- llm_provider("meta", effort = "low")   # less hidden thinking, lower cost
gemini <- llm_provider("gemini", model = "gemini-flash-lite-latest", temperature = 0, seed = 42)
dry    <- llm_provider("mock"))-"
)

FUNCTIONS[["print.llm_provider"]] <- list(
  internal = TRUE,
  summary = r"-(Prints a provider on one line, without the API key.)-",
  args = c(x = r"-(From [`llm_provider`](llm_provider).)-", `...` = r"-(Ignored.)-"),
  value = r"-(`x`, invisibly.)-",
  details = r"-(Notes when a seed is set for an API that doesn't support one.)-",
  example = r"-(llm_provider("mock", seed = 1)
#> <llm_provider> mock, model mock, max_tokens 4096, seed 1)-"
)

FUNCTIONS[[".ap_compact"]] <- list(
  internal = TRUE,
  summary = r"-(Removes `NULL` entries from a list, so unset options aren't sent in requests.)-",
  args = c(x = r"-(A list.)-"),
  value = r"-(`x` without its `NULL` entries.)-",
  example = r"-(.ap_compact(list(a = 1, b = NULL)))-"
)

FUNCTIONS[[".ap_build_request"]] <- list(
  internal = TRUE,
  summary = r"-(Builds the URL, headers and JSON body of one request in the chosen provider's format.)-",
  args = c(p = r"-(From [`llm_provider`](llm_provider).)-",
           messages = r"-(List of `list(role, content)`, roles `"user"` and `"assistant"`.)-",
           system = r"-(Optional system prompt.)-",
           json = r"-(`TRUE` asks for a JSON reply where the API supports it (OpenAI, Gemini); Claude relies on the prompt.)-"),
  value = r"-(`list(url, headers, body)`.)-",
  details = r"-(| Provider | Endpoint | Notes |
|---|---|---|
| Claude | `/messages` | `x-api-key` header; system prompt as `system`; no seed |
| ChatGPT | `/chat/completions` | bearer token; `max_completion_tokens`; `seed`; `response_format` for JSON |
| Gemini | `/models/{model}:generateContent` | `x-goog-api-key` header; `systemInstruction`; assistant role is `model`; `seed` and `responseMimeType` in `generationConfig` |)-",
  example = r"-(req <- .ap_build_request(llm_provider("gemini", api_key = "x"), list(list(role = "user", content = "Hi")))
req$url)-"
)

FUNCTIONS[[".ap_parse_response"]] <- list(
  internal = TRUE,
  summary = r"-(Turns a provider's reply into the same shape for every API.)-",
  args = c(p = r"-(From [`llm_provider`](llm_provider).)-", json = r"-(The parsed JSON reply.)-"),
  value = r"-(`list(text, finish, tokens_in, tokens_out)`. `finish` is `"stop"` for a complete reply and `"length"` when it was cut off by `max_tokens`; other values (e.g. `"refusal"`, `"blocked:SAFETY"`) are passed through.)-",
  details = r"-(Gemini's thinking tokens are counted in `tokens_out`, since they are billed as output.)-",
  example = r"-(# used inside .ap_request())-"
)

FUNCTIONS[[".ap_mock_reply"]] <- list(
  internal = TRUE,
  summary = r"-(Offline stand-in for an API, used by `llm_provider("mock")`.)-",
  args = c(p = r"-(The mock provider.)-", messages = r"-(Conversation so far.)-",
           system = r"-(Ignored.)-", json = r"-(In JSON mode, answers batched rewrite requests.)-"),
  value = r"-(Same shape as [`.ap_parse_response`](ap_parse_response): a short echo of the last message, or in JSON mode `{"rewrites": [...]}` with `"[mock rewrite] "` before each text.)-",
  details = r"-(Lets you run the whole pipeline for free to check settings and files before paying for real requests.)-",
  example = r"-(llm_chat(llm_provider("mock"), "Hello")$text)-"
)

FUNCTIONS[[".ap_classify_error"]] <- list(
  internal = TRUE,
  summary = r"-(Decides what to do about a failed request.)-",
  args = c(status = r"-(HTTP status code.)-", body = r"-(Response body.)-",
           headers = r"-(Response headers (for `retry-after`).)-"),
  value = r"-(`list(type, message, wait)`, where `wait` is the server's suggested wait in seconds (or `NA`).)-",
  details = r"-(| `type` | Meaning | What happens |
|---|---|---|
| `retry` | rate limit, overload, server error | wait and try again |
| `quota` | out of credits or daily quota | stop the run; resume later |
| `auth` | bad or missing API key | stop the run |
| `model` | unknown model or endpoint | stop the run |
| `context` | conversation too long for the model | row fails (batch mode trims history) |
| `request` | anything else wrong with the request | row fails |)-",
  example = r"-(.ap_classify_error(429, '{"error": {"code": "insufficient_quota"}}')$type   # "quota")-"
)

# ---- 2_AIPrompter: llm_call.R -------------------------------------------------------------

FUNCTIONS[[".ap_condition"]] <- list(
  internal = TRUE,
  summary = r"-(Creates the error conditions the LLM code raises, so callers can react to each kind.)-",
  args = c(class = r"-(`"llm_fatal"`, `"llm_context"` or `"llm_failed"`.)-",
           message = r"-(Error message.)-", type = r"-(Type from [`.ap_classify_error`](ap_classify_error).)-"),
  value = r"-(A condition object.)-",
  details = r"-(- `llm_fatal`: the run cannot continue (out of credits or quota, bad key, unknown model, or still rate-limited after every retry).
- `llm_context`: the conversation is too long for the model.
- `llm_failed`: this request failed; the next one may work.)-",
  example = r"-(tryCatch(llm_chat(provider, "Hi"), llm_fatal = function(e) message("Stopping: ", conditionMessage(e))))-"
)

FUNCTIONS[[".ap_request"]] <- list(
  internal = TRUE,
  summary = r"-(Sends one request, retrying temporary failures.)-",
  args = c(provider = r"-(From [`llm_provider`](llm_provider).)-", messages = r"-(Conversation.)-",
           system = r"-(Optional system prompt.)-", max_retries = r"-(Retries for temporary failures.)-",
           verbose = r"-(Print retry messages.)-", json = r"-(Ask for a JSON reply.)-"),
  value = r"-(As [`.ap_parse_response`](ap_parse_response).)-",
  details = r"-(Waits as long as the server asks (`retry-after`, or Gemini's `retryDelay`), otherwise backs off exponentially, never more than `AP_MAX_WAIT_SECONDS`. Raises the conditions described in [`.ap_condition`](ap_condition).)-",
  example = r"-(# used by llm_chat())-"
)

FUNCTIONS[["llm_chat"]] <- list(
  internal = FALSE,
  summary = r"-(Sends a conversation to the model and returns the reply, continuing it if it was cut off.)-",
  args = c(provider = r"-(From [`llm_provider`](llm_provider).)-",
           messages = r"-(A character string (one user message), or a list of `list(role, content)`.)-",
           system = r"-(Optional system prompt.)-",
           max_retries = r"-(Retries for rate limits, overload and network errors.)-",
           max_continuations = r"-(How many times to ask the model to continue a reply cut off by `max_tokens`.)-",
           verbose = r"-(Print retry and continuation messages.)-",
           json = r"-(Ask for a JSON reply where the API supports it.)-"),
  value = r"-(`list(text, finish, truncated, tokens_in, tokens_out, continuations)`. `truncated` is `TRUE` if the reply was still cut off after the continuations.)-",
  details = r"-(Raises `llm_fatal`, `llm_context` or `llm_failed` on errors: see [`.ap_condition`](ap_condition).)-",
  example = r"-(r <- llm_chat(llm_provider("claude"), "Say hello in French.")
r$text)-"
)

# ---- 2_AIPrompter: output.R ---------------------------------------------------------------

FUNCTIONS[["results_path"]] <- list(
  internal = TRUE,
  summary = r"-(Path of a run's results file.)-",
  args = c(run_id = r"-(Run name.)-"),
  value = r"-(`0_Data/2_Outputs/results_{run_id}.arrow`.)-",
  example = r"-(results_path("amazon_beauty_claude_v1"))-"
)

FUNCTIONS[["log_path"]] <- list(
  internal = TRUE,
  summary = r"-(Path of a run's log file.)-",
  args = c(run_id = r"-(Run name.)-"),
  value = r"-(`0_Data/3_Logs/log_{run_id}.txt`.)-",
  example = r"-(readLines(log_path("amazon_beauty_claude_v1")))-"
)

FUNCTIONS[[".ap_ipc_write"]] <- list(
  internal = TRUE,
  summary = r"-(Writes an `.arrow` file with whichever function the installed `arrow` version provides.)-",
  args = c(x = r"-(Data frame or Arrow table.)-", path = r"-(File to write.)-",
           `...` = r"-(Passed on, e.g. `compression = "zstd"`.)-"),
  value = r"-(As `arrow::write_ipc_file`.)-",
  details = r"-(Recent `arrow` versions renamed `write_feather` to `write_ipc_file`; this uses the new name when available, so neither old nor new versions print warnings.)-",
  example = r"-(.ap_ipc_write(mtcars, "mtcars.arrow"))-"
)

FUNCTIONS[[".ap_ipc_read"]] <- list(
  internal = TRUE,
  summary = r"-(Reads an `.arrow` file with whichever function the installed `arrow` version provides.)-",
  args = c(path = r"-(File to read.)-", `...` = r"-(Passed on, e.g. `as_data_frame = FALSE`.)-"),
  value = r"-(As `arrow::read_ipc_file`.)-",
  example = r"-(.ap_ipc_read("mtcars.arrow"))-"
)

FUNCTIONS[["read_arrow"]] <- list(
  internal = FALSE,
  summary = r"-(Reads any `.arrow` file into a data frame.)-",
  args = c(path = r"-(File to read.)-"),
  value = r"-(A data frame.)-",
  example = r"-(df <- read_arrow("0_Data/1_Clean_Data/imdb.arrow"))-"
)

FUNCTIONS[["write_arrow"]] <- list(
  internal = FALSE,
  summary = r"-(Saves a data frame as a compressed `.arrow` file, with optional settings stored inside it.)-",
  args = c(df = r"-(Data frame to save.)-", path = r"-(File to write; folders are created.)-",
           metadata = r"-(Optional list (e.g. settings), stored in the file as JSON.)-"),
  value = r"-(`path`, invisibly.)-",
  details = r"-(Uses zstd compression. Writes to a temporary file and then renames it, so a crash in the middle of a save never leaves a broken file. Read the metadata back with [`read_arrow_metadata`](read_arrow_metadata).)-",
  example = r"-(write_arrow(mtcars, "cars.arrow", list(source = "datasets::mtcars")))-"
)

FUNCTIONS[["read_arrow_metadata"]] <- list(
  internal = FALSE,
  summary = r"-(Reads the settings stored in an `.arrow` file by [`write_arrow`](write_arrow).)-",
  args = c(path = r"-(File to read.)-"),
  value = r"-(A list, or `NULL` if the file has none.)-",
  details = r"-(Clean datasets store the dataset, sample size, seed, rewrite model and instructions. Results files store the run settings and the priming reply.)-",
  example = r"-(read_arrow_metadata(clean_path("imdb"))$instructions)-"
)

FUNCTIONS[["read_results"]] <- list(
  internal = FALSE,
  summary = r"-(Loads the results of a run.)-",
  args = c(run_id_or_path = r"-(A run ID, or the path of a results file.)-"),
  value = r"-(The results data frame: one row per data row, with `id`, the columns the prompts used, `response_1`, `response_2`, `finish_1`, `finish_2`, `status`, `error`, `tokens_in`, `tokens_out`, `model` and `timestamp`.)-",
  example = r"-(res <- read_results("amazon_beauty_claude_v1")
table(res$status))-"
)

FUNCTIONS[["write_results"]] <- list(
  internal = FALSE,
  summary = r"-(Exports results in another format, chosen by the file extension.)-",
  args = c(results = r"-(Results data frame.)-", file = r"-(Output path; folders are created.)-"),
  value = r"-(`file`, invisibly.)-",
  details = r"-(| Extension | Format |
|---|---|
| `.csv` | spreadsheet-friendly |
| `.rds` | R's own format (exact types) |
| `.txt`, `.md` | readable transcript, one block per row |
| `.arrow`, `.feather`, `.parquet` | columnar formats for R, Python and others |)-",
  example = r"-(res <- read_results("amazon_beauty_claude_v1")
write_results(res, "0_Data/2_Outputs/amazon_beauty_claude_v1.csv")
write_results(res, "0_Data/2_Outputs/amazon_beauty_claude_v1.txt"))-"
)

FUNCTIONS[[".ap_transcript"]] <- list(
  internal = TRUE,
  summary = r"-(Formats results as a readable transcript.)-",
  args = c(results = r"-(Results data frame.)-"),
  value = r"-(Character vector of lines: for each row, its id, status, inputs, both responses and any error.)-",
  example = r"-(writeLines(.ap_transcript(head(res, 2))))-"
)

FUNCTIONS[[".ap_log"]] <- list(
  internal = TRUE,
  summary = r"-(Appends time-stamped lines to a log file.)-",
  args = c(path = r"-(Log file, or `NULL` to do nothing.)-", `...` = r"-(Text, pasted together; may contain line breaks.)-"),
  value = r"-(Nothing useful (called for its effect).)-",
  example = r"-(.ap_log(log_path("test"), "Something happened"))-"
)

FUNCTIONS[[".ap_format_settings"]] <- list(
  internal = TRUE,
  summary = r"-(Formats a list of settings as readable `name: value` lines for the logs.)-",
  args = c(settings = r"-(Named list.)-"),
  value = r"-(Character vector of lines; multi-line values (such as prompts) are indented below their name.)-",
  example = r"-(.ap_format_settings(list(model = "m", seed = NULL)))-"
)

# ---- 2_AIPrompter: prompter.R ----------------------------------------------------------------

FUNCTIONS[["prompter_prompts"]] <- list(
  internal = FALSE,
  summary = r"-(Bundles the priming message and the two per-row prompts.)-",
  args = c(priming = r"-(Setup message sent at the start of each conversation, or `NULL` for none.)-",
           prompt_1 = r"-(First prompt for each row, e.g. `"The review is [transformed_review]"`.)-",
           prompt_2 = r"-(Second prompt for each row, e.g. `"Our model thinks this customer's rating was [rating_class]."`.)-"),
  value = r"-(An object of class `prompter_prompts`.)-",
  details = r"-(Write `[column_name]` wherever a value from the row should go. Brackets that don't name a column of the data are left as written, with a warning.)-",
  example = r"-(prompts <- prompter_prompts(
  priming  = "You will read product reviews one at a time.",
  prompt_1 = "The review is: [transformed_review]",
  prompt_2 = "Our model thinks this customer's rating was [rating_class]. How likely now?"))-"
)

FUNCTIONS[["extract_probability"]] <- list(
  internal = FALSE,
  summary = r"-(Pulls a probability out of each reply: the first number from 0 to 100.)-",
  args = c(text = r"-(Character vector of replies.)-"),
  value = r"-(Numeric vector, `NA` where a reply has no number from 0 to 100.)-",
  details = r"-(Accepts `70`, `70%` or `72.5`, and skips numbers above 100. It takes the first number, so replies should start with the probability, as the template's priming asks. Pass it to [`run_prompter`](run_prompter) as `extract = extract_probability`; the results go in `extracted_1` and `extracted_2`.)-",
  example = r"-(extract_probability(c("70", "I'd say 85%.", "Probability: 72.5", "no idea"))
#> 70.0 85.0 72.5   NA)-"
)

FUNCTIONS[[".ap_bind"]] <- list(
  internal = TRUE,
  summary = r"-(Stacks two data frames even when their columns differ.)-",
  args = c(a = r"-(First data frame.)-", b = r"-(Second data frame.)-"),
  value = r"-(The rows of `a` then `b`, with columns missing from either filled with `NA`.)-",
  details = r"-(Lets a run resume from a results file saved by an older version of the code, without `extracted_1` or `extracted_2`.)-",
  example = r"-(.ap_bind(data.frame(x = 1), data.frame(x = 2, y = "a")))-"
)

FUNCTIONS[[".ap_placeholders"]] <- list(
  internal = TRUE,
  summary = r"-(Lists the `[column]` placeholders in a prompt.)-",
  args = c(prompt = r"-(Prompt text, or `NULL`.)-"),
  value = r"-(Character vector of column names.)-",
  example = r"-(.ap_placeholders("The review is [review], rated [rating]")   # "review" "rating")-"
)

FUNCTIONS[[".ap_fill"]] <- list(
  internal = TRUE,
  summary = r"-(Replaces each `[column]` in a prompt with that column's value for one row.)-",
  args = c(prompt = r"-(Prompt text.)-", row = r"-(Named list of values.)-"),
  value = r"-(The filled-in prompt.)-",
  example = r"-(.ap_fill("Rated [rating]", list(rating = "5"))   # "Rated 5")-"
)

FUNCTIONS[[".ap_msg"]] <- list(
  internal = TRUE,
  summary = r"-(Creates one conversation message.)-",
  args = c(role = r"-(`"user"` or `"assistant"`.)-", content = r"-(Message text.)-"),
  value = r"-(`list(role, content)`.)-",
  example = r"-(.ap_msg("user", "Hello"))-"
)

FUNCTIONS[["run_prompter"]] <- list(
  internal = FALSE,
  summary = r"-(Step 2: runs the priming / prompt 1 / prompt 2 conversation over every row of a data frame and saves the replies.)-",
  args = c(data = r"-(Data frame, e.g. from [`load_clean_data`](load_clean_data). Any columns; the prompts pick what they need with `[column]` placeholders.)-",
           prompts = r"-(From [`prompter_prompts`](prompter_prompts).)-",
           provider = r"-(From [`llm_provider`](llm_provider); set the model, seed and temperature there.)-",
           run_id = r"-(Names the files `results_{run_id}.arrow` and `log_{run_id}.txt`. Reuse it to resume. `NULL` saves nothing.)-",
           mode = r"-(`"single"` (default) or `"batch"`; see Details.)-",
           id_col = r"-(Column identifying rows (default `"id"`); row numbers are used if it doesn't exist.)-",
           dataset = r"-(Dataset name, recorded in the log.)-",
           resume = r"-(`TRUE` (default) continues an existing run. `FALSE` starts over; the old files are kept with an `_old_<time>` suffix.)-",
           max_continuations = r"-(How many times to ask the model to continue a reply cut off by `max_tokens`.)-",
           max_consecutive_failures = r"-(Stop after this many rows fail in a row (e.g. the service is down).)-",
           max_retries = r"-(Retries per request for rate limits and server errors.)-",
           delay = r"-(Seconds to wait between rows, for low rate limits.)-",
           extract = r"-(Optional function applied to each reply, e.g. [`extract_probability`](extract_probability); its results go in `extracted_1` and `extracted_2`. `NULL` (default) leaves them empty.)-",
           verbose = r"-(Print progress.)-"),
  value = r"-(Invisibly, the results data frame for every row done so far (see [`read_results`](read_results)). `status` is `"ok"`, `"truncated"` (a reply was still cut off) or `"error"`.)-",
  details = r"-(**Modes**

- `single`: each row is its own conversation: priming, prompt 1, reply, prompt 2, reply. The priming reply is fetched once and reused for every row.
- `batch`: one conversation for all rows: priming, then prompt 1 and prompt 2 for each row, with the history of earlier rows. Every request resends the history, so cost grows quickly with the number of rows; when the history gets longer than the model allows, the oldest rows are dropped from it.

**Saving and resuming**

Results are saved after every row, with the settings and priming reply stored in the file. Running again with the same `run_id` skips finished rows (in batch mode it rebuilds the history from them) and retries failed ones. If the dataset, mode, model, temperature, seed, `max_tokens` or prompts differ from the saved run, it stops instead of mixing results; use a new `run_id` or `resume = FALSE`.

**Errors**

Running out of credits or quota, a bad key or an unknown model stops the run, with the reason in the log. Other failures mark the row as `error` and move on.)-",
  example = r"-(results <- run_prompter(load_clean_data("amazon_All_Beauty"), prompts,
                        llm_provider("claude", seed = 42),
                        run_id = "amazon_beauty_claude_v1", mode = "single"))-"
)

FUNCTIONS[["prompt_one"]] <- list(
  internal = FALSE,
  summary = r"-(Runs the conversation for a single observation, e.g. to test prompts.)-",
  args = c(row = r"-(Named list (or one-row data frame) with the columns the prompts use.)-",
           prompts = r"-(From [`prompter_prompts`](prompter_prompts).)-",
           provider = r"-(From [`llm_provider`](llm_provider).)-",
           run_id = r"-(`NULL` (default) saves nothing.)-",
           `...` = r"-(Other [`run_prompter`](run_prompter) options, e.g. `mode`.)-"),
  value = r"-(A one-row results data frame.)-",
  example = r"-(one <- prompt_one(list(transformed_review = "Great value.", rating = 5), prompts,
                  llm_provider("mock"))
one$response_2)-"
)

FUNCTIONS[["load_settings"]] <- list(
  internal = FALSE,
  summary = r"-(Loads your settings for [build_dataset.R](Script-build_dataset) and [run_prompter.R](Script-run_prompter), so you never edit the scripts.)-",
  args = c(env = r"-(Where to put the settings; by default, the script that calls it.)-",
           file = r"-(Settings file to use; `NULL` (default) picks one as described below.)-"),
  value = r"-(Invisibly, the path of the settings file used.)-",
  details = r"-(Which file is used:

1. a `.R` path given after the script name: `Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R`;
2. otherwise the `AI_LEARNING_SETTINGS` environment variable;
3. otherwise `config/settings.R`, which is created from `config/settings.example.R` the first time.

The template is loaded first, then your file, so any setting your file doesn't define keeps the template's value. A file that still sets a single `PROVIDER` (from before `MODELS`) has it turned into `MODELS`. Relative paths are read from the repo folder. `config/settings*.R` files (except the template) are ignored by git. See [Configuration](Configuration#your-settings).)-",
  example = r"-(load_settings()
RUN_ID
Sys.setenv(AI_LEARNING_SETTINGS = "config/settings_haiku.R"); load_settings())-"
)

FUNCTIONS[["run_models"]] <- list(
  internal = FALSE,
  summary = r"-(Runs the same rows and prompts on several models, one after another or all at once, one run each.)-",
  args = c(data = r"-(Data frame, e.g. from [`load_clean_data`](load_clean_data).)-",
           prompts = r"-(From [`prompter_prompts`](prompter_prompts).)-",
           providers = r"-(Named list of [`llm_provider`](llm_provider), e.g. `list(haiku = llm_provider("claude", model = "claude-haiku-5-5"))`. Names may use letters, digits, `_`, `-` and `.`. A single provider also works.)-",
           run_id = r"-(Start of each run's name: model `haiku` with `run_id = "pilot"` saves `results_pilot_haiku.arrow`.)-",
           parallel = r"-(`FALSE` (default): one model after another. `TRUE`: all at the same time, one R process per model.)-",
           verbose = r"-(Print progress and the summary.)-",
           `...` = r"-(Passed to [`run_prompter`](run_prompter), e.g. `mode`, `dataset`, `delay`, `extract`.)-"),
  value = r"-(Invisibly, a named list of results data frames, one per model. `attr(, "summary")` is a table with each model's `run_id`, rows `ok`, `truncated` and `error`, `tokens_in`, `tokens_out` and why it `stopped`.)-",
  details = r"-(Each model's run resumes on its own, exactly as [`run_prompter`](run_prompter) does. A model that stops (out of credits, bad or missing key) or fails doesn't stop the others.

In parallel, each model runs in a separate R process (`parallel::makeCluster`, which also works on Windows) that loads the project's functions first. Messages from those processes only show in a terminal, so follow progress in each run's log file, which gets a line per row. Different providers have separate rate limits, so running them side by side takes about as long as the slowest one.)-",
  example = r"-(models <- list(a = llm_provider("mock"), b = llm_provider("mock", seed = 1))
out <- run_models(load_clean_data("amazon_All_Beauty")[1:5, ], prompts, models,
                  run_id = "try", parallel = TRUE)
attr(out, "summary"))-"
)

FUNCTIONS[[".ap_run_job"]] <- list(
  internal = TRUE,
  summary = r"-(Runs one model's share of [`run_models`](run_models).)-",
  args = c(job = r"-(List with `name`, `data`, `prompts`, `provider`, `run_id` and `args` (more arguments for [`run_prompter`](run_prompter)).)-",
           verbose = r"-(Print progress.)-"),
  value = r"-(The results data frame from [`run_prompter`](run_prompter). An unexpected error is returned as an empty data frame with the message in `attr(, "stopped")`, so the other models carry on.)-",
  example = r"-(.ap_run_job(list(name = "mock", data = data.frame(id = 1, review = "ok"),
                 prompts = prompter_prompts(NULL, "[review]", "Sure?"),
                 provider = llm_provider("mock"), run_id = NULL, args = list())))-"
)

FUNCTIONS[["auc"]] <- list(
  internal = FALSE,
  summary = r"-(Area under the ROC curve: how well a score ranks positives above negatives.)-",
  args = c(score = r"-(Numeric scores, e.g. the first guesses.)-",
           positive = r"-(`TRUE`/`FALSE` for each score: the right answer.)-",
           weight = r"-(Optional weight per row (stratified datasets): each positive/negative pair counts by the product of their weights.)-"),
  value = r"-(The chance that a random positive scores higher than a random negative, ties counting half: 0.5 is chance, 1 is a perfect ranking. `NA` if either group is empty. Rows with a missing score are left out.)-",
  example = r"-(auc(c(90, 80, 30, 60), c(TRUE, TRUE, FALSE, FALSE))
#> 1)-"
)

FUNCTIONS[["update_weight"]] <- list(
  internal = FALSE,
  summary = r"-(How much of the way toward what it was told the second guess moved.)-",
  args = c(first = r"-(First guesses, 0-100.)-", second = r"-(Second guesses, 0-100.)-",
           told_high = r"-(`TRUE` where "our model" said high (target 100), `FALSE` where it said low (target 0).)-"),
  value = r"-(`(second - first) / (target - first)`: 0 = didn't move, 1 = moved all the way, 0.5 = halfway, below 0 = moved away. `NA` where the first guess already equals the target or a guess is missing.)-",
  example = r"-(update_weight(first = c(60, 60, 30), second = c(80, 100, 40), told_high = c(TRUE, TRUE, FALSE))
#> 0.5000000 1.0000000 -0.3333333)-"
)

FUNCTIONS[["analysis_rows"]] <- list(
  internal = FALSE,
  summary = r"-(Reads one run's results and tidies them for analysis.)-",
  args = c(run_id = r"-(The run, e.g. `"test_haiku"`.)-",
           model = r"-(Name to put in the `model` column; defaults to `run_id`.)-"),
  value = r"-(Data frame: `model`, `run_id`, `id`, `rating_class`, `high` (`TRUE`/`FALSE`), `first`, `second`, `status`, `tokens_in`, `tokens_out`, `timestamp` and `update` (from [`update_weight`](update_weight)).)-",
  details = r"-(Uses `extracted_1` and `extracted_2`; for runs made without `EXTRACT`, it pulls the numbers out of the replies with [`extract_probability`](extract_probability). Stops if the results have no `rating_class` column, since the right answers are then unknown.)-",
  example = r"-(rows <- analysis_rows("test_haiku", "haiku")
table(rows$high, rows$first > 50))-"
)

FUNCTIONS[["summarise_model"]] <- list(
  internal = FALSE,
  summary = r"-(One row of measures for one model.)-",
  args = c(rows = r"-(One model's rows from [`analysis_rows`](analysis_rows).)-",
           spend = r"-(Dollars spent on the run, optional; adds cost per 1,000 rows and rows per $10.)-"),
  value = r"-(One-row data frame. If `rows` has a `weight` column (a [stratified dataset](Script-build_stratified_dataset)), the quality measures are weighted so they describe the population; counts, tokens, time and cost are not. Columns:

| Column | Meaning |
|---|---|
| `rows`, `parsed_first`, `parsed_second` | rows, and the share with a number found in each reply |
| `share_high` | share of reviews that were high: the accuracy you'd get by always saying high |
| `mean_first_high`, `mean_first_low` | average first guess for high and for low reviews |
| `auc_first` | how well the first guess ranks high above low reviews ([`auc`](auc)) |
| `accuracy_first` | share of first guesses on the right side of 50 (50 counts half) |
| `brier_first`, `brier_second` | mean squared error of each guess as a probability; 0 is perfect, always answering 50 scores 0.25 |
| `update_told_high`, `update_told_low` | median [`update_weight`](update_weight) when told high and when told low |
| `adopted` | share of second guesses within 5 points of what it was told (100 or 0) |
| `moved_away` | share of second guesses that moved away from what it was told |
| `tokens_in_per_row`, `tokens_out_per_row` | average tokens per row |
| `minutes` | time from the first row's timestamp to the last |
| `spend`, `cost_per_1000_rows`, `rows_per_10_dollars` | when `spend` is given |)-",
  example = r"-(summarise_model(analysis_rows("test_haiku", "haiku"), spend = 0.20))-"
)

FUNCTIONS[["analyse_runs"]] <- list(
  internal = FALSE,
  summary = r"-(Analyses several runs, prints a summary and saves tables and charts.)-",
  args = c(runs = r"-(Named character vector, model name to run ID, e.g. `c(haiku = "test_haiku", gpt = "test_gpt")`.)-",
           name = r"-(Output folder: `0_Data/4_Analysis/{name}/`.)-",
           spend = r"-(Optional named numeric vector of dollars spent per model, e.g. `c(haiku = 0.20)`.)-",
           stars = r"-(Optional data frame with `id` and `rating`, usually `load_clean_data(DATASET)`, for the per-star table and chart. If it has a `weight` column (a [stratified dataset](Script-build_stratified_dataset)), the summary is weighted.)-",
           charts = r"-(Save the charts.)-",
           verbose = r"-(Print the summary.)-"),
  value = r"-(Invisibly, the summary from [`summarise_model`](summarise_model), one row per model, with every tidy row in `attr(, "rows")`.)-",
  details = r"-(Runs without a results file are skipped with a message. Saves `summary.csv`, `by_stars.csv` (the measures for each star rating, when star ratings are available), `rows.csv`, `first_vs_second.png` ([`plot_first_vs_second`](plot_first_vs_second)), `measures.png` ([`plot_measures`](plot_measures)) and, when star ratings are available, `first_guess_by_stars.png` ([`plot_by_stars`](plot_by_stars)).)-",
  example = r"-(a <- analyse_runs(c(haiku = "test_haiku", gpt = "test_gpt"), name = "test",
                  spend = c(haiku = 0.20, gpt = 0.73), stars = load_clean_data("amazon_All_Beauty"))
View(a))-"
)

FUNCTIONS[["plot_first_vs_second"]] <- list(
  internal = FALSE,
  summary = r"-(Chart: each model's first guess against its second, coloured by what it was told.)-",
  args = c(rows = r"-(Tidy rows from [`analysis_rows`](analysis_rows), for one or more models.)-",
           file = r"-(PNG file to write.)-"),
  value = r"-(Nothing; writes the PNG.)-",
  details = r"-(One panel per model. Points on the dashed diagonal didn't move; blue points (told high) above it and orange points (told low) below it moved toward what they were told. Points are jittered slightly so identical answers don't hide each other.)-",
  example = r"-(plot_first_vs_second(attr(a, "rows"), "first_vs_second.png"))-"
)

FUNCTIONS[["plot_measures"]] <- list(
  internal = FALSE,
  summary = r"-(Chart: ranking, accuracy and updating for all models side by side.)-",
  args = c(summary = r"-(Summary from [`analyse_runs`](analyse_runs).)-",
           file = r"-(PNG file to write.)-"),
  value = r"-(Nothing; writes the PNG.)-",
  details = r"-(Three panels with the models down the side: `auc_first`, `accuracy_first` (with a dashed line at the share of high reviews, the accuracy of always saying high), and `update_told_high` / `update_told_low`.)-",
  example = r"-(plot_measures(a, "measures.png"))-"
)

FUNCTIONS[["plot_by_stars"]] <- list(
  internal = FALSE,
  summary = r"-(Chart: each model's average first guess for each star rating.)-",
  args = c(rows = r"-(Tidy rows with a `stars` column, as [`analyse_runs`](analyse_runs) adds.)-",
           file = r"-(PNG file to write.)-"),
  value = r"-(Nothing; writes the PNG.)-",
  details = r"-(One panel per model, with a dashed line between 2 and 3 stars, where "high" starts, and the number of reviews at each rating. Shows whether a model separates 2- from 3-star reviews, where the high/low line falls.)-",
  example = r"-(plot_by_stars(attr(a, "rows"), "first_guess_by_stars.png"))-"
)

FUNCTIONS[[".an_png"]] <- list(
  internal = TRUE,
  summary = r"-(Opens a PNG file with the charts' shared style.)-",
  args = c(file = r"-(PNG file.)-", width = r"-(Width in inches.)-", height = r"-(Height in inches.)-"),
  value = r"-(Nothing; opens the device (200 dpi) and sets colours and margins.)-",
  example = r"-(.an_png("chart.png", 6, 4); plot(1:10); dev.off())-"
)

FUNCTIONS[[".an_grid"]] <- list(
  internal = TRUE,
  summary = r"-(Draws light grid lines.)-",
  args = c(at_x = r"-(Positions of vertical lines.)-", at_y = r"-(Positions of horizontal lines.)-"),
  value = r"-(Nothing; draws on the current plot.)-",
  example = r"-(plot(NA, xlim = c(0, 100), ylim = c(0, 100)); .an_grid(seq(0, 100, 25), seq(0, 100, 25)))-"
)

FUNCTIONS[[".ap_effort"]] <- list(
  internal = TRUE,
  summary = r"-(Checks a thinking effort level and moves it to the nearest level the API takes.)-",
  args = c(effort = r"-(The level asked for, or `NULL`.)-",
           style = r"-(How the provider takes effort, from `AP_PROVIDERS`: `"anthropic"`, `"reasoning_effort"`, `"openrouter"`, `"gemini"` or `"none"`.)-",
           provider_name = r"-(Provider name, for messages.)-"),
  value = r"-(The level to send, or `NULL`. Stops for a level not in `AP_EFFORT_LEVELS`; for a level the API doesn't take (from `AP_EFFORT_SUPPORTED`), uses the nearest one and says so.)-",
  example = r"-(.ap_effort("none", "anthropic", "claude")
#> claude doesn't take effort "none"; using "low".
#> "low")-"
)

FILES[["1_Data_Cleaning/1_Functions/stratified.R"]] <- r"-(Step 1, stratified alternative: pilot spreads, Neyman and other allocations, and the stratified build.)-"
FILES[["1_Data_Cleaning/build_stratified_dataset.R"]] <- r"-(Step 1, stratified alternative: the script you run.)-"

FUNCTIONS[["pilot_spread"]] <- list(
  summary = r"-(Spread (standard deviation) of a measure inside each stratum, from a pilot run of step 2. Neyman allocation uses it.)-",
  args = c(run_id = r"-(The pilot's run ID. Every `results_{run_id}_*.arrow` (one per model) is used, or `results_{run_id}.arrow` for a single-model run.)-",
           dataset = r"-(The clean dataset the pilot ran on; each row's stratum comes from it.)-",
           strata = r"-(Column of that dataset defining the strata. Default `"rating"`.)-",
           measure = r"-(`"first"` (default) or `"second"` guess, or `"first_error"` / `"second_error"`, the squared error of the guess as a probability.)-"),
  value = r"-(A data frame with `stratum`, `sd`, `n_pilot` (rows in the pilot) and `models`. `sd` pools the models: the square root of their average variance.)-",
  example = r"-(pilot_spread("test", "amazon_All_Beauty")
#>   stratum    sd n_pilot models
#>         1 11.73     147      6
#>         3 30.49      90      6   ...)-"
)

FUNCTIONS[[".strat_label"]] <- list(
  internal = TRUE,
  summary = r"-(Stratum labels as text, with numbers written without trailing zeros (`5.0` becomes `"5"`), so ratings match across files.)-",
  args = c(x = r"-(Values of the strata column.)-"),
  value = r"-(Character vector.)-"
)

FUNCTIONS[["allocate_strata"]] <- list(
  summary = r"-(Splits a sample of `n` rows between strata.)-",
  args = c(share = r"-(Named numeric: each stratum's share of the population.)-",
           n = r"-(Total rows.)-",
           method = r"-(`"neyman"` (rows proportional to share × sd), `"proportional"`, `"equal"`, or named counts such as ``c(`2` = 400, `3` = 600)``.)-",
           sd = r"-(Named numeric: the spread in each stratum, for `"neyman"` (from [`pilot_spread`](pilot_spread)).)-",
           min_n = r"-(At least this many rows per stratum, or all it has if fewer. Default 30.)-",
           max_n = r"-(Named numeric: rows available in each stratum. A stratum that reaches it keeps it, and the others share the rest in the same proportions.)-"),
  value = r"-(Named integer counts that add up to `n` (except for your own counts, which are used as given). Stops if there aren't enough rows.)-",
  example = r"-(allocate_strata(c(`1` = .147, `2` = .05, `3` = .09, `4` = .115, `5` = .598), 1000, "neyman",
                sd = c(`1` = 11.7, `2` = 19.5, `3` = 30.5, `4` = 19.1, `5` = 11.2))
#>   1   2   3   4   5
#> 120  68 192 153 467)-"
)

FUNCTIONS[["build_stratified_dataset"]] <- list(
  summary = r"-(Builds a stratified clean dataset from one or more raw datasets, and saves it as `0_Data/1_Clean_Data/{name}.arrow` with `source`, `stratum` and `weight` columns. What [build_stratified_dataset.R](Script-build_stratified_dataset) runs.)-",
  args = c(name = r"-(Name of the new dataset; not the name of a raw dataset.)-",
           sources = r"-(One or more raw datasets, e.g. `c("amazon_All_Beauty", "amazon_Software")`.)-",
           provider = r"-(Rewrite model, as in [`build_dataset`](build_dataset); `NULL` skips the rewrite.)-",
           instructions = r"-(Rewrite instructions.)-",
           batch_size = r"-(Reviews per rewrite request.)-",
           n = r"-(Rows in the sample. Default 1000.)-",
           allocation = r"-(`"neyman"` (default), `"proportional"`, `"equal"`, or named counts per stratum. See [`allocate_strata`](allocate_strata).)-",
           pilot = r"-(For Neyman: `list(run_id = ..., dataset = ...)`, the earlier step 2 run.)-",
           measure = r"-(What Neyman uses from the pilot; see [`pilot_spread`](pilot_spread). Default `"first"`.)-",
           strata = r"-(Column defining the strata, after cleaning. Default `"rating"`.)-",
           by_source = r"-(`TRUE`: separate strata for each source. Default `FALSE`.)-",
           pool = r"-(Rows read from each raw dataset to sample from. Default 20000.)-",
           min_n = r"-(At least this many rows per stratum. Default 30.)-",
           seed = r"-(For the pools and the sample. Default 42.)-",
           verbose = r"-(Print progress and the allocation.)-"),
  value = r"-(The clean data frame, invisibly. Ids are `{source}:{row in the raw file}`. The weight of a row is W_h / (n_h / n): its stratum's population share over its sample share, averaging 1.)-",
  details = r"-(Population shares come from the pools: each pool row stands for (rows in its raw file / rows read), so a bigger source counts for more. The allocation table is printed, written to the build log and stored in the file's metadata.)-"
)

FUNCTIONS[[".rewrite_and_save"]] <- list(
  internal = TRUE,
  summary = r"-(Rewrites the reviews (if a provider is given) and saves the clean dataset. Shared by [`build_dataset`](build_dataset) and [`build_stratified_dataset`](build_stratified_dataset).)-",
  args = c(clean = r"-(The cleaned sample.)-", name = r"-(Dataset name, for the file names.)-",
           provider = r"-(Rewrite model or `NULL`.)-", instructions = r"-(Rewrite instructions.)-",
           batch_size = r"-(Reviews per request.)-", log_file = r"-(Build log.)-",
           meta = r"-(List stored in the file's metadata.)-", verbose = r"-(Print progress.)-"),
  value = r"-(The data frame, invisibly. If the rewrite stops early (quota, Ctrl+C), nothing is saved yet and progress is kept for the next run.)-"
)

FUNCTIONS[[".wmean"]] <- list(internal = TRUE, summary = r"-(Weighted mean, ignoring NAs.)-",
  args = c(x = r"-(Values.)-", w = r"-(Weights.)-"), value = r"-(A number, or NA.)-")
FUNCTIONS[[".wmedian"]] <- list(internal = TRUE, summary = r"-(Weighted median, ignoring NAs.)-",
  args = c(x = r"-(Values.)-", w = r"-(Weights.)-"), value = r"-(A number, or NA.)-")
