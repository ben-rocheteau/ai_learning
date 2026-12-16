# `log_path`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L12))

Path of a run's log file.

## Usage

```r
log_path(run_id)
```

## Arguments

| Argument | Description |
|---|---|
| `run_id` | Run name. |

## Value

`0_Data/3_Logs/log_{run_id}.txt`.

## Example

```r
readLines(log_path("amazon_beauty_claude_v1"))
```

## Related

- **Calls:** none
- **Called by:** [`run_prompter`](run_prompter)
