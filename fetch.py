import requests, time, pandas as pd

BASE = "https://api.jolpi.ca/ergast/f1"
HEAD = {"User-Agent": "f1-project"}

def pull(season, kind):
    out, offset = [], 0
    while True:
        for attempt in range(6):
            r = requests.get(f"{BASE}/{season}/{kind}.json?limit=100&offset={offset}", headers=HEAD)
            if r.status_code == 429:
                print("429, waiting...")
                time.sleep(20 * (attempt + 1))
                continue
            r.raise_for_status()
            break
        else:
            r.raise_for_status()
        mr = r.json()["MRData"]
        for race in mr["RaceTable"]["Races"]:
            base = dict(season=int(race["season"]), round=int(race["round"]),
                        race=race["raceName"], circuit_id=race["Circuit"]["circuitId"],
                        date=race["date"])
            if kind == "results":
                for x in race["Results"]:
                    out.append({**base,
                        "driver_id": x["Driver"]["driverId"],
                        "driver": x["Driver"]["givenName"] + " " + x["Driver"]["familyName"],
                        "constructor_id": x["Constructor"]["constructorId"],
                        "constructor": x["Constructor"]["name"],
                        "grid": int(x["grid"]), "position": int(x["position"]),
                        "status": x["status"], "points": float(x["points"]),
                        "laps": int(x["laps"])})
            else:
                for x in race["QualifyingResults"]:
                    out.append({**base,
                        "driver_id": x["Driver"]["driverId"],
                        "constructor_id": x["Constructor"]["constructorId"],
                        "quali_pos": int(x["position"]),
                        "q1": x.get("Q1"), "q2": x.get("Q2"), "q3": x.get("Q3")})
        offset += 100
        time.sleep(3)
        if offset >= int(mr["total"]):
            return out

for kind in ["results", "qualifying"]:
    rows = []
    for s in range(2021, 2027):
        rows += pull(s, kind)
        print(kind, s, "ok")
    pd.DataFrame(rows).to_csv(f"data/{kind}.csv", index=False)
    print(kind, "rows:", len(rows))
