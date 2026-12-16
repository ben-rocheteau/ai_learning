# `.ap_condition`

**Internal helper** · defined in [llm_call.R](File-llm_call) ([`2_AIPrompter/1_Functions/llm_call.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/llm_call.R#L9))

Creates the error conditions the LLM code raises, so callers can react to each kind.

## Usage

```r
.ap_condition(class, message, type)
```

## Arguments

| Argument | Description |
|---|---|
| `class` | `"llm_fatal"`, `"llm_context"` or `"llm_failed"`. |
| `message` | Error message. |
| `type` | Type from [`.ap_classify_error`](ap_classify_error). |

## Value

A condition object.

## Details

- `llm_fatal`: the run cannot continue (out of credits or quota, bad key, unknown model, or still rate-limited after every retry).
- `llm_context`: the conversation is too long for the model.
- `llm_failed`: this request failed; the next one may work.

## Example

```r
tryCatch(llm_chat(provider, "Hi"), llm_fatal = function(e) message("Stopping: ", conditionMessage(e)))
```

## Related

- **Calls:** none
- **Called by:** [`.ap_request`](ap_request)
