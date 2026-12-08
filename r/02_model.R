library(tidyverse)
library(lme4)
library(lmerTest)

d <- read_csv("data/model_data.csv", show_col_types = FALSE) |>
  filter(classified == 1) |>
  mutate(car = paste(constructor_id, season, sep = "_")) |>
  group_by(season, round) |>
  mutate(n = n(), score = (n - finish_pos) / (n - 1)) |>
  ungroup()

m <- lmer(score ~ 1 + (1 | driver_id) + (1 | car), data = d)

vc <- as.data.frame(VarCorr(m))
vc$share <- round(vc$vcov / sum(vc$vcov), 3)
print(vc[, c("grp", "vcov", "share")])

saveRDS(m, "r/model1.rds")
saveRDS(d, "r/model_data.rds")