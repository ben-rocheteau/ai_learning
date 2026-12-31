# `results_path`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L11))

Path of a run's results file.

## Usage

```r
results_path(run_id)
```

## Arguments

| Argument | Description |
|---|---|
| `run_id` | Run name. |

## Value

`0_Data/2_Outputs/results_{run_id}.arrow`.

## Example

```r
results_path("amazon_beauty_claude_v1")
```

## Related

- **Calls:** none
- **Called by:** [`pilot_spread`](pilot_spread), [`read_results`](read_results), [`run_prompter`](run_prompter), [`analyse_runs`](analyse_runs)
