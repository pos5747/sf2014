
# load packages
library(tidyverse)
library(tidybayes)
library(rstan)
library(loo)


# --- load data

# load data
cf <- read_csv("data/cf2014.csv") |>
  glimpse()

# sample countries and years for testing
sample_countries <- unique(dat_raw$COW) |>
  sample(5)
sample_countries <- c(
  645, # iraq
  100, # columbia
  395, # iceland
  2, # united states
  260, # germany
  369 # ukraine
)
sample_years <- 2000:2005
cf <- cf |>
  filter(cow %in% sample_countries) |>
  filter(year %in% sample_years) |>
  glimpse()
  

# ---- prep data for stan

# unique, ordered lists of countries, years, and measures
country_levels <- sort(unique(cf$cow))
year_levels    <- sort(unique(cf$year))
measure_levels <- sort(unique(cf$measure))

# a data frame with the country, year, and country-year indexes
indexes <- cf |>
  distinct(country_name, cow, year) |>
  arrange(cow, year) |>
  mutate(
    country_year_id = row_number(),
    country_id = match(cow,  country_levels),  
    year_id = match(year, year_levels)    
  ) |>
  glimpse()

# observed data (NAs not allowed in Stan)
obs <- cf |>
  left_join(indexes) |>
  mutate(measure_id  = as.integer(factor(measure))) |>
  # drop missing values
  filter(!is.na(y)) |>
  glimpse()

# make list of data for stan
stan_data <- list(
  N = nrow(indexes), # country–years (C * T if fully balanced; but not!)
  J = length(measure_levels),  # number of outcomes; 4 in our case
  C = length(country_levels),  # number of countries
  T = length(year_levels),  # number of years
  countries = indexes$country_id,
  years    = indexes$year_id,
  N_obs = nrow(obs),
  country_year_id = obs$country_year_id,
  measure_id = obs$measure_id,
  y = as.integer(obs$y)
) |>
  glimpse()

# --- fit baseline stan model

stan_file <- "stan/baseline.stan"  # your Stan program saved exactly as posted
sm1 <- stan_model(stan_file)
fit1 <- sampling(
  sm1,
  data = stan_data,
  cores = 4,
  chains = 4,
  iter = 2000,
  warmup = 1000,
  seed = 20251110
)

# compute loo
ll_mat <- extract_log_lik(fit1, parameter_name = "log_lik")
loo1 <- loo(ll_mat)

# compute mu for each country year
c1 <- spread_draws(fit1, mu[country_id, year_id]) |>
  mean_qi() |> 
  left_join(indexes) |> 
  write_csv("output/baseline-mu.csv")
  glimpse()

# plot the mus
ggplot(c1, aes(x = year, y = mu)) + 
  geom_line() + 
  geom_point() + 
  facet_wrap(vars(country_name))
