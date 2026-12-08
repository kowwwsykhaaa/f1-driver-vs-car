import sqlite3, pandas as pd
con = sqlite3.connect("f1.db")
df = pd.read_sql("""
SELECT ra.season, ra.round, ra.circuit_id, r.driver_id, r.constructor_id,
       r.grid, q.quali_pos, r.position AS finish_pos, r.points,
       (r.status IN ('Finished', 'Lapped') OR r.status LIKE '+%') AS classified
FROM results r
JOIN races ra ON ra.race_id = r.race_id
LEFT JOIN qualifying q ON q.race_id = r.race_id AND q.driver_id = r.driver_id
""", con)
df.to_csv("data/model_data.csv", index=False)
print(len(df), "rows;", int(df.classified.sum()), "classified")
print(df.groupby("driver_id").season.nunique().sort_values(ascending=False).head(8))
print("driver-seasons with 8+ races:",
      (df.groupby(["driver_id","season"]).size() >= 8).sum())