# `print.llm_provider`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L47))

Prints a provider on one line, without the API key.

## Usage

```r
print.llm_provider(x, ...)
```

## Arguments

| Argument | Description |
|---|---|
| `x` | From [`llm_provider`](llm_provider). |
| `...` | Ignored. |

## Value

`x`, invisibly.

## Details

Notes when a seed is set for an API that doesn't support one.

## Example

```r
llm_provider("mock", seed = 1)
#> <llm_provider> mock, model mock, max_tokens 1024, seed 1
```

## Related

- **Calls:** none
- **Called by:** no other function (you call it directly)
