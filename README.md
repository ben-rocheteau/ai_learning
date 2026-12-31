# ai_learning

The pipeline runs in three steps, on one dataset at a time (`imdb` or `amazon_<Category>`):

1. **Dataset generation** (`1_Data_Cleaning/build_dataset.R`): download the raw data,
   take a seeded sample, clean it, and have Gemini rewrite each review into a
   `transformed_review` column. Saved as `0_Data/1_Clean_Data/{dataset}.arrow`.
2. **AI prompting** (`2_AIPrompter/run_prompter.R`): send a priming prompt, then for each
   row prompt 1 (review) and prompt 2 (rating) to Claude, ChatGPT, Gemini or Meta (Muse Spark, or Llama via OpenRouter). Replies go to
   `0_Data/2_Outputs/results_{run_id}.arrow`, settings and events to `0_Data/3_Logs/log_{run_id}.txt`.
3. **Analysis** (`3_Analysis/analyze_results.R`): how good each model's first guess is and how
   far its second guess moves toward what it was told. Summary table and charts go to
   `0_Data/4_Analysis/{RUN_ID}/`.

### Requirements

R 4.1 or newer, plus three packages: `curl`, `jsonlite` and `arrow`. The main scripts
install any that are missing the first time they run (`config/install_packages.R`), so
there's nothing to do by hand. To install them yourself instead:

```r
install.packages(c("curl", "jsonlite", "arrow"))
```

### API keys

Copy `config/api_keys.example.env` to `config/api_keys.env` (git-ignored) and fill in the
keys you need. They are loaded automatically; keys already set in `~/.Renviron` also work.

```
ANTHROPIC_API_KEY=...
OPENAI_API_KEY=...
GEMINI_API_KEY=...
META_API_KEY=...
OPENROUTER_API_KEY=...
KAGGLE_USERNAME=...
KAGGLE_KEY=...
```

### Data folders (all git-ignored)

```
0_Data/0_Raw_Data/     imdb.csv, amazon_<Category>.jsonl.gz, amazon_<Category>_meta.jsonl.gz
0_Data/1_Clean_Data/   {dataset}.arrow
0_Data/2_Outputs/      results_{run_id}.arrow
0_Data/3_Logs/         log_build_{dataset}.txt, log_{run_id}.txt
0_Data/4_Analysis/     {RUN_ID}/summary.csv, by_stars.csv, rows.csv and charts
```

## Data setup

Datasets are **not** stored in git. They are downloaded locally into `0_Data/`,
which is listed in `.gitignore`.

| Dataset | Source | Local path |
|---|---|---|
| Amazon Reviews 2023 | https://amazon-reviews-2023.github.io/ | `0_Data/0_Raw_Data/amazon_<Category>.jsonl.gz` (+ `_meta`) |
| IMDB 50K movie reviews | https://www.kaggle.com/datasets/lakshmi25npathi/imdb-dataset-of-50k-movie-reviews | `0_Data/0_Raw_Data/imdb.csv` |

`build_dataset.R` downloads what it needs by itself, so `setup_data.R` is only needed
to fetch several categories at once or browse their sizes.

### Running the setup

In RStudio: open `ai_learning.Rproj` (this sets the working directory to the
repo), open `1_Data_Cleaning/setup_data.R` and click **Source**. Running it line
by line also works.

From a terminal (from any folder):

```bash
Rscript 1_Data_Cleaning/setup_data.R
```

The script finds the repo from its own location, so the working directory
doesn't matter. If it can't, it stops and tells you to open `ai_learning.Rproj`
or `setwd()` to the repo.

For Amazon, this opens an interactive menu that:

1. lists all 34 categories with the download size of the reviews and the item
   metadata files, and marks the ones you already have with `[have]`;
2. asks which categories you want (`1,3,5-7`, names like `All_Beauty Software`,
   or `all`) and which parts (reviews, metadata or both);
3. shows what will be downloaded vs. skipped and asks you to confirm the total size.

It then downloads the IMDB CSV. Re-running skips files that already exist.

To see the table without downloading anything:

```bash
Rscript 1_Data_Cleaning/setup_data.R --list-amazon
```

To skip the menu, pass categories directly:

```bash
Rscript 1_Data_Cleaning/setup_data.R --amazon-categories All_Beauty Software Video_Games
```

