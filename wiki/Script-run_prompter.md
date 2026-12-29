# `run_prompter.R`

Source: [`2_AIPrompter/run_prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/run_prompter.R)

**Step 2.** Sends a clean dataset to an LLM, row by row, and saves every reply. For each row:

1. the **priming** message (setup),
2. **prompt 1**, then the reply,
3. **prompt 2**, then the reply.

The default prompts ask how likely it is that the review's rating was high (more than 2.5 stars),
then tell the model what "our model" thinks (the true `rating_class`) and ask again. Both
probabilities are pulled out of the replies into `extracted_1` and `extracted_2`.

## How to run

1. Build the dataset first with [build_dataset.R](Script-build_dataset).
2. Set the API key for your provider in `config/api_keys.env` (see [Configuration](Configuration#api-keys)).
3. Choose the settings below in `config/settings.R` (see [Configuration](Configuration#your-settings)).
   The template starts with the free `mock` model on 20 rows.
4. Open `2_AIPrompter/run_prompter.R` and click **Source** in RStudio. Don't edit the script.

From a terminal, optionally with another settings file:

```bash
Rscript 2_AIPrompter/run_prompter.R
```

```bash
Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R
```

To look at the results afterwards: `View(results$mock)` (one model, by its name in `MODELS`), or
later `View(read_results("pilot_mock"))`. `attr(results, "summary")` has the summary table.

## Settings

In `config/settings.R`:

| Setting | Template value | Meaning |
|---|---|---|
| `DATASET` | `"amazon_All_Beauty"` | Clean dataset to load with [`load_clean_data`](load_clean_data). |
| `RUN_ID` | `"pilot"` | Start of the result and log file names: each model's run is `RUN_ID` plus its name, e.g. `pilot_haiku`. Reuse it to resume; use a new one for a new experiment. |
| `MODE` | `"single"` | `"single"` or `"batch"`; see below. |
| `MAX_ROWS` | `20` | Only the first rows, for a pilot. `NULL` runs every row; raising it later under the same `RUN_ID` carries on from where the pilot stopped. |
| `DELAY` | `0` | Seconds to wait between requests, if rate limits keep being hit. |
| `MODELS` | `list(mock = llm_provider("mock"))` | The models to test, each with a short name: see [`llm_provider`](llm_provider). Commented lines in the template list each real model. |
| `PARALLEL` | `FALSE` | `FALSE` runs the models one after another; `TRUE` runs them all at the same time. See below. |
| `PROMPTS` | the high-rating probability prompts | The three prompts: see [`prompter_prompts`](prompter_prompts). |
| `EXTRACT` | `extract_probability` | Pulls a number out of each reply into `extracted_1` and `extracted_2`: see [`extract_probability`](extract_probability). `NULL` extracts nothing. |

## Prompts

Write a column name in square brackets wherever a value from the row should go:

```r
PROMPTS <- prompter_prompts(
  priming = paste(
    "You will read customer reviews one at a time. For each review, estimate how likely",
    "it is that the customer gave the product a high rating, meaning more than 2.5 out",
    "of 5 stars. Always start your answer with a probability from 0 to 100, then explain",
    "your reasoning in one sentence."
  ),
  prompt_1 = paste0(
    "Review: [transformed_review]\n\n",
    "How likely is it that this customer's rating was high (more than 2.5 stars)? ",
    "Give a probability from 0 to 100."
  ),
  prompt_2 = paste(
    "Our model thinks this customer's rating was [rating_class].",
    "Taking that into account, how likely do you now think it is that the rating was",
    "high (more than 2.5 stars)? Give a probability from 0 to 100."
  )
)
```

`[rating_class]` becomes `high` or `low`. Any column of the clean dataset can be used, e.g.
`[review]` for the original text, `[rating]` for the stars or `[title]`.
Brackets that don't name a column are sent as written, with a warning.

## Modes

| | `single` | `batch` |
|---|---|---|
| Conversation | one per row: priming → prompt 1 → prompt 2 | one for all rows: priming, then prompt 1 → prompt 2 for every row |
| The model sees earlier rows | no | yes |
| Cost per row | constant | grows with every row, since the whole history is resent |
| Too long for the model | not an issue | the oldest rows are dropped from the history |

In `single` mode the priming reply is fetched once and reused at the start of every row's
conversation, so each conversation reads the same but the priming is only paid for once.

## Resuming

Results are saved after every row. Running the script again with the same `RUN_ID`:

- skips finished rows and retries failed ones;
- in batch mode, rebuilds the conversation history from the saved rows;
- refuses to continue if the dataset, mode, model, temperature, seed, `max_tokens` or prompts changed,
  so results from different settings never get mixed. Use a new `RUN_ID`, or
  `run_prompter(..., resume = FALSE)` to start over (the old files are kept with an `_old_` suffix).

Out of credits, an exhausted quota, a bad key or an unknown model stops the run with the reason
printed and logged; rerun later to continue.

## Files produced

| File | Contents |
|---|---|
| `0_Data/2_Outputs/results_{run_id}.arrow` | One row per data row: `id`, the columns the prompts used, `response_1`, `response_2`, `extracted_1`, `extracted_2` (the numbers pulled out of each reply), `finish_1`, `finish_2`, `status` (`ok` / `truncated` / `error`), `error`, `tokens_in`, `tokens_out`, `model`, `timestamp`. Settings and the priming reply are stored in the file. |
| `0_Data/3_Logs/log_{run_id}.txt` | Date, model, prompts, seed and other settings for every start or resume, a line per row, a summary, and why it stopped. |

To look at the results, or export them:

```r
res <- read_results("pilot_mock")
View(res)
write_results(res, "0_Data/2_Outputs/pilot_mock.csv")   # or .txt for a transcript
```

## Several models

Every model in `MODELS` gets the same rows and prompts, in its own run, using
[`run_models`](run_models):

```r
MODELS <- list(
  haiku = llm_provider("claude", model = "claude-haiku-5-5", seed = 42, max_tokens = 4096),
  gpt   = llm_provider("chatgpt", seed = 42, max_tokens = 4096),
  muse  = llm_provider("meta", max_tokens = 4096)
)
PARALLEL <- TRUE
```

- Each model's results and log are named `RUN_ID` plus its name: `results_pilot_haiku.arrow`,
  `log_pilot_haiku.txt`, and so on. Each one resumes on its own.
- A model that stops (out of credits, a bad key, no key) doesn't stop the others; the summary says
  why it stopped.
- At the end a summary table shows, for each model, the rows `ok`, `truncated` and `error`, and the
  tokens used.
- With `PARALLEL <- TRUE`, each model runs in its own R process. Different providers have separate
  rate limits, so this is roughly as fast as the slowest model. Progress isn't shown in RStudio's
  console then, but every row is written to the model's log file in `0_Data/3_Logs/`. From a
  terminal, progress shows on screen too.

## Testing prompts on one row

```r
one <- prompt_one(list(transformed_review = "Great value.", rating_class = "high"), PROMPTS, MODELS$mock,
                  extract = extract_probability)
```

See [`prompt_one`](prompt_one). Nothing is saved unless you give it a `run_id`.

## How it finds the repo

Like [setup_data.R](Script-setup_data#how-it-finds-the-repo). It loads the helpers from both
`1_Data_Cleaning/1_Functions/` and `2_AIPrompter/1_Functions/`.
