library(tidyverse)
library(lme4)

d <- readRDS("r/model_data.rds")
set.seed(42)

share <- function(m) {
  vc <- as.data.frame(VarCorr(m))
  dr <- vc$vcov[vc$grp == "driver_id"]
  ca <- vc$vcov[vc$grp == "constructor_id"]
  dr / (dr + ca)
}

out <- map_dfr(sort(unique(d$season)), function(s) {
  ds <- filter(d, season == s)
  m <- lmer(score ~ 1 + (1 | driver_id) + (1 | constructor_id), data = ds)
  b <- bootMer(m, share, nsim = 500, type = "parametric", use.u = FALSE)
  tibble(season = s,
         driver_share = share(m),
         lo = quantile(b$t, 0.025, na.rm = TRUE),
         hi = quantile(b$t, 0.975, na.rm = TRUE))
}) |>
  mutate(across(where(is.numeric), ~ round(.x, 2)))

print(out)
write_csv(out, "data/season_split_ci.csv")