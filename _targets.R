# Created by use_targets().
# Follow the comments below to fill in this target script.
# Then follow the manual to check and run the pipeline:
#   https://books.ropensci.org/targets/walkthrough.html#inspect-the-pipeline

# Load packages required to define the pipeline:
library(targets)
library(tarchetypes) # Load other packages as needed.

# Run the R scripts in the R/ folder with your custom functions:
tar_source()
# tar_source("other_functions.R") # Source other scripts as needed.

# Replace the target list below with your own:
list(
  tar_target(
    name = data_file,
    command = "data/cv-risk.csv",
    format = "file"
  ),
  tar_target(
    name = cv_risk,
    command = readr::read_csv(data_file, show_col_types = FALSE)
  ),
  tar_quarto(
    name = report,
    path = "docs/report.qmd" #docs should be an existing folder
  )
)
