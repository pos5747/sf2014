# README


## Replication Data

We use replication data from [SchakenbergFariss
(2014)](https://doi.org/10.1017/psrm.2013.15) available
[here](https://doi.org/10.7910/DVN/1X1ZZ2) (and included in this repo
under `SchnakenberFarissReplicationFiles/`).

The script `R/make-data.R` wrangles their data into `data/cf2014.csv`,
which is the most user friendly format I could muster. It relies on
`R/01-from-sf2014.R`, which borrow the portion of their replication code
to recode the raw data (found in
`SchnakenberFarissReplicationFiles/data/`).

``` r
library(tidyverse)
cf <- read_csv("data/cf2014.csv") |>
  glimpse()
```

    Rows: 18,992
    Columns: 5
    $ country_name <chr> "Afghanistan", "Afghanistan", "Afghanistan", "Afghanistan…
    $ cow          <dbl> 700, 700, 700, 700, 700, 700, 700, 700, 700, 700, 700, 70…
    $ year         <dbl> 1981, 1981, 1981, 1981, 1982, 1982, 1982, 1982, 1983, 198…
    $ measure      <chr> "DISAP", "KILL", "POLPRIS", "TORT", "DISAP", "KILL", "POL…
    $ y            <dbl> 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, …

## Fitting the Stan model

The script`R/03-fit-stan-model.R` fits the baseline stan model in
`stan/baseline.stan`.
