# `llm_chat`

**Main function** · defined in [llm_call.R](File-llm_call) ([`2_AIPrompter/1_Functions/llm_call.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/llm_call.R#L65))

Sends a conversation to the model and returns the reply, continuing it if it was cut off.

## Usage

```r
llm_chat(
  provider,
  messages,
  system = NULL,
  max_retries = AP_MAX_RETRIES,
  max_continuations = 1,
  verbose = TRUE,
  json = FALSE
)
```

## Arguments

| Argument | Description |
|---|---|
| `provider` | From [`llm_provider`](llm_provider). |
| `messages` | A character string (one user message), or a list of `list(role, content)`. |
| `system` | Optional system prompt. |
| `max_retries` | Retries for rate limits, overload and network errors. |
| `max_continuations` | How many times to ask the model to continue a reply cut off by `max_tokens`. |
| `verbose` | Print retry and continuation messages. |
| `json` | Ask for a JSON reply where the API supports it. |

## Value

`list(text, finish, truncated, tokens_in, tokens_out, continuations)`. `truncated` is `TRUE` if the reply was still cut off after the continuations.

## Details

Raises `llm_fatal`, `llm_context` or `llm_failed` on errors: see [`.ap_condition`](ap_condition).

## Example

```r
r <- llm_chat(llm_provider("claude"), "Say hello in French.")
r$text
```

## Related

- **Calls:** [`.ap_request`](ap_request)
- **Called by:** [`.rewrite_batch`](rewrite_batch), [`run_prompter`](run_prompter)
