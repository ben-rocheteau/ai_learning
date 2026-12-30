# `providers.R`

Source: [`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R)

Claude, ChatGPT, Gemini and mock adapters: building requests, reading replies, classifying errors.

## Functions

| Function | Description |
|---|---|
| [`llm_provider`](llm_provider) | Chooses the API, model and reply settings used for every request. |
| [`.ap_effort`](ap_effort) *(internal)* | Checks a thinking effort level and moves it to the nearest level the API takes. |
| [`print.llm_provider`](print_llm_provider) *(internal)* | Prints a provider on one line, without the API key. |
| [`.ap_compact`](ap_compact) *(internal)* | Removes `NULL` entries from a list, so unset options aren't sent in requests. |
| [`.ap_build_request`](ap_build_request) *(internal)* | Builds the URL, headers and JSON body of one request in the chosen provider's format. |
| [`.ap_parse_response`](ap_parse_response) *(internal)* | Turns a provider's reply into the same shape for every API. |
| [`.ap_mock_reply`](ap_mock_reply) *(internal)* | Offline stand-in for an API, used by `llm_provider("mock")`. |
| [`.ap_classify_error`](ap_classify_error) *(internal)* | Decides what to do about a failed request. |
