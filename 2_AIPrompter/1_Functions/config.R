# Settings for the LLM code. Loaded with source() by 2_AIPrompter/run_prompter.R and
# 1_Data_Cleaning/build_dataset.R (which uses Gemini to rewrite reviews).
# Names start with AP_ so they don't clash with 1_Data_Cleaning's helpers.

# This file lives in <repo>/2_AIPrompter/1_Functions/, so the repo root is two folders up.
AP_REPO_ROOT <- local({
  files <- Filter(Negate(is.null), lapply(rev(sys.frames()), function(f) f$ofile))
  if (!length(files)) stop("config.R must be loaded with source(), not run line by line.", call. = FALSE)
  normalizePath(file.path(dirname(files[[1]]), "..", ".."), winslash = "/")
})

# Results and logs go next to the datasets, in the git-ignored 0_Data folder:
#   0_Data/2_Outputs/results_{run_id}.arrow    0_Data/3_Logs/log_{run_id}.txt
AP_DATA_DIR <- Sys.getenv("AI_LEARNING_DATA_DIR", file.path(AP_REPO_ROOT, "0_Data"))
AP_OUTPUT_DIR <- file.path(AP_DATA_DIR, "2_Outputs")
AP_LOG_DIR <- file.path(AP_DATA_DIR, "3_Logs")

AP_REQUIRED_PACKAGES <- c("curl", "jsonlite", "arrow")

# ---------------------------------------------------------------------------
# API keys: config/api_keys.env (git-ignored; copy config/api_keys.example.env).
# Non-empty values are loaded into environment variables; keys already set
# elsewhere (e.g. ~/.Renviron) are used when the file leaves them empty.
# ---------------------------------------------------------------------------
AP_KEY_FILE <- file.path(AP_REPO_ROOT, "config", "api_keys.env")
local({
  if (!file.exists(AP_KEY_FILE)) return()
  lines <- trimws(readLines(AP_KEY_FILE, warn = FALSE))
  lines <- lines[grepl("^[A-Za-z_][A-Za-z0-9_]*\\s*=", lines)]
  keys <- trimws(sub("=.*$", "", lines))
  values <- trimws(sub("^[^=]*=", "", lines))
  values <- gsub('^["\']|["\']$', "", values)
  keep <- nzchar(values)
  if (any(keep)) do.call(Sys.setenv, as.list(stats::setNames(values[keep], keys[keep])))
})

# ---------------------------------------------------------------------------
# Your settings: config/settings.R (git-ignored), made from config/settings.example.R
# ---------------------------------------------------------------------------
AP_SETTINGS_FILE <- file.path(AP_REPO_ROOT, "config", "settings.R")
AP_SETTINGS_TEMPLATE <- file.path(AP_REPO_ROOT, "config", "settings.example.R")

# Load the settings into `env` (the calling script, by default). Which file:
#   1. a path given after the script name: Rscript run_prompter.R config/settings_x.R
#   2. the AI_LEARNING_SETTINGS environment variable
#   3. config/settings.R, created from the template the first time
# The template is loaded first, so a setting missing from your file keeps its
# template value. Relative paths are read from the repo folder.
load_settings <- function(env = parent.frame(), file = NULL) {
  args <- commandArgs(trailingOnly = TRUE)
  file <- file %||% c(grep("\\.R$", args, value = TRUE, ignore.case = TRUE),
                      Sys.getenv("AI_LEARNING_SETTINGS"))[1]
  if (is.na(file) || !nzchar(file)) {
    file <- AP_SETTINGS_FILE
    if (!file.exists(file)) {
      file.copy(AP_SETTINGS_TEMPLATE, file)
      message("Created config/settings.R from the template. Change your settings there;\n",
              "git ignores it, so it never reaches GitHub.")
    }
  } else if (!file.exists(file) && file.exists(file.path(AP_REPO_ROOT, file))) {
    file <- file.path(AP_REPO_ROOT, file)
  }
  if (!file.exists(file)) stop("Settings file not found: ", file, call. = FALSE)

  template <- new.env(parent = env)
  sys.source(AP_SETTINGS_TEMPLATE, envir = template)
  mine <- new.env(parent = template)   # your file can use template values
  sys.source(file, envir = mine)
  # Settings files written before MODELS existed set a single PROVIDER instead.
  if (exists("PROVIDER", envir = mine, inherits = FALSE) && !exists("MODELS", envir = mine, inherits = FALSE)) {
    assign("MODELS", stats::setNames(list(mine$PROVIDER), mine$PROVIDER$name), envir = mine)
    message("Your settings set PROVIDER; it is now MODELS, a list of models (see the template).")
  }
  list2env(as.list(template, all.names = TRUE), envir = env)
  list2env(as.list(mine, all.names = TRUE), envir = env)
  message("Settings: ", normalizePath(file, winslash = "/"))
  invisible(normalizePath(file, winslash = "/"))
}

