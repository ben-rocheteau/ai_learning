# `prompter_prompts`

**Main function** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L17))

Bundles the priming message and the two per-row prompts.

## Usage

```r
prompter_prompts(priming = NULL, prompt_1, prompt_2)
```

## Arguments

| Argument | Description |
|---|---|
| `priming` | Setup message sent at the start of each conversation, or `NULL` for none. |
| `prompt_1` | First prompt for each row, e.g. `"The review is [transformed_review]"`. |
| `prompt_2` | Second prompt for each row, e.g. `"Our model thinks this customer's rating was [rating_class]."`. |

## Value

An object of class `prompter_prompts`.

## Details

Write `[column_name]` wherever a value from the row should go. Brackets that don't name a column of the data are left as written, with a warning.

## Example

```r
prompts <- prompter_prompts(
  priming  = "You will read product reviews one at a time.",
  prompt_1 = "The review is: [transformed_review]",
  prompt_2 = "Our model thinks this customer's rating was [rating_class]. How likely now?")
```

## Related

- **Calls:** none
- **Called by:** no other function (you call it directly)
