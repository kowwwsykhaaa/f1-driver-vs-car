library(tidyverse)
library(lme4)

d <- readRDS("r/model_data.rds")

out <- map_dfr(sort(unique(d$season)), function(s) {
  ds <- filter(d, season == s)
  m <- lmer(score ~ 1 + (1 | driver_id) + (1 | constructor_id), data = ds)
  vc <- as.data.frame(VarCorr(m))
  tibble(
    season = s,
    car    = vc$vcov[vc$grp == "constructor_id"],
    driver = vc$vcov[vc$grp == "driver_id"],
    singular = isSingular(m)
  ) |>
    mutate(driver_share = round(driver / (driver + car), 2),
           car_share    = round(car / (driver + car), 2))
})

print(out)
write_csv(out, "data/season_split.csv")