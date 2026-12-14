# Annual population estimates for U.S. states

Population estimates for the 50 U.S. states from 2014 to 2024.

## Usage

``` r
population_data
```

## Format

A data frame with 550 rows and 3 variables:

- Location:

  Two-letter state abbreviation.

- YEAR:

  Calendar year.

- Population:

  Estimated population on July 1.

## Source

<https://www.census.gov/data/tables/time-series/demo/popest/intercensal-2010-2020-state.html>

<https://www2.census.gov/programs-surveys/popest/datasets/2020-2024/state/totals/NST-EST2024-ALLDATA.csv>

## Note

The data preparation code is available in data-raw/population.R.
Washington, D.C. is excluded.
