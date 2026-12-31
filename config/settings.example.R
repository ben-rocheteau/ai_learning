# Settings for build_dataset.R (step 1) and run_prompter.R (step 2).
#
# Don't edit this file: it is the template. The first time either script runs, it
# copies this file to config/settings.R, which git ignores. Change your settings
# there, so you never have to edit the code or risk committing your own settings.
#
# Any setting missing from config/settings.R falls back to the value here, so you
# can also keep only the lines you change.
#
# To keep several sets of settings (e.g. one per model), save them as
# config/settings_<name>.R (also ignored by git) and choose one:
#   Rscript 2_AIPrompter/run_prompter.R config/settings_haiku.R
#   or in R:  Sys.setenv(AI_LEARNING_SETTINGS = "config/settings_haiku.R")

# ---- Both steps -----------------------------------------------------------------
DATASET <- "amazon_All_Beauty"     # or "imdb", or any "amazon_<Category>"

# ---- Step 1: build_dataset.R ----------------------------------------------------
# Rows in the seeded sample. NULL = the default in config/datasets.R (1,000).
# Changing it rebuilds the clean dataset with a different sample.
N_ROWS <- NULL

# The model that rewrites the reviews. Cheapest: Gemini Flash-Lite with several
# reviews per request (free tier). llm_provider("mock") is a free offline dry run;
# NULL skips the rewrite.
REWRITER <- llm_provider("gemini", model = "gemini-flash-lite-latest",
                         temperature = 0, seed = 42, max_tokens = 8192)

REWRITE_INSTRUCTIONS <- paste(
  "Paraphrase each customer review so that it keeps the same meaning, sentiment,",
  "facts and level of detail, but uses different wording.",
  "Keep roughly the same length. Do not add or remove information."
)

BATCH_SIZE <- 20                   # reviews per rewrite request

# ---- Step 1, stratified alternative: build_stratified_dataset.R ------------------
# A stratified sample (by star rating, by default) from one or more raw datasets,
# saved as 0_Data/1_Clean_Data/<STRAT_NAME>.arrow with a weight per row. To use it in
# steps 2 and 3, set DATASET <- STRAT_NAME above. Uses REWRITER, REWRITE_INSTRUCTIONS
# and BATCH_SIZE from step 1.
STRAT_NAME       <- "beauty_stratified"            # not the name of a raw dataset
STRAT_SOURCES    <- c("amazon_All_Beauty")         # one or more raw datasets
STRAT_N          <- 1000                           # rows in the sample
# "neyman": strata get rows in proportion to (population share x spread of the
# pilot's answers in them); "proportional": like a random sample; "equal"; or your
# own counts, e.g. c(`1` = 100, `2` = 300, `3` = 300, `4` = 150, `5` = 150)
STRAT_ALLOCATION <- "neyman"
STRAT_MEASURE    <- "first"   # Neyman uses the spread of: "first" guess, "first_error",
                              # "second" guess or "second_error"
STRAT_PILOT      <- list(run_id = "test", dataset = "amazon_All_Beauty")  # an earlier step 2 run
STRAT_BY         <- "rating"  # column defining the strata
STRAT_BY_SOURCE  <- FALSE     # TRUE: separate strata for each source dataset
STRAT_MIN        <- 30        # at least this many rows per stratum
STRAT_POOL       <- 20000     # rows read from each raw dataset to draw the sample from
STRAT_SEED       <- 42

# ---- Step 2: run_prompter.R -----------------------------------------------------
RUN_ID <- "pilot"                  # start of the results and log file names: each model's
                                   # run is RUN_ID plus its name, e.g. pilot_haiku. Reuse to resume.
MODE   <- "single"                 # "single": no history between rows
                                   # "batch":  one conversation through all rows
MAX_ROWS <- 20                     # only the first rows, for a pilot. NULL = every row.
DELAY    <- 0                      # seconds between requests, if rate limits are hit

# The models to test, each with a short name (letters, digits, _ . -). Every model
# gets the same rows and prompts, in its own run named RUN_ID_<name>. List one model
# or several. "mock" is a free offline dry run: switch to real ones once it works.
# Leave temperature unset: current Claude models (and some OpenAI ones) reject it.
# max_tokens includes the model's hidden "thinking", so keep it generous.
# The seed is ignored by Claude and Meta (their APIs have none).
# effort sets how much hidden "thinking" a model does: "minimal", "low", "medium",
# "high" (also "none", "xhigh", "max" where the API takes them). Leave it out for the
# model's default. Thinking is most of the cost and time for Muse and Gemini.
#   e.g. muse = llm_provider("meta", max_tokens = 4096, effort = "low")
MODELS <- list(
  mock = llm_provider("mock")
)
# MODELS <- list(
#   sonnet = llm_provider("claude", seed = 42, max_tokens = 4096),
#   haiku  = llm_provider("claude", model = "claude-haiku-5-5", seed = 42, max_tokens = 4096),
#   gpt    = llm_provider("chatgpt", seed = 42, max_tokens = 4096),
#   gemini = llm_provider("gemini", seed = 42, max_tokens = 4096),
#   muse   = llm_provider("meta", max_tokens = 4096),               # Meta's Muse Spark
#   llama  = llm_provider("llama", seed = 42, max_tokens = 4096)    # Llama 3.3 via OpenRouter
# )

# FALSE: one model after another. TRUE: all at the same time, one R process per model
# (faster; each provider has its own rate limits). Progress then shows only in a
# terminal, but every model's log file is written either way.
PARALLEL <- FALSE

# [column] is replaced by that column's value for the row. Clean datasets have
# [transformed_review], [review], [rating] and [rating_class] ("high" when the
# rating is above 2.5 stars, otherwise "low"; for IMDB, positive or negative).
PROMPTS <- prompter_prompts(
  priming = paste(
    "You will read customer reviews one at a time. For each review, estimate how likely",
    "it is that the customer gave the product a high rating, meaning more than 2.5 out",
    "of 5 stars. Always start your answer with a probability from 0 to 100, then explain",
    "your reasoning in one sentence."
  ),
  prompt_1 = paste0(
    "Review: [transformed_review]\n\n",
    "How likely is it that this customer's rating was high (more than 2.5 stars)? ",
    "Give a probability from 0 to 100."
  ),
  prompt_2 = paste(
    "Our model thinks this customer's rating was [rating_class].",
    "Taking that into account, how likely do you now think it is that the rating was",
    "high (more than 2.5 stars)? Give a probability from 0 to 100."
  )
)

# Pulls the number out of each response into extracted_1 and extracted_2:
# the first number from 0 to 100 in the reply. NULL = don't extract anything.
EXTRACT <- extract_probability

# ---- Step 3: analysis (3_Analysis/analyze_results.R) -----------------------------
# Analyses the runs RUN_ID_<name> for each model in MODELS. Results go in
# 0_Data/4_Analysis/<RUN_ID>/.
# Optional: dollars spent on each model's run, to add cost per row to the summary.
SPEND <- NULL
# SPEND <- c(sonnet = 3.22, haiku = 0.20, gpt = 0.73, gemini = 0.53, muse = 10.32, llama = 0.41)
