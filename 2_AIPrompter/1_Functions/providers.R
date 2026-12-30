# One small adapter per LLM API: build the HTTP request, read the reply, and
# classify errors. Everything else in the prompter is provider-neutral.
#
# Messages are passed around as a list of list(role = "user"|"assistant", content = "...").

`%||%` <- function(a, b) if (is.null(a)) b else a

# Create a provider: which API, which model, and how long replies may be.
#   name        "claude", "chatgpt", "gemini", "meta" (Muse Spark) or "llama" (Llama on
#               OpenRouter); also "anthropic", "openai", "google", "muse", "openrouter".
#               "mock" is a free offline dry run.
#   model       model ID; NULL = the default in config.R.
#   api_key     NULL = read from the environment variable in config.R (ANTHROPIC_API_KEY,
#               OPENAI_API_KEY, GEMINI_API_KEY, META_API_KEY, OPENROUTER_API_KEY).
#   max_tokens  maximum length of each reply, in tokens. Current models "think" before
#               answering and that counts too, so leave room: 4096 by default.
#   temperature NULL = the provider's default. Leave it NULL for current Claude models and
#               some OpenAI models: they reject any other value.
#   seed        integer sent with every request where the API supports it (Gemini, OpenAI,
#               OpenRouter); ignored by Claude and Meta. NULL = no seed.
#   base_url    NULL = the official API. Set it for proxies or other OpenAI-compatible
#               servers, e.g. Llama on your own computer with Ollama:
#               llm_provider("llama", model = "llama3.3", base_url = "http://localhost:11434/v1",
#                            api_key = "ollama")
llm_provider <- function(name = "claude", model = NULL, api_key = NULL, max_tokens = 4096,
                         temperature = NULL, seed = NULL, base_url = NULL, effort = NULL) {
  key <- tolower(name)
  key <- if (key %in% names(AP_PROVIDER_ALIASES)) AP_PROVIDER_ALIASES[[key]] else key
  if (!key %in% names(AP_PROVIDERS)) {
    stop("Unknown provider '", name, "'. Use one of: ",
         paste(c(names(AP_PROVIDERS), names(AP_PROVIDER_ALIASES)), collapse = ", "), call. = FALSE)
  }
  cfg <- AP_PROVIDERS[[key]]

  # A missing key only stops things at the first request, so a settings file can
  # describe models for both steps without needing every key.
  if (is.null(api_key) && length(cfg$key_env)) {
    found <- Filter(nzchar, Sys.getenv(cfg$key_env))
    if (length(found)) api_key <- found[[1]]
  }

  model <- model %||% cfg$model
  if (key == "claude" && !is.null(temperature)) {
    warning("Most current Claude models reject `temperature` and the request will fail. ",
            "Leave temperature = NULL unless you use an older model that accepts it.", call. = FALSE)
  }

  effort <- .ap_effort(effort, cfg$effort %||% "none", key)

  structure(list(
    name = key, format = cfg$format, model = model, api_key = api_key, key_env = cfg$key_env,
    effort = effort, effort_style = cfg$effort %||% "none",
    token_arg = cfg$token_arg, seed_supported = isTRUE(cfg$seed),
    max_tokens = as.integer(max_tokens), temperature = temperature,
    seed = if (is.null(seed)) NULL else as.integer(seed),
    base_url = sub("/+$", "", base_url %||% cfg$base_url)
  ), class = "llm_provider")
}

# Check a thinking effort level and move it to the nearest level the API takes.
.ap_effort <- function(effort, style, provider_name) {
  if (is.null(effort)) return(NULL)
  effort <- tolower(as.character(effort))
  if (length(effort) != 1 || !effort %in% AP_EFFORT_LEVELS) {
    stop("effort must be one of: ", paste(AP_EFFORT_LEVELS, collapse = ", "), call. = FALSE)
  }
  if (style == "none") {
    if (provider_name != "mock") message("effort is ignored for ", provider_name, ".")
    return(effort)
  }
  ok <- AP_EFFORT_SUPPORTED[[style]]
  if (!effort %in% ok) {
    rank <- match(effort, AP_EFFORT_LEVELS)
    nearest <- ok[which.min(abs(match(ok, AP_EFFORT_LEVELS) - rank))]
    message(sprintf("%s doesn't take effort \"%s\"; using \"%s\".", provider_name, effort, nearest))
    effort <- nearest
  }
  effort
}

