# Rebuild the generated wiki pages in wiki/ from the code and tools/wiki_content.R.
#
#   Rscript tools/build_wiki.R          (from the repo root)
#
# Generated: one page per function, one page per helper file (File-*.md), the
# function index (Functions.md) and the sidebar (_Sidebar.md).
# Written by hand (never touched here): Home.md, Script-*.md, Configuration.md, _Footer.md.
#
# Usage lines, source line numbers and the "Calls" / "Called by" links are read from
# the code, so they stay correct when the code changes. Descriptions come from
# tools/wiki_content.R: the build warns about functions that have no entry there.

REPO_URL <- "https://github.com/ben-rocheteau/ai_learning/blob/main"
HAND_WRITTEN <- c("Home", "Configuration", "_Footer")   # plus every Script-* page
SCRIPTS <- c("1_Data_Cleaning/build_dataset.R" = "Script-build_dataset",
             "1_Data_Cleaning/build_stratified_dataset.R" = "Script-build_stratified_dataset",
             "2_AIPrompter/run_prompter.R" = "Script-run_prompter",
             "1_Data_Cleaning/setup_data.R" = "Script-setup_data",
             "3_Analysis/analyze_results.R" = "Script-analyze_results")

if (!dir.exists("wiki") || !file.exists("tools/wiki_content.R")) {
  stop("Run this from the repo root: Rscript tools/build_wiki.R", call. = FALSE)
}
`%||%` <- function(a, b) if (is.null(a)) b else a
source("tools/wiki_content.R")

# ---- Read the functions from the code -----------------------------------------------
read_functions <- function(files) {
  out <- list()
  for (f in files) {
    exprs <- parse(f, keep.source = TRUE)
    refs <- attr(exprs, "srcref")
    for (i in seq_along(exprs)) {
      e <- exprs[[i]]
      if (!(is.call(e) && as.character(e[[1]]) %in% c("<-", "=") && is.name(e[[2]]))) next
      rhs <- e[[3]]
      if (!(is.call(rhs) && identical(rhs[[1]], as.name("function")))) next
      name <- as.character(e[[2]])
      fmls <- as.list(rhs[[2]])
      usage <- vapply(seq_along(fmls), function(j) {
        a <- names(fmls)[j]
        if (identical(fmls[[j]], quote(expr = ))) a else paste(a, "=", paste(deparse(fmls[[j]]), collapse = " "))
      }, "")
      if (!is.null(out[[name]])) {                      # same helper defined in two files
        out[[name]]$also <- c(out[[name]]$also, f)
        next
      }
      out[[name]] <- list(name = name, file = f, line = refs[[i]][1], args = names(fmls),
                          usage = usage, symbols = unique(all.names(rhs[[3]])), also = character())
    }
  }
  for (n in names(out)) out[[n]]$calls <- setdiff(intersect(out[[n]]$symbols, names(out)), n)
  for (n in names(out)) out[[n]]$called_by <- Filter(function(m) n %in% out[[m]]$calls, names(out))
  out
}

helper_files <- c(Sys.glob("1_Data_Cleaning/1_Functions/*.R"), Sys.glob("2_AIPrompter/1_Functions/*.R"),
                  Sys.glob("3_Analysis/1_Functions/*.R"))
fns <- read_functions(c(helper_files, "1_Data_Cleaning/setup_data.R"))

# ---- Naming and links ----------------------------------------------------------------
slug <- function(name) {
  if (name == "%||%") return("null-default-operator")
  gsub(".", "_", sub("^\\.", "", name), fixed = TRUE)
}
file_page <- function(f) {
  if (f %in% names(SCRIPTS)) return(SCRIPTS[[f]])
  base <- sub("\\.R$", "", basename(f))
  # Both folders have a config.R
  if (base == "config") return(if (startsWith(f, "2_AIPrompter")) "File-config-prompter" else "File-config")
  paste0("File-", base)
}
md_name <- function(name) gsub("|", "\\|", name, fixed = TRUE)
fn_link <- function(name, table = FALSE) sprintf("[`%s`](%s)", if (table) md_name(name) else name, slug(name))
src_link <- function(f, line = NULL) sprintf("[`%s`](%s/%s%s)", f, REPO_URL, f, if (is.null(line)) "" else paste0("#L", line))
links <- function(names, none) if (length(names)) paste(vapply(names, fn_link, ""), collapse = ", ") else none

# ---- Check the content ---------------------------------------------------------------
missing <- setdiff(names(fns), names(FUNCTIONS))
extra <- setdiff(names(FUNCTIONS), names(fns))
if (length(missing)) warning("No entry in tools/wiki_content.R for: ", paste(missing, collapse = ", "), call. = FALSE)
if (length(extra)) warning("Entries for functions no longer in the code: ", paste(extra, collapse = ", "), call. = FALSE)
for (n in intersect(names(fns), names(FUNCTIONS))) {
  documented <- names(FUNCTIONS[[n]]$args) %||% character()
  if (!setequal(documented, fns[[n]]$args)) {
    warning(n, ": arguments in the code (", paste(fns[[n]]$args, collapse = ", "),
            ") differ from tools/wiki_content.R (", paste(documented, collapse = ", "), ")", call. = FALSE)
  }
}

