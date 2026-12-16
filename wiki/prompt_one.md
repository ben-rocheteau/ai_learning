# `prompt_one`

**Main function** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L279))

Runs the conversation for a single observation, e.g. to test prompts.

## Usage

```r
prompt_one(row, prompts, provider, run_id = NULL, ...)
```

## Arguments

| Argument | Description |
|---|---|
| `row` | Named list (or one-row data frame) with the columns the prompts use. |
| `prompts` | From [`prompter_prompts`](prompter_prompts). |
| `provider` | From [`llm_provider`](llm_provider). |
| `run_id` | `NULL` (default) saves nothing. |
| `...` | Other [`run_prompter`](run_prompter) options, e.g. `mode`. |

## Value

A one-row results data frame.

## Example

```r
one <- prompt_one(list(transformed_review = "Great value.", rating = 5), prompts,
                  llm_provider("mock"))
one$response_2
```

## Related

- **Calls:** [`run_prompter`](run_prompter)
- **Called by:** no other function (you call it directly)
