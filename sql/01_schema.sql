DROP TABLE IF EXISTS qualifying;
DROP TABLE IF EXISTS results;
DROP TABLE IF EXISTS constructors;
DROP TABLE IF EXISTS drivers;
DROP TABLE IF EXISTS races;

CREATE TABLE races (
  race_id INTEGER PRIMARY KEY,
  season INTEGER NOT NULL,
  round INTEGER NOT NULL,
  race TEXT,
  circuit_id TEXT,
  date TEXT,
  UNIQUE (season, round)
);
CREATE TABLE drivers (
  driver_id TEXT PRIMARY KEY,
  driver TEXT
);
CREATE TABLE constructors (
  constructor_id TEXT PRIMARY KEY,
  constructor TEXT
);
CREATE TABLE results (
  race_id INTEGER,
  driver_id TEXT,
  constructor_id TEXT,
  grid INTEGER,
  position INTEGER,
  status TEXT,
  points REAL,
  laps INTEGER,
  PRIMARY KEY (race_id, driver_id)
);
CREATE TABLE qualifying (
  race_id INTEGER,
  driver_id TEXT,
  constructor_id TEXT,
  quali_pos INTEGER,
  q1 TEXT, q2 TEXT, q3 TEXT,
  PRIMARY KEY (race_id, driver_id)
);
