# `.ap_compact`

**Internal helper** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L56))

Removes `NULL` entries from a list, so unset options aren't sent in requests.

## Usage

```r
.ap_compact(x)
```

## Arguments

| Argument | Description |
|---|---|
| `x` | A list. |

## Value

`x` without its `NULL` entries.

## Example

```r
.ap_compact(list(a = 1, b = NULL))
```

## Related

- **Calls:** none
- **Called by:** [`.ap_build_request`](ap_build_request)
