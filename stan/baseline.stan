data {
  int<lower=1> N; 
  int<lower=1> J; 
  int<lower=1> C;
  int<lower=1> T;

  array[N] int<lower=1, upper=C> countries;
  array[N] int<lower=1, upper=T> years;

  int<lower=1> N_obs;
  array[N_obs] int<lower=1, upper=N> country_year_id; 
  array[N_obs] int<lower=1, upper=J> measure_id; 
  array[N_obs] int<lower=1, upper=3> y;
}

parameters {
  matrix[C, T] mu;                   // latent state: mu[c, t]
  vector<lower=0>[J] beta;
  array[J] ordered[2] alpha;
  real<lower=0, upper=1> sigma;      // SD of state innovations
}

model {
  // IRT parameters
  beta ~ gamma(4, 3);
  for (j in 1:J) alpha[j] ~ normal(0, 2);

  // state evolution
  // - initial state
  for (c in 1:C) mu[c, 1] ~ normal(0, 1);
  // - subsequent states
  sigma ~ uniform(0, 1);
  for (c in 1:C)
    for (t in 2:T)
      mu[c, t] ~ normal(mu[c, t - 1], sigma);

  // likelihood over observed cells (skipping NA)
  for (n in 1:N_obs) {
    int i = country_year_id[n];           // row index (1..N)
    int c = countries[i];                 // country for this row
    int t = years[i];                     // year for this row
    int j = measure_id[n];                // item
    real theta = beta[j] * mu[c, t];
    y[n] ~ ordered_logistic(theta, alpha[j]);
  }
}

generated quantities {
  // per-observation log-lik for loo
  vector[N_obs] log_lik;
  for (n in 1:N_obs) {
    int i = country_year_id[n];
    int c = countries[i];
    int t = years[i];
    int j = measure_id[n];
    real theta = beta[j] * mu[c, t];
    log_lik[n] = ordered_logistic_lpmf(y[n] | theta, alpha[j]);
  }
}
