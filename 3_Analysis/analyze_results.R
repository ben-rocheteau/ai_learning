# Step 3: analysis.
#   For every model in MODELS, reads its results (results_{RUN_ID}_{name}.arrow) and
#   measures how good its first guess is and how far its second guess moves toward
#   what "our model" said. Saves in 0_Data/4_Analysis/{RUN_ID}/:
#     summary.csv               one row of measures per model (see 3_Analysis/1_Functions/analysis.R)
#     by_stars.csv              the same measures for each star rating (Amazon datasets)
#     rows.csv                  every row: model, id, rating_class, first, second, update, ...
#     first_vs_second.png       first guess against second guess, per model
#     measures.png              ranking, accuracy and updating, all models side by side
#     first_guess_by_stars.png  average first guess per star rating (Amazon datasets)
#
# Don't edit this file. It uses DATASET, RUN_ID, MODELS and (optionally) SPEND from
# config/settings.R. Click "Source" in RStudio, or run:
#   Rscript 3_Analysis/analyze_results.R
#   Rscript 3_Analysis/analyze_results.R config/settings_haiku.R   # another settings file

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
      if (dir.exists(file.path(dir, "3_Analysis", "1_Functions"))) {
        source(file.path(dir, "config", "install_packages.R"))   # install missing packages
        for (sub in c("1_Data_Cleaning", "2_AIPrompter", "3_Analysis")) {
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

# ---- Analyse -------------------------------------------------------------------
runs <- stats::setNames(paste0(RUN_ID, "_", names(MODELS)), names(MODELS))
stars <- tryCatch(load_clean_data(DATASET), error = function(e) NULL)   # star ratings, if available

analysis <- analyse_runs(runs, name = RUN_ID, spend = SPEND, stars = stars)

# To look at the measures:  View(analysis)
# Every row:                View(attr(analysis, "rows"))
