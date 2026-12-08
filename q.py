import sqlite3, sys, pandas as pd
con = sqlite3.connect("f1.db")
for f in sys.argv[1:]:
    con.executescript(open(f).read())
con.commit()
print(pd.read_sql("""
SELECT g.season, d.driver, g.constructor_id, COUNT(*) AS races,
       ROUND(AVG(race_gap),2) AS race_gap, ROUND(AVG(quali_gap),2) AS quali_gap
FROM teammate_gap g JOIN drivers d USING (driver_id)
GROUP BY g.season, g.driver_id, g.constructor_id
HAVING races >= 8
ORDER BY race_gap DESC LIMIT 12
""", con).to_string(index=False))