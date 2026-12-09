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
    dplyr::summarise(dplyr::across(value, list(mean = mean, sd = sd))) |>
    dplyr::mutate(
      name = name |>
        stringr::str_replace_all("_", " ")
    ) |>
    # Round all number columns to one digit.
    dplyr::mutate(dplyr::across(
      tidyselect::where(is.numeric),
      \(x) round(x, digits = 1)
    )) |>
    # Join the mean and SD columns into one so it looks like, e.g. `2.3 (0.2)`.
    dplyr::mutate(MeanSD = glue::glue("{value_mean} ({value_sd})")) |>
    # Rename the columns so that they will look how you want them to look in
    # the table.
    dplyr::select(Variable = name, `Mean SD` = MeanSD)
}


#' Creating bar plot with counts for logical variables
#'
#' @param data Data frame with the logical variable columns
#'
#' @returns A bar plot with counts of the different possibilities for all logical variables in the dataset
plot_counts <- function(data) {
  data |>
    dplyr::select(tidyselect::where(is.logical)) |>
    tidyr::pivot_longer(tidyselect::everything()) |>
    dplyr::mutate(
      name = snakecase::to_sentence_case(name)
    ) |>
    ggplot2::ggplot(ggplot2::aes(x = value, fill = value)) +
    ggplot2::geom_bar() +
    ggplot2::geom_text(ggplot2::aes(label = ggplot2::after_stat(count)),
                       stat = "count",
                         vjust = -0.3) +
    ggplot2::facet_wrap(ggplot2::vars(name),
                        axes = "all_x",
                        axis.labels = "all_x") +
    ggplot2::scale_x_discrete(labels = c("FALSE" = "No", "TRUE" = "Yes"), drop = FALSE) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.1))) +
    ggsci::scale_fill_lancet() +
    ggplot2::theme_minimal() +
    ggplot2::theme(legend.position = "none") +
    ggplot2::labs(
      x = "Binary values",
      y = "Counts"
    )
}
