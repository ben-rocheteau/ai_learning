# `extract_probability`

**Main function** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L41))

Pulls a probability out of each reply: the first number from 0 to 100.

## Usage

```r
extract_probability(text)
```

## Arguments

| Argument | Description |
|---|---|
| `text` | Character vector of replies. |

## Value

Numeric vector, `NA` where a reply has no number from 0 to 100.

## Details

Accepts `70`, `70%` or `72.5`, and skips numbers above 100. It takes the first number, so replies should start with the probability, as the template's priming asks. Pass it to [`run_prompter`](run_prompter) as `extract = extract_probability`; the results go in `extracted_1` and `extracted_2`.

## Example

```r
extract_probability(c("70", "I'd say 85%.", "Probability: 72.5", "no idea"))
#> 70.0 85.0 72.5   NA
```

## Related

- **Calls:** none
- **Called by:** [`pilot_spread`](pilot_spread), [`analysis_rows`](analysis_rows)