```bash
Rscript 1_Data_Cleaning/setup_data.R --skip-imdb --no-amazon-meta
```

or, after sourcing the script once in R:
`setup_data(amazon_categories = c("Software"), amazon_meta = FALSE, skip_imdb = TRUE)`.

Some Amazon categories (e.g. `Books`, `Clothing_Shoes_and_Jewelry`,
`Home_and_Kitchen`) are several GB each — `all` is very large. When run without a
terminal (e.g. by another program) and no categories are given, only
`All_Beauty` is downloaded.

### Kaggle credentials

The IMDB dataset comes from the Kaggle API. If the download is refused, create
an API token (Kaggle > Settings > API) and either put `kaggle.json` in
`~/.kaggle/`, or set `KAGGLE_USERNAME` and `KAGGLE_KEY` in `config/api_keys.env`.
You can also download the zip from the dataset page by hand and save
`IMDB Dataset.csv` as `0_Data/0_Raw_Data/imdb.csv`.

## Your settings: `config/settings.R`

You never need to edit the code. Everything you choose (dataset, sample size, model,
prompts, run ID) is in `config/settings.R`, which git ignores, so your settings can't be
committed by accident. The first time `build_dataset.R` or `run_prompter.R` runs, it
creates that file from the template `config/settings.example.R`; edit it, then Source
the script again. Any setting missing from your file keeps the template's value.

To keep several sets of settings, e.g. one per model, save them as
`config/settings_<name>.R` (also ignored) and pick one:

```bash
Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R
```

In RStudio: `Sys.setenv(AI_LEARNING_SETTINGS = "config/settings_haiku.R")`, then Source.

## Step 1: build a clean dataset

Set `DATASET` in `config/settings.R`, then open `1_Data_Cleaning/build_dataset.R` and
Source it. It:

1. downloads the raw file if it is missing;
2. takes a seeded random sample (`N_ROWS`, default 1,000, seed 42; see `config/datasets.R`);
3. keeps and renames the useful columns (`review`, `rating`, ...), strips HTML, drops
   empty or duplicate reviews, and adds `rating_class`: `"high"` for more than 2.5 stars
   (3, 4 or 5), otherwise `"low"`;
4. asks Gemini to paraphrase each review into `transformed_review`, 20 reviews per request
   (`gemini-flash-lite-latest`, temperature 0, seed 42). A batch with a bad reply is split
   and retried; if the quota runs out it stops, and re-running picks up where it stopped;
5. saves `0_Data/1_Clean_Data/{dataset}.arrow`, with the settings stored in the file.

Datasets are defined in `config/datasets.R` (which raw columns map to `review` and
`rating`, what counts as a high rating, sample size, seed). For IMDB, `rating` is the
positive/negative sentiment, and positive counts as high.

```r
View(load_clean_data("amazon_All_Beauty"))
```

### Alternative: a stratified dataset

`1_Data_Cleaning/build_stratified_dataset.R` builds a dataset sampled by star rating,
from one or more raw datasets, instead of a simple random sample. By default it uses a
**Neyman allocation** on the first guesses of an earlier run (`STRAT_PILOT`, e.g. the
test run): stars where the models' answers vary more get more rows. On the test run,
that's 120 / 68 / 192 / 153 / 467 rows for 1–5 stars, against 147 / 50 / 90 / 115 / 598
in a random sample. Other options: `"proportional"`, `"equal"`, or your own counts.

