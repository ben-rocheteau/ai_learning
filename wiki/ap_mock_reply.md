# `.ap_mock_reply`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L152))

Offline stand-in for an API, used by `llm_provider("mock")`.

## Usage

```r
.ap_mock_reply(p, messages, system = NULL, json = FALSE)
```

## Arguments

| Argument | Description |
|---|---|
| `p` | The mock provider. |
| `messages` | Conversation so far. |
| `system` | Ignored. |
| `json` | In JSON mode, answers batched rewrite requests. |

## Value

Same shape as [`.ap_parse_response`](ap_parse_response): a short echo of the last message, or in JSON mode `{"rewrites": [...]}` with `"[mock rewrite] "` before each text.

## Details

Lets you run the whole pipeline for free to check settings and files before paying for real requests.

## Example

```r
llm_chat(llm_provider("mock"), "Hello")$text
```

## Related

- **Calls:** none
- **Called by:** [`.ap_request`](ap_request)
