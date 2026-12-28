# `read_arrow_metadata`

**Main function** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L44))

Reads the settings stored in an `.arrow` file by [`write_arrow`](write_arrow).

## Usage

```r
read_arrow_metadata(path)
```

## Arguments

| Argument | Description |
|---|---|
| `path` | File to read. |

## Value

A list, or `NULL` if the file has none.

## Details

Clean datasets store the dataset, sample size, seed, rewrite model and instructions. Results files store the run settings and the priming reply.

## Example

```r
read_arrow_metadata(clean_path("imdb"))$instructions
```

## Related

- **Calls:** [`.ap_ipc_read`](ap_ipc_read)
- **Called by:** [`run_prompter`](run_prompter)
