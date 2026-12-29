# Checks that the R packages this project needs are installed, and installs any
# that are missing. build_dataset.R, setup_data.R and run_prompter.R run it first.
# To run it on its own: source("config/install_packages.R"), or
#   Rscript config/install_packages.R
#
# Packages are installed from CRAN into your normal R library. Nothing is updated
# or removed: packages you already have are left as they are.

PROJECT_PACKAGES <- c(
  "curl",       # downloads and API requests
  "jsonlite",   # reading Amazon data and API replies
  "arrow"       # .arrow files for clean datasets and results
)
# Nice to have: lets scripts find the repo when run line by line in RStudio.
OPTIONAL_PACKAGES <- "rstudioapi"

ensure_packages <- function(packages = PROJECT_PACKAGES, optional = OPTIONAL_PACKAGES) {
  installed <- function(p) vapply(p, requireNamespace, logical(1), quietly = TRUE)
  missing <- packages[!installed(packages)]
  # Optional packages only when running inside RStudio, where they help.
  if (length(optional) && nzchar(Sys.getenv("RSTUDIO"))) {
    missing <- c(missing, optional[!installed(optional)])
  }
  if (!length(missing)) return(invisible(TRUE))

  # A CRAN mirror is needed to install from a script; use the cloud mirror if none is set.
  repos <- getOption("repos")
  if (is.null(repos) || !length(repos) || any(repos %in% c("@CRAN@", ""))) {
    repos <- c(CRAN = "https://cloud.r-project.org")
  }

  message("Installing missing R packages: ", paste(missing, collapse = ", "),
          "\n(one-off; arrow can take a few minutes)")
  tryCatch(utils::install.packages(missing, repos = repos),
           error = function(e) message("Installation error: ", conditionMessage(e)))

  still_missing <- intersect(missing[!installed(missing)], packages)
  if (length(still_missing)) {
    stop("Could not install: ", paste(still_missing, collapse = ", "), ".\n",
         "Try in the R console: install.packages(c(",
         paste0('"', still_missing, '"', collapse = ", "), "))\n",
         "If that fails too, its error message says what is missing on your computer.",
         call. = FALSE)
  }
  message("All required packages are installed.")
  invisible(TRUE)
}

ensure_packages()
