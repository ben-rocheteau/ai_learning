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
# Providers
# ---------------------------------------------------------------------------
# Default models change often: check each provider's model list and edit here,
# or pass `model =` to llm_provider().
#   Claude:  https://docs.anthropic.com/en/docs/about-claude/models
#   OpenAI:  https://platform.openai.com/docs/models
#   Gemini:  https://ai.google.dev/gemini-api/docs/models
AP_PROVIDERS <- list(
  claude = list(
    model    = "claude-sonnet-5-5",
    key_env  = "ANTHROPIC_API_KEY",
    base_url = "https://api.anthropic.com/v1"
  ),
  chatgpt = list(
    model    = "gpt-5-mini",
    key_env  = "OPENAI_API_KEY",
    base_url = "https://api.openai.com/v1"
  ),
  gemini = list(
    model    = "gemini-flash-latest",          # Google's alias for the latest Flash model
                                               # (cheaper: "gemini-flash-lite-latest")
    key_env  = c("GEMINI_API_KEY", "GOOGLE_API_KEY"),
    base_url = "https://generativelanguage.googleapis.com/v1beta"
  ),
  mock = list(                                 # free, offline: echoes the prompt
    model    = "mock",
    key_env  = character(),
    base_url = NA_character_
  )
)

# Which APIs accept a random seed. Claude's API has none; OpenAI's is "best effort".
# Even with a seed, replies are not guaranteed to be identical between runs.
AP_SEED_SUPPORTED <- c(claude = FALSE, chatgpt = TRUE, gemini = TRUE, mock = TRUE)

# Other names accepted by llm_provider().
AP_PROVIDER_ALIASES <- c(
  anthropic = "claude", openai = "chatgpt", gpt = "chatgpt", chat = "chatgpt",
  google = "gemini"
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
