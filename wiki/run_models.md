# `run_models`

**Main function** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L324))

Runs the same rows and prompts on several models, one after another or all at once, one run each.

## Usage

```r
run_models(
  data,
  prompts,
  providers,
  run_id,
  parallel = FALSE,
  verbose = TRUE,
  ...
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | Data frame, e.g. from [`load_clean_data`](load_clean_data). |
| `prompts` | From [`prompter_prompts`](prompter_prompts). |
| `providers` | Named list of [`llm_provider`](llm_provider), e.g. `list(haiku = llm_provider("claude", model = "claude-haiku-5-5"))`. Names may use letters, digits, `_`, `-` and `.`. A single provider also works. |
| `run_id` | Start of each run's name: model `haiku` with `run_id = "pilot"` saves `results_pilot_haiku.arrow`. |
| `parallel` | `FALSE` (default): one model after another. `TRUE`: all at the same time, one R process per model. |
| `verbose` | Print progress and the summary. |
| `...` | Passed to [`run_prompter`](run_prompter), e.g. `mode`, `dataset`, `delay`, `extract`. |

## Value

Invisibly, a named list of results data frames, one per model. `attr(, "summary")` is a table with each model's `run_id`, rows `ok`, `truncated` and `error`, `tokens_in`, `tokens_out` and why it `stopped`.

## Details

Each model's run resumes on its own, exactly as [`run_prompter`](run_prompter) does. A model that stops (out of credits, bad or missing key) or fails doesn't stop the others.

In parallel, each model runs in a separate R process (`parallel::makeCluster`, which also works on Windows) that loads the project's functions first. Messages from those processes only show in a terminal, so follow progress in each run's log file, which gets a line per row. Different providers have separate rate limits, so running them side by side takes about as long as the slowest one.

## Example

```r
models <- list(a = llm_provider("mock"), b = llm_provider("mock", seed = 1))
out <- run_models(load_clean_data("amazon_All_Beauty")[1:5, ], prompts, models,
                  run_id = "try", parallel = TRUE)
attr(out, "summary")
```

## Related

- **Calls:** [`.ap_run_job`](ap_run_job), [`%||%`](null-default-operator)
- **Called by:** no other function (you call it directly)
