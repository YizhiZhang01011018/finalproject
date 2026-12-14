# Changes in Water Exposure Types from 1971 to 2023

## Abstract

This analysis examines how water exposure patterns among 3,106 reported
waterborne outbreaks changed from 1971 to 2023 using CDC data. I compare
the percentages of different water exposure types across decades and
geographic regions. The percentage of drinking water outbreaks decreased
from about 84% in the 1970s to 29% in the 2020s, while treated
recreational water became the most common exposure type in the last
three decades. The results also show differences in recreational water
outbreak patterns across the four regions. Further analysis shows
statistically significant regional differences in water exposure types,
with stronger observed associations in recent decades. A sensitivity
analysis excluding Utah shows that Utah contributes substantially to the
high percentage of untreated recreational water outbreaks in the West,
but does not fully explain this pattern.

## Background and Motivation

A previous study examined drinking water outbreaks in the United States
from 1971 to 2006 and found that outbreak patterns changed over time
([Craun et al. 2010](#ref-Craun2010)). However, drinking water is not
the only source of waterborne outbreaks. Other types of water exposure,
such as treated and untreated recreational water, can also lead to
outbreaks. I am interested in whether some water exposure types have
become more or less common over time. Since the dataset covers more than
50 years, I think it would be interesting to compare the patterns across
different decades instead of only looking at the overall number of
outbreaks. This analysis may help us better understand how the patterns
of reported waterborne outbreaks have changed in the United States.

## Research Question

How has the distribution of water exposure types among reported
waterborne outbreaks changed from 1971 to 2023 in the United States?

## Data Provenance

The data used in this analysis come from the Centers for Disease Control
and Prevention (CDC). I use the `waterborne` dataset from the BST 260
course package (`bst260project`), which is now included in my
`finalproject` package.

The dataset contains information on waterborne and foodborne illness
events. It is stored as a list with 66713 records in the
`data/waterborne.rda` file. The original data source is the [CDC Open
Data API](https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json). For
this analysis, I use the version of the dataset provided in the course
package.

## Data Description and Preparation

### Load the Data

The original dataset is stored as a list. I first load the dataset and
combine the records into a data frame to make the data easier to work
with.

Code

``` r

library(finalproject)
library(dplyr)
library(ggplot2)
library(plotly)
```

Code

``` r

data("waterborne", package = "finalproject")
waterborne_data <- bind_rows(waterborne)
dim(waterborne_data)
```

    [1] 66713    23

After combining the records, the dataset contains 66713 observations and
23 variables. The dataset includes information on different types of
outbreaks. Since I am only interested in waterborne outbreaks, I need to
select the records related to water.

### Study Population

Since my research question focuses on waterborne outbreaks, I only
include records where the primary mode of transmission is water.

Code

``` r

waterborne_only <- waterborne_data %>%
  filter(primary_mode == "Water")
nrow(waterborne_only)
```

    [1] 3106

Code

``` r

range(waterborne_only$year, na.rm = TRUE)
```

    [1] "1971" "2023"

After filtering the data, there are 3106 reported waterborne outbreaks
from 1971 to 2023. Each record represents one reported outbreak, rather
than one individual with a waterborne illness. The main analysis
includes all reported waterborne outbreaks in the dataset, while the
regional analysis is restricted to the 50 U.S. states.

### Variables of Interest

The main exposure variable is calendar decade, which is created from the
`year` variable. I will group the outbreaks into six decades from the
1970s to the 2020s. The outcome variable is water exposure type
(`water_exposure`). I want to compare the percentage of outbreaks for
each water exposure type across different decades. I will also use the
`state` variable to explore whether the patterns are different across
geographic regions.

Code

``` r

str(waterborne_only[, c("year", "water_exposure", "state")])
```

    tibble [3,106 × 3] (S3: tbl_df/tbl/data.frame)
     $ year          : chr [1:3106] "1971" "1971" "1971" "1971" ...
     $ water_exposure: chr [1:3106] "Drinking water" "Drinking water" "Drinking water" "Drinking water" ...
     $ state         : chr [1:3106] "California" "Alabama" "Arkansas" "Missouri" ...

Code

``` r

table(waterborne_only$water_exposure, useNA = "ifany")
```

                                                   Drinking water
                                                             1256
                         Drinking water;Other/Environmental water
                                                               11
                     Drinking water;Recreational water -- treated
                                                               14
                                Drinking water;Undetermined water
                                                                5
                                        Other/Environmental water
                                                              180
          Other/Environmental water;Recreational water -- treated
                                                                1
                                    Recreational water -- treated
                                                             1085
    Recreational water -- treated;Recreational water -- untreated
                                                                1
                                  Recreational water -- untreated
                                                              361
                                               Undetermined water
                                                              192 

### Missing Data

Before preparing the variables for the analysis, I check for missing
values in the three variables of interest.

Code

``` r

sum(is.na(waterborne_only$year))
```

    [1] 0

Code

``` r

sum(is.na(waterborne_only$water_exposure))
```

    [1] 0

Code

``` r

sum(is.na(waterborne_only$state))
```

    [1] 0

Code

``` r

sum(!(waterborne_only$year %in% 1971:2023))
```

    [1] 0

Code

``` r

sum(waterborne_only$water_exposure == "", na.rm = TRUE)
```

    [1] 0

Code

``` r

sum(waterborne_only$state == "", na.rm = TRUE)
```

    [1] 0

There are no missing or empty values in the three variables of interest.
All years are also within the range of 1971 to 2023. Therefore, I keep
all 3,106 outbreaks for the main analysis. Also, I will keep
“Undetermined water” as a separate category because it is recorded as a
water exposure type in the original dataset.

### Variable Preparation

**Calendar Decade**

Since the `year` variable is stored as a character variable, I need to
convert it to numeric. I create a new variable called `decade` to group
the outbreaks into six decades.

Code

``` r

waterborne_only <- waterborne_only %>%
  mutate(year = as.numeric(year),
    decade = floor(year / 10) * 10)
table(waterborne_only$decade)
```

    1970 1980 1990 2000 2010 2020
     296  453  347  604 1037  369 

Code

``` r

waterborne_only <- waterborne_only %>%
  mutate(
    decade = factor(
      decade,
      levels = seq(1970, 2020, by = 10),
      labels = c("1970s", "1980s", "1990s",
                 "2000s", "2010s", "2020s")))
table(waterborne_only$decade)
```

    1970s 1980s 1990s 2000s 2010s 2020s
      296   453   347   604  1037   369 

The 1970s only include data from 1971 to 1979, and the 2020s only
include data from 2020 to 2023. Since these two decades are not
complete, I will mainly use percentages instead of counts when comparing
water exposure patterns across decades.

**Water Exposure Type**

I noticed that some outbreaks have more than one water exposure type in
the original dataset. I group these outbreaks into a new category called
“Multiple exposure types” so that each outbreak is only counted once.
The other five categories remain the same.

Code

``` r

waterborne_only <- waterborne_only %>%
  mutate(
    exposure_type = ifelse(
      grepl(";", water_exposure),
      "Multiple exposure types",water_exposure))
table(waterborne_only$exposure_type)
```

                     Drinking water         Multiple exposure types
                               1256                              32
          Other/Environmental water   Recreational water -- treated
                                180                            1085
    Recreational water -- untreated              Undetermined water
                                361                             192 

After grouping the outbreaks with multiple water exposure types, there
are six categories. 32 outbreaks are included in the multiple exposure
types category.

**Geographic Region**

I also want to explore whether water exposure patterns are different
across geographic regions. Before grouping the states into regions, I
check whether all locations in the dataset belong to the 50 U.S. states.

Code

``` r

waterborne_only %>%
  filter(!(state %in% state.name)) %>%
  count(state)
```

    # A tibble: 8 × 2
      state                                n
      <chr>                            <int>
    1 District of Columbia                 2
    2 Guam                                 2
    3 Multistate                           3
    4 Northern Mariana Islands             1
    5 Puerto Rico                         15
    6 Republic of Palau                    1
    7 Republic of the Marshall Islands     1
    8 Virgin Islands                       2

There are 27 outbreaks that are not assigned to one of the 50 U.S.
states. Since I want to compare water exposure patterns across four U.S.
regions, I exclude these records from the regional analysis. However, I
still keep all 3,106 outbreaks for the main analysis.

I use `state.name` and `state.region` in R to group the states into four
geographic regions.

Code

``` r

waterborne_region <- waterborne_only %>%
  filter(state %in% state.name) %>%
  mutate(region = state.region[match(state, state.name)])
table(waterborne_region$region)
```

        Northeast         South North Central          West
              660           833           938           648 

Code

``` r

nrow(waterborne_region)
```

    [1] 3079

After grouping the states into four regions, there are 3,079 outbreaks
available for the regional analysis.

## Descriptive Statistics

### Distribution of Water Exposure Types

First,I look at the overall distribution of water exposure types among
the 3,106 waterborne outbreaks. I calculate the number and percentage of
outbreaks for each category.

Code

``` r

exposure_sum <- waterborne_only %>%
  count(exposure_type) %>%
  mutate(percentage = round(n / sum(n) * 100, 2))
exposure_sum
```

    # A tibble: 6 × 3
      exposure_type                       n percentage
      <chr>                           <int>      <dbl>
    1 Drinking water                   1256      40.4
    2 Multiple exposure types            32       1.03
    3 Other/Environmental water         180       5.8
    4 Recreational water -- treated    1085      34.9
    5 Recreational water -- untreated   361      11.6
    6 Undetermined water                192       6.18

Code

``` r

a <- ggplot(exposure_sum,
       aes(x = exposure_type, y = percentage)) +
  geom_col(fill = "lightblue") +
  coord_flip() +
  labs(
    title = "Distribution of Water Exposure Types",
    x = "Water Exposure Type",
    y = "Percentage of Outbreaks (%)"
  ) +theme_minimal()
ggplotly(a)
```

From the plot, we can see that drinking water is the most common
exposure type (40.44%), followed by treated recreational water (34.93%).
These two types make up about 75% of all reported outbreaks. Multiple
exposure types is the least common category, accounting for only 1.03%
of the reported outbreaks.

### Distribution of Outbreaks by Decade

Next, I look at the distribution of reported waterborne outbreaks across
the six decades.

Code

``` r

decade_sum <- waterborne_only %>%
  count(decade) %>%
  mutate(percentage = round(n / sum(n) * 100, 2))
```

Code

``` r

b <- ggplot(decade_sum, aes(x = decade, y = n)) +
  geom_col(fill = "lightblue") +
  labs(
    title = "Number of Reported Outbreaks by Decade",
    x = "Decade",
    y = "Number of Outbreaks"
  ) + theme_minimal()
ggplotly(b)
```

From the plot, we can see that the 2010s have the largest number of
reported outbreaks, with 1,037 outbreaks. However, the 1970s and 2020s
do not cover a full ten-year period, so it is difficult to directly
compare their counts with those of other decades.

### Distribution of Outbreaks by Geographic Region

Then, I look at the distribution of reported outbreaks across the four
geographic regions. This part of the analysis includes 3,079 outbreaks
from the 50 U.S. states.

Code

``` r

region_sum <- waterborne_region %>%
  count(region) %>%
  mutate(percentage = round(n / sum(n) * 100, 2))
c <- ggplot(region_sum, aes(x = region, y = n)) +
  geom_col(fill = "lightblue") +
  labs(
    title = "Reported Outbreaks by Region",
    x = "Geographic Region",
    y = "Number of Outbreaks"
  ) +
  theme_minimal()
ggplotly(c)
```

From the plot, we can see that the North Central region has the largest
number of reported outbreaks, followed by the South. The Northeast and
West have similar numbers of reported outbreaks. However, the number of
outbreaks may also be related to population size and reporting practices
in each region.

## Analysis and Results

### Changes in Water Exposure Types Across Decades

To answer my main research question, I calculate the percentage of each
water exposure type within each decade. I use percentages instead of
counts because the total number of reported outbreaks is different
across decades.

Code

``` r

decade_exposure_sum <- waterborne_only %>%
  mutate(exposure_type = factor(exposure_type)) %>%
  count(decade, exposure_type, .drop = FALSE) %>%
  group_by(decade) %>%
  mutate(percentage = round(n / sum(n) * 100, 2)) %>%
  ungroup()

d <- ggplot(decade_exposure_sum,
            aes(x = decade, y = percentage,
                color = exposure_type,
                linetype = exposure_type,
                group = exposure_type)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  scale_color_manual(values = c(
    "#222222", "#B8860B", "#008450",
    "#0057B8", "#D55E00", "#8E44AD"
  )) +
  scale_linetype_manual(values = c(
    "solid", "dashed", "solid",
    "solid", "dashed", "dashed"
  )) +
  labs(
    title = "Changes in Water Exposure Types Across Decades",
    x = "Decade",
    y = "Percentage of Outbreaks (%)",
    color = "Water Exposure Type",
    linetype = "Water Exposure Type"
  ) +
  theme_minimal() +
  theme(legend.key.width = grid::unit(1.5, "cm"))
ggplotly(d, tooltip = c("x", "y", "colour"))
```

The percentage of drinking water outbreaks decreased from about 84% in
the 1970s to 29% in the 2020s. In contrast, treated recreational water
increased from 3% to 52% between the 1970s and 2000s and remained the
most common exposure type in the last three decades. I also noticed that
undetermined water and multiple exposure types became more common in
recent decades.

### Changes in Water Exposure Types Across Geographic Regions and Decades

I also want to see whether the changes in water exposure types over time
are similar across the four geographic regions.

Code

``` r

region_decade_sum <- waterborne_region %>%
  mutate(exposure_type = factor(exposure_type)) %>%
  count(region, decade, exposure_type, .drop = FALSE) %>%
  group_by(region, decade) %>%
  mutate(percentage = round(n / sum(n) * 100, 2)) %>%
  ungroup()

e <- ggplot(region_decade_sum,
            aes(x = decade, y = percentage,
                color = exposure_type,
                linetype = exposure_type,
                group = exposure_type)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  facet_wrap(~ region, ncol = 2) +
  scale_color_manual(values = c(
    "#222222", "#B8860B", "#008450",
    "#0057B8", "#D55E00", "#8E44AD"
  )) +
  scale_linetype_manual(values = c(
    "solid", "dashed", "solid",
    "solid", "dashed", "dashed"
  )) +
  labs(
    title = "Changes in Water Exposure Types by Region",
    x = "Decade",
    y = "Percentage of Outbreaks (%)",
    color = "Exposure Type",
    linetype = "Exposure Type"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "right",
    legend.text = element_text(size = 9),
    legend.key.width = grid::unit(1.5, "cm"))
ggplotly(e, tooltip = c("x", "y", "colour"))
```

The percentage of drinking water outbreaks decreased in all four regions
over time. Treated recreational water became the most common exposure
type in the South and North Central regions in recent decades. However,
drinking water was still the most common type in the Northeast in the
2020s. One interesting finding is that untreated recreational water
increased sharply in the West in the 2020s, reaching about 59%.

### Statistical Assessment of Regional Differences

To assess whether the regional differences observed in the previous
plots are statistically meaningful, I use Pearson’s chi-square test of
independence. The null hypothesis is that water exposure type is
independent of geographic region. The alternative hypothesis is that
water exposure type is associated with geographic region. I first
examine the overall association using all 3,079 reported outbreaks from
the 50 U.S. states between 1971 and 2023.

Code

``` r

region_table <- table(
  waterborne_region$region,
  waterborne_region$exposure_type)
region_table
```

                    Drinking water Multiple exposure types
      Northeast                357                       5
      South                    343                       8
      North Central            261                      12
      West                     279                       6

                    Other/Environmental water Recreational water -- treated
      Northeast                            39                           128
      South                                41                           325
      North Central                        50                           448
      West                                 50                           179

                    Recreational water -- untreated Undetermined water
      Northeast                                  66                 65
      South                                      63                 53
      North Central                             115                 52
      West                                      113                 21

Code

``` r

region_test <- chisq.test(region_table)
region_test
```

        Pearson's Chi-squared test

    data:  region_table
    X-squared = 235.29, df = 15, p-value < 2.2e-16

Code

``` r

min(region_test$expected)
```

    [1] 6.524196

Code

``` r

sum(region_test$expected < 5)
```

    [1] 0

Code

``` r

cramer_v <- sqrt(
  as.numeric(region_test$statistic) /
    (sum(region_table) *
       min(nrow(region_table) - 1,
           ncol(region_table) - 1))
)

cramer_v
```

    [1] 0.1596026

All expected counts are greater than 5, satisfying the expected count
requirement for Pearson’s chi-square test. The test shows a
statistically significant association between geographic region and
water exposure type (chi-square = 235.29, df = 15, p \< 0.001).

However, Cramer’s V is approximately 0.160, suggesting that the overall
association is relatively weak despite its statistical significance.
Since this analysis combines all decades, I further examine regional
differences within each decade.

#### Regional Differences Within Each Decade

Since the distribution of water exposure types changes over time,
combining all decades may hide some regional differences. Therefore, I
examine the association between geographic region and water exposure
type separately within each decade.

Code

``` r

decade_tables <- with(
  waterborne_region,
  table(region, exposure_type, decade))
```

Code

``` r

for (d in dimnames(decade_tables)[[3]]) {
  tab <- decade_tables[, , d]
  tab <- tab[, colSums(tab) > 0, drop = FALSE]
  test <- suppressWarnings(chisq.test(tab))
  cat("\nDecade:", d, "\n")
  cat("Minimum expected count:",
      min(test$expected), "\n")
  cat("Percentage below 5:",
      mean(test$expected < 5) * 100, "%\n")}
```

    Decade: 1970s
    Minimum expected count: 0.3571429
    Percentage below 5: 65 %

    Decade: 1980s
    Minimum expected count: 1.655481
    Percentage below 5: 30 %

    Decade: 1990s
    Minimum expected count: 1.180233
    Percentage below 5: 40 %

    Decade: 2000s
    Minimum expected count: 2.490756
    Percentage below 5: 20 %

    Decade: 2010s
    Minimum expected count: 0.3078412
    Percentage below 5: 16.66667 %

    Decade: 2020s
    Minimum expected count: 1.904372
    Percentage below 5: 16.66667 %

Several decades do not satisfy the expected count requirements for the
standard chi-square test. Therefore, I use chi-square tests with Monte
Carlo simulated p-values based on 100,000 replicates for all six
decades. Exposure categories with zero observations across all regions
within a decade are removed from the corresponding contingency table. No
outbreak observations are excluded.

Code

``` r

set.seed(260)
decade_results <- data.frame()
for (d in dimnames(decade_tables)[[3]]) {

  tab <- decade_tables[, , d]

  tab <- tab[, colSums(tab) > 0, drop = FALSE]

  test <- chisq.test(
    tab,
    simulate.p.value = TRUE,
    B = 100000
  )

  v <- sqrt(
    as.numeric(test$statistic) /
      (sum(tab) *
         min(nrow(tab) - 1, ncol(tab) - 1))
  )

  decade_results <- rbind(
    decade_results,
    data.frame(
      Decade = d,
      N = sum(tab),
      Chi_square = as.numeric(test$statistic),
      P_value = test$p.value,
      Cramer_V = v
    )
  )
}
```

Since six hypothesis tests are conducted, I use the Holm method to
adjust the p-values for multiple testing.

Code

``` r

decade_results$Adjusted_P_value <- p.adjust(
  decade_results$P_value,
  method = "holm")
knitr::kable(
  decade_results,
  digits = 5,
  col.names = c(
    "Decade", "N", "Chi-square",
    "p-value", "Cramer's V", "Adjusted p-value"
  ),
  caption = "Statistical assessment of regional differences by decade"
)
```

| Decade |    N | Chi-square | p-value | Cramer’s V | Adjusted p-value |
|:-------|-----:|-----------:|--------:|-----------:|-----------------:|
| 1970s  |  294 |   12.43070 | 0.40730 |    0.11872 |          0.71865 |
| 1980s  |  447 |   32.13625 | 0.00132 |    0.15480 |          0.00396 |
| 1990s  |  344 |   13.16193 | 0.35933 |    0.11293 |          0.71865 |
| 2000s  |  595 |   38.78073 | 0.00014 |    0.14740 |          0.00056 |
| 2010s  | 1033 |  160.46202 | 0.00001 |    0.22755 |          0.00006 |
| 2020s  |  366 |  135.56875 | 0.00001 |    0.35138 |          0.00006 |

Statistical assessment of regional differences by decade {.table
.caption-top}

After Holm adjustment, statistically significant regional differences
are found in the 1980s, 2000s, 2010s, and 2020s. There is insufficient
evidence of regional differences in the 1970s and 1990s.

Cramer’s V ranges from approximately 0.113 to 0.155 between the 1970s
and 2000s, increases to 0.228 in the 2010s, and reaches 0.351 in the
2020s. These results suggest that the association between geographic
region and water exposure type is stronger in recent decades. However,
the 2020s only include data from 2020 to 2023.

### Comparison of Regional and Overall Distributions

To examine whether combining all regions hides important geographic
differences, I compare the distribution of water exposure types within
each region with the overall distribution across all four regions.

Code

``` r

region_pct <- prop.table(region_table, margin = 1) * 100
overall_pct <- prop.table(colSums(region_table)) * 100
comparison_pct <- rbind(
  region_pct,
  Overall = overall_pct
)
knitr::kable(
  t(comparison_pct),
  digits = 1,
  caption = "Distribution of water exposure types by region (%)"
)
```

|                                | Northeast | South | North Central | West | Overall |
|:-------------------------------|----------:|------:|--------------:|-----:|--------:|
| Drinking water                 |      54.1 |  41.2 |          27.8 | 43.1 |    40.3 |
| Multiple exposure types        |       0.8 |   1.0 |           1.3 |  0.9 |     1.0 |
| Other/Environmental water      |       5.9 |   4.9 |           5.3 |  7.7 |     5.8 |
| Recreational water – treated   |      19.4 |  39.0 |          47.8 | 27.6 |    35.1 |
| Recreational water – untreated |      10.0 |   7.6 |          12.3 | 17.4 |    11.6 |
| Undetermined water             |       9.8 |   6.4 |           5.5 |  3.2 |     6.2 |

Distribution of water exposure types by region (%) {.table .caption-top}

Drinking water accounts for 54.1% of reported outbreaks in the
Northeast, compared with 40.3% across all regions. Treated recreational
water accounts for 47.8% of outbreaks in the North Central region,
compared with 35.1% overall. The West has the highest percentage of
untreated recreational water outbreaks (17.4%), compared with 11.6%
overall. These differences suggest that combining all regions into a
single summary may hide important regional patterns.

Code

``` r

recent_region_table <- decade_tables[, , "2020s"]
recent_region_pct <- prop.table(
  recent_region_table, margin = 1) * 100

recent_overall_pct <- prop.table(
  colSums(recent_region_table)) * 100

recent_comparison <- rbind(
  recent_region_pct,
  Overall = recent_overall_pct)
knitr::kable(
  t(recent_comparison),
  digits = 1,
  caption = "Distribution of water exposure types by region, 2020-2023 (%)"
)
```

|                                | Northeast | South | North Central | West | Overall |
|:-------------------------------|----------:|------:|--------------:|-----:|--------:|
| Drinking water                 |      43.9 |  32.9 |          30.4 |  3.7 |    29.0 |
| Multiple exposure types        |       7.3 |   5.5 |           9.6 | 11.1 |     7.9 |
| Other/Environmental water      |       2.4 |   4.1 |           5.6 |  5.6 |     4.6 |
| Recreational water – treated   |      17.1 |  39.7 |          37.6 | 14.8 |    32.8 |
| Recreational water – untreated |       7.3 |   6.2 |           4.0 | 59.3 |    13.4 |
| Undetermined water             |      22.0 |  11.6 |          12.8 |  5.6 |    12.3 |

Distribution of water exposure types by region, 2020-2023 (%) {.table
.caption-top}

The regional differences are particularly noticeable in the 2020s.
Untreated recreational water accounts for 59.3% of reported outbreaks in
the West, compared with only 13.4% across all four regions. Therefore,
an overall summary alone would not fully capture this regional pattern.
This finding also motivates further investigation of untreated
recreational water outbreaks in the West.

### Sensitivity Analysis: Excluding Utah

The previous analysis shows that untreated recreational water accounts
for a particularly high percentage of reported outbreaks in the West
during the 2020s. To investigate whether this finding is driven by a
particular state or year, I examine the distribution of untreated
recreational water outbreaks by state and year.

Code

``` r

west_recent <- waterborne_region %>%
  filter(
    region == "West",
    decade == "2020s")
west_untreated <- west_recent %>%
  filter(exposure_type == "Recreational water -- untreated")
nrow(west_recent)
```

    [1] 54

Code

``` r

nrow(west_untreated)
```

    [1] 32

Code

``` r

west_state_year <- table(
  west_untreated$state,
  west_untreated$year)
knitr::kable(
  addmargins(west_state_year),
  caption = "Untreated recreational water outbreaks in the West by state and year")
```

|            | 2020 | 2021 | 2022 | 2023 | Sum |
|:-----------|-----:|-----:|-----:|-----:|----:|
| Colorado   |    0 |    0 |    1 |    2 |   3 |
| Idaho      |    0 |    0 |    1 |    2 |   3 |
| Utah       |    5 |    6 |    9 |    4 |  24 |
| Washington |    0 |    0 |    1 |    0 |   1 |
| Wyoming    |    0 |    0 |    0 |    1 |   1 |
| Sum        |    5 |    6 |   12 |    9 |  32 |

Untreated recreational water outbreaks in the West by state and year
{.table .caption-top}

Among the 32 untreated recreational water outbreaks reported in the
West, 24 were reported in Utah. These outbreaks were reported in all
four years from 2020 to 2023, suggesting that the high percentage in the
West is not driven by a single unusual year. Since Utah contributes a
large proportion of these outbreaks, I conduct a sensitivity analysis
excluding Utah to assess its influence on the regional findings.

Code

``` r

west_no_utah <- west_recent %>%
  filter(state != "Utah")
west_pct <- prop.table(
  table(west_recent$exposure_type)
) * 100
west_no_utah_pct <- prop.table(
  table(west_no_utah$exposure_type)
) * 100
utah_comparison <- cbind(
  "Including Utah" = west_pct,
  "Excluding Utah" = west_no_utah_pct
)
knitr::kable(
  utah_comparison,
  digits = 1,
  caption = "Water exposure distribution in the West with and without Utah (%)"
)
```

|                                | Including Utah | Excluding Utah |
|:-------------------------------|---------------:|---------------:|
| Drinking water                 |            3.7 |            7.7 |
| Multiple exposure types        |           11.1 |           23.1 |
| Other/Environmental water      |            5.6 |            7.7 |
| Recreational water – treated   |           14.8 |           19.2 |
| Recreational water – untreated |           59.3 |           30.8 |
| Undetermined water             |            5.6 |           11.5 |

Water exposure distribution in the West with and without Utah (%)
{.table .caption-top}

After excluding Utah, the percentage of untreated recreational water
outbreaks in the West decreases from 59.3% to 30.8%. However, this
percentage remains higher than those observed in the other three regions
during the same period. This suggests that Utah has a considerable
influence on the observed pattern, but the high percentage in the West
is not entirely explained by Utah.

To further assess the influence of Utah, I repeat the chi-square test
with Monte Carlo simulated p-values for the 2020s after excluding Utah.
I also recalculate Cramer’s V to compare the strength of the regional
association.

Code

``` r

recent_no_utah <- waterborne_region %>%
  filter(
    decade == "2020s",
    state != "Utah")
recent_table <- table(
  recent_no_utah$region,
  recent_no_utah$exposure_type
)
set.seed(260)
recent_test <- chisq.test(
  recent_table,
  simulate.p.value = TRUE,
  B = 100000
)
recent_test
```

        Pearson's Chi-squared test with simulated p-value (based on 1e+05
        replicates)

    data:  recent_table
    X-squared = 47.32, df = NA, p-value = 1e-04

Code

``` r

recent_v <- sqrt(
  as.numeric(recent_test$statistic) /
    (sum(recent_table) *
       min(nrow(recent_table) - 1,
           ncol(recent_table) - 1)))
recent_v
```

    [1] 0.2160251

Code

``` r

recent_result <- decade_results %>%
  filter(Decade == "2020s")
sensitivity_results <- data.frame(
  Analysis = c("Including Utah", "Excluding Utah"),
  N = c(recent_result$N, sum(recent_table)),
  Chi_square = c(
    recent_result$Chi_square,
    as.numeric(recent_test$statistic)
  ),
  P_value = c(
    recent_result$P_value,
    recent_test$p.value
  ),
  Cramer_V = c(
    recent_result$Cramer_V,
    recent_v
  )
)
knitr::kable(
  sensitivity_results,
  digits = 5,
  col.names = c(
    "Analysis", "N", "Chi-square",
    "p-value", "Cramer's V"
  ),
  caption = "Regional association with and without Utah, 2020-2023"
)
```

| Analysis       |   N | Chi-square | p-value | Cramer’s V |
|:---------------|----:|-----------:|--------:|-----------:|
| Including Utah | 366 |  135.56875 |   1e-05 |    0.35138 |
| Excluding Utah | 338 |   47.32017 |   1e-04 |    0.21603 |

Regional association with and without Utah, 2020-2023 {.table
.caption-top}

After excluding Utah, Cramer’s V decreases from 0.351 to 0.216, showing
a weaker association between geographic region and water exposure type.
However, the overall regional association remains statistically
significant (p \< 0.001). These findings suggest that Utah contributes
substantially to the regional differences observed in the 2020s, but the
overall regional association is not entirely driven by Utah. Since there
is no evidence that the observations from Utah are incorrect, I retain
Utah in the main analysis.

## Discussion and Limitations

### Discussion

Based on my results, the distribution of reported waterborne outbreaks
has changed over time. Drinking water became less common as a reported
exposure type, while recreational water became more common. This may be
related to improvements in drinking water treatment or changes in
recreational water use. The regional analysis also shows that these
changes are not exactly the same across the four regions. Differences in
climate, water use, and recreational activities may help explain these
regional patterns. However, more data would be needed to understand the
reasons behind these differences.

The statistical analysis provides further evidence of regional
differences in water exposure types. After Holm adjustment, significant
regional associations are found in the 1980s, 2000s, 2010s, and 2020s.
The comparison between regional and overall distributions suggests that
combining all regions may hide important geographic patterns. These
differences are particularly noticeable in recent decades.

The sensitivity analysis shows that Utah has a substantial influence on
the high percentage of untreated recreational water outbreaks in the
West. However, even after excluding Utah, this percentage remains higher
than those in the other three regions, and the overall regional
association remains statistically significant.

### Limitations

One thing to keep in mind is that the data cover more than 50 years. The
way outbreaks were reported may have changed during this period. Also, I
do not know how many people were exposed to each water type, so a higher
percentage of outbreaks does not necessarily mean a higher risk of
illness.

Another limitation is that the 1970s and 2020s are not complete decades.
This makes it harder to compare them with other decades. For the
regional analysis, I also had to exclude 27 outbreaks because they could
not be assigned to one of the 50 U.S. states.

The chi-square tests assume that individual outbreak observations are
independent. However, outbreaks reported within the same state may share
similar environmental conditions or reporting practices. Although
Cramer’s V is higher in recent decades, I do not formally test whether
the strength of the regional association changes over time.

The sensitivity analysis excluding Utah helps assess its influence on
the regional findings. However, the available data do not explain why
Utah reported a large number of untreated recreational water outbreaks.
It is difficult to determine whether this pattern reflects actual
differences in outbreaks or differences in reporting practices.

## Conclusion

This analysis shows that the distribution of reported waterborne
outbreaks changed substantially from 1971 to 2023. The percentage of
drinking water outbreaks decreased from about 84% in the 1970s to 29% in
the 2020s, while treated recreational water became the most common
exposure type in the last three decades. The regional analysis showed a
similar decline in the percentage of drinking water outbreaks across all
four regions, but the patterns of recreational water outbreaks varied by
region. The statistical analysis also showed significant regional
differences, with stronger observed associations in recent decades.

In particular, the percentage of untreated recreational water outbreaks
increased sharply in the West in the 2020s. After excluding Utah, this
percentage decreased from 59.3% to 30.8% but remained higher than those
in the other three regions. These findings suggest that looking at the
overall trend alone may not fully capture important geographic
differences. Examining both overall trends and regional patterns
provides a more complete understanding of changes in water exposure
types over time.

## AI Use Disclosure

I used ChatGPT (GPT-6.2) to help with this analysis, including refining
my research question, understanding R functions, improving data
visualizations, and revising my writing.

**Prompts used:**

1.  “How to add website source in markdown file?”
2.  “What is data provenance?”
3.  “How can I include missing values when using the table() function in
    R?”
4.  “How can I combine water exposure types that contain a semicolon
    into one category in R?”
5.  “How can I use state.name and state.region in R to group the 50 U.S.
    states into four geographic regions?”
6.  “How does the match() function work?”
7.  “How to flip the barplot in R?”
8.  “When I hover over a point in my interactive plot, the exposure_type
    appears twice. How can I remove one of them?”
9.  “Can you help me make my writing more concise while keeping an
    academic writing style?”
10. “What statistical methods can I use to assess whether regional
    differences are meaningful?”
11. “What does Cramer’s V tell us about the association?”
12. “How to check whether the expected counts satisfy the requirements
    for a chi-square test?”
13. “How to perform chi-square tests with Monte Carlo simulated p-values
    in R?”
14. “Do I need to adjust the p-values when conducting multiple
    hypothesis tests?”
15. “How to make the table looks good in R?”

## References

Craun, Gunther F., Joan M. Brunkard, Jonathan S. Yoder, et al. 2010.
“Causes of Outbreaks Associated with Drinking Water in the United States
from 1971 to 2006.” *Clinical Microbiology Reviews* 23 (3): 507–28.
<https://doi.org/10.1128/CMR.00077-09>.
