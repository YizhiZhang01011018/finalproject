# Changes in Water Exposure Types from 1971 to 2023

## Abstract

This analysis examines how water exposure patterns among 3,106 reported
waterborne outbreaks changed from 1971 to 2023 using CDC data. I compare
the percentages of different water exposure types across decades and
geographic regions. The percentage of drinking water outbreaks decreased
from about 84% in the 1970s to 29% in the 2020s, while treated
recreational water became the most common exposure type in the last
three decades. The results also show differences in recreational water
outbreak patterns across the four regions.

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

Since my analysis is mainly descriptive, I can see how the patterns
changed over time, but I cannot explain why these changes happened. It
would be interesting to include other information, such as climate,
population size, and water use, in a future analysis.

## Conclusion

This analysis shows that the distribution of reported waterborne
outbreaks changed substantially from 1971 to 2023. The percentage of
drinking water outbreaks decreased from about 84% in the 1970s to 29% in
the 2020s, while treated recreational water became the most common
exposure type in the last three decades. The regional analysis showed a
similar decline in the percentage of drinking water outbreaks across all
four regions, but the patterns of recreational water outbreaks varied by
region. In particular, the percentage of untreated recreational water
outbreaks increased sharply in the West in the 2020s. These findings
suggest that looking at the overall trend alone may not fully capture
the differences between geographic regions.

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

## References

Craun, Gunther F., Joan M. Brunkard, Jonathan S. Yoder, et al. 2010.
“Causes of Outbreaks Associated with Drinking Water in the United States
from 1971 to 2006.” *Clinical Microbiology Reviews* 23 (3): 507–28.
<https://doi.org/10.1128/CMR.00077-09>.
