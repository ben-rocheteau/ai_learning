# `.ap_fill`

**Internal helper** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L30))

Replaces each `[column]` in a prompt with that column's value for one row.

## Usage

```r
.ap_fill(prompt, row)
```

## Arguments

| Argument | Description |
|---|---|
| `prompt` | Prompt text. |
| `row` | Named list of values. |

## Value

The filled-in prompt.

## Example

```r
.ap_fill("Rated [rating]", list(rating = "5"))   # "Rated 5"
```

## Related

- **Calls:** [`.ap_placeholders`](ap_placeholders)
- **Called by:** [`run_prompter`](run_prompter)
