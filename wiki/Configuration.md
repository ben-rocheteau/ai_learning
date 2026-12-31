# Configuration

Settings live in files, not in the code you run: the `config/` folder at the root of the repo, and
the two `config.R` helper files. You never need to edit the scripts themselves.

## Your settings

Everything you choose for a run is in `config/settings.R`: the dataset, sample size, rewrite model,
run ID, model, prompts and so on. Git ignores that file, so your settings can't be committed by
accident.

- The first time [build_dataset.R](Script-build_dataset) or [run_prompter.R](Script-run_prompter)
  runs, it creates `config/settings.R` from the committed template `config/settings.example.R`.
- Edit `config/settings.R`, then Source the script again.
- Any setting missing from your file keeps the template's value, so you can also keep only the
  lines you change. Settings added to the template later reach you the same way.

To keep several sets of settings, e.g. one per model, save each as `config/settings_<name>.R`
(also ignored by git) and choose one, from a terminal:

```bash
Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R
```

or in RStudio, before clicking **Source**:

```r
Sys.setenv(AI_LEARNING_SETTINGS = "config/settings_haiku.R")
```

The scripts load the file with [`load_settings`](load_settings).

## API keys

Copy `config/api_keys.example.env` to `config/api_keys.env` and fill in the keys you need. The
file is git-ignored, so your keys never reach GitHub.

```
ANTHROPIC_API_KEY=...
OPENAI_API_KEY=...
GEMINI_API_KEY=...
META_API_KEY=...
OPENROUTER_API_KEY=...
KAGGLE_USERNAME=...
KAGGLE_KEY=...
```

| Key | Used for | Where to get it |
|---|---|---|
| `GEMINI_API_KEY` | step 1 rewrite; step 2 with Gemini | [Google AI Studio](https://aistudio.google.com/apikey) |
| `ANTHROPIC_API_KEY` | step 2 with Claude | [Claude Console](https://console.anthropic.com/) |
| `OPENAI_API_KEY` | step 2 with ChatGPT | [OpenAI platform](https://platform.openai.com/api-keys) |
| `META_API_KEY` | step 2 with Meta's Muse Spark (`MODEL_API_KEY` also works) | [Meta Model API](https://ai.developer.meta.com/docs/) |
| `OPENROUTER_API_KEY` | step 2 with Llama | [OpenRouter](https://openrouter.ai/settings/keys) |
| `KAGGLE_USERNAME`, `KAGGLE_KEY` | IMDB download, if Kaggle asks you to log in | Kaggle > Settings > API |

The scripts load the file automatically (in the prompter's [`config.R`](File-config-prompter)).
Empty lines are ignored, and keys already set elsewhere, e.g. in `~/.Renviron`, still work.
[`llm_provider`](llm_provider) stops with a message naming the missing key if it can't find one.

## Datasets

`config/datasets.R` defines what [`build_dataset`](build_dataset) keeps from each kind of dataset:

```r
DATASETS <- list(
  amazon = list(
    columns = c(review = "text", rating = "rating", title = "title",
                product_id = "parent_asin", verified_purchase = "verified_purchase",
                helpful_vote = "helpful_vote"),
    high_rating = function(rating) as.numeric(rating) > 2.5,   # 3, 4 or 5 stars
    n_rows = 1000,
    seed = 42
  ),
  imdb = list(
    columns = c(review = "review", rating = "sentiment"),
    high_rating = function(rating) rating == "positive",
    n_rows = 1000,
    seed = 42
  )
)
```

| Field | Meaning |
|---|---|
| `columns` | Columns to keep, as `new_name = "column in the raw data"`. `review` is required (it is rewritten); `rating` is used as `[rating]` in prompts. Everything else is dropped. |
| `high_rating` | A function of the rating: `TRUE` when it counts as high. It fills the `rating_class` column (`"high"` or `"low"`), used as `[rating_class]` in prompts. |
| `n_rows` | Size of the seeded random sample. `NULL` keeps every row, which is slow and costly for big Amazon categories. `N_ROWS` in `config/settings.R` overrides it. |
| `seed` | Seed for the sample, so the same rows are picked every time. |

Every Amazon category (`amazon_All_Beauty`, `amazon_Software`, ...) uses the `amazon` entry. To add a
new kind of dataset, add an entry here, and teach [`raw_path`](raw_path) and
[`load_raw_dataset`](load_raw_dataset) where its raw file is and how to read it.

## Script settings

What each script reads from `config/settings.R`:

| Script | Settings |
|---|---|
| [build_dataset.R](Script-build_dataset) | `DATASET`, `N_ROWS`, `REWRITER` (model), `REWRITE_INSTRUCTIONS`, `BATCH_SIZE` |
| [build_stratified_dataset.R](Script-build_stratified_dataset) | `STRAT_NAME`, `STRAT_SOURCES`, `STRAT_N`, `STRAT_ALLOCATION`, `STRAT_MEASURE`, `STRAT_PILOT`, `STRAT_BY`, `STRAT_BY_SOURCE`, `STRAT_MIN`, `STRAT_POOL`, `STRAT_SEED`, plus `REWRITER`, `REWRITE_INSTRUCTIONS`, `BATCH_SIZE` |
| [run_prompter.R](Script-run_prompter) | `DATASET`, `RUN_ID`, `MODE`, `MAX_ROWS`, `DELAY`, `MODELS` (each model's temperature, seed, max tokens), `PARALLEL`, `PROMPTS`, `EXTRACT` |
| [analyze_results.R](Script-analyze_results) | uses `DATASET`, `RUN_ID` and the names in `MODELS`; `SPEND` (optional dollars per model, for cost per row) |

## Default models and limits

In `2_AIPrompter/1_Functions/config.R` ([page](File-config-prompter)):

| Setting | Default | Meaning |
|---|---|---|
| `AP_PROVIDERS$claude$model` | `claude-sonnet-5-6` | used when `llm_provider("claude")` has no `model` (cheaper: `claude-haiku-5-5`) |
| `AP_PROVIDERS$chatgpt$model` | `gpt-6.1-terra` | same for ChatGPT |
| `AP_PROVIDERS$gemini$model` | `gemini-flash-latest` | same for Gemini (step 1 uses `gemini-flash-lite-latest`, set in `build_dataset.R`) |
| `AP_PROVIDERS$meta$model` | `muse-spark-1.1` | same for Meta's API, at `api.meta.ai` |
| `AP_PROVIDERS$llama$model` | `meta-llama/llama-3.3-70b-instruct` | same for Llama, through OpenRouter |
| `AP_MAX_RETRIES` | `5` | retries for rate limits, overload and network errors |
| `AP_MAX_WAIT_SECONDS` | `120` | longest single wait between retries |
| `AP_TIMEOUT_SECONDS` | `300` | time limit per request |
| `AP_CONTINUE_PROMPT` | "Your previous reply was cut off..." | sent to continue a cut-off reply |

Model names change often: check them against each provider's model list.

## Environment variables

Optional, e.g. in `~/.Renviron`:

| Variable | Effect |
|---|---|
| `AI_LEARNING_DATA_DIR` | Store data, results and logs somewhere other than `<repo>/0_Data`. |
| `AMAZON_2023_BASE_URL` | Use a different Amazon Reviews 2023 server or mirror. |
| `IMDB_KAGGLE_URL` | Use a different IMDB download URL. |
| `KAGGLE_API_TOKEN` | Kaggle API token, sent as a bearer token. |
| `KAGGLE_CONFIG_DIR` | Folder containing `kaggle.json` (default `~/.kaggle`). |
