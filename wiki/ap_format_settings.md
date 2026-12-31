# `.ap_format_settings`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L103))

Formats a list of settings as readable `name: value` lines for the logs.

## Usage

```r
.ap_format_settings(settings)
```

## Arguments

| Argument | Description |
|---|---|
| `settings` | Named list. |

## Value

Character vector of lines; multi-line values (such as prompts) are indented below their name.

## Example

```r
.ap_format_settings(list(model = "m", seed = NULL))
```

## Related

- **Calls:** none
- **Called by:** [`build_dataset`](build_dataset), [`.rewrite_and_save`](rewrite_and_save), [`build_stratified_dataset`](build_stratified_dataset), [`run_prompter`](run_prompter)
