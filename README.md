# SQL Practice Project — Pharma Commercial Analytics
### Prepared for: procDNA Consulting Interview (Intermediate SQL)

## Why this scenario
procDNA is a life-sciences/pharma commercial analytics consulting firm. Their case
studies and interviews typically revolve around **sales performance, prescriber
(HCP) behavior, territory management, and product launches** — not generic
"employees and departments" tables. This project mirrors that world so you're
practicing on data that looks like what they'll actually show you.

## Files in this project
1. `schema_and_data.sql` — 6 tables + sample data, ready to run in PostgreSQL
   (or MySQL with minor tweaks — noted inline).
2. `practice_questions.md` — 20 questions, grouped by SQL concept, roughly
   ordered from easier to harder.
3. `solutions.sql` — full worked solutions with comments explaining the logic,
   not just the answer.

## The scenario
You're a data analyst supporting a pharma client. The database tracks:
- **Products** the client sells (with therapy area and launch date)
- **Territories** the sales force is organized into
- **Sales_Reps** assigned to territories
- **HCPs** (Healthcare Providers / doctors) who prescribe drugs, also tied to territories
- **Prescriptions** — what each HCP prescribed and when
- **Sales** — revenue/units booked by each rep, by product, by month

This lets you practice the query patterns consulting interviews love:
territory performance ranking, rep productivity, prescriber segmentation,
month-over-month trends, and "top N per group" problems.

## Schema (ERD in words)
```
Products (product_id PK)
Territories (territory_id PK)
Sales_Reps (rep_id PK, territory_id FK -> Territories)
HCPs (hcp_id PK, territory_id FK -> Territories)
Prescriptions (rx_id PK, hcp_id FK -> HCPs, product_id FK -> Products)
Sales (sale_id PK, rep_id FK -> Sales_Reps, product_id FK -> Products, territory_id FK -> Territories)
```

## How to use this
1. Run `schema_and_data.sql` in any Postgres instance (e.g. a free
   [SQLite/Postgres online sandbox](https://www.db-fiddle.com/), or locally).
2. Try each question in `practice_questions.md` **before** looking at
   `solutions.sql`. Say your query out loud as you write it — that's the skill
   consulting interviews actually test (structured thinking, not memorization).
3. For the interview itself, be ready to explain *why* you chose a window
   function vs. a subquery, not just produce the right output — that's the
   "consulting" part of a consulting SQL round.

## Interview tips specific to this style of question
- **Narrate your approach first**: "I'll start by joining Sales to Territories
  to get region-level revenue, then rank within each region." Consultants are
  evaluated on communication as much as correctness.
- **Expect ambiguity on purpose** — e.g., "top performing territory" could mean
  by revenue, units, or growth rate. Ask which, or state your assumption
  explicitly before writing the query.
- **Know your window functions cold**: `RANK()`, `DENSE_RANK()`,
  `ROW_NUMBER()`, `LAG()/LEAD()`, and `SUM() OVER (PARTITION BY ...)` come up
  constantly in "top N per category" and "month-over-month" questions.
- **CTEs over nested subqueries** for anything with more than one logical
  step — it reads like a case-study slide, which is the point.
