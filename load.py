import sqlite3, pandas as pd

res = pd.read_csv("data/results.csv")
q = pd.read_csv("data/qualifying.csv")
con = sqlite3.connect("f1.db")
con.executescript(open("sql/01_schema.sql").read())

races = (pd.concat([res, q])[["season","round","race","circuit_id","date"]]
         .drop_duplicates(["season","round"]).sort_values(["season","round"]))
races.insert(0, "race_id", range(1, len(races) + 1))
races.to_sql("races", con, if_exists="append", index=False)

rid = dict(zip(zip(races.season, races["round"]), races.race_id))
for df in (res, q):
    df["race_id"] = [rid[k] for k in zip(df.season, df["round"])]

res[["driver_id","driver"]].drop_duplicates("driver_id").to_sql("drivers", con, if_exists="append", index=False)
res[["constructor_id","constructor"]].drop_duplicates("constructor_id").to_sql("constructors", con, if_exists="append", index=False)
res[["race_id","driver_id","constructor_id","grid","position","status","points","laps"]].to_sql("results", con, if_exists="append", index=False)
q[["race_id","driver_id","constructor_id","quali_pos","q1","q2","q3"]].to_sql("qualifying", con, if_exists="append", index=False)

for t in ["races","drivers","constructors","results","qualifying"]:
    print(t, con.execute(f"select count(*) from {t}").fetchone()[0])
con.close()