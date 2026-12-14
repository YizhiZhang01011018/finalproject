#' data from CDC on homicide rates by state by year
#' @note This data frame describes murder rates over time in the 50 states and D.C. 
#' The dataset is available at [https://www.cdc.gov/nchs/state-stats/deaths/homicide.html](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html).  
#' @format data.frame
#' @docType data
"cdcmurd"

#' data from CDC on rates of mortality by firearm by state by year
#' @note This data frame describes murder rates over time in the 50 states and D.C. 
#' The dataset is available at [https://www.cdc.gov/nchs/state-stats/deaths/firearms.html](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html)
#' @format data.frame
#' @docType data
"cdcfiremort"

#' data from RAND corporation on historical record of state legislatures actions on firearms control
#' @note This data.frame has dates, statute text extracts, and interpretive categories.
#' The dataset was retrieved from [RAND corporation site](https://www.rand.org/pubs/tools/TLA243-2-v4.html)
#' @format data.frame
#' @docType data
"gunleg"

#' data from CDC on waterborne and foodborne illness events
#' @note The source is `https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`
#' Run the example to see metadata labels.
#' @examples
#' data("waterborne", package="bst260project")
#' unique(unlist(lapply(waterborne, names)))
#' waterborne[[1]]
"waterborne"

#' Annual population estimates for U.S. states
#'
#' Population estimates for the 50 U.S. states
#' from 2014 to 2024.
#'
#' @format A data frame with 550 rows and 3 variables:
#' \describe{
#'   \item{Location}{Two-letter state abbreviation.}
#'   \item{YEAR}{Calendar year.}
#'   \item{Population}{Estimated population on July 1.}
#' }
#' @source
#' \url{https://www.census.gov/data/tables/time-series/demo/popest/intercensal-2010-2020-state.html}
#'
#' \url{https://www2.census.gov/programs-surveys/popest/datasets/2020-2024/state/totals/NST-EST2024-ALLDATA.csv}
#' @note The data preparation code is available in
#' data-raw/population.R. Washington, D.C. is excluded.
#' @docType data
"population_data"