# `.ap_log`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L94))

Appends time-stamped lines to a log file.

## Usage

```r
.ap_log(path, ...)
```

## Arguments

| Argument | Description |
|---|---|
| `path` | Log file, or `NULL` to do nothing. |
| `...` | Text, pasted together; may contain line breaks. |

## Value

Nothing useful (called for its effect).

## Example

```r
.ap_log(log_path("test"), "Something happened")
```

## Related

- **Calls:** none
- **Called by:** [`build_dataset`](build_dataset), [`.rewrite_and_save`](rewrite_and_save), [`build_stratified_dataset`](build_stratified_dataset), [`run_prompter`](run_prompter)
