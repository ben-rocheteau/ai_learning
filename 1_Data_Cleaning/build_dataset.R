# Step 1: Dataset generation, for one dataset at a time.
#   1. download the raw data       -> 0_Data/0_Raw_Data/{dataset}.{extension}
#   2. take a seeded random sample, keep the useful columns, tidy the reviews,
#      add rating_class ("high" above 2.5 stars, otherwise "low")
#   3. have Gemini rewrite each review into "transformed_review"
#   4. save                        -> 0_Data/1_Clean_Data/{dataset}.arrow
#
# Don't edit this file. Your settings (dataset, sample size, rewrite model) are in
# config/settings.R, which git ignores; it is created from config/settings.example.R
# the first time you run this. Then click "Source" in RStudio, or run:
#   Rscript 1_Data_Cleaning/build_dataset.R
# Columns kept, sample size, seed and the high-rating rule per dataset: config/datasets.R
# API keys: config/api_keys.env (copy config/api_keys.example.env)
#
# If it stops (quota, rate limits, Ctrl+C), run it again: rows already rewritten
# with the same settings are kept.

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
      if (dir.exists(file.path(dir, "1_Data_Cleaning", "1_Functions"))) {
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
clean <- build_dataset(DATASET, REWRITER, REWRITE_INSTRUCTIONS, batch_size = BATCH_SIZE, n_rows = N_ROWS)

# To look at it:  View(clean)
# Saved in 0_Data/1_Clean_Data/<DATASET>.arrow; read it again with load_clean_data(DATASET).
