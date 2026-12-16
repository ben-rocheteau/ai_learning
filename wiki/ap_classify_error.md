# `.ap_classify_error`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L177))

Decides what to do about a failed request.

## Usage

```r
.ap_classify_error(status, body, headers = list())
```

## Arguments

| Argument | Description |
|---|---|
| `status` | HTTP status code. |
| `body` | Response body. |
| `headers` | Response headers (for `retry-after`). |

## Value

`list(type, message, wait)`, where `wait` is the server's suggested wait in seconds (or `NA`).

## Details

| `type` | Meaning | What happens |
|---|---|---|
| `retry` | rate limit, overload, server error | wait and try again |
| `quota` | out of credits or daily quota | stop the run; resume later |
| `auth` | bad or missing API key | stop the run |
| `model` | unknown model or endpoint | stop the run |
| `context` | conversation too long for the model | row fails (batch mode trims history) |
| `request` | anything else wrong with the request | row fails |

## Example

```r
.ap_classify_error(429, '{"error": {"code": "insufficient_quota"}}')$type   # "quota"
```

## Related

- **Calls:** [`%||%`](null-default-operator)
- **Called by:** [`.ap_request`](ap_request)
