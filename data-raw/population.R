library(readxl)
library(dplyr)
library(tidyr)

# Load population data
pop_old <- read_excel(
  "data-raw/nst-est2020int-pop.xlsx",
  skip = 4,
  col_names = FALSE)

pop_new <- read.csv(
  "data-raw/NST-EST2024-ALLDATA.csv")

# Prepare population data from 2014 to 2019
pop_old_clean <- pop_old %>%
  select(1, 7:12)

colnames(pop_old_clean) <- c("State", 2014:2019)

pop_old_clean <- pop_old_clean %>%
  mutate(State = sub("^\\.", "", State)) %>%
  filter(State %in% state.name) %>%
  pivot_longer(
    cols = -State,
    names_to = "YEAR",
    values_to = "Population"
  ) %>%
  mutate(YEAR = as.integer(YEAR))

# Prepare population data from 2020 to 2024
pop_new_clean <- pop_new %>%
  filter(NAME %in% state.name) %>%
  select(NAME, POPESTIMATE2020:POPESTIMATE2024)

colnames(pop_new_clean) <- c("State", 2020:2024)

pop_new_clean <- pop_new_clean %>%
  pivot_longer(
    cols = -State,
    names_to = "YEAR",
    values_to = "Population"
  ) %>%
  mutate(YEAR = as.integer(YEAR))

# Combine the two datasets
population_data <- bind_rows(
  pop_old_clean,
  pop_new_clean
) %>%
  mutate(Location = state.abb[match(State, state.name)]) %>%
  select(Location, YEAR, Population) %>%
  arrange(Location, YEAR)

# Check data quality
dim(population_data)
table(population_data$YEAR)
colSums(is.na(population_data))
sum(duplicated(population_data[, c("Location", "YEAR")]))
summary(population_data$Population)

# Save the dataset
usethis::use_data(population_data, overwrite = TRUE)

