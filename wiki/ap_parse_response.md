# `.ap_parse_response`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L108))

Turns a provider's reply into the same shape for every API.

## Usage

```r
.ap_parse_response(p, json)
```

## Arguments

| Argument | Description |
|---|---|
| `p` | From [`llm_provider`](llm_provider). |
| `json` | The parsed JSON reply. |

## Value

`list(text, finish, tokens_in, tokens_out)`. `finish` is `"stop"` for a complete reply and `"length"` when it was cut off by `max_tokens`; other values (e.g. `"refusal"`, `"blocked:SAFETY"`) are passed through.

## Details

Gemini's thinking tokens are counted in `tokens_out`, since they are billed as output.

## Example

```r
# used inside .ap_request()
```

## Related

- **Calls:** [`%||%`](null-default-operator)
- **Called by:** [`.ap_request`](ap_request)
