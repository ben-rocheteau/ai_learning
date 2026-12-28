# `llm_provider`

**Main function** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L20))

Chooses the API, model and reply settings used for every request.

## Usage

```r
llm_provider(
  name = "claude",
  model = NULL,
  api_key = NULL,
  max_tokens = 1024,
  temperature = NULL,
  seed = NULL,
  base_url = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `name` | `"claude"`, `"chatgpt"` or `"gemini"` (also `"anthropic"`, `"openai"`, `"google"`), or `"mock"` for a free offline dry run. |
| `model` | Model ID; `NULL` uses the default in `2_AIPrompter/1_Functions/config.R`. |
| `api_key` | `NULL` (default) reads it from `config/api_keys.env` or the environment (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`). |
| `max_tokens` | Maximum length of each reply, in tokens. |
| `temperature` | `NULL` uses the provider's default; `0` gives the most repeatable replies. Some OpenAI models only accept the default. |
| `seed` | Integer sent with every request where the API supports it (Gemini, and OpenAI on a best-effort basis). Claude's API has no seed, so it is ignored there. |
| `base_url` | `NULL` uses the official API. Set it for a proxy or an OpenAI-compatible server, e.g. Ollama with `name = "chatgpt"`. |

## Value

An object of class `llm_provider`; printing it shows the provider, model and settings.

## Details

Stops if the name is unknown or no API key is found; the message says where to put the key.

## Example

```r
claude <- llm_provider("claude", temperature = 0, max_tokens = 1024)
gemini <- llm_provider("gemini", model = "gemini-flash-lite-latest", temperature = 0, seed = 42)
dry    <- llm_provider("mock")
```

## Related

- **Calls:** [`%||%`](null-default-operator)
- **Called by:** no other function (you call it directly)
