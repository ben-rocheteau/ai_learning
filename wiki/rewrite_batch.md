# `.rewrite_batch`

**Internal helper** · defined in [clean_data.R](File-clean_data) ([`1_Data_Cleaning/1_Functions/clean_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/clean_data.R#L44))

Asks the model to rewrite one batch of reviews in a single JSON request.

## Usage

```r
.rewrite_batch(ids, texts, provider, instructions, verbose)
```

## Arguments

| Argument | Description |
|---|---|
| `ids` | Row ids. |
| `texts` | Reviews to rewrite, in the same order. |
| `provider` | From [`llm_provider`](llm_provider). |
| `instructions` | What to do to each review; sent as the system prompt with the JSON format rules. |
| `verbose` | Print progress messages. |

## Value

Data frame with `id`, `transformed_review`, `rewrite_error`, `tokens_in`, `tokens_out` (token counts are shared between rows by text length).

## Details

Sends `{"items": [{"id", "text"}, ...]}` and expects `{"rewrites": [{"id", "rewrite"}, ...]}` back. If the reply is cut off, isn't valid JSON or misses an id, the batch is split in half and each half retried, down to single rows; a single row that still fails gets an error message in `rewrite_error`. Out of quota or a bad key (`llm_fatal`) is not retried: it stops the run.

## Example

```r
.rewrite_batch(c("1", "2"), c("Great soap.", "Too small."),
               llm_provider("mock"), "Paraphrase each review.", verbose = TRUE)
```

## Related

- **Calls:** [`llm_chat`](llm_chat), [`%||%`](null-default-operator)
- **Called by:** [`rewrite_reviews`](rewrite_reviews)
