#' Calculate annual variation in homicide mortality rates
#'
#' @param data A data frame containing YEAR and Death.Rate.
#' @return A data frame containing the number of available
#' states, SD, and IQR for each year.
#' @export
annual_variation <- function(data) {
  data |>
    dplyr::group_by(YEAR) |>
    dplyr::summarise(
      available_states = sum(!is.na(Death.Rate)),
      SD = stats::sd(Death.Rate, na.rm = TRUE),
      IQR = stats::IQR(Death.Rate, na.rm = TRUE)
    )
}