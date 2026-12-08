library(tidyverse)
library(lme4)

m <- readRDS("r/model1.rds")
d <- readRDS("r/model_data.rds")

nm <- read_csv("data/results.csv", show_col_types = FALSE) |>
  select(season, round, race, date, driver_id, driver, constructor)

de <- ranef(m)$driver_id |>
  rownames_to_column("driver_id") |>
  rename(driver_effect = `(Intercept)`)
ce <- ranef(m)$car |>
  rownames_to_column("car") |>
  rename(car_effect = `(Intercept)`)

out <- d |>
  left_join(de, by = "driver_id") |>
  left_join(ce, by = "car") |>
  left_join(nm, by = c("season", "round", "driver_id")) |>
  mutate(across(c(driver_effect, car_effect), ~ round(.x, 3)))

write_csv(out, "data/dashboard_rows.csv")
cat(nrow(out), "rows\n")
cat("missing names:", sum(is.na(out$driver)), "\n")