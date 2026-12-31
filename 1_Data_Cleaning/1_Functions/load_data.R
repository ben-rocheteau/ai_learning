# Load raw and cleaned datasets into data frames.
#
#   load_clean_data("amazon_All_Beauty")           cleaned + rewritten (0_Data/1_Clean_Data/)
#   load_raw_dataset("imdb", n = 1000, seed = 42)  seeded random sample of the raw data
#   load_amazon_reviews("All_Beauty", n_max = 100) first rows of a raw Amazon file
#   load_amazon_meta("All_Beauty")
#   load_imdb()
#
# Amazon metadata has nested fields (lists such as images or categories); they
# come back as list-columns.

.check_file <- function(path, hint = "Rscript 1_Data_Cleaning/build_dataset.R") {
  if (!file.exists(path)) stop(path, " not found. Run: ", hint, call. = FALSE)
  path
}

# Read a .jsonl.gz file; n_max limits the number of rows (NULL = all).
read_jsonl_gz <- function(path, n_max = NULL) {
  check_packages("jsonlite")
  con <- gzfile(.check_file(path), "r")
  on.exit(close(con))
  if (is.null(n_max)) {
    jsonlite::stream_in(con, verbose = FALSE)
  } else {
    lines <- readLines(con, n = n_max, warn = FALSE)
    jsonlite::stream_in(textConnection(lines), verbose = FALSE)
  }
}

# Seeded random sample of `n` lines from a (gzipped) text file, without loading
# the whole file: one pass counts the lines, a second keeps the chosen ones.
# Returns list(lines, line_numbers, total), total being the file's number of lines.
sample_lines <- function(path, n, seed, chunk = 100000L) {
  count <- 0L
  con <- gzfile(.check_file(path), "r")
  while (length(x <- readLines(con, n = chunk, warn = FALSE))) count <- count + length(x)
  close(con)

  set.seed(seed)
  keep <- sort(sample.int(count, min(n, count)))
  out <- character(length(keep))
  con <- gzfile(path, "r")
  on.exit(close(con))
  seen <- 0L
  got <- 0L
  while (got < length(keep) && length(x <- readLines(con, n = chunk, warn = FALSE))) {
    idx <- keep[keep > seen & keep <= seen + length(x)]
    out[got + seq_along(idx)] <- x[idx - seen]
    got <- got + length(idx)
    seen <- seen + length(x)
  }
  list(lines = out, line_numbers = keep, total = count)
}

# Which definition in config/datasets.R a dataset name uses.
#   "imdb" -> imdb;  "amazon_All_Beauty" -> amazon (category All_Beauty)
dataset_spec <- function(dataset) {
  if (startsWith(dataset, "amazon_")) {
    category <- sub("^amazon_", "", dataset)
    if (!category %in% AMAZON_CATEGORIES) {
      stop("Unknown Amazon category '", category, "'. Valid names: ",
           paste(AMAZON_CATEGORIES, collapse = ", "), call. = FALSE)
    }
    return(c(DATASETS$amazon, list(kind = "amazon", category = category)))
  }
  if (dataset %in% names(DATASETS)) return(c(DATASETS[[dataset]], list(kind = dataset)))
  stop("Unknown dataset '", dataset, "'. Use \"imdb\" or \"amazon_<Category>\" ",
       "(or add a definition to config/datasets.R).", call. = FALSE)
}

raw_path <- function(dataset) {
  spec <- dataset_spec(dataset)
  switch(spec$kind,
         amazon = amazon_path(spec$category, "reviews"),
         imdb = IMDB_RAW_PATH,
         stop("No raw file defined for dataset kind '", spec$kind, "'", call. = FALSE))
}

# Raw data with an `id` column (row number in the raw file, so it never changes).
# n = NULL reads every row; otherwise a seeded random sample of n rows.
# attr(, "total_rows") is the number of rows in the whole raw file.
load_raw_dataset <- function(dataset, n = NULL, seed = 42) {
  spec <- dataset_spec(dataset)
  path <- .check_file(raw_path(dataset))
  if (spec$kind == "amazon") {
    if (is.null(n)) {
      df <- read_jsonl_gz(path)
      ids <- seq_len(nrow(df))
      total <- nrow(df)
    } else {
      s <- sample_lines(path, n, seed)
      df <- jsonlite::stream_in(textConnection(s$lines), verbose = FALSE)
      ids <- s$line_numbers
      total <- s$total
    }
  } else {
    df <- utils::read.csv(path, stringsAsFactors = FALSE, encoding = "UTF-8")
    ids <- seq_len(nrow(df))
    total <- nrow(df)
    if (!is.null(n) && n < nrow(df)) {
      set.seed(seed)
      keep <- sort(sample.int(nrow(df), n))
      df <- df[keep, , drop = FALSE]
      ids <- keep
    }
  }
  structure(cbind(id = as.character(ids), df, stringsAsFactors = FALSE), total_rows = total)
}

load_amazon_reviews <- function(category = "All_Beauty", n_max = NULL) {
  read_jsonl_gz(amazon_path(category, "reviews"), n_max)
}

load_amazon_meta <- function(category = "All_Beauty", n_max = NULL) {
  read_jsonl_gz(amazon_path(category, "meta"), n_max)
}

load_imdb <- function() {
  utils::read.csv(.check_file(IMDB_RAW_PATH), stringsAsFactors = FALSE, encoding = "UTF-8")
}

clean_path <- function(dataset) file.path(CLEAN_DIR, paste0(dataset, ".arrow"))

# Cleaned (and rewritten) dataset made by build_dataset.R.
load_clean_data <- function(dataset) {
  check_packages("arrow")
  df <- read_arrow(.check_file(clean_path(dataset)))
  # Datasets built before rating_class existed get it here.
  if (!"rating_class" %in% names(df)) df <- add_rating_class(df, dataset_spec(dataset)$high_rating)
  df
}
