# Step 2: AI prompting.
#   send the priming (setup) message, then for each row of a clean dataset:
#     prompt 1 -> save response 1,  prompt 2 -> save response 2
#   Results: 0_Data/2_Outputs/results_{RUN_ID}.arrow
#   Log:     0_Data/3_Logs/log_{RUN_ID}.txt  (date, model, prompts, seed, ...)
#
# Edit the settings below, then click "Source" in RStudio, or run:
#   Rscript 2_AIPrompter/run_prompter.R
# API keys: config/api_keys.env (copy config/api_keys.example.env)
#
# If it stops (out of credits, rate limits, Ctrl+C), run it again with the same
# RUN_ID: it continues where it stopped.

# ---- Find this repo, install missing packages, load the helper functions ---
local({
  this_file <- c(
    sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)),          # Rscript
    unlist(lapply(rev(sys.frames()), function(f) f$ofile)),                           # source()
    if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable())  # RStudio, line by line
      tryCatch(rstudioapi::getSourceEditorContext()$path, error = function(e) NULL)
  )
  starts <- c(dirname(this_file[nzchar(this_file)]), getwd())
  for (dir in normalizePath(starts, winslash = "/", mustWork = FALSE)) {
    repeat {
      if (dir.exists(file.path(dir, "2_AIPrompter", "1_Functions"))) {
        source(file.path(dir, "config", "install_packages.R"))   # install missing packages
        for (sub in c("1_Data_Cleaning", "2_AIPrompter")) {
          for (f in list.files(file.path(dir, sub, "1_Functions"), "\\.R$", full.names = TRUE)) source(f)
        }
        return(invisible())
      }
      if (dirname(dir) == dir) break
      dir <- dirname(dir)
    }
  }
  stop("Could not find the ai_learning repo (looked from: ", paste(unique(starts), collapse = ", "),
       ").\nOpen ai_learning.Rproj in RStudio, or setwd() to the repo folder.", call. = FALSE)
})

# ---- Settings ------------------------------------------------------------------
DATASET <- "amazon_All_Beauty"           # made by 1_Data_Cleaning/build_dataset.R
RUN_ID  <- "amazon_beauty_claude_v1"     # names the results and log files; reuse it to resume
MODE    <- "single"                      # "single": no history between rows
                                         # "batch":  one conversation through all rows

# Leave temperature unset: current Claude models (and some OpenAI ones) reject it.
# max_tokens includes the model's hidden "thinking", so keep it generous.
# The seed is ignored by Claude and Meta (their APIs have none).
# "mock" is a free offline dry run.
PROVIDER <- llm_provider("claude", seed = 42, max_tokens = 4096)
# PROVIDER <- llm_provider("claude", model = "claude-haiku-5-5", seed = 42, max_tokens = 4096)
# PROVIDER <- llm_provider("chatgpt", seed = 42, max_tokens = 4096)
# PROVIDER <- llm_provider("gemini", seed = 42, max_tokens = 4096)
# PROVIDER <- llm_provider("meta", max_tokens = 4096)              # Meta's Muse Spark
# PROVIDER <- llm_provider("llama", seed = 42, max_tokens = 4096)  # Llama 3.3 via OpenRouter
# PROVIDER <- llm_provider("mock")

# [column] is replaced by that column's value for the row, e.g. [review], [rating],
# [transformed_review], [title].
PROMPTS <- prompter_prompts(
  priming  = paste("You will read product reviews one at a time and answer questions about them.",
                   "Be concise."),
  prompt_1 = "The review is: [transformed_review]\nSummarise it in one sentence.",
  prompt_2 = "Our model thinks this is likely to have a [rating] rating. Do you agree? Answer yes or no, then explain in one sentence."
)

# ---- Run -----------------------------------------------------------------------
data <- load_clean_data(DATASET)
# data <- head(data, 20)                 # try a few rows first

results <- run_prompter(data, PROMPTS, PROVIDER, run_id = RUN_ID, mode = MODE, dataset = DATASET)

# One observation, nothing saved:
# one <- prompt_one(list(transformed_review = "Great value.", rating = 5), PROMPTS, PROVIDER)

# Other formats: .csv, .txt (readable transcript), .rds, .parquet
# write_results(results, file.path(AP_OUTPUT_DIR, paste0("results_", RUN_ID, ".txt")))
