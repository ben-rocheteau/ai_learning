# `%||%`

**Internal helper** · defined in [utils.R](File-utils) ([`1_Data_Cleaning/1_Functions/utils.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/utils.R#L5)); also defined in [providers.R](File-providers)

Returns `a`, or `b` when `a` is `NULL`. Base R only has this operator from 4.4, so it is defined here for older versions.

## Usage

```r
a %||% b
```

## Arguments

| Argument | Description |
|---|---|
| `a` | Any value. |
| `b` | Fallback used when `a` is `NULL`. |

## Value

`a` if not `NULL`, else `b`.

## Example

```r
NULL %||% "default"   #> "default"
"x" %||% "default"    #> "x"
```

## Related

- **Calls:** none
- **Called by:** [`.rewrite_batch`](rewrite_batch), [`rewrite_reviews`](rewrite_reviews), [`kaggle_handle`](kaggle_handle), [`pilot_spread`](pilot_spread), [`load_settings`](load_settings), [`.ap_transcript`](ap_transcript), [`run_prompter`](run_prompter), [`run_models`](run_models), [`llm_provider`](llm_provider), [`.ap_build_request`](ap_build_request), [`.ap_parse_response`](ap_parse_response), [`.ap_classify_error`](ap_classify_error), [`analysis_rows`](analysis_rows), [`setup_data`](setup_data)
