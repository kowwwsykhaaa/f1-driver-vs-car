install.packages(c("tidyverse", "lme4", "lmerTest",
                   "performance", "broom.mixed", "see"))

library(tidyverse)

d <- read_csv("data/model_data.csv") |>
  filter(classified == 1) |>
  mutate(car = paste(constructor_id, season, sep = "_"))

glimpse(d)
cat("drivers:", n_distinct(d$driver_id), "\n")
cat("cars (team x season):", n_distinct(d$car), "\n")