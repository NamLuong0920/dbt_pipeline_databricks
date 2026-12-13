# Job Posting Pipeline - DBT + Databricks

![dbt pipeline databricks](img/dbt_pipeline_databricks.png)

A production dbt pipeline on **Databricks** over 843,097 raw job-posting scrapes, rebuilt nightly by a scheduled job with zero secrets.

- Shapes medallion layers into a tested star schema — 491,140 jobs at a declared grain.
- Tracks a year of salary history with SCD2 snapshots — 504,591 version rows.
- Loads incrementally and runs itself on a scheduled Databricks Job — no tokens anywhere.

| What I Built | How I Implemented | Where to Look |
| --- | --- | --- |
| **Star schema** | fact + dims + bridge on a declared grain | [`analytics/models/marts/`](analytics/models/marts/) |
| **SCD2 snapshots** | slowly change dimension type 2 over 13 columns | [`snapshots.yml`](analytics/snapshots/snapshots.yml) |
| **Incremental fact** | merge on job_id, only new days load | [`fct_job_postings.sql`](analytics\models\marts\fct_job_postings.sql)
| **Macros** | a custom parser + an overridden built-in | [`analytics/macros/`](analytics/macros/) |
| **Tests** | generic, singular, and custom generic | [`analytics/tests/`](analytics/tests/)+ the properties YAML|
| **Orchestration** | scheduled Databricks Job, zero secrets | Databricks -> Jobs & Pipelines |


# The dbt pipeline
Raw scrapes flow through the medallion layers — raw → staging → intermediate → the star-schema marts — while snapshots capture history off staging. 

And the dbt features doing the work:
| dbt Feature | How I Used It |
| --- | --- | 
| Declared sources | `source('raw', 'job_postings')` |
| Seeds | the skill taxonomy: version-controlled reference data |
| SCD2 snapshots | `check` strategy on 13 content columns; `searched_at` dates the versions |
| Incremental | merge on `job_id`; `is_incremental()` + a `search_date` high-water filter |
| Environments | `dev` catalog from the local profile, `prod` catalog only from the scheduled job |


# Production
Databricks owns the runtime — storage, compute, and the schedule, one platform:

- **Dev and prod as catalogs**: laptop builds land in the `dev` catalog; only the scheduled job writes the same schemas into `prod`.
- **Scheduled Databricks Job** runs the whole pipeline nightly: load_raw (the ingest notebook), then `dbt deps` → `dbt debug` → `dbt build`, pulling the repo straight from GitHub.
- **Zero secrets**: the job generates a temporary-credentials profile against the attached warehouse and revokes it after the run — no tokens in the repo, no CI secrets
Any BI tool connects straight to the warehouse — SQL editor, Excel, Power BI, and Tableau all query the prod catalog directly.


# Snapshots
The marts keep each job's latest scrape — the snapshot table keeps every version, SCD2 over 13 watched columns:
- 504,591 version rows across 491,140 jobs — 10,187 jobs with real change history.
- 2,756 postings changed their salary between scrapes.


# Project layout
```bash
├── analytics/
│   ├── dbt_project.yml
│   ├── models/                       # staging → intermediate → marts (the star)
│   ├── snapshots/                    # SCD2: job_postings_snapshot
│   ├── seeds/                        # the skill taxonomy
│   ├── macros/                       # parse_salary + generate_schema_name
│   ├── tests/                        # singular + custom generic
│   └── analyses/                     # the questions
├── scripts/                          # load_raw.py (the job's ingest task) + snapshot backfill
└── img/                              # README assets
```