Set the `STRAT_*` settings in `config/settings.R`, Source the script, then set
`DATASET <- STRAT_NAME` for steps 2 and 3. Each row has a `weight` (its star's population
share over its sample share), and step 3 uses it, so overall figures still describe the
population. See the [wiki page](https://github.com/ben-rocheteau/ai_learning/wiki/Script-build_stratified_dataset).

## Step 2: prompt an LLM (`2_AIPrompter/`)

Set the `RUN_ID`, models (`MODELS`), mode and prompts in `config/settings.R`, then
open `2_AIPrompter/run_prompter.R` and Source it. The template starts with the free
`mock` model and the first 20 rows (`MAX_ROWS`), so the first run costs nothing.

`MODELS` is a named list, so one run can test several models on the same rows and
prompts. Each model gets its own results and log, named `RUN_ID` plus the model's
name, and a summary table is printed at the end. A model that runs out of credits
doesn't stop the others. With `PARALLEL <- TRUE` they all run at the same time, one
R process each:

```r
MODELS <- list(
  haiku = llm_provider("claude", model = "claude-haiku-5-5", seed = 42, max_tokens = 4096),
  gpt   = llm_provider("chatgpt", seed = 42, max_tokens = 4096),
  muse  = llm_provider("meta", max_tokens = 4096)
)
PARALLEL <- TRUE   # results_pilot_haiku.arrow, results_pilot_gpt.arrow, ...
```

The default prompts ask how likely it is that the rating was high, tell the model what
"our model" thinks (the true `rating_class`), and ask again. Prompts refer to columns
in square brackets:

```r
PROMPTS <- prompter_prompts(
  priming  = "... estimate how likely it is that the customer gave a high rating (more than 2.5 stars) ...",
  prompt_1 = "Review: [transformed_review]\n\nHow likely is it that this customer's rating was high ...?",
  prompt_2 = "Our model thinks this customer's rating was [rating_class]. ... how likely do you now think ...?")
EXTRACT  <- extract_probability   # the first number from 0 to 100 in each reply
```

The two probabilities are saved as numbers in `extracted_1` and `extracted_2`, next to
the full replies. The same functions work outside the script:

```r
provider <- llm_provider("claude", seed = 42)   # or "chatgpt", "gemini", "meta", "llama", "mock"
results  <- run_prompter(load_clean_data("amazon_All_Beauty"), PROMPTS, provider,
                         run_id = "beauty_claude", extract = extract_probability)
several  <- run_models(load_clean_data("amazon_All_Beauty"), PROMPTS, MODELS,
                       run_id = "beauty", parallel = TRUE, extract = extract_probability)
one <- prompt_one(list(transformed_review = "Great value.", rating_class = "high"), PROMPTS, provider)
```

- **Modes:** `single` gives each row its own conversation (priming, prompt 1, prompt 2);
  the priming reply is fetched once and reused. `batch` keeps one conversation across
  all rows, so each request resends the whole history: cost grows quickly with the number
  of rows, and the oldest rows are dropped if the model's limit is reached.
- **Run ID and resuming:** results are saved after every row. Running again with the same
  `run_id` skips finished rows (in batch mode it rebuilds the history). Changing the model
  or prompts under the same `run_id` is refused; use a new `run_id`, or `resume = FALSE`
  to start over (the old files are kept with an `_old_` suffix).
- **Providers:** `claude`, `chatgpt` and `gemini` use each company's own API. `meta` is
  Meta's own API (Muse Spark models); `llama` is Meta's open Llama models through
  OpenRouter. Any other OpenAI-compatible server works with `base_url =`, e.g. Llama on
  your own computer with Ollama (see `llm_provider()` in `providers.R`).
- **Settings:** leave `temperature` unset: current Claude models and some OpenAI models
  reject it. Replies may be up to `max_tokens = 4096` tokens, which includes the model's
  hidden thinking.
- **Thinking effort:** `llm_provider(..., effort = "low")` sets how much hidden thinking a
  model does (`"minimal"` to `"high"`, plus `"none"`, `"xhigh"`, `"max"` where taken). Thinking
  is billed as output, so it drives cost and time; it is logged and must match to resume.
- **Seeds:** ChatGPT, Gemini and OpenRouter accept a seed (best effort); Claude's and
  Meta's APIs have none. The seed used is logged either way.
- **Robust to limits:** cut-off replies are continued, rate limits and server errors are
  retried, and running out of credits or a bad key stops the run cleanly.
- **Output:** `results_{run_id}.arrow` with both responses, status, errors, tokens, model
  and time; `read_results(run_id)` loads it, `write_results()` exports `.csv`, `.txt`
  transcripts, `.rds` or `.parquet`.

Default models are set in `2_AIPrompter/1_Functions/config.R`; check them against
each provider's current model list.

## Step 3: analyse the results (`3_Analysis/`)

Open `3_Analysis/analyze_results.R` and Source it, or run `Rscript 3_Analysis/analyze_results.R`.
It reads the results of every model in `MODELS` under your `RUN_ID` (models without results
are skipped), prints a summary and saves to `0_Data/4_Analysis/{RUN_ID}/`:

| File | What's in it |
|---|---|
| `summary.csv` | one row of measures per model (below); weighted if `DATASET` is stratified |
| `by_stars.csv` | the same measures for each star rating |
| `rows.csv` | every row: model, id, right answer, first and second guess, how far it moved |
| `first_vs_second.png` | first guess against second guess, one panel per model |
| `measures.png` | ranking, accuracy and updating, all models side by side |
| `first_guess_by_stars.png` | average first guess for each star rating (Amazon) |

The main measures (probabilities 0-100, "high" = more than 2.5 stars):

- **`auc_first`:** how well the first guess ranks high reviews above low ones. 0.5 is chance, 1 is perfect.
- **`accuracy_first`:** share of first guesses on the right side of 50. Compare it with
  `share_high`, the accuracy of always saying "high".
- **`brier_first`, `brier_second`:** mean squared error of each guess as a probability. 0 is
  perfect; always answering 50 scores 0.25.
- **`update_told_high`, `update_told_low`:** median share of the gap to what "our model" said
  that the second guess closed. 0 = ignored it, 1 = adopted it, below 0 = moved away.
- **`adopted`, `moved_away`:** share of second guesses within 5 points of what it was told, and
  share that moved the other way.

To add cost per row, put what you spent in `config/settings.R`:

```r
SPEND <- c(sonnet = 3.22, haiku = 0.20, gpt = 0.73)   # dollars, by model name
```

## Documentation

Detailed docs (code structure, dependencies, one page per script and function) are in
[`wiki/`](wiki/Home.md), formatted for the GitHub wiki.

Function, file and index pages are generated from the code: after changing a function, update its
entry in `tools/wiki_content.R` and run `Rscript tools/build_wiki.R` (it warns about functions or
arguments that aren't documented). `Home`, `Configuration` and the `Script-*` pages are written by hand.

The wiki publishes itself: whenever `wiki/` changes on `main`, the **Publish wiki** GitHub Action
(`.github/workflows/publish-wiki.yml`) copies every page to the repo's wiki. To force a sync, open the
**Actions** tab, choose **Publish wiki** and click **Run workflow**. Don't edit pages on GitHub
directly: the next sync replaces them with the files in `wiki/`.

## Layout

```
ai_learning.Rproj               # RStudio project (sets working directory to the repo)
config/
  settings.example.R            # template for your settings (copied to settings.R, git-ignored)
  datasets.R                    # dataset definitions: columns, high-rating rule, sample size, seed
  install_packages.R            # installs missing R packages; run by the main scripts
  api_keys.example.env          # template; copy to api_keys.env (git-ignored)
0_Data/                         # local data (git-ignored), see "Data folders"
1_Data_Cleaning/
  build_dataset.R               # step 1 entry point: raw -> clean .arrow
  build_stratified_dataset.R    # step 1 alternative: stratified sample, Neyman allocation
  setup_data.R                  # optional: bulk downloads with the interactive menu
  1_Functions/
    config.R                    # paths, URLs, category list
    download_amazon_reviews.R   # Amazon Reviews 2023 downloader + interactive menu
    download_imdb.R             # IMDB 50K downloader (Kaggle)
    load_data.R                 # raw / clean loaders, seeded sampling
    clean_data.R                # cleaning, Gemini rewrite, build_dataset()
    stratified.R                # pilot spreads, allocations, build_stratified_dataset()
    utils.R                     # download, size lookup, prompt and argument helpers
2_AIPrompter/
  run_prompter.R                # step 2 entry point
  1_Functions/
    config.R                    # folders, default models, key loading, retry settings
    providers.R                 # Claude / OpenAI-format / Gemini / mock adapters, error types
    llm_call.R                  # one LLM call with retries and continuation
    prompter.R                  # run_prompter(), prompt_one(), prompter_prompts()
    output.R                    # .arrow read/write, logs, write_results()
3_Analysis/
  analyze_results.R             # step 3 entry point
  1_Functions/
    analysis.R                  # measures, analyse_runs(), charts
.github/workflows/
  publish-wiki.yml              # copies wiki/ to the GitHub wiki on every change
tools/
  build_wiki.R                  # regenerates the wiki function pages
  wiki_content.R                # hand-written descriptions used by build_wiki.R
wiki/                           # GitHub wiki pages (see Documentation)
```
