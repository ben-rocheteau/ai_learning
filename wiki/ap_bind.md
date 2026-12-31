# `.ap_bind`

**Internal helper** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L51))

Stacks two data frames even when their columns differ.

## Usage

```r
.ap_bind(a, b)
```

## Arguments

| Argument | Description |
|---|---|
| `a` | First data frame. |
| `b` | Second data frame. |

## Value

The rows of `a` then `b`, with columns missing from either filled with `NA`.

## Details

Lets a run resume from a results file saved by an older version of the code, without `extracted_1` or `extracted_2`.

## Example

```r
.ap_bind(data.frame(x = 1), data.frame(x = 2, y = "a"))
```

## Related

- **Calls:** none
- **Called by:** [`build_stratified_dataset`](build_stratified_dataset), [`run_prompter`](run_prompter)
