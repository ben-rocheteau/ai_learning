# `load_settings`

**Main function** · defined in [config.R](File-config-prompter) ([`2_AIPrompter/1_Functions/config.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/config.R#L49))

Loads your settings for [build_dataset.R](Script-build_dataset) and [run_prompter.R](Script-run_prompter), so you never edit the scripts.

## Usage

```r
load_settings(env = parent.frame(), file = NULL)
```

## Arguments

| Argument | Description |
|---|---|
| `env` | Where to put the settings; by default, the script that calls it. |
| `file` | Settings file to use; `NULL` (default) picks one as described below. |

## Value

Invisibly, the path of the settings file used.

## Details

Which file is used:

1. a `.R` path given after the script name: `Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R`;
2. otherwise the `AI_LEARNING_SETTINGS` environment variable;
3. otherwise `config/settings.R`, which is created from `config/settings.example.R` the first time.

The template is loaded first, then your file, so any setting your file doesn't define keeps the template's value. A file that still sets a single `PROVIDER` (from before `MODELS`) has it turned into `MODELS`. Relative paths are read from the repo folder. `config/settings*.R` files (except the template) are ignored by git. See [Configuration](Configuration#your-settings).

## Example

```r
load_settings()
RUN_ID
Sys.setenv(AI_LEARNING_SETTINGS = "config/settings_haiku.R"); load_settings()
```

## Related

- **Calls:** [`%||%`](null-default-operator)
- **Called by:** no other function (you call it directly)
