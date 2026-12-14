# Changes in Geographic Variation in Homicide Mortality Rates from 2014 to 2024

## Abstract

Homicide mortality rates vary across U.S. states, and these differences
may change over time. In this analysis, I use CDC homicide mortality
data from 2014 to 2024 to examine changes in these differences. I
calculate the standard deviation (SD) and interquartile range (IQR) of
state mortality rates for each year. The SD increased from 2.29 in 2014
to 4.75 in 2021, and then decreased to 3.65 in 2024. The IQR showed a
similar overall trend. Two sensitivity analyses were conducted using the
44 states with complete mortality data and crude homicide mortality
rates for all 50 states. Both analyses showed similar overall trends to
the main analysis.

## Background and Motivation

Homicide is an important public health issue in the United States.
Previous studies have examined differences in homicide mortality across
geographic areas and demographic groups ([GBD US Health Disparities
Collaborators 2025](#ref-GBD2025)). However, looking at the overall
homicide mortality rate alone may not tell us whether the differences
between states have become larger or smaller over time.

Since the dataset includes homicide mortality rates for different states
over multiple years, I am interested in comparing the variation across
states from year to year. I want to understand whether states have
become more similar or more different in their homicide mortality rates
over time.

## Research Question

Have differences in homicide mortality rates between U.S. states
increased or decreased from 2014 to 2024?

## Data Provenance

The data used in this analysis come from the Centers for Disease Control
and Prevention (CDC). I use the `cdcmurd` dataset from the BST 260
course package (`bst260project`), which is now included in my
`finalproject` package. The dataset contains information on homicide
mortality rates over time for the 50 U.S. states and Washington, D.C. It
is stored as a data frame with 612 observations and 5 variables in the
`data/cdcmurd.rda` file.

The original data source is [CDC Homicide Mortality by
State](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html). For
this analysis, I use the version of the dataset provided in the course
package.

For the additional sensitivity analysis, I use annual population
estimates from the U.S. Census Bureau. I combine population estimates
from 2014 to 2019 and from 2020 to 2024. These estimates represent the
resident population as of July 1 of each year. The combined dataset
contains 550 observations and 3 variables, covering the 50 U.S. states
from 2014 to 2024. It is stored as `population_data` in the
`data/population_data.rda` file.

The original population data sources are: - [2010–2020 Intercensal
Population
Estimates](https://www.census.gov/data/tables/time-series/demo/popest/intercensal-2010-2020-state.html) -
[2020–2024 Population
Estimates](https://www2.census.gov/programs-surveys/popest/datasets/2020-2024/state/totals/NST-EST2024-ALLDATA.csv)

The data preparation code is available in `data-raw/population.R` in my
GitHub repository.

## Data Description and Preparation

### Load the Data

First, I load the `cdcmurd` dataset from the `finalproject` package.

Code

``` r

library(finalproject)
library(dplyr)
library(ggplot2)
library(plotly)
data("cdcmurd", package = "finalproject")
```

Code

``` r

dim(cdcmurd)
```

    [1] 612   5

Code

``` r

head(cdcmurd)
```

      YEAR Location Death.Rate Deaths                              URL
    1 2024       AL       13.3    645 /nchs/state-stats/states/al.html
    2 2024       AK        7.7     56 /nchs/state-stats/states/ak.html
    3 2024       AZ        6.4    467 /nchs/state-stats/states/az.html
    4 2024       AR        8.5    247 /nchs/state-stats/states/ar.html
    5 2024       CA        4.5   1768 /nchs/state-stats/states/ca.html
    6 2024       CO        5.1    305 /nchs/state-stats/states/co.html

Code

``` r

str(cdcmurd)
```

    'data.frame':   612 obs. of  5 variables:
     $ YEAR      : int  2024 2024 2024 2024 2024 2024 2024 2024 2024 2024 ...
     $ Location  : chr  "AL" "AK" "AZ" "AR" ...
     $ Death.Rate: num  13.3 7.7 6.4 8.5 4.5 5.1 3 6.9 23.3 5.5 ...
     $ Deaths    : int  645 56 467 247 1768 305 104 67 172 1183 ...
     $ URL       : chr  "/nchs/state-stats/states/al.html" "/nchs/state-stats/states/ak.html" "/nchs/state-stats/states/az.html" "/nchs/state-stats/states/ar.html" ...

The original dataset contains 612 observations and 5 variables. Each
observation represents a U.S. state or Washington, D.C. in a given year.

### Study Population

Code

``` r

table(cdcmurd$YEAR, useNA = "ifany")
```

    2005 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024
      51   51   51   51   51   51   51   51   51   51   51   51 

This analysis focuses on the 50 U.S. states from 2014 to 2024. I exclude
Washington, D.C. because it is a federal district rather than a state.
Since my research question focuses on differences between states, this
exclusion is based on the definition of my study population rather than
the observed mortality rates.

Code

``` r

homicide_data <- cdcmurd %>%
  filter(YEAR >= 2014,
         YEAR <= 2024,
         Location %in% state.abb)
dim(homicide_data)
```

    [1] 550   5

Code

``` r

table(homicide_data$YEAR)
```

    2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024
      50   50   50   50   50   50   50   50   50   50   50 

Code

``` r

length(unique(homicide_data$Location))
```

    [1] 50

After applying these criteria, the dataset contains 550 state-year
observations, with 50 states in each year from 2014 to 2024.

### Variables of Interest

- `YEAR`: Calendar year, treated as a numeric variable. This is the
  exposure variable in my analysis.

- `Location`: State abbreviation, used to identify each state.

- `Death.Rate`: Homicide mortality rate per 100,000 population, treated
  as a continuous variable.

- `Deaths`: Reported number of homicide deaths in each state and year.

- `Population`: Estimated resident population of each state as of July 1
  of each year.

- `Crude.Rate`: Crude homicide mortality rate per 100,000 population,
  calculated using the reported number of deaths and population
  estimates for the additional sensitivity analysis.

The main outcome of interest is the standard deviation (SD) of state
homicide mortality rates for each year. I also use the interquartile
range (IQR) as an additional measure of variation across states. For the
additional sensitivity analysis, I use crude homicide mortality rates to
examine geographic variation across all 50 states.

### Data Quality Check

Before examining missing values, I check whether any mortality rates are
recorded as zero.

Code

``` r

homicide_data %>%
  filter(Death.Rate == 0)
```

      YEAR Location Death.Rate Deaths                              URL
    1 2021       NH          0     15 /nchs/state-stats/states/nh.html
    2 2020       NH          0     14 /nchs/state-stats/states/nh.html
    3 2018       RI          0     16 /nchs/state-stats/states/ri.html
    4 2015       WY          0     17 /nchs/state-stats/states/wy.html

There are four observations with a mortality rate of zero, although the
reported numbers of deaths range from 14 to 17. According to the [CDC
data documentation](https://wonder.cdc.gov/wonder/help/ucd.html),
mortality rates based on fewer than 20 deaths are considered unreliable.
These zero values may represent rates that were not reported rather than
actual zero mortality rates.

Therefore, I treat these four mortality rates as missing values for the
analysis.

Code

``` r

homicide_data <- homicide_data %>%
  mutate(Death.Rate = ifelse(Death.Rate == 0 & Deaths > 0,
                             NA, Death.Rate))
```

### Missing Data

Before conducting the analysis, I check for missing values in the three
variables of interest.

Code

``` r

sum(is.na(homicide_data$YEAR))
```

    [1] 0

Code

``` r

sum(is.na(homicide_data$Location))
```

    [1] 0

Code

``` r

sum(is.na(homicide_data$Death.Rate))
```

    [1] 29

There are no missing values in `YEAR` or `Location` in the selected
dataset. However, 29 out of 550 observations have missing homicide
mortality rates. This leaves 521 observations with available mortality
rates.

Code

``` r

missing_by_year <- homicide_data %>%
  group_by(YEAR) %>%
  summarise(
    total_states = n(),
    missing_rates = sum(is.na(Death.Rate)),
    available_states = sum(!is.na(Death.Rate)))
missing_by_year
```

    # A tibble: 11 × 4
        YEAR total_states missing_rates available_states
       <int>        <int>         <int>            <int>
     1  2014           50             3               47
     2  2015           50             3               47
     3  2016           50             5               45
     4  2017           50             6               44
     5  2018           50             3               47
     6  2019           50             1               49
     7  2020           50             2               48
     8  2021           50             3               47
     9  2022           50             2               48
    10  2023           50             1               49
    11  2024           50             0               50

The number of states with available mortality rates varies across years.
The largest number of missing values occurs in 2017, with 6 states
having missing mortality rates. In comparison, fewer mortality rates are
missing in more recent years.

Code

``` r

missing_by_state <- homicide_data %>%
  filter(is.na(Death.Rate)) %>%
  count(Location, sort = TRUE)
missing_by_state
```

      Location n
    1       VT 9
    2       NH 6
    3       WY 6
    4       ME 3
    5       ND 3
    6       RI 2

The 29 missing mortality rates are concentrated in six states. Vermont
has the largest number of missing values, with 9 missing mortality
rates. For the main analysis, I will use all states with available
mortality rates in each year without imputing missing values.

Since the states included in the analysis may differ across years,
missing values may affect the comparison of SD and IQR over time. As a
sensitivity analysis, I will repeat the analysis using only the 44
states with complete mortality data for all 11 years.

### Variable Preparation

Since `YEAR` and `Death.Rate` are already numeric, no variable type
conversion is needed.

First, I check whether each state has only one record for each year.

Code

``` r

sum(duplicated(homicide_data[, c("YEAR", "Location")]))
```

    [1] 0

For the sensitivity analysis, I create a separate dataset that includes
only states with complete mortality data for all 11 years.

Code

``` r

homicide_complete <- homicide_data %>%
  group_by(Location) %>%
  filter(all(!is.na(Death.Rate))) %>%
  ungroup()
dim(homicide_complete)
```

    [1] 484   5

Code

``` r

length(unique(homicide_complete$Location))
```

    [1] 44

Code

``` r

table(homicide_complete$YEAR)
```

    2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024
      44   44   44   44   44   44   44   44   44   44   44 

Code

``` r

sum(is.na(homicide_complete$Death.Rate))
```

    [1] 0

The dataset for the sensitivity analysis contains 484 observations from
44 states, with 44 observations in each year from 2014 to 2024.

## Descriptive Statistics

### Overall Distribution of Homicide Mortality Rates

I first examine the overall distribution of homicide mortality rates
using all available observations from 2014 to 2024.

Code

``` r

summary(homicide_data$Death.Rate)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs
      1.400   3.600   6.100   6.524   8.500  23.700      29 

Code

``` r

mean(homicide_data$Death.Rate, na.rm = TRUE)
```

    [1] 6.524376

Code

``` r

sd(homicide_data$Death.Rate, na.rm = TRUE)
```

    [1] 3.665772

Code

``` r

IQR(homicide_data$Death.Rate, na.rm = TRUE)
```

    [1] 4.9

Code

``` r

a <- ggplot(homicide_data %>%
               filter(!is.na(Death.Rate)),
             aes(x = Death.Rate)) +
  geom_histogram(binwidth = 1,
                 fill = "lightgreen",
                 color = "white") +
  labs(title = "Distribution of Homicide Mortality Rates",
       x = "Homicide Mortality Rate per 100,000",
       y = "Number of State-Year Observations") +
  theme_minimal()
ggplotly(a)
```

Among the 521 available state-year observations, the average homicide
mortality rate is 6.52 per 100,000 population, with a median of 6.10.
The standard deviation is 3.67. Half of the observed mortality rates
fall between 3.60 and 8.50 per 100,000 population, giving an IQR of
4.90. We can see that homicide mortality rates vary quite a bit across
states and years.

### Distribution of Homicide Mortality Rates by Year

I also compare the distribution of homicide mortality rates across
states for each year. Boxplots allow me to examine changes in the
median, spread, and extreme values over time.

Code

``` r

b <- ggplot(homicide_data %>%
              filter(!is.na(Death.Rate)),
            aes(x = factor(YEAR), y = Death.Rate)) +
  geom_boxplot(fill = "lightgreen") +
  labs(title = "Homicide Mortality Rates by Year",
       x = "Year",
       y = "Homicide Mortality Rate per 100,000") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggplotly(b)
```

From the boxplot above, we can see that the distribution of homicide
mortality rates changes over time. Both the median and the spread of
mortality rates increase from 2019 to 2021 and then decrease in more
recent years.

The differences in homicide mortality rates between states appear to be
larger in 2021. Some states also have much higher mortality rates than
others from 2020 onward. These patterns make me interested in looking
more closely at how the variation across states has changed over time.

## Analysis and Results

### Annual Variation in Homicide Mortality Rates

To answer my research question, I calculate the SD and IQR of homicide
mortality rates across states for each year. I use both measures because
SD is more sensitive to extreme values than IQR. I create a reusable
function,
[`annual_variation()`](https://github.com/vjcitn/bst260project-template/reference/annual_variation.md),
in my package to calculate these statistics without repeating the same
code.

Code

``` r

annual_summary <- finalproject::annual_variation(homicide_data)
annual_summary
```

    # A tibble: 11 × 4
        YEAR available_states    SD   IQR
       <int>            <int> <dbl> <dbl>
     1  2014               47  2.29  3.35
     2  2015               47  2.64  3.75
     3  2016               45  2.95  4.3
     4  2017               44  3.11  4.82
     5  2018               47  3.12  4.15
     6  2019               49  3.45  5
     7  2020               48  4.16  5.38
     8  2021               47  4.75  5.85
     9  2022               48  4.31  5.28
    10  2023               49  4.06  4.9
    11  2024               50  3.65  4.2 

I use a line plot to compare the changes in SD and IQR from 2014 to
2024.

Code

``` r

c <- ggplot(annual_summary, aes(x = YEAR)) +
  geom_line(aes(y = SD, color = "SD"), linewidth = 1) +
  geom_point(aes(y = SD, color = "SD"), size = 2) +
  geom_line(aes(y = IQR, color = "IQR"), linewidth = 1) +
  geom_point(aes(y = IQR, color = "IQR"), size = 2) +
  scale_x_continuous(breaks = 2014:2024) +
  labs(title = "Changes in SD and IQR from 2014 to 2024",
       x = "Year",
       y = "Variation in Mortality Rates",
       color = "Measure") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggplotly(c)
```

Both SD and IQR show similar trends from 2014 to 2024. The SD increases
from 2.29 in 2014 to 4.75 in 2021, while the IQR increases from 3.35 to
5.85. After 2021, both measures decrease each year. However, the SD and
IQR in 2024 are still higher than those in 2014. These results suggest
that differences in homicide mortality rates between states increased
overall from 2014 to 2024, even though the differences became smaller
after 2021.

### Sensitivity Analysis

Since some states have missing mortality rates, the states included in
the main analysis are not exactly the same each year. To check whether
this affects my results, I use the same
[`annual_variation()`](https://github.com/vjcitn/bst260project-template/reference/annual_variation.md)
function to repeat the analysis using the 44 states with complete
mortality data from 2014 to 2024.

Code

``` r

complete_sum <- finalproject::annual_variation(homicide_complete)
complete_sum
```

    # A tibble: 11 × 4
        YEAR available_states    SD   IQR
       <int>            <int> <dbl> <dbl>
     1  2014               44  2.29  3.42
     2  2015               44  2.60  3.4
     3  2016               44  2.92  3.95
     4  2017               44  3.11  4.82
     5  2018               44  3.09  4
     6  2019               44  3.46  4.92
     7  2020               44  4.12  5.38
     8  2021               44  4.70  6.53
     9  2022               44  4.19  5.05
    10  2023               44  4.03  4.32
    11  2024               44  3.62  3.67

I compare the results from the main analysis and the sensitivity
analysis using line plots.

Code

``` r

d <- ggplot(annual_summary, aes(x = YEAR)) +
  geom_line(aes(y = SD, color = "Main Analysis"),
            linewidth = 1) +
  geom_point(aes(y = SD, color = "Main Analysis")) +
  geom_line(data = complete_sum,
            aes(y = SD, color = "Sensitivity Analysis"),
            linewidth = 1, linetype = "dashed") +
  geom_point(data = complete_sum,
             aes(y = SD, color = "Sensitivity Analysis")) +
  scale_x_continuous(breaks = 2014:2024) +
  labs(title = "Comparison of SD Between Two Analyses",
       x = "Year",
       y = "Standard Deviation",
       color = "Analysis") +
  theme_minimal() + theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggplotly(d)
```

Code

``` r

e <- ggplot(annual_summary, aes(x = YEAR)) +
  geom_line(aes(y = IQR, color = "Main Analysis"),
            linewidth = 1) +
  geom_point(aes(y = IQR, color = "Main Analysis")) +
  geom_line(data = complete_sum,
            aes(y = IQR, color = "Sensitivity Analysis"),
            linewidth = 1, linetype = "dashed") +
  geom_point(data = complete_sum,
             aes(y = IQR, color = "Sensitivity Analysis")) +
  scale_x_continuous(breaks = 2014:2024) +
  labs(title = "Comparison of IQR Between Two Analyses",
       x = "Year",
       y = "Interquartile Range",
       color = "Analysis") +
  theme_minimal() + theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggplotly(e)
```

The SD values from the two analyses are very close to each other. For
IQR, there are some differences, especially in 2021 and the last two
years. However, both analyses show a similar overall trend. Both SD and
IQR reach their highest values in 2021 and then decrease through 2024.
This suggests that using the same 44 states for each year does not
change the main findings of my analysis.

### Sensitivity Analysis 2: Using Crude Homicide Mortality Rates

Although the first sensitivity analysis uses the same 44 states for each
year, it still excludes six states with missing mortality rates. For
this additional sensitivity analysis, I assume that the reported numbers
of homicide deaths are correct, even when the corresponding mortality
rates are missing or considered unreliable.

I use annual population estimates from the U.S. Census Bureau to
calculate crude homicide mortality rates for all 50 states.

The crude homicide mortality rate is calculated as:
``` math
\text{Crude Mortality Rate} =
\frac{\text{Number of Deaths}}{\text{Population}}
\times 100,000
```

First, I load the population dataset and check whether any reported
death counts are missing.

Code

``` r

data("population_data", package = "finalproject")
sum(is.na(homicide_data$Deaths))
```

    [1] 0

Next, I combine the homicide and population datasets by state and year.

Code

``` r

homicide_pop <- homicide_data %>%
  left_join(population_data,
            by = c("Location", "YEAR"))
dim(homicide_pop)
```

    [1] 550   6

Code

``` r

sum(is.na(homicide_pop$Population))
```

    [1] 0

I then calculate the crude homicide mortality rate per 100,000
population for each state and year.

Code

``` r

homicide_pop <- homicide_pop %>%
  mutate(Crude.Rate = Deaths / Population * 100000)
summary(homicide_pop$Crude.Rate)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
      1.015   3.152   5.548   6.006   7.800  22.258 

Code

``` r

sum(is.na(homicide_pop$Crude.Rate))
```

    [1] 0

I use the same
[`annual_variation()`](https://github.com/vjcitn/bst260project-template/reference/annual_variation.md)
function to calculate the SD and IQR of crude homicide mortality rates
for each year.

Code

``` r

crude_sum <- homicide_pop %>%
  mutate(Death.Rate = Crude.Rate) %>%
  finalproject::annual_variation()
crude_sum
```

    # A tibble: 11 × 4
        YEAR available_states    SD   IQR
       <int>            <int> <dbl> <dbl>
     1  2014               50  2.27  3.31
     2  2015               50  2.60  3.50
     3  2016               50  2.94  4.36
     4  2017               50  3.11  4.66
     5  2018               50  3.04  4.73
     6  2019               50  3.28  4.47
     7  2020               50  4.01  5.01
     8  2021               50  4.55  5.24
     9  2022               50  4.08  5.17
    10  2023               50  3.81  4.69
    11  2024               50  3.44  4.14

I compare the results from the main analysis and the additional
sensitivity analysis to examine whether including all 50 states changes
the overall trends in SD and IQR.

Code

``` r

f <- ggplot(annual_summary, aes(x = YEAR)) +
  geom_line(aes(y = SD, color = "Main Analysis"),
            linewidth = 1) +
  geom_point(aes(y = SD, color = "Main Analysis")) +
  geom_line(data = crude_sum,
            aes(y = SD, color = "Crude Rates"),
            linewidth = 1, linetype = "dashed") +
  geom_point(data = crude_sum,
             aes(y = SD, color = "Crude Rates")) +
  scale_color_manual(values = c(
    "Main Analysis" = "#0057B8",
    "Crude Rates" = "#D55E00"
  )) +
  scale_x_continuous(breaks = 2014:2024) +
  labs(title = "Comparison of SD Using Reported and Crude Rates",
       x = "Year",
       y = "Standard Deviation",
       color = "Analysis") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggplotly(f)
```

Code

``` r

g <- ggplot(annual_summary, aes(x = YEAR)) +
  geom_line(aes(y = IQR, color = "Main Analysis"),
            linewidth = 1) +
  geom_point(aes(y = IQR, color = "Main Analysis")) +
  geom_line(data = crude_sum,
            aes(y = IQR, color = "Crude Rates"),
            linewidth = 1, linetype = "dashed") +
  geom_point(data = crude_sum,
             aes(y = IQR, color = "Crude Rates")) +
  scale_color_manual(values = c(
    "Main Analysis" = "#0057B8",
    "Crude Rates" = "#D55E00"
  )) +
  scale_x_continuous(breaks = 2014:2024) +
  labs(title = "Comparison of IQR Using Reported and Crude Rates",
       x = "Year",
       y = "Interquartile Range",
       color = "Analysis") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggplotly(g)
```

Both SD and IQR calculated using crude homicide mortality rates show
similar overall trends to those in the main analysis. The SD increased
from 2.27 in 2014 to 4.55 in 2021 and then decreased through 2024. The
IQR also increased overall from 3.31 in 2014 to 5.24 in 2021 before
decreasing.

Although there are some differences in the annual values, both measures
remain higher in 2024 than in 2014. This sensitivity analysis suggests
that the main findings remain consistent when all 50 states are included
using crude homicide mortality rates.

## Discussion and Limitations

### Discussion

The results show that differences in homicide mortality rates between
U.S. states increased overall from 2014 to 2024. The differences were
largest in 2021 and became smaller in the following years.

One interesting finding is that SD and IQR show similar overall trends.
This suggests that the increase in variation may not be driven only by
states with extremely high mortality rates. The sensitivity analysis
also shows a similar pattern when I use the same 44 states for each
year.

The additional sensitivity analysis using crude homicide mortality rates
for all 50 states shows a similar overall trend to the main analysis.
Both SD and IQR increased overall from 2014 to 2021 and then decreased
through 2024.

This provides further support for my main finding that geographic
variation in homicide mortality rates was greater in 2024 than in 2014,
even when all 50 states were included in the analysis.

### Limitations

There are several limitations in this analysis.

First, some states have missing mortality rates, including the four zero
values that I treat as missing based onvthe CDC reporting guidelines.
Although the sensitivity analysis shows a similar overall trend, missing
data may still affect the results.

Second, states have different population sizes, but each state is given
the same weight when calculating SD and IQR. Therefore, my results
describe differences between states rather than differences at the
individual level.

Third, other factors such as age, sex, socioeconomic conditions, and
firearm ownership may help explain differences in homicide mortality
rates. However, these variables are not available in this dataset.

Another limitation is that the additional sensitivity analysis assumes
that the reported numbers of homicide deaths are correct.

The crude mortality rates calculated using population estimates do not
account for differences in age distribution across states. Therefore,
they are not directly equivalent to the age-adjusted mortality rates
used in the main analysis.

Differences between the two analyses may be related to both the
inclusion of additional states and the different methods used to
calculate mortality rates.

## Conclusion

This analysis shows that differences in homicide mortality rates between
U.S. states increased overall from 2014 to 2024. Both SD and IQR reached
their highest values in 2021 and decreased in the following years.
However, the differences between states were still larger in 2024 than
in 2014.

Both sensitivity analyses support the main findings. Using the same 44
states with complete mortality data and using crude homicide mortality
rates for all 50 states showed similar overall trends. Although
geographic variation decreased after 2021, differences in homicide
mortality rates across states remained greater in 2024 than in 2014.

## AI Use Disclosure

I used ChatGPT (GPT-6.2) to help with this analysis, including refining
my research question, understanding R functions, improving data
visualizations, and revising my writing.

**Prompts used:**

1.  “How to count the if a state has only one record in the dataset?”
2.  “What kind of plot is easier to see the mean, median and spread for
    several years?”
3.  “How can I create a reusable r function?”
4.  “What kind of plot may I use to show the change of statistics?”
5.  “How to create dashed lines in the line plot?”
6.  “How can I clean and combine the two population datasets in R?”
7.  “How can I save the population dataset in my R package?”
8.  “How can I add documentation for the new population dataset in
    `R/data.R`?”
9.  “How can I check whether the population estimates correspond to the
    correct years?”
10. “Can I reuse my
    [`annual_variation()`](https://github.com/vjcitn/bst260project-template/reference/annual_variation.md)
    function for the additional sensitivity analysis?”

## References

GBD US Health Disparities Collaborators. 2025. “Homicide Rates Across
County, Race, Ethnicity, Age, and Sex in the US: A Global Burden of
Disease Study.” *JAMA Network Open* 8 (2): e2462069.
<https://doi.org/10.1001/jamanetworkopen.2024.62069>.
