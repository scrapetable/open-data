# ScrapeTable Open Data

Open, sourced data on **cars, companies, US elections, government, history, store brands, movies, permits, research, sports and weather**, from [ScrapeTable](https://www.scrapetable.com/open-data).
Every fact carries its source, the exact source URL, the date we checked it, and its license. Free to download.

[Browse on the web](https://www.scrapetable.com/open-data) · [Hugging Face](https://huggingface.co/scrapetable) · [MCP server](https://www.scrapetable.com/mcp) · [API](https://www.scrapetable.com/api/v1) · [Changelog](CHANGELOG.md) · [llms.txt](https://www.scrapetable.com/llms.txt)

Each topic is released on its own, tagged `<topic>-<date>`. Older releases stay up.

| Topic | Latest release | Entities | Facts (claims) | Links | Size (JSONL.gz) | Sources |
|---|---|---:|---:|---:|---:|---|
| cars | [cars-2026-12-08](https://github.com/scrapetable/open-data/releases/tag/cars-2026-12-08) | 1,715 | 42,350 | 3,140 | 566 KB | ScrapeTable (computed), EPA fueleconomy.gov, NHTSA, Wikipedia |
| companies | [companies-2026-12-08](https://github.com/scrapetable/open-data/releases/tag/companies-2026-12-08) | 10 | 1,403 | 0 | 19 KB | SEC EDGAR |
| elections | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 2,793 | 20,735 | 14,067 | 504 KB | MIT Election Data and Science Lab, ScrapeTable (computed) |
| government | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 2,023 | 35,479 | 6,935 | 952 KB | Federal Register, ScrapeTable (computed) |
| history | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 7,196 | 34,795 | 31,061 | 1.4 MB | Wikidata, ScrapeTable (computed) |
| locations | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 28 | 1,089 | 0 | 15 KB | ScrapeTable Maps Search, Publix's official store locator, via All the Places (run 2026-11-21-13-32-33) |
| movies | [movies-2026-12-07](https://github.com/scrapetable/open-data/releases/tag/movies-2026-12-07) | 443,492 | 3,977,558 | 4,054,846 | 165.6 MB | Wikidata, ScrapeTable (computed) |
| permits | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 738 | 23,242 | 2,068 | 260 KB | Census Building Permits Survey, ScrapeTable (computed) |
| research | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 3,000 | 70,602 | 12,943 | 1.4 MB | OpenAlex, ScrapeTable (computed) |
| sports | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 19,524 | 0 | 0 | 552 KB | — |
| weather | [v2026-12-03](https://github.com/scrapetable/open-data/releases/tag/v2026-12-03) | 60 | 19,833 | 196 | 165 KB | NOAA GHCN-Daily, ScrapeTable (computed) |

**cars** also has `complaints` (2,201,110 rows) and `recalls` (222,205 rows), as Parquet.
**companies** also has `facts` (280,430 rows) and `filings` (201,034 rows), as Parquet.

Sports stats come from sources without an open license, so only the team and player records are here, not the stats. See [Licenses](#licenses).

## Download

Every table comes as gzipped JSON Lines, gzipped CSV and (newer releases) Parquet. File names are `<topic>-<table>.<format>`, on each topic's release page.

```sh
curl -LO https://github.com/scrapetable/open-data/releases/download/companies-2026-12-08/companies-entities.jsonl.gz
```

```sql
-- DuckDB, straight from GitHub (no download step)
SELECT name, path FROM 'https://github.com/scrapetable/open-data/releases/download/companies-2026-12-08/companies-entities.parquet' WHERE type = 'person' LIMIT 10;
```

```python
import pandas as pd
entities = pd.read_parquet("https://github.com/scrapetable/open-data/releases/download/companies-2026-12-08/companies-entities.parquet")
```

Not sure what's inside? See [`samples/`](samples) (first 25 rows of every table) and [`manifest.json`](manifest.json) (row counts, sizes, sha256, download URLs).

## Query it without downloading

- **MCP** for AI agents: `https://www.scrapetable.com/mcp`. Search and look up any entity. 100 free calls a day; with a ScrapeTable API key (`https://www.scrapetable.com/mcp?key=<key>`) it is 1 credit per call, no cap.
- **Web**: every entity has a page with `.json` and `.md` versions, e.g. [https://www.scrapetable.com/movies/the-matrix-1999.json](https://www.scrapetable.com/movies/the-matrix-1999.json).

## The shape

Three tables, the same for every topic ([schema](schema/entities.sql)):

- **entities**: one row per thing. `id` is a stable ScrapeTable ID (`st:<type>/<slug>`, e.g. `st:movie/the-matrix-1999`) that never changes. `path` is its page on scrapetable.com. `wikidata_id` links to Wikidata when known.
- **claims**: one row per fact: `entity_id`, `property`, `value` (JSON-encoded), `unit`, `qualifier` (what the value applies to, like a model year), `source_id`, `source_url`, `retrieved_at`, `license`.
- **links**: connections: `from_id`, `relation` (`directed_by`, `cast_member`, `made_by`, ...), `to_id` (null when the other side has no entity yet), `to_name`, `qualifier`.

[`sources/`](sources) says who each `source_id` is, with homepage and license. In Parquet every column is text.

## Licenses

Each claim has its own license, in the `license` column:

- `CC0-1.0`: no rights reserved (movie facts from Wikidata, election results from the MIT Election Lab).
- `public-domain`: US government works (EPA, NHTSA).
- `CC-BY-4.0`: ScrapeTable's own counts and rankings. Credit "ScrapeTable" with a link to https://www.scrapetable.com.
- `CC-BY-SA-4.0`: from Wikipedia. Credit and share alike.

Facts from sources without an open license are left out of these files. More: [https://www.scrapetable.com/open-data#licenses](https://www.scrapetable.com/open-data#licenses).

## Cite

> ScrapeTable Open Data, companies release 2026-12-08. https://www.scrapetable.com/open-data

See [CITATION.cff](CITATION.cff). Found a wrong fact? [Open an issue](https://github.com/scrapetable/open-data/issues) with the entity ID.
