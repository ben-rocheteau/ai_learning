# ai_learning

Learning project for working with text review data and LLM APIs in R. The code runs in three
steps, on one dataset at a time:

1. **Dataset generation** ([build_dataset.R](Script-build_dataset)): download a raw dataset, take a
   seeded sample, clean it, and have Gemini rewrite every review into a `transformed_review` column.
2. **AI prompting** ([run_prompter.R](Script-run_prompter)): send a priming prompt, then for each
   row a prompt about the review and a prompt about its rating, to Claude, ChatGPT, Gemini or Meta (Muse Spark, or Llama via OpenRouter), and
   save every reply.
3. **Analysis** ([analyze_results.R](Script-analyze_results)): measure how good each model's first
   guess is and how far its second guess moves toward what it was told; save a summary and charts.

## Datasets

| Dataset | Source | Name in the code |
|---|---|---|
| Amazon Reviews 2023 | [amazon-reviews-2023.github.io](https://amazon-reviews-2023.github.io/) (McAuley Lab, UCSD) | `amazon_<Category>`, e.g. `amazon_All_Beauty` |
| IMDB 50K movie reviews | [Kaggle](https://www.kaggle.com/datasets/lakshmi25npathi/imdb-dataset-of-50k-movie-reviews) | `imdb` |

The data is **not** in git: everything under `0_Data/` is git-ignored and created locally. Which
columns are kept, the sample size and the seed for each dataset are set in
[`config/datasets.R`](Configuration#datasets). IMDB has no star rating, so its `rating` is the
positive/negative sentiment.

## Quick start

The scripts install the R packages they need (`curl`, `jsonlite`, `arrow`) the first time they run,
using `config/install_packages.R`.

1. Copy `config/api_keys.example.env` to `config/api_keys.env` and fill in your keys
   (see [Configuration](Configuration#api-keys)).
2. In RStudio, open `ai_learning.Rproj`.
3. Open `1_Data_Cleaning/build_dataset.R` and click **Source**. The first run creates
   `config/settings.R` (git-ignored), where all your settings live: see
   [Configuration](Configuration#your-settings). You never edit the scripts.
4. Open `2_AIPrompter/run_prompter.R` and click **Source**. It starts with the free `mock` model
   on 20 rows; choose real models (one or several), a `RUN_ID` and `MAX_ROWS` in `config/settings.R`.
5. Open `3_Analysis/analyze_results.R` and click **Source** to analyse the results.

From a terminal:

```bash
Rscript 1_Data_Cleaning/build_dataset.R
```

```bash
Rscript 2_AIPrompter/run_prompter.R
```

```bash
Rscript 3_Analysis/analyze_results.R
```

## Code base structure

```
ai_learning/
├── ai_learning.Rproj               RStudio project (sets the working directory to the repo)
├── README.md
├── config/
│   ├── settings.example.R          template for your settings
│   ├── settings.R                  your settings (git-ignored, created on first run)
│   ├── datasets.R                  dataset definitions: columns, high-rating rule, sample size, seed
│   ├── install_packages.R          installs missing R packages; run by the main scripts
│   ├── api_keys.example.env        template for your API keys
│   └── api_keys.env                your keys (git-ignored, you create it)
├── 0_Data/                         local data (git-ignored)
│   ├── 0_Raw_Data/                 imdb.csv, amazon_<Category>.jsonl.gz (+ _meta)
│   ├── 1_Clean_Data/               {dataset}.arrow
│   ├── 2_Outputs/                  results_{run_id}.arrow
│   ├── 3_Logs/                     log_build_{dataset}.txt, log_{run_id}.txt
│   └── 4_Analysis/                 {RUN_ID}/summary.csv, rows.csv, charts
├── 1_Data_Cleaning/
│   ├── build_dataset.R             step 1 entry point
│   ├── setup_data.R                optional bulk downloads with the interactive menu
│   └── 1_Functions/                helper functions (nothing runs when they are loaded)
│       ├── config.R                paths, URLs, category list
│       ├── utils.R                 downloads, size lookups, prompts, argument parsing
│       ├── download_amazon_reviews.R   Amazon downloader + interactive menu
│       ├── download_imdb.R         IMDB downloader (Kaggle)
│       ├── load_data.R             raw and clean loaders, seeded sampling
│       └── clean_data.R            cleaning, LLM rewrite, build_dataset()
├── 2_AIPrompter/
│   ├── run_prompter.R              step 2 entry point
│   └── 1_Functions/
│       ├── config.R                folders, default models, key loading, retry settings
│       ├── providers.R             Claude / OpenAI-format / Gemini / mock adapters
│       ├── llm_call.R              one LLM call with retries and continuation
│       ├── prompter.R              run_prompter(), prompt_one(), prompter_prompts()
│       └── output.R                .arrow files, results, exports, logs
├── 3_Analysis/
│   ├── analyze_results.R           step 3 entry point
│   └── 1_Functions/
│       └── analysis.R              measures, analyse_runs(), charts
├── tools/                          wiki generator
└── wiki/                           source of these wiki pages
```

| File | Purpose |
|---|---|
| [build_dataset.R](Script-build_dataset) | Step 1: builds one clean dataset. |
| [build_stratified_dataset.R](Script-build_stratified_dataset) | Step 1, alternative: a stratified sample (Neyman allocation by default) from one or more raw datasets. |
| [run_prompter.R](Script-run_prompter) | Step 2: runs the prompts over a clean dataset. |
| [analyze_results.R](Script-analyze_results) | Step 3: analyses the results of every model. |
| [setup_data.R](Script-setup_data) | Optional: downloads several raw datasets at once. |
| [Data cleaning `config.R`](File-config) | Paths, URLs and dataset settings for step 1. |
| [utils.R](File-utils) | Package checks, downloads, size lookups, prompts and command-line parsing. |
| [download_amazon_reviews.R](File-download_amazon_reviews) | Amazon Reviews 2023 downloads and the interactive menu. |
| [download_imdb.R](File-download_imdb) | IMDB 50K download from Kaggle. |
| [load_data.R](File-load_data) | Raw and clean loaders, seeded sampling. |
| [clean_data.R](File-clean_data) | Cleaning, the LLM rewrite, and [`build_dataset`](build_dataset). |
| [Prompter `config.R`](File-config-prompter) | Output folders, default models, API keys, retry limits. |
| [providers.R](File-providers) | One adapter per API: requests, replies, error types. |
| [llm_call.R](File-llm_call) | Sends one request with retries and continues cut-off replies. |
| [prompter.R](File-prompter) | The prompting workflow, in single or batch mode. |
| [output.R](File-output) | `.arrow` files, results, exports and logs. |
| [analysis.R](File-analysis) | Measures, [`analyse_runs`](analyse_runs) and the charts. |

## How it fits together

```mermaid
flowchart LR
    subgraph S1[Step 1: build_dataset.R]
      R[(0_Raw_Data)] --> SM[seeded sample<br/>load_raw_dataset]
      SM --> CL[clean_reviews]
      CL --> RW[rewrite_reviews<br/>Gemini, 20 reviews per request]
      RW --> C[(1_Clean_Data/<br/>dataset.arrow)]
    end
    subgraph S2[Step 2: run_prompter.R]
      C --> RP[run_prompter]
      RP --> P0[priming] --> P1["prompt 1 [transformed_review]"] --> P2["prompt 2 [rating_class]"]
      P2 -->|next row| P1
      RP --> O[(2_Outputs/<br/>results_run_id.arrow)]
      RP --> L[(3_Logs/<br/>log_run_id.txt)]
    end
    subgraph S3[Step 3: analyze_results.R]
      O --> AR[analyse_runs] --> A[(4_Analysis/<br/>summary, charts)]
    end
    DL[download_amazon<br/>download_imdb] --> R
    API{{Claude · ChatGPT · Gemini · Meta}} -.- RW
    API -.- RP
```

1. [`build_dataset`](build_dataset) downloads the raw file if needed, samples and cleans it, has the
   model rewrite each review, and saves `0_Data/1_Clean_Data/{dataset}.arrow` with its settings stored
   inside.
2. [`run_prompter`](run_prompter) reads that file with [`load_clean_data`](load_clean_data), fills the
   `[column]` placeholders in your prompts for each row, sends them with [`llm_chat`](llm_chat), and
   saves the replies after every row.
3. Both steps can be stopped and restarted: a rerun with the same settings only does what is left.

## Robustness

| Problem | What happens |
|---|---|
| Reply cut off by `max_tokens` | The model is asked to continue and the parts are joined. |
| Rate limit, overload, server error | Retried, waiting as long as the server asks. |
| Out of credits or quota, bad API key, unknown model | The run stops cleanly; rerun later to continue. |
| Conversation too long (batch mode) | The oldest rows are dropped from the history. |
| Rewrite reply missing ids or not valid JSON | The batch is split in half and retried. |
| Crash or Ctrl+C | Finished rows are already saved; files are written safely (temporary file, then rename). |

## Reproducibility

- Samples are seeded (`config/datasets.R`), and the same seed always picks the same rows.
- Gemini, ChatGPT and OpenRouter accept a seed on a best-effort basis; Claude's and Meta's APIs have none.
  Even with a seed, LLM replies are not guaranteed to be identical. Leave `temperature` unset: current
  Claude models reject it.
- The settings of every build and run (model, prompts, seed, temperature, date) are written to the
  log and stored in the `.arrow` file.

## Dependencies

| Dependency | Needed for | Required |
|---|---|---|
| R ≥ 4.1 | everything | yes |
| [`curl`](https://cran.r-project.org/package=curl) | downloads and API requests | yes |
| [`jsonlite`](https://cran.r-project.org/package=jsonlite) | Amazon JSON Lines, API requests and replies | yes |
| [`arrow`](https://cran.r-project.org/package=arrow) | `.arrow` clean datasets and results | yes |
| [`rstudioapi`](https://cran.r-project.org/package=rstudioapi) | finding the repo when running a script line by line in RStudio | optional |
| API key for Gemini | rewriting reviews in step 1 | for step 1 |
| API key for Claude, ChatGPT, Gemini, Meta or OpenRouter | step 2 | for step 2 |
| Network access to `mcauleylab.ucsd.edu` / `www.kaggle.com` | raw data downloads | for downloading |

## More

- [Configuration](Configuration): API keys, dataset definitions, models and environment variables.
- [All functions](Functions): every function, grouped by file.
