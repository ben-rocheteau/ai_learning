# `.ap_placeholders`

**Internal helper** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L23))

Lists the `[column]` placeholders in a prompt.

## Usage

```r
.ap_placeholders(prompt)
```

## Arguments

| Argument | Description |
|---|---|
| `prompt` | Prompt text, or `NULL`. |

## Value

Character vector of column names.

## Example

```r
.ap_placeholders("The review is [review], rated [rating]")   # "review" "rating"
```

## Related

- **Calls:** none
- **Called by:** [`.ap_fill`](ap_fill), [`run_prompter`](run_prompter)
