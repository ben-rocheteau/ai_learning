# `llm_call.R`

Source: [`2_AIPrompter/1_Functions/llm_call.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/llm_call.R)

One LLM call with retries, back-off and continuation of cut-off replies.

## Functions

| Function | Description |
|---|---|
| [`.ap_condition`](ap_condition) *(internal)* | Creates the error conditions the LLM code raises, so callers can react to each kind. |
| [`.ap_request`](ap_request) *(internal)* | Sends one request, retrying temporary failures. |
| [`llm_chat`](llm_chat) | Sends a conversation to the model and returns the reply, continuing it if it was cut off. |
