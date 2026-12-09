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
      vjust = -0.3
    ) +
    ggplot2::facet_wrap(ggplot2::vars(name),
      axes = "all_x",
      axis.labels = "all_x"
    ) +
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


#' Logistic regression model taking an outcome and exposure from same data frame to plot
#'
#' @param data Data frame in the targets pipeline (use targets::tar_read(df))
#' @param model Define the outcome ~ exposure in this format
#'
fit_model <- function(data, model) {
  subset_data_model <- data |>
    dplyr::select(all.vars(model))

  transformed_data <- subset_data_model |>
    dplyr::mutate(
      dplyr::across(tidyselect::where(is.numeric), \(x) as.vector(scale(x)))
    )

  fitted_model <- stats::glm(
    formula = model,
    data = transformed_data,
    family = binomial(link = logit)
  )

  fitted_model |>
    broom::tidy(exp = TRUE) |>
    dplyr::mutate(
      model = deparse(model, width.cutoff = 200), .before = everything()
    )
}

fit_model(targets::tar_read(cv_risk), outcome_death ~ score2_10y)


#' Fits all models to produce on tibble with results from different logistic regression models
#'
#' @param data Data frame were information on exposure and outcome is available
#'
#' @returns A tibble with results of the listed models

fit_all_models <- function(data) {
  list(
    outcome_death ~ score2_10y,
    outcome_death ~ ascvd_pce_10y,
    outcome_any_cv_event ~ score2_10y,
    outcome_any_cv_event ~ ascvd_pce_10y,
    outcome_death ~ score2_10y + age + gender + smoking + alcohol_use,
    outcome_death ~ ascvd_pce_10y + age + gender + smoking + alcohol_use,
    outcome_any_cv_event ~ score2_10y + age + gender + smoking + alcohol_use,
    outcome_any_cv_event ~ ascvd_pce_10y + age + gender + smoking + alcohol_use
  ) |>
    purrr::map(\(model) fit_model(data, model)) |>
    purrr::list_rbind() # list_rbind will make the different outputs in two separate tibbles/lists into one tibble to read collectively
}
