# `llm_provider`

**Main function** · defined in [providers.R](File-providers) ([`2_AIPrompter/1_Functions/providers.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/providers.R#L25))

Chooses the API, model and reply settings used for every request.

## Usage

```r
llm_provider(
  name = "claude",
  model = NULL,
  api_key = NULL,
  max_tokens = 4096,
  temperature = NULL,
  seed = NULL,
  base_url = NULL,
  effort = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `name` | `"claude"`, `"chatgpt"`, `"gemini"`, `"meta"` (Meta's Muse Spark models) or `"llama"` (Llama through OpenRouter); also `"anthropic"`, `"openai"`, `"google"`, `"muse"`, `"openrouter"`. `"mock"` is a free offline dry run. |
| `model` | Model ID; `NULL` uses the default in `2_AIPrompter/1_Functions/config.R`. |
| `api_key` | `NULL` (default) reads it from `config/api_keys.env` or the environment (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`, `META_API_KEY`, `OPENROUTER_API_KEY`). |
| `max_tokens` | Maximum length of each reply, in tokens. Current models think before answering and that counts too, so the default is a generous 4096. |
| `temperature` | `NULL` (default) uses the provider's default. Leave it unset for current Claude models and some OpenAI models, which reject any other value; setting it for Claude gives a warning. |
| `seed` | Integer sent with every request where the API supports it (Gemini, OpenAI and OpenRouter, all on a best-effort basis). Claude's and Meta's APIs have no seed, so it is ignored there. |
| `base_url` | `NULL` uses the official API. Set it for a proxy or another OpenAI-compatible server, e.g. Llama on your own computer with Ollama: `llm_provider("llama", model = "llama3.3", base_url = "http://localhost:11434/v1", api_key = "ollama")`. |
| `effort` | How much hidden thinking the model does: `"none"`, `"minimal"`, `"low"`, `"medium"`, `"high"`, `"xhigh"` or `"max"`. `NULL` (default) leaves the model's own default. Sent as `output_config.effort` to Claude, `reasoning_effort` to ChatGPT and Meta, `reasoning.effort` to OpenRouter, and `thinkingConfig.thinkingLevel` to Gemini. A level the API doesn't take is moved to the nearest one it does, with a message: Claude takes `low` to `max` (thinking can't be turned off), Gemini `minimal` to `high`. Which levels a given model accepts can differ; Muse rejects `"none"`. Thinking is billed as output, so lower effort costs less, but may change the answers. |

## Value

An object of class `llm_provider`; printing it shows the provider, model and settings.

## Details

Stops if the name is unknown. A missing API key only stops things at the first request (as `llm_fatal`), with a message saying where to put the key, so a settings file can set up models for both steps without every key. Each provider's API format, default model, key name and address are set in `AP_PROVIDERS` in `2_AIPrompter/1_Functions/config.R`; `meta` and `llama` use OpenAI's request format.

## Example

```r
claude <- llm_provider("claude", model = "claude-haiku-5-5")
meta   <- llm_provider("meta")
llama  <- llm_provider("llama", seed = 42)
muse   <- llm_provider("meta", effort = "low")   # less hidden thinking, lower cost
gemini <- llm_provider("gemini", model = "gemini-flash-lite-latest", temperature = 0, seed = 42)
dry    <- llm_provider("mock")
```

## Related

- **Calls:** [`%||%`](null-default-operator), [`.ap_effort`](ap_effort)
- **Called by:** no other function (you call it directly)
