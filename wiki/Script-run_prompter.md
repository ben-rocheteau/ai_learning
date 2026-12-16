# `run_prompter.R`

Source: [`2_AIPrompter/run_prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/run_prompter.R)

**Step 2.** Sends a clean dataset to an LLM, row by row, and saves every reply. For each row:

1. the **priming** message (setup),
2. **prompt 1**, e.g. about the review, then the reply,
3. **prompt 2**, e.g. about the rating, then the reply.

## How to run

1. Build the dataset first with [build_dataset.R](Script-build_dataset).
2. Set the API key for your provider in `config/api_keys.env` (see [Configuration](Configuration#api-keys)).
3. Open `2_AIPrompter/run_prompter.R`, edit the settings, and click **Source** in RStudio.

From a terminal:

```bash
Rscript 2_AIPrompter/run_prompter.R
```

## Settings

| Setting | Example | Meaning |
|---|---|---|
| `DATASET` | `"amazon_All_Beauty"` | Clean dataset to load with [`load_clean_data`](load_clean_data). |
| `RUN_ID` | `"amazon_beauty_claude_v1"` | Names the result and log files. Reuse it to resume; use a new one for a new experiment. |
| `MODE` | `"single"` | `"single"` or `"batch"`; see below. |
| `PROVIDER` | `llm_provider("claude", temperature = 0, seed = 42, max_tokens = 1024)` | API, model and reply settings: see [`llm_provider`](llm_provider). |
| `PROMPTS` | `prompter_prompts(priming, prompt_1, prompt_2)` | The three prompts: see [`prompter_prompts`](prompter_prompts). |

## Prompts

Write a column name in square brackets wherever a value from the row should go:

```r
PROMPTS <- prompter_prompts(
  priming  = "You will read product reviews one at a time and answer questions about them.",
  prompt_1 = "The review is: [transformed_review]\nSummarise it in one sentence.",
  prompt_2 = "Our model thinks this is likely to have a [rating] rating. Do you agree?"
)
```

Any column of the clean dataset can be used, e.g. `[review]` for the original text or `[title]`.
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
| `0_Data/2_Outputs/results_{run_id}.arrow` | One row per data row: `id`, the columns the prompts used, `response_1`, `response_2`, `finish_1`, `finish_2`, `status` (`ok` / `truncated` / `error`), `error`, `tokens_in`, `tokens_out`, `model`, `timestamp`. Settings and the priming reply are stored in the file. |
| `0_Data/3_Logs/log_{run_id}.txt` | Date, model, prompts, seed and other settings for every start or resume, per-row failures, a summary, and why it stopped. |

To look at the results, or export them:

```r
res <- read_results("amazon_beauty_claude_v1")
write_results(res, "0_Data/2_Outputs/amazon_beauty_claude_v1.csv")   # or .txt for a transcript
```

## Testing prompts on one row

```r
one <- prompt_one(list(transformed_review = "Great value.", rating = 5), PROMPTS, PROVIDER)
```

See [`prompt_one`](prompt_one). Nothing is saved unless you give it a `run_id`.

## How it finds the repo

Like [setup_data.R](Script-setup_data#how-it-finds-the-repo). It loads the helpers from both
`1_Data_Cleaning/1_Functions/` and `2_AIPrompter/1_Functions/`.