# ---- Write pages ------------------------------------------------------------------------
written <- character()
write_page <- function(page, lines) {
  writeLines(lines, file.path("wiki", paste0(page, ".md")), useBytes = TRUE)
  written <<- c(written, page)
}
info <- function(n) FUNCTIONS[[n]] %||% list(internal = TRUE, summary = "*(No description yet.)*")
label <- function(n) paste0(fn_link(n, table = TRUE), if (isTRUE(info(n)$internal)) " *(internal)*" else "")
fn_table <- function(names) c("| Function | Description |", "|---|---|",
                              sprintf("| %s | %s |", vapply(names, label, ""),
                                      vapply(names, function(n) info(n)$summary, "")))

# One page per function
for (n in names(fns)) {
  f <- fns[[n]]
  d <- info(n)
  where <- sprintf("defined in [%s](%s) (%s)", basename(f$file), file_page(f$file), src_link(f$file, f$line))
  if (length(f$also)) where <- paste0(where, "; also defined in ", paste(sprintf("[%s](%s)", basename(f$also), vapply(f$also, file_page, "")), collapse = ", "))
  usage <- if (grepl("^[A-Za-z.][A-Za-z0-9._]*$", n)) paste0(n, "(", paste(f$usage, collapse = ", "), ")")
           else paste(f$args, collapse = paste0(" ", n, " "))
  if (nchar(usage) > 80) usage <- paste0(n, "(\n  ", paste(f$usage, collapse = ",\n  "), "\n)")
  args <- if (length(f$args)) c("| Argument | Description |", "|---|---|",
    sprintf("| `%s` | %s |", f$args, vapply(f$args, function(a) d$args[[a]] %||% "", ""))) else "None."
  write_page(slug(n), c(
    sprintf("# `%s`", n), "",
    sprintf("**%s** · %s", if (isTRUE(d$internal)) "Internal helper" else "Main function", where), "",
    d$summary, "",
    "## Usage", "", "```r", usage, "```", "",
    "## Arguments", "", args, "",
    "## Value", "", d$value %||% "", "",
    if (!is.null(d$details)) c("## Details", "", d$details, ""),
    if (!is.null(d$example)) c("## Example", "", "```r", d$example, "```", ""),
    "## Related", "",
    paste("- **Calls:**", links(f$calls, "none")),
    paste("- **Called by:**", links(f$called_by, "no other function (you call it directly)"))
  ))
}

# One page per helper file
by_file <- split(names(fns), vapply(fns, `[[`, "", "file"))
for (f in helper_files) {
  write_page(file_page(f), c(
    sprintf("# `%s`", basename(f)), "",
    paste("Source:", src_link(f)), "",
    FILES[[f]] %||% "", "",
    "## Functions", "",
    if (length(by_file[[f]])) fn_table(by_file[[f]]) else "This file defines settings only, no functions."
  ))
}

# Function index
groups <- list("Step 1: data cleaning (`1_Data_Cleaning/`)" = grep("^1_", c(helper_files, "1_Data_Cleaning/setup_data.R"), value = TRUE),
               "Step 2: AI prompter (`2_AIPrompter/`)" = grep("^2_", helper_files, value = TRUE),
               "Step 3: analysis (`3_Analysis/`)" = grep("^3_", helper_files, value = TRUE))
index <- c("# All functions", "",
           "Main functions are the ones you are likely to call yourself; *internal* helpers are used by them.",
           "This page is generated by `tools/build_wiki.R`.", "")
for (g in names(groups)) {
  index <- c(index, paste("##", g), "")
  for (f in groups[[g]]) if (length(by_file[[f]])) {
    index <- c(index, sprintf("### [%s](%s)", basename(f), file_page(f)), "", fn_table(by_file[[f]]), "")
  }
}
write_page("Functions", index)

# Sidebar
side <- c("**[Home](Home)** · [Configuration](Configuration) · [All functions](Functions)", "",
          "**Scripts you run**", "",
          "- [build_dataset.R](Script-build_dataset) (step 1)",
          "- [build_stratified_dataset.R](Script-build_stratified_dataset) (step 1, stratified)",
          "- [run_prompter.R](Script-run_prompter) (step 2)",
          "- [analyze_results.R](Script-analyze_results) (step 3)",
          "- [setup_data.R](Script-setup_data) (bulk downloads)", "")
for (g in names(groups)) {
  side <- c(side, sprintf("**%s**", sub(" \\(.*", "", g)), "")
  for (f in groups[[g]]) {
    if (f %in% names(SCRIPTS)) next
    fn <- by_file[[f]]
    if (!length(fn)) { side <- c(side, sprintf("- [%s](%s)", basename(f), file_page(f))); next }
    side <- c(side, sprintf("<details><summary>%s</summary>", basename(f)), "",
              sprintf("- [File overview](%s)", file_page(f)),
              sprintf("- [`%s`](%s)", fn, vapply(fn, slug, "")), "", "</details>", "")
  }
  side <- c(side, "")
}
write_page("_Sidebar", side)

# ---- Remove pages for functions that no longer exist ---------------------------------
keep <- c(written, HAND_WRITTEN, SCRIPTS)
stale <- setdiff(sub("\\.md$", "", list.files("wiki", "\\.md$")), keep)
if (length(stale)) {
  file.remove(file.path("wiki", paste0(stale, ".md")))
  message("Removed stale pages: ", paste(stale, collapse = ", "))
}
message("Wrote ", length(written), " pages to wiki/")