print.llm_provider <- function(x, ...) {
  cat(sprintf("<llm_provider> %s, model %s, max_tokens %d%s%s%s\n", x$name, x$model, x$max_tokens,
              if (is.null(x$effort)) "" else sprintf(", effort %s", x$effort),
              if (is.null(x$temperature)) "" else sprintf(", temperature %s", x$temperature),
              if (is.null(x$seed)) "" else sprintf(", seed %d%s", x$seed,
                if (x$seed_supported) "" else " (not supported by this API)")))
  invisible(x)
}

# Drop NULL entries so they are not sent as {} in JSON.
.ap_compact <- function(x) x[!vapply(x, is.null, logical(1))]

# ---------------------------------------------------------------------------
# Requests: list(url, headers, body)
#   json = TRUE asks for a JSON reply where the API supports it (OpenAI, Gemini);
#   Claude relies on the prompt asking for JSON.
# ---------------------------------------------------------------------------

.ap_build_request <- function(p, messages, system = NULL, json = FALSE) {
  switch(p$format,
    anthropic = list(
      url = paste0(p$base_url, "/messages"),
      headers = c(`x-api-key` = p$api_key, `anthropic-version` = "2023-06-01"),
      body = .ap_compact(list(
        model = p$model, max_tokens = p$max_tokens, system = system,
        temperature = p$temperature, messages = messages,
        output_config = if (!is.null(p$effort)) list(effort = p$effort)
      ))
    ),
    openai = {
      body <- list(
        model = p$model,
        messages = c(if (!is.null(system)) list(list(role = "system", content = system)), messages),
        temperature = p$temperature, seed = if (p$seed_supported) p$seed,
        response_format = if (json) list(type = "json_object"),
        reasoning_effort = if (identical(p$effort_style, "reasoning_effort")) p$effort,
        reasoning = if (identical(p$effort_style, "openrouter") && !is.null(p$effort)) list(effort = p$effort)
      )
      body[[p$token_arg %||% "max_completion_tokens"]] <- p$max_tokens
      list(
        url = paste0(p$base_url, "/chat/completions"),
        headers = c(Authorization = paste("Bearer", p$api_key)),
        body = .ap_compact(body)
      )
    },
    gemini = list(
      url = sprintf("%s/models/%s:generateContent", p$base_url, p$model),
      headers = c(`x-goog-api-key` = p$api_key),
      body = .ap_compact(list(
        systemInstruction = if (!is.null(system)) list(parts = list(list(text = system))),
        contents = lapply(messages, function(m) list(
          role = if (m$role == "assistant") "model" else "user",
          parts = list(list(text = m$content))
        )),
        generationConfig = .ap_compact(list(maxOutputTokens = p$max_tokens,
                                            temperature = p$temperature, seed = p$seed,
                                            responseMimeType = if (json) "application/json",
                                            thinkingConfig = if (!is.null(p$effort)) list(thinkingLevel = p$effort)))
      ))
    ),
    stop("No request builder for API format ", p$format)
  )
}

# ---------------------------------------------------------------------------
# Replies: list(text, finish, tokens_in, tokens_out)
#   finish is "stop" (complete), "length" (hit max_tokens), or the provider's own
#   reason (e.g. "refusal", "SAFETY", "blocked").
# ---------------------------------------------------------------------------

