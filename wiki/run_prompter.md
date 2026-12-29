# `run_prompter`

**Main function** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L76))

Step 2: runs the priming / prompt 1 / prompt 2 conversation over every row of a data frame and saves the replies.

## Usage

```r
run_prompter(
  data,
  prompts,
  provider,
  run_id = NULL,
  mode = c("single", "batch"),
  id_col = "id",
  dataset = NULL,
  resume = TRUE,
  max_continuations = 1,
  max_consecutive_failures = 3,
  max_retries = AP_MAX_RETRIES,
  delay = 0,
  extract = NULL,
  verbose = TRUE
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | Data frame, e.g. from [`load_clean_data`](load_clean_data). Any columns; the prompts pick what they need with `[column]` placeholders. |
| `prompts` | From [`prompter_prompts`](prompter_prompts). |
| `provider` | From [`llm_provider`](llm_provider); set the model, seed and temperature there. |
| `run_id` | Names the files `results_{run_id}.arrow` and `log_{run_id}.txt`. Reuse it to resume. `NULL` saves nothing. |
| `mode` | `"single"` (default) or `"batch"`; see Details. |
| `id_col` | Column identifying rows (default `"id"`); row numbers are used if it doesn't exist. |
| `dataset` | Dataset name, recorded in the log. |
| `resume` | `TRUE` (default) continues an existing run. `FALSE` starts over; the old files are kept with an `_old_<time>` suffix. |
| `max_continuations` | How many times to ask the model to continue a reply cut off by `max_tokens`. |
| `max_consecutive_failures` | Stop after this many rows fail in a row (e.g. the service is down). |
| `max_retries` | Retries per request for rate limits and server errors. |
| `delay` | Seconds to wait between rows, for low rate limits. |
| `extract` | Optional function applied to each reply, e.g. [`extract_probability`](extract_probability); its results go in `extracted_1` and `extracted_2`. `NULL` (default) leaves them empty. |
| `verbose` | Print progress. |

## Value

Invisibly, the results data frame for every row done so far (see [`read_results`](read_results)). `status` is `"ok"`, `"truncated"` (a reply was still cut off) or `"error"`.

## Details

**Modes**

- `single`: each row is its own conversation: priming, prompt 1, reply, prompt 2, reply. The priming reply is fetched once and reused for every row.
- `batch`: one conversation for all rows: priming, then prompt 1 and prompt 2 for each row, with the history of earlier rows. Every request resends the history, so cost grows quickly with the number of rows; when the history gets longer than the model allows, the oldest rows are dropped from it.

**Saving and resuming**

Results are saved after every row, with the settings and priming reply stored in the file. Running again with the same `run_id` skips finished rows (in batch mode it rebuilds the history from them) and retries failed ones. If the dataset, mode, model, temperature, seed, `max_tokens` or prompts differ from the saved run, it stops instead of mixing results; use a new `run_id` or `resume = FALSE`.

**Errors**

Running out of credits or quota, a bad key or an unknown model stops the run, with the reason in the log. Other failures mark the row as `error` and move on.

## Example

```r
results <- run_prompter(load_clean_data("amazon_All_Beauty"), prompts,
                        llm_provider("claude", seed = 42),
                        run_id = "amazon_beauty_claude_v1", mode = "single")
```

## Related

- **Calls:** [`.ap_placeholders`](ap_placeholders), [`results_path`](results_path), [`log_path`](log_path), [`read_arrow_metadata`](read_arrow_metadata), [`read_results`](read_results), [`.ap_log`](ap_log), [`.ap_format_settings`](ap_format_settings), [`llm_chat`](llm_chat), [`.ap_msg`](ap_msg), [`%||%`](null-default-operator), [`.ap_fill`](ap_fill), [`write_arrow`](write_arrow), [`.ap_bind`](ap_bind)
- **Called by:** [`prompt_one`](prompt_one), [`.ap_run_job`](ap_run_job)
