# `.ap_effort`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L61))

Checks a thinking effort level and moves it to the nearest level the API takes.

## Usage

```r
.ap_effort(effort, style, provider_name)
```

## Arguments

| Argument | Description |
|---|---|
| `effort` | The level asked for, or `NULL`. |
| `style` | How the provider takes effort, from `AP_PROVIDERS`: `"anthropic"`, `"reasoning_effort"`, `"openrouter"`, `"gemini"` or `"none"`. |
| `provider_name` | Provider name, for messages. |

## Value

The level to send, or `NULL`. Stops for a level not in `AP_EFFORT_LEVELS`; for a level the API doesn't take (from `AP_EFFORT_SUPPORTED`), uses the nearest one and says so.

## Example

```r
.ap_effort("none", "anthropic", "claude")
#> claude doesn't take effort "none"; using "low".
#> "low"
```

## Related

- **Calls:** none
- **Called by:** [`llm_provider`](llm_provider)
