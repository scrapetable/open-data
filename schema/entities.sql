-- ScrapeTable Open Data Web: one shared shape for every shelf (movies, cars, brands, places, ...).
-- Apply to each shelf's D1 (e.g. scrapetable-movies). Rows come from src/scripts/entities/export-*.ts.
-- See docs/open-data-web-plan.md, Part 2.

-- Library cards: one row per thing. id never changes (st:<type>/<slug>); slug renames go in entity_redirects.
CREATE TABLE IF NOT EXISTS entities (
  id TEXT PRIMARY KEY,            -- st:movie/the-matrix-1999
  type TEXT NOT NULL,             -- movie | person | studio | car_model | brand | place | ...
  shelf TEXT NOT NULL,            -- things | places | who | media | events | measurements | records
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  path TEXT NOT NULL,             -- /movies/the-matrix-1999 (current HTML page)
  description TEXT,
  image TEXT,
  wikidata_id TEXT,               -- Q83495, the bridge to the rest of the web
  other_ids_json TEXT,            -- {"imdb":"tt0133093","tmdb":"603"}
  quality_score REAL,             -- 0-1: fields filled, sources agreeing, freshness
  updated_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS entities_type_name ON entities (type, name);
CREATE INDEX IF NOT EXISTS entities_wikidata ON entities (wikidata_id);
CREATE UNIQUE INDEX IF NOT EXISTS entities_path ON entities (path);

-- Fact cards: one row per fact value. Multi-valued facts (genres) are several rows.
-- Every claim carries its receipt: source, exact URL, date checked, license.
CREATE TABLE IF NOT EXISTS claims (
  entity_id TEXT NOT NULL,
  property TEXT NOT NULL,         -- release_date, runtime_minutes, box_office_usd, genre, ...
  value TEXT NOT NULL,            -- JSON-encoded scalar
  unit TEXT,                      -- minute, USD, ...
  qualifier TEXT,                 -- what the value applies to: model year, season, state
  source_id TEXT NOT NULL,
  source_url TEXT,
  retrieved_at TEXT NOT NULL,
  license TEXT NOT NULL,          -- SPDX id (CC0-1.0, CC-BY-4.0, ...), public-domain, or source-terms (not open)
  confidence REAL NOT NULL DEFAULT 1,
  rank TEXT NOT NULL DEFAULT 'normal' -- preferred | normal | deprecated (sources disagree -> keep both)
);
CREATE UNIQUE INDEX IF NOT EXISTS claims_key ON claims (entity_id, property, value, source_id, ifnull(qualifier, ''));
CREATE INDEX IF NOT EXISTS claims_property_value ON claims (property, value);
CREATE INDEX IF NOT EXISTS claims_source ON claims (source_id);

-- Strings between cards. to_id is NULL when the other side has no entity yet (to_name keeps the label).
CREATE TABLE IF NOT EXISTS links (
  from_id TEXT NOT NULL,
  relation TEXT NOT NULL,         -- directed_by, cast_member, production_company, acted_in, ...
  to_id TEXT,
  to_name TEXT NOT NULL,
  qualifier TEXT,                 -- e.g. the character played
  source_id TEXT NOT NULL
);
CREATE UNIQUE INDEX IF NOT EXISTS links_key ON links (from_id, relation, ifnull(to_id, to_name));
CREATE INDEX IF NOT EXISTS links_to ON links (to_id, relation);

-- Receipts' issuers: where facts come from and on what terms.
CREATE TABLE IF NOT EXISTS sources (
  id TEXT PRIMARY KEY,            -- wikidata, nhtsa, epa-fueleconomy, scrapetable
  name TEXT NOT NULL,
  homepage TEXT NOT NULL,
  license TEXT NOT NULL,
  terms_url TEXT,
  method TEXT NOT NULL,           -- bulk | api | scrape | computed
  cadence TEXT,                   -- daily | weekly | monthly
  last_run_at TEXT
);

-- Full-text search over names (GET /search on the data worker). Rebuilt after each load:
--   DELETE FROM entities_fts; INSERT INTO entities_fts SELECT name, description, id, type, path FROM entities;
CREATE VIRTUAL TABLE IF NOT EXISTS entities_fts USING fts5(
  name, description, id UNINDEXED, type UNINDEXED, path UNINDEXED, tokenize = 'unicode61 remove_diacritics 2'
);

-- Old slugs keep working forever.
CREATE TABLE IF NOT EXISTS entity_redirects (
  old_id TEXT PRIMARY KEY,
  new_id TEXT NOT NULL,
  created_at TEXT NOT NULL
);
