# BST 260 Final Project

Welcome to my BST 260 final project!

This project explores temporal changes in public health patterns using
two publicly available datasets from the Centers for Disease Control and
Prevention (CDC). The two analyses focus on waterborne illness outbreaks
and geographic variation in homicide mortality rates in the United
States.

Through data cleaning, descriptive statistics, and interactive
visualizations in R, this project aims to provide a better understanding
of how these public health patterns have changed over time.

------------------------------------------------------------------------

## CDC Waterborne Illness Outbreaks

### Research Objective

This analysis focuses on how the distribution of water exposure types
among reported waterborne outbreaks in the United States changed from
1971 to 2023. The analysis compares the number and percentage of
outbreaks across decades and further explores differences in these
patterns across four U.S. geographic regions.

### Research Outcomes

The analysis of 3,106 reported waterborne outbreaks revealed several
notable patterns:

- The proportion of drinking water outbreaks decreased from
  approximately 84% in the 1970s to 29% in the 2020s.
- Treated recreational water became the most common exposure type in the
  last three decades.
- Statistically significant regional differences in water exposure types
  were found, with stronger observed associations in recent decades.
- During 2020–2023, untreated recreational water accounted for 59.3% of
  reported outbreaks in the West, compared with 13.4% across all four
  regions.
- A sensitivity analysis excluding Utah reduced this percentage in the
  West from 59.3% to 30.8%, suggesting that Utah substantially
  influenced the regional pattern but did not fully explain it.

These findings suggest that combining all regions into a single summary
may hide important geographic differences. The regional analysis
included 3,079 outbreaks reported across the 50 U.S. states. ![Changes
in Water Exposure Types Across
Decades](reference/figures/waterborne-trends.png)

### Explore the Analysis

The full analysis provides additional details on data preparation,
analytical methods, interactive visualizations, and study limitations.

[Read the Waterborne Illness Outbreaks
Analysis](https://yizhizhang01011018.github.io/finalproject/articles/waterborne-analysis.html)

**Data Source and Reference:**

- [CDC Waterborne Outbreak
  Data](https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json)
- [Craun et al. (2010): Causes of Outbreaks Associated with Drinking
  Water in the United States from 1971 to
  2006](https://doi.org/10.1128/CMR.00077-09)

------------------------------------------------------------------------

## CDC Homicide Mortality

### Research Objective

This analysis aims to examine whether differences in homicide mortality
rates across the 50 U.S. states increased or decreased between 2014 and
2024. The standard deviation (SD) and interquartile range (IQR) of state
homicide mortality rates will be used to assess changes in geographic
variation over time.

### Research Outcomes

Both SD and IQR increased from 2014 to 2021 and then decreased through
2024. The SD increased from 2.29 in 2014 to 4.75 in 2021, before
decreasing to 3.65 in 2024.

Although geographic differences became smaller after 2021, they were
still larger in 2024 than in 2014. Two sensitivity analyses using the 44
states with complete mortality data and crude homicide mortality rates
for all 50 states showed similar overall trends. These results provide
further support for the main findings.

![Changes in geographic variation in homicide mortality
rates](reference/figures/homicide-trends.png)

Changes in geographic variation in homicide mortality rates

### Explore the Analysis

The full analysis provides additional details on data preparation,
analytical methods, interactive visualizations, and study limitations.

[Read the full Homicide Mortality
Analysis](https://yizhizhang01011018.github.io/finalproject/articles/homicide-analysis.html)

**Data Source and Reference:**

- [CDC Homicide Mortality
  Data](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html)
- [Homicide Rates Across County, Race, Ethnicity, Age, and Sex in the
  US: A Global Burden of Disease Study
  (2025)](https://doi.org/10.1001/jamanetworkopen.2024.62069)
- [U.S. Census Bureau: 2010–2020 Intercensal Population
  Estimates](https://www.census.gov/data/tables/time-series/demo/popest/intercensal-2010-2020-state.html)
- [U.S. Census Bureau: 2020–2024 Population
  Estimates](https://www2.census.gov/programs-surveys/popest/datasets/2020-2024/state/totals/NST-EST2024-ALLDATA.csv)

------------------------------------------------------------------------

## Project Proposal

The original project proposal provides further information on the
motivation, research questions, data sources, and proposed analytical
approaches for both analyses.

[Read the Project
Proposal](https://yizhizhang01011018.github.io/finalproject/articles/proposal.html)

The full analyses can also be accessed through the Articles menu at the
top of this website.

Thank you for visiting my project!
