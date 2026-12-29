# Step 2: AI prompting.
#   send the priming (setup) message, then for each row of a clean dataset:
#     prompt 1 -> save response 1,  prompt 2 -> save response 2
#   Results: 0_Data/2_Outputs/results_{RUN_ID}.arrow
#   Log:     0_Data/3_Logs/log_{RUN_ID}.txt  (date, model, prompts, seed, ...)
#
# Runs every model listed in MODELS, one after another or all at once (PARALLEL).
#
# Don't edit this file. Your settings (dataset, run ID, models, prompts) are in
# config/settings.R, which git ignores; it is created from config/settings.example.R
# the first time you run this. Then click "Source" in RStudio, or run:
#   Rscript 2_AIPrompter/run_prompter.R
#   Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R   # another settings file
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

# ---- Settings: config/settings.R ----------------------------------------------
load_settings()

# ---- Run -----------------------------------------------------------------------
data <- load_clean_data(DATASET)
if (!is.null(MAX_ROWS)) data <- head(data, MAX_ROWS)

results <- run_models(data, PROMPTS, MODELS, run_id = RUN_ID, parallel = PARALLEL,
                      mode = MODE, dataset = DATASET, delay = DELAY, extract = EXTRACT)

# To look at one model's results:  View(results$mock)   (use the names in MODELS)
# Saved in 0_Data/2_Outputs/results_<RUN_ID>_<name>.arrow; read them again with
# read_results("pilot_mock"). Summary of all models: attr(results, "summary")
# Other formats: write_results(results, "0_Data/2_Outputs/my_results.csv")   # or .txt transcript
