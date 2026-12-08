#' Descriptive statistics for a table 1
#'
#' @param data The dataframe in wide format to run
#'
#' @returns A dataframe/tibble with mean and sd for selected variable
#'
table_descriptive_stats <- function(data) {
  data |>
    dplyr::select(tidyselect::where(is.numeric)) |>
    tidyr::pivot_longer(tidyselect::everything()) |>
    dplyr::group_by(name) |>
    dplyr::summarise(dplyr::across(value, list(mean = mean, sd = sd)))
}
