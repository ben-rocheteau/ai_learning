# `read_arrow`

**Main function** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L25))

Reads any `.arrow` file into a data frame.

## Usage

```r
read_arrow(path)
```

## Arguments

| Argument | Description |
|---|---|
| `path` | File to read. |

## Value

A data frame.

## Example

```r
df <- read_arrow("0_Data/1_Clean_Data/imdb.arrow")
```

## Related

- **Calls:** [`.ap_ipc_read`](ap_ipc_read)
- **Called by:** [`rewrite_reviews`](rewrite_reviews), [`load_clean_data`](load_clean_data), [`pilot_spread`](pilot_spread), [`read_results`](read_results)
