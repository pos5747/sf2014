
# load packages
library(tidyverse)
library(countrycode)

# load data
dat_raw <- read_csv("output/recoded-data.csv") |>
  glimpse()

# tidy data up
dat <- dat_raw |>
  mutate(
    COW     = as.integer(COW),
    YEAR    = as.integer(YEAR),
    DISAP   = as.integer(DISAP) + 1,  # add one so bottom category is 1
    KILL    = as.integer(KILL) + 1,
    POLPRIS = as.integer(POLPRIS) + 1,
    TORT    = as.integer(TORT) + 1
  ) |> 
  select(country_name = CTRY, cow = COW, year = YEAR, DISAP, KILL, POLPRIS, TORT) |>
  pivot_longer(
    cols = DISAP:TORT,
    names_to = "measure",
    values_to = "y"
  ) |>
  mutate(measure = factor(measure), 
         y = factor(y, ordered = TRUE)) |> 
  write_csv("data/cf2014.csv") |>
  glimpse()
