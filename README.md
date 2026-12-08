# F1: How Much Is the Driver, and How Much Is the Car?

## The short answer

**The car matters more than the driver in every season from 2021 to 2026. Once you remove the car's effect, the most consistent answer for "most underrated driver" is Alex Albon. That is a likely answer, not a proven one.**

- Across the six seasons, about **45%** of the spread in race results comes from the car and **13%** from the driver. The other **42%** is luck, strategy and noise. Of the part the model can explain, that is roughly **78% car and 22% driver**.
- Inside a single season the driver share is around **7 to 11%** in every season except 2025, which shows **32%**. The 95% ranges are very wide and overlap (2025 runs from 0.10 to 0.91), so no single season is pinned down and I do not claim the 2025 jump is real.
- **Alex Albon** gains 8 places once the car is removed. He is tied at +8 with Bearman, Colapinto and Giovinazzi, and all four ranges touch zero. To separate them I dropped one season at a time and re-ranked: Albon stayed in the top 3 in 5 of 6 runs, Bearman 3 of 6, Colapinto 1 of 6. That is why I say "likely" and not "proven".
- **Pierre Gasly** (+6, tightest range at 0.000 to 0.126) is a solid runner-up. He did not reach the top 3 in any leave-one-out run.
- **Max Verstappen** is first on adjusted skill (0.311, range 0.241 to 0.381). His low end is above everyone else's high end.
- The reverse case: **Lewis Hamilton** looks 3 places better on raw results than he does once the car is accounted for.

