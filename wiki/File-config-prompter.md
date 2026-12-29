# `config.R`

Source: [`2_AIPrompter/1_Functions/config.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/config.R)

Settings for the LLM code: output folders, API key loading from `config/api_keys.env`, loading your settings from `config/settings.R`, default models, retry limits.

## Functions

| Function | Description |
|---|---|
| [`load_settings`](load_settings) | Loads your settings for [build_dataset.R](Script-build_dataset) and [run_prompter.R](Script-run_prompter), so you never edit the scripts. |
