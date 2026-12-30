# `read_results`

**Main function** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L50))

Loads the results of a run.

## Usage

```r
read_results(run_id_or_path)
```

## Arguments

| Argument | Description |
|---|---|
| `run_id_or_path` | A run ID, or the path of a results file. |

## Value

The results data frame: one row per data row, with `id`, the columns the prompts used, `response_1`, `response_2`, `finish_1`, `finish_2`, `status`, `error`, `tokens_in`, `tokens_out`, `model` and `timestamp`.

## Example

```r
res <- read_results("amazon_beauty_claude_v1")
table(res$status)
```

## Related

- **Calls:** [`results_path`](results_path), [`read_arrow`](read_arrow)
- **Called by:** [`run_prompter`](run_prompter), [`analysis_rows`](analysis_rows)
