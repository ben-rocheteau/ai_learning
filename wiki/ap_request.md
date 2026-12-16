# `.ap_request`

**Internal helper** · defined in [llm_call.R](File-llm_call) ([`2_AIPrompter/1_Functions/llm_call.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/llm_call.R#L15))

Sends one request, retrying temporary failures.

## Usage

```r
.ap_request(
  provider,
  messages,
  system = NULL,
  max_retries = AP_MAX_RETRIES,
  verbose = TRUE,
  json = FALSE
)
```

## Arguments

| Argument | Description |
|---|---|
| `provider` | From [`llm_provider`](llm_provider). |
| `messages` | Conversation. |
| `system` | Optional system prompt. |
| `max_retries` | Retries for temporary failures. |
| `verbose` | Print retry messages. |
| `json` | Ask for a JSON reply. |

## Value

As [`.ap_parse_response`](ap_parse_response).

## Details

Waits as long as the server asks (`retry-after`, or Gemini's `retryDelay`), otherwise backs off exponentially, never more than `AP_MAX_WAIT_SECONDS`. Raises the conditions described in [`.ap_condition`](ap_condition).

## Example

```r
# used by llm_chat()
```

## Related

- **Calls:** [`.ap_mock_reply`](ap_mock_reply), [`.ap_build_request`](ap_build_request), [`.ap_parse_response`](ap_parse_response), [`.ap_classify_error`](ap_classify_error), [`.ap_condition`](ap_condition)
- **Called by:** [`llm_chat`](llm_chat)
