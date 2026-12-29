# `.ap_run_job`

**Internal helper** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L386))

Runs one model's share of [`run_models`](run_models).

## Usage

```r
.ap_run_job(job, verbose = TRUE)
```

## Arguments

| Argument | Description |
|---|---|
| `job` | List with `name`, `data`, `prompts`, `provider`, `run_id` and `args` (more arguments for [`run_prompter`](run_prompter)). |
| `verbose` | Print progress. |

## Value

The results data frame from [`run_prompter`](run_prompter). An unexpected error is returned as an empty data frame with the message in `attr(, "stopped")`, so the other models carry on.

## Example

```r
.ap_run_job(list(name = "mock", data = data.frame(id = 1, review = "ok"),
                 prompts = prompter_prompts(NULL, "[review]", "Sure?"),
                 provider = llm_provider("mock"), run_id = NULL, args = list()))
```

## Related

- **Calls:** [`run_prompter`](run_prompter)
- **Called by:** [`run_models`](run_models)
