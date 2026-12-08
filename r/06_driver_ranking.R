library(tidyverse)
library(lme4)

m <- readRDS("r/model1.rds")
d <- readRDS("r/model_data.rds")

adj <- as.data.frame(ranef(m, condVar = TRUE)) |>
  filter(grpvar == "driver_id") |>
  transmute(driver_id = as.character(grp),
            adj = condval,
            lo = condval - 1.96 * condsd,
            hi = condval + 1.96 * condsd)

raw <- d |>
  group_by(driver_id) |>
  summarise(races = n(), seasons = n_distinct(season),
            raw = mean(score), .groups = "drop")

rank_tbl <- adj |>
  inner_join(raw, by = "driver_id") |>
  filter(races >= 20) |>
  mutate(adj_rank = rank(-adj), raw_rank = rank(-raw),
         underrated = raw_rank - adj_rank) |>
  arrange(adj_rank) |>
  mutate(across(c(adj, lo, hi, raw), ~ round(.x, 3)))

print(head(rank_tbl, 12))
cat("\nMost underrated:\n")
print(rank_tbl |> arrange(desc(underrated)) |> head(5) |>
        select(driver_id, races, adj_rank, raw_rank, underrated, lo, hi))

write_csv(rank_tbl, "data/driver_ranking.csv")