# `.ap_ipc_write`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L15))

Writes an `.arrow` file with whichever function the installed `arrow` version provides.

## Usage

```r
.ap_ipc_write(x, path, ...)
```

## Arguments

| Argument | Description |
|---|---|
| `x` | Data frame or Arrow table. |
| `path` | File to write. |
| `...` | Passed on, e.g. `compression = "zstd"`. |

## Value

As `arrow::write_ipc_file`.

## Details

Recent `arrow` versions renamed `write_feather` to `write_ipc_file`; this uses the new name when available, so neither old nor new versions print warnings.

## Example

```r
.ap_ipc_write(mtcars, "mtcars.arrow")
```

## Related

- **Calls:** none
- **Called by:** [`write_arrow`](write_arrow), [`write_results`](write_results)
