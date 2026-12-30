# `rewrite_reviews`

**Main function** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L95))

Rewrites every `review` into a new `transformed_review` column, several reviews per request, and can resume after a stop.

## Usage

```r
rewrite_reviews(
  data,
  provider,
  instructions,
  batch_size = 20,
  progress_file = NULL,
  verbose = TRUE
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | Data frame with `id` and `review`. |
| `provider` | From [`llm_provider`](llm_provider); e.g. Gemini Flash-Lite. |
| `instructions` | What to do to each review. |
| `batch_size` | Reviews per request (default 20). Larger is cheaper but each reply is longer. |
| `progress_file` | `.arrow` file where finished rows are saved after every request, or `NULL` to keep nothing. |
| `verbose` | Print progress messages. |

## Value

`data` with `transformed_review` added (`NA` for rows not rewritten). The attribute `"rewrite"` holds `stopped` (why it stopped, or `NULL`), `failed`, `missing`, `tokens_in` and `tokens_out`.

## Details

Rows already in `progress_file` with the same provider, model, seed, temperature and instructions are skipped, so running it again after a stop only sends what is left; changing any of those redoes everything. If the quota runs out or the key is wrong, it stops, saves, and reports why in `attr(result, "rewrite")$stopped`.

## Example

```r
out <- rewrite_reviews(clean, llm_provider("mock"), "Paraphrase each review.",
                       progress_file = "progress.arrow")
attr(out, "rewrite")$failed
```

## Related

- **Calls:** [`%||%`](null-default-operator), [`read_arrow`](read_arrow), [`write_arrow`](write_arrow), [`.rewrite_batch`](rewrite_batch)
- **Called by:** [`.rewrite_and_save`](rewrite_and_save)
