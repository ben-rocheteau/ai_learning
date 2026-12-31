# `.ap_build_request`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L99))

Builds the URL, headers and JSON body of one request in the chosen provider's format.

## Usage

```r
.ap_build_request(p, messages, system = NULL, json = FALSE)
```

## Arguments

| Argument | Description |
|---|---|
| `p` | From [`llm_provider`](llm_provider). |
| `messages` | List of `list(role, content)`, roles `"user"` and `"assistant"`. |
| `system` | Optional system prompt. |
| `json` | `TRUE` asks for a JSON reply where the API supports it (OpenAI, Gemini); Claude relies on the prompt. |

## Value

`list(url, headers, body)`.

## Details

| Provider | Endpoint | Notes |
|---|---|---|
| Claude | `/messages` | `x-api-key` header; system prompt as `system`; no seed |
| ChatGPT | `/chat/completions` | bearer token; `max_completion_tokens`; `seed`; `response_format` for JSON |
| Gemini | `/models/{model}:generateContent` | `x-goog-api-key` header; `systemInstruction`; assistant role is `model`; `seed` and `responseMimeType` in `generationConfig` |

## Example

```r
req <- .ap_build_request(llm_provider("gemini", api_key = "x"), list(list(role = "user", content = "Hi")))
req$url
```

## Related

- **Calls:** [`.ap_compact`](ap_compact), [`%||%`](null-default-operator)
- **Called by:** [`.ap_request`](ap_request)
