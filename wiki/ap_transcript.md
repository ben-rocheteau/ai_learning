# `.ap_transcript`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L75))

Formats results as a readable transcript.

## Usage

```r
.ap_transcript(results)
```

## Arguments

| Argument | Description |
|---|---|
| `results` | Results data frame. |

## Value

Character vector of lines: for each row, its id, status, inputs, both responses and any error.

## Example

```r
writeLines(.ap_transcript(head(res, 2)))
```

## Related

- **Calls:** [`%||%`](null-default-operator)
- **Called by:** [`write_results`](write_results)
