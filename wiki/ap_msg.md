# `.ap_msg`

**Internal helper** · defined in [prompter.R](File-prompter) ([`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R#L37))

Creates one conversation message.

## Usage

```r
.ap_msg(role, content)
```

## Arguments

| Argument | Description |
|---|---|
| `role` | `"user"` or `"assistant"`. |
| `content` | Message text. |

## Value

`list(role, content)`.

## Example

```r
.ap_msg("user", "Hello")
```

## Related

- **Calls:** none
- **Called by:** [`run_prompter`](run_prompter)
