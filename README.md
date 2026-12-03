# ScrapeTable Open Data

Open, sourced data on **cars, US elections, store brands, movies and sports**, from [ScrapeTable](https://www.scrapetable.com/open-data).
Every fact carries its source, the exact source URL, the date we checked it, and its license.

**Latest: [v2026-12-02](https://github.com/scrapetable/open-data/releases/tag/v2026-12-02)** · [Browse on the web](https://www.scrapetable.com/open-data) · [API](https://www.scrapetable.com/api/v1) · [MCP server](https://www.scrapetable.com/mcp) · [llms.txt](https://www.scrapetable.com/llms.txt)

| Topic | Entities | Facts (claims) | Links | Size (JSONL.gz) | Sources |
|---|---:|---:|---:|---:|---|
| cars | 1,715 | 42,329 | 3,140 | 594 KB | ScrapeTable (computed), EPA fueleconomy.gov, NHTSA, Wikipedia |
| elections | 2,793 | 20,735 | 14,067 | 504 KB | MIT Election Data and Science Lab, ScrapeTable (computed) |
| locations | 28 | 1,089 | 0 | 15 KB | ScrapeTable Maps Search, Publix's official store locator, via All the Places (run 2026-11-21-13-32-33) |
| movies | 316,039 | 2,098,260 | 3,207,273 | 115.1 MB | Wikidata, ScrapeTable (computed) |
| sports | 19,524 | 0 | 0 | 552 KB | — |

Sports stats come from sources without an open license, so only the team and player records are here, not the stats. See [Licenses](#licenses).

## Download

Files are on the [release page](https://github.com/scrapetable/open-data/releases/latest), as gzipped JSON Lines and gzipped CSV. Each topic has three tables:

```sh
curl -LO https://github.com/scrapetable/open-data/releases/download/v2026-12-02/movies-entities.jsonl.gz
curl -LO https://github.com/scrapetable/open-data/releases/download/v2026-12-02/cars-claims.csv.gz
```

```python
import pandas as pd
claims = pd.read_csv("https://github.com/scrapetable/open-data/releases/download/v2026-12-02/cars-claims.csv.gz")
claims[claims.property == "combined_mpg"].head()
```

```sql
-- DuckDB
SELECT name, path FROM read_json_auto('https://github.com/scrapetable/open-data/releases/download/v2026-12-02/movies-entities.jsonl.gz') WHERE type = 'person' LIMIT 10;
```

Not sure what's inside? Look at [`samples/`](samples) (first 25 rows of every table) and [`manifest.json`](manifest.json) (row counts, sizes, sha256).

## The shape

Three tables, the same for every topic ([schema](schema/entities.sql)):

- **entities** — one row per thing. `id` is a stable ScrapeTable ID (`st:<type>/<slug>`, e.g. `st:movie/the-matrix-1999`) that never changes. `path` is its page on scrapetable.com. `wikidata_id` links to Wikidata when known.
- **claims** — one row per fact: `entity_id`, `property`, `value` (JSON-encoded), `unit`, `qualifier` (what the value applies to, like a model year), `source_id`, `source_url`, `retrieved_at`, `license`.
- **links** — connections: `from_id`, `relation` (`directed_by`, `cast_member`, `made_by`, ...), `to_id` (null when the other side has no entity yet), `to_name`, `qualifier`.

[`sources/`](sources) says who each `source_id` is, with homepage and license.

Every entity also has a live page with JSON-LD, plus `.json` and `.md` versions: [https://www.scrapetable.com/movies/the-matrix-1999.json](https://www.scrapetable.com/movies/the-matrix-1999.json).

## Licenses

Each claim has its own license, in the `license` column:

- `CC0-1.0` — no rights reserved (movie facts from Wikidata, election results from the MIT Election Lab).
- `public-domain` — US government works (EPA, NHTSA).
- `CC-BY-4.0` — ScrapeTable's own counts and rankings. Credit "ScrapeTable" with a link to https://www.scrapetable.com.
- `CC-BY-SA-4.0` — from Wikipedia. Credit and share alike.

Facts from sources without an open license are left out of these files. More: [https://www.scrapetable.com/open-data#licenses](https://www.scrapetable.com/open-data#licenses).

## Cite

> ScrapeTable Open Data, version 2026-12-02. https://www.scrapetable.com/open-data

See [CITATION.cff](CITATION.cff). Found a wrong fact? [Open an issue](https://github.com/scrapetable/open-data/issues) with the entity ID.
