# Step 1, alternative: a stratified dataset (e.g. by star rating), from one or more
# raw datasets, instead of a simple random sample.
#   1. read a seeded pool of rows from each raw dataset and clean it
#   2. estimate each stratum's share of the population
#   3. allocate the sample: by default Neyman on the first guesses of a pilot run,
#      so strata where the models' answers vary more (e.g. 2 and 3 stars) get more rows
#   4. draw the sample, have Gemini rewrite it, save with a weight per row
#                                  -> 0_Data/1_Clean_Data/{STRAT_NAME}.arrow
# Then set DATASET <- STRAT_NAME in config/settings.R for steps 2 and 3; step 3 uses
# the weights so overall figures still describe the population.
#
# Don't edit this file. The STRAT_* settings are in config/settings.R (see the
# template, config/settings.example.R). Then click "Source" in RStudio, or run:
#   Rscript 1_Data_Cleaning/build_stratified_dataset.R
#
# If the rewrite stops (quota, rate limits, Ctrl+C), run it again: the sample is the
# same and rows already rewritten are kept.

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
clean <- build_stratified_dataset(
  STRAT_NAME, STRAT_SOURCES, REWRITER, REWRITE_INSTRUCTIONS, batch_size = BATCH_SIZE,
  n = STRAT_N, allocation = STRAT_ALLOCATION, pilot = STRAT_PILOT, measure = STRAT_MEASURE,
  strata = STRAT_BY, by_source = STRAT_BY_SOURCE, pool = STRAT_POOL, min_n = STRAT_MIN,
  seed = STRAT_SEED)

# To look at it:  View(clean);  rows per stratum: table(clean$stratum)
# Saved in 0_Data/1_Clean_Data/<STRAT_NAME>.arrow; read it again with load_clean_data(STRAT_NAME).
