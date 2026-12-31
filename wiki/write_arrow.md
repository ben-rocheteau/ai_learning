# `write_arrow`

**Main function** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L28))

Saves a data frame as a compressed `.arrow` file, with optional settings stored inside it.

## Usage

```r
write_arrow(df, path, metadata = NULL)
```

## Arguments

| Argument | Description |
|---|---|
| `df` | Data frame to save. |
| `path` | File to write; folders are created. |
| `metadata` | Optional list (e.g. settings), stored in the file as JSON. |

## Value

`path`, invisibly.

## Details

Uses zstd compression. Writes to a temporary file and then renames it, so a crash in the middle of a save never leaves a broken file. Read the metadata back with [`read_arrow_metadata`](read_arrow_metadata).

## Example

```r
write_arrow(mtcars, "cars.arrow", list(source = "datasets::mtcars"))
```

## Related

- **Calls:** [`.ap_ipc_write`](ap_ipc_write)
- **Called by:** [`rewrite_reviews`](rewrite_reviews), [`.rewrite_and_save`](rewrite_and_save), [`run_prompter`](run_prompter)
