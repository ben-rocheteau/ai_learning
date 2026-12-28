# `.ap_ipc_read`

**Internal helper** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L19))

Reads an `.arrow` file with whichever function the installed `arrow` version provides.

## Usage

```r
.ap_ipc_read(path, ...)
```

## Arguments

| Argument | Description |
|---|---|
| `path` | File to read. |
| `...` | Passed on, e.g. `as_data_frame = FALSE`. |

## Value

As `arrow::read_ipc_file`.

## Example

```r
.ap_ipc_read("mtcars.arrow")
```

## Related

- **Calls:** none
- **Called by:** [`read_arrow`](read_arrow), [`read_arrow_metadata`](read_arrow_metadata)