.ap_parse_response <- function(p, json) {
  num <- function(x) if (is.null(x)) 0 else as.numeric(x)
  switch(p$format,
    anthropic = {
      texts <- vapply(Filter(function(b) identical(b$type, "text"), json$content %||% list()),
                      function(b) b$text, character(1))
      reason <- json$stop_reason %||% "unknown"
      list(text = paste(texts, collapse = ""),
           finish = switch(reason, end_turn = , stop_sequence = "stop", max_tokens = "length", reason),
           tokens_in = num(json$usage$input_tokens), tokens_out = num(json$usage$output_tokens))
    },
    openai = {
      choice <- json$choices[[1]] %||% list()
      msg <- choice$message %||% list()
      reason <- choice$finish_reason %||% "unknown"
      text <- msg$content %||% ""
      if (!nzchar(text) && !is.null(msg$refusal)) {
        text <- msg$refusal
        reason <- "refusal"
      }
      list(text = text, finish = if (reason == "stop") "stop" else reason,
           tokens_in = num(json$usage$prompt_tokens), tokens_out = num(json$usage$completion_tokens))
    },
    gemini = {
      usage <- json$usageMetadata %||% list()
      tokens <- list(tokens_in = num(usage$promptTokenCount),
                     tokens_out = num(usage$candidatesTokenCount) + num(usage$thoughtsTokenCount))
      cand <- json$candidates[[1]]
      if (is.null(cand)) {
        return(c(list(text = "", finish = paste0("blocked:", json$promptFeedback$blockReason %||% "unknown")),
                 tokens))
      }
      parts <- Filter(function(x) !isTRUE(x$thought) && !is.null(x$text), cand$content$parts %||% list())
      reason <- cand$finishReason %||% "unknown"
      c(list(text = paste(vapply(parts, function(x) x$text, character(1)), collapse = ""),
             finish = switch(reason, STOP = "stop", MAX_TOKENS = "length", reason)),
        tokens)
    },
    stop("No response parser for API format ", p$format)
  )
}

# Offline stand-in: replies with a short echo of the last message. In JSON mode
# (batched rewrites) it echoes each item back as {"rewrites": [{"id", "rewrite"}]}.
.ap_mock_reply <- function(p, messages, system = NULL, json = FALSE) {
  last <- messages[[length(messages)]]$content
  text <- sprintf("[mock reply to: %s]", substr(gsub("\\s+", " ", last), 1, 80))
  if (json) {
    items <- tryCatch(jsonlite::fromJSON(sub("^[^{]*", "", last), simplifyVector = FALSE)$items,
                      error = function(e) list())
    text <- jsonlite::toJSON(list(rewrites = lapply(items, function(x)
      list(id = x$id, rewrite = paste("[mock rewrite]", x$text)))), auto_unbox = TRUE)
  }
  list(text = text, finish = "stop",
       tokens_in = sum(nchar(vapply(messages, `[[`, "", "content"))) %/% 4,
       tokens_out = nchar(text) %/% 4)
}

# ---------------------------------------------------------------------------
# Errors
# ---------------------------------------------------------------------------
# Returns list(type, message, wait):
#   retry    temporary (rate limit, overload, server error): wait and try again
#   quota    out of credits / quota: stop the run, resume later
#   auth     bad or missing API key: stop the run
#   model    unknown model or endpoint: stop the run
#   context  conversation longer than the model's context window
#   request  anything else wrong with this request: skip the row

.ap_classify_error <- function(status, body, headers = list()) {
  msg <- tryCatch({
    j <- jsonlite::fromJSON(body, simplifyVector = FALSE)
    e <- j$error %||% j
    if (is.list(e)) paste(c(e$type, e$code, e$status, e$message), collapse = ": ") else as.character(e)
  }, error = function(e) substr(body, 1, 500))
  low <- tolower(paste(msg, body))

  # Wait time suggested by the server: Retry-After header, or Gemini's RetryInfo.
  wait <- suppressWarnings(as.numeric(headers[["retry-after"]]))
  if (is.null(wait) || !length(wait) || is.na(wait)) {
    m <- regmatches(body, regexpr('"retryDelay"\\s*:\\s*"[0-9.]+s"', body))
    wait <- if (length(m)) as.numeric(gsub("[^0-9.]", "", m)) else NA_real_
  }

  type <-
    # OpenAI "insufficient_quota", Anthropic "credit balance is too low", Gemini daily quotas.
    # (Per-minute limits share wording with these but are "retry".)
    if (grepl("insufficient_quota|credit balance|perday|per_day|requests per day", low)) "quota"
    else if (status %in% c(401, 403) || grepl("api key not valid|invalid x-api-key|incorrect api key", low)) "auth"
    else if (status == 413 || grepl("prompt is too long|context_length_exceeded|context window|maximum context length|input token count.*exceeds|too many tokens", low)) "context"
    else if (status == 404) "model"
    else if (status %in% c(408, 409, 425, 429, 500, 502, 503, 504, 529) || status >= 500) "retry"
    else "request"

  list(type = type, message = sprintf("HTTP %s: %s", status, msg), wait = wait)
}
