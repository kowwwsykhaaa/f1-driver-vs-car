library(tidyverse)
library(lme4)

d <- readRDS("r/model_data.rds")

res <- map_dfr(sort(unique(d$season)), function(s) {
  ds <- filter(d, season != s)
  m <- lmer(score ~ 1 + (1 | driver_id) + (1 | car), data = ds)
  adj <- ranef(m)$driver_id |>
    rownames_to_column("driver_id") |>
    rename(adj = `(Intercept)`)
  raw <- ds |> group_by(driver_id) |>
    summarise(races = n(), raw = mean(score), .groups = "drop")
  inner_join(adj, raw, by = "driver_id") |>
    filter(races >= 15) |>
    mutate(adj_rank = rank(-adj), raw_rank = rank(-raw),
           underrated = raw_rank - adj_rank, left_out = s) |>
    arrange(desc(underrated)) |>
    head(3) |>
    select(left_out, driver_id, races, adj_rank, raw_rank, underrated)
})

print(res)
write_csv(res, "data/leave_one_out.csv")