**Live dashboard:** [Tableau Public](https://public.tableau.com/app/profile/kowsykha.s/viz/f1_dashboard_17966426376960/Carmattersmorethandrivereveryseason___?publish=yes)

**Repo:** https://github.com/kowwwsykhaaa/f1-driver-vs-car

![Power BI: constructor trends](dashboards/powerbi_constructor_trend.png)
![Power BI: race weekend](dashboards/powerbi_race_weekend.png)

---

## The numbers

**Driver share per season, with 95% range:**

| Season | Driver share | 95% range |
|---|---|---|
| 2021 | 0.11 | 0.02 to 0.39 |
| 2022 | 0.10 | 0.02 to 0.42 |
| 2023 | 0.09 | 0.01 to 0.34 |
| 2024 | 0.10 | 0.02 to 0.36 |
| 2025 | 0.32 | 0.10 to 0.91 |
| 2026 | 0.07 | 0.01 to 0.23 |

**Driver ranking, adjusted for car (20+ races, top 3):**

| Rank | Driver | Adjusted skill | 95% range |
|---|---|---|---|
| 1 | Verstappen | 0.311 | 0.241 to 0.381 |
| 2 | Leclerc | 0.120 | 0.050 to 0.189 |
| 3 | Norris | 0.113 | 0.031 to 0.195 |

**Most underrated** (raw rank minus adjusted rank):

| Driver | Places gained | Races | In top 3 when one season is dropped |
|---|---|---|---|
| Albon | +8 | 86 | 5 of 6 |
| Bearman | +8 | 41 | 3 of 6 |
| Colapinto | +8 | 43 | 1 of 6 |
| Giovinazzi | +8 | 21 | not reported |
| Gasly | +6 | not listed | 0 of 6 |

---

## Where this idea came from

Every F1 argument I have heard ends the same way. Someone says a driver is brilliant, someone else says it is only the car. Both sides sound sure, and neither has numbers.

I wanted to see if the question could be answered properly. A driver's result is tangled up with the car, so you cannot just read it off the standings. The trick that F1 fans already use is to compare teammates, since they drive the same car. I wanted to take that idea further and build a model that separates the two effects for every driver and every season at once, and tells me how sure it is.

I also wanted a project that forced me to use the full chain in one place: pulling data from an API, putting it into a SQL database, modelling it in R, and showing it in two dashboard tools.

## My sources

- **Race and qualifying data:** the [Jolpica-F1 API](https://api.jolpi.ca/ergast/f1/), which replaced the old Ergast service. I checked all the options first. The old Ergast site no longer answers, and OpenF1 only covers 2023 onward, so Jolpica was the only one with the full 2021 to 2026 range.
- **Tools:** Python (requests, pandas), SQLite, R (tidyverse, lme4, lmerTest, performance), Tableau Public, Power BI Desktop.
- No data was scraped or bought. Everything comes from the public API.

## What I did

1. **Pulled the data.** A Python script downloads results and qualifying for 2021 to 2026 (137 races, 2,784 result rows). The API rate-limits requests, so the script retries with a growing wait when it gets a 429 error.
2. **Built a SQL database.** Five tables (races, drivers, constructors, results, qualifying) in SQLite. I wrote a teammate-gap view using window functions. It compares each driver with the other car in the same team, only in races where both finished.
3. **Kept the model honest.** I only modelled classified finishers (2,373 rows, drivers with status `Finished` or `Lapped`), so a crash or a breakdown is not blamed on the driver. Each race result is turned into a score from 0 (last) to 1 (winner), so a 20-car grid and a 24-car grid are comparable.
4. **Fitted a mixed-effects model in R.** The model has one random effect for the driver and one for the car, where a car means a team in a single season. The variance split between the two is the answer to the main question.
5. **Checked the model.** Residual plots, random-effect QQ plots, and a singularity and convergence check. The model converged and is not singular. (The residual plot looks odd at the edges because the score is a rank between 0 and 1, so it can never be bell shaped.)
6. **Split it by season, with uncertainty.** One model per season, plus a parametric bootstrap (500 runs) to get 95% ranges for the driver share.
7. **Ranked the drivers.** Each driver gets an effect with the car removed and a 95% range. "Underrated" means raw rank minus adjusted rank. Only drivers with at least 20 races are included.
8. **Stress tested the answer.** I left one season out at a time and re-ranked. Albon stayed in the top 3 in 5 of 6 runs.
9. **Built the dashboards.** Tableau for the driver-versus-car story (season split, driver ranking, circuit view). Power BI for constructor trends and a race weekend view, with team colours.

## Things that went wrong, and what I did about them

- **A hidden filter bug (the big one).** My classified-finisher test only accepted `Finished` and `+N Lap`. Many drivers are recorded with the status `Lapped`, and they were silently dropped as if they had retired. Classified rows went from 1,668 to 2,373. The bug affected every season, so every number I had was wrong. I fixed the filter in both `export.py` and the SQL view, checked the remaining status words for other hidden finisher labels (there were none), and reran everything. The car's share of the explained part moved from 59% to 78%. The Albon result survived, but he is no longer alone at +8.
- **API rate limit.** My first download crashed on a 429 error. I added retries with a longer wait each time and a slower request pace.
- **Missing qualifying data.** Some rows had no qualifying position, written as the text "NA". Power BI would not turn the column into numbers until I cleaned those values in Power Query.
- **Tableau treated the year as a number.** It added up all the seasons into one value. I converted it to a dimension.
- **A misleading chart.** I tried a line chart on the driver ranking. It joined different drivers into one curve that meant nothing. I switched to dots with a range, which shows the uncertainty properly.

## Limits (please read before trusting any single number)

- Only six seasons, and about 20 drivers per season. The ranges are wide and overlap.
- Teammate swaps and small samples add noise. A driver who changed teammates or teams mid-period is harder to separate from the car.
- Drivers with few races, such as Giovinazzi (21), Bearman (41) and Colapinto (43), are too few to rank with confidence. Bearman shows up as underrated, but I do not claim it.
- The four-way tie at +8 means "most underrated" is a best-supported answer, not a proof. All four ranges touch zero.
- A car is a team in one season. Mid-season upgrades are not modelled.
- Inside one season, the driver is only separated from the car through teammates, so per-season shares come out lower than the pooled share.
- The circuit view is descriptive. It uses the pooled effects, so it shows who raced where, not a special effect of that circuit.

## Skills this project shows

| Area | What I used |
|---|---|
| Data collection | REST API, pagination, rate-limit handling |
| SQL | Schema design, joins, window functions (SUM OVER PARTITION), views |
| Statistics | Mixed-effects models, variance components, bootstrap confidence intervals, model diagnostics, sensitivity (leave-one-out) checks |
| R and Python | tidyverse, lme4, pandas, scripted and reproducible pipeline |
| Visualisation | Tableau Public dashboard, Power BI report with a custom theme |
| Data quality | Found and fixed a silent filter bug that affected every result |
| Communication | Headline finding first, honest limits, plain-language summary |

## Reproduce it

```
pip install requests pandas
python fetch.py
python load.py
python q.py sql\02_teammate_gap.sql
python export.py
```

Then run these R scripts in order from the project folder:

`r/01_setup.R`, `r/02_model.R`, `r/03_diagnostics.R`, `r/04_season_split.R`, `r/05_season_ci.R`, `r/06_driver_ranking.R`, `r/07_leave_one_out.R`, `r/08_dashboard_data.R`

Dashboards are in the `dashboards` folder: `f1_dashboard.twb` (Tableau) and `f1_powerbi.pbix` (Power BI). They read `data/season_split_ci.csv`, `data/driver_ranking.csv` and `data/dashboard_rows.csv`.

## Folder layout

```
data/          raw and processed CSV files
sql/           schema and teammate-gap view
r/             model, diagnostics, ranking, stress test
dashboards/    Tableau workbook, Power BI report, screenshots
fetch.py, load.py, q.py, export.py
```