# ---------------------------------------------------------------------------
# Providers
# ---------------------------------------------------------------------------
# Default models change often: check each provider's model list and edit here,
# or pass `model =` to llm_provider().
#   Claude:  https://docs.anthropic.com/en/docs/about-claude/models
#   OpenAI:  https://platform.openai.com/docs/models
#   Gemini:  https://ai.google.dev/gemini-api/docs/models
#   Meta:    https://ai.developer.meta.com/docs/models/
#   Llama:   https://openrouter.ai/models?q=llama
#
# format     which request/reply shape the API uses: "anthropic", "openai" (OpenAI's
#            chat completions, also used by Meta and OpenRouter), "gemini" or "mock".
# token_arg  for "openai" format: the name of the reply-length setting it accepts.
# seed       whether the API accepts a random seed. Claude's has none; others are
#            "best effort", so replies are still not guaranteed to be identical.
# effort     how llm_provider(effort = ...) is sent: "anthropic" (output_config.effort),
#            "reasoning_effort" (OpenAI and Meta), "openrouter" (reasoning.effort),
#            "gemini" (thinkingConfig.thinkingLevel) or "none" (not sent).
AP_PROVIDERS <- list(
  claude = list(
    format   = "anthropic",
    model    = "claude-sonnet-5-6",            # cheaper: "claude-haiku-5-5"
    key_env  = "ANTHROPIC_API_KEY",
    base_url = "https://api.anthropic.com/v1",
    seed     = FALSE,
    effort   = "anthropic"
  ),
  chatgpt = list(
    format   = "openai",
    model    = "gpt-6.1-terra",                # OpenAI's replacement for the retired gpt-5-mini
    key_env  = "OPENAI_API_KEY",
    base_url = "https://api.openai.com/v1",
    token_arg = "max_completion_tokens",
    seed     = TRUE,
    effort   = "reasoning_effort"
  ),
  gemini = list(
    format   = "gemini",
    model    = "gemini-flash-latest",          # Google's alias for the latest Flash model
                                               # (cheaper: "gemini-flash-lite-latest")
    key_env  = c("GEMINI_API_KEY", "GOOGLE_API_KEY"),
    base_url = "https://generativelanguage.googleapis.com/v1beta",
    seed     = TRUE,
    effort   = "gemini"
  ),
  meta = list(                                 # Meta Model API: Meta's own Muse Spark models
    format   = "openai",
    model    = "muse-spark-1.1",
    key_env  = c("META_API_KEY", "MODEL_API_KEY"),
    base_url = "https://api.meta.ai/v1",
    token_arg = "max_completion_tokens",
    seed     = FALSE,
    effort   = "reasoning_effort"
  ),
  llama = list(                                # Meta's open Llama models, hosted by OpenRouter
    format   = "openai",
    model    = "meta-llama/llama-3.3-70b-instruct",
    key_env  = "OPENROUTER_API_KEY",
    base_url = "https://openrouter.ai/api/v1",
    token_arg = "max_tokens",
    seed     = TRUE,
    effort   = "openrouter"
  ),
  mock = list(                                 # free, offline: echoes the prompt
    format   = "mock",
    model    = "mock",
    key_env  = character(),
    base_url = NA_character_,
    seed     = TRUE,
    effort   = "none"
  )
)

# Thinking effort levels accepted by llm_provider(effort = ...), lowest first.
# Not every API takes every level: llm_provider() moves an unsupported level to the
# nearest one the API takes, with a message.
AP_EFFORT_LEVELS <- c("none", "minimal", "low", "medium", "high", "xhigh", "max")
AP_EFFORT_SUPPORTED <- list(
  anthropic        = c("low", "medium", "high", "xhigh", "max"),   # thinking can't be turned off
  reasoning_effort = AP_EFFORT_LEVELS,                              # per model; Muse rejects "none"
  openrouter       = c("none", "minimal", "low", "medium", "high", "xhigh"),
  gemini           = c("minimal", "low", "medium", "high")
)

# Other names accepted by llm_provider().
AP_PROVIDER_ALIASES <- c(
  anthropic = "claude", openai = "chatgpt", gpt = "chatgpt", chat = "chatgpt",
  google = "gemini", muse = "meta", openrouter = "llama"
)

# ---------------------------------------------------------------------------
# Robustness
# ---------------------------------------------------------------------------
AP_MAX_RETRIES <- 5          # retries for rate limits, overload and network errors
AP_MAX_WAIT_SECONDS <- 120   # longest single wait between retries
AP_TIMEOUT_SECONDS <- 300    # per request

# Sent when a reply was cut off by the output-token limit.
AP_CONTINUE_PROMPT <- paste(
  "Your previous reply was cut off.",
  "Continue exactly where you stopped, without repeating anything."
)
