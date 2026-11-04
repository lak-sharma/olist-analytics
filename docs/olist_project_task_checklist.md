# Olist E-Commerce Analytics --- Project Task Checklist

**Project:** Olist E-Commerce Sales and Customer Performance Analytics\
**Checklist created:** 4 November 2026\
**Project root:** `olist-analytics/`\
**Purpose:** One ordered checklist of the remaining work, based on the
Beginner Training Handbook and the project tasks scheduled in Google
Calendar for 4--5 November 2026.

> **Status rule:** Mark an item complete only after running it in the
> local project and saving evidence. A task being scheduled does not
> mean it is completed. Do not invent analysis results.

## 1. Google Calendar --- scheduled project work

All times are India Standard Time (Asia/Kolkata).

### Wednesday, 4 November 2026 --- Day 5: SQL/Python analysis and findings

-   [ ] **11:00--12:15 --- Load analytical data into pandas and
    cross-check SQL**
    -   Read validated analytical tables into pandas.
    -   Compare row counts and selected KPIs with SQL using the same
        filters, grain, and missing-value rules.
    -   Fix differences before interpreting results.
    -   **Evidence:** `notebooks/03_exploratory_analysis.ipynb` and a
        SQL-versus-pandas cross-check table.
-   [ ] **12:30--13:15 --- Analyze revenue and order trends**
    -   Create monthly time-series tables/visuals for revenue, order
        volume, and average order value.
    -   State the date logic, units, and caveats.
    -   **Evidence:** saved queries/notebook visuals and short
        observations.
-   [ ] **14:15--15:30 --- Explore categories, states, and repeat
    behavior**
    -   Rank categories and customer states by revenue.
    -   Assess category concentration.
    -   Define repeat customer consistently using `customer_unique_id`
        and a documented eligible-order policy.
    -   **Evidence:** supporting tables and candidate findings.
-   [ ] **15:45--16:45 --- Examine late deliveries, reviews, and seller
    regions**
    -   Compare delivery lateness with review scores.
    -   Assess seller/region delivery performance with sample sizes and
        exclusions stated.
    -   Treat results as associations, not proof of causation;
        distinguish missing delivery dates from actual late deliveries.
    -   **Evidence:** tables/visuals and limitations.
-   [ ] **17:15--18:00 --- Select evidence-backed findings**
    -   Choose findings that are directly supported by validated
        SQL/notebook output.
    -   Record the query or notebook cell supporting each claim.
    -   Record caveats and limitations.
    -   **Evidence:** a shortlist ready for the executive summary.

### Thursday, 5 November 2026 --- Day 6: Power BI model, report, and validation

-   [ ] **11:00--12:15 --- Connect Power BI to validated analytical
    data**
    -   Connect to the PostgreSQL `analytics` schema or a validated
        export.
    -   Confirm data types, table grain, and relationships.
    -   If the connection blocks progress, document and use a validated
        extract as a fallback.
    -   **Evidence:** functioning Power BI model.
-   [ ] **12:30--13:15 --- Create a date table and explicit DAX
    measures**
    -   Create a proper date table and relate it to the relevant date
        field.
    -   Build explicit measures from approved KPI definitions.
    -   **Evidence:** measures with documented business definitions.
-   [ ] **14:15--15:30 --- Build the executive overview page**
    -   Include a small, purposeful set of KPI cards, a revenue/order
        trend, and one category or geography view.
    -   Avoid redundant visuals and repeated KPIs without a
        page-specific reason.
    -   **Evidence:** readable overview page.
-   [ ] **15:45--16:45 --- Add delivery/customer analysis and slicers**
    -   Build one distinct delivery/customer page if validated fields
        and time allow.
    -   Add useful slicers and navigation.
    -   If scope must be reduced, document what was deferred and why.
    -   **Evidence:** second analytical page or a documented scope
        decision.
-   [ ] **17:15--18:00 --- Reconcile Power BI against SQL**
    -   Compare core Power BI measures with SQL using identical filters.
    -   Check totals, unique order counts, relationships, and slicer
        behavior.
    -   Fix critical discrepancies before polishing.
    -   **Evidence:** validation table and issue log.

## 2. Project completion checklist --- follow this order

### A. Source, environment, and raw data

-   [ ] Confirm `SOURCE.md` records the dataset name, source URL, access
    date, downloaded version, license wording, attribution notes, and
    CSV inventory.
-   [ ] Confirm original CSVs remain unchanged in `data/raw/`.
-   [x] Raw-load row-count reconciliation CSV has been created
    previously: `docs/raw_load_validation.csv`.
-   [x] Previously reported CSV and raw-table counts matched for the
    nine expected tables; rerun/check the current report before final
    sign-off.
-   [ ] Complete `docs/raw_load_validation.md` with run date,
    Python/package versions, database name, each CSV/table row count,
    mismatches, warnings, and pass/fail decision.
-   [ ] Confirm `logs/raw_load.log` has no unresolved errors or
    unexplained mismatches.
-   [ ] Confirm `.env` is ignored by Git and contains no committed
    credentials; never publish `.env`, raw data, database dumps, or
    secrets.
-   [ ] Save a reproducible environment snapshot if appropriate:
    `requirements-lock.txt`.

### B. Profiling and documentation

-   [ ] Run the CSV profiling process and save results in
    `docs/profiling_report.md`.
-   [ ] Document each table's grain, row/column counts, candidate keys,
    missing/empty values, duplicates, date ranges, category values,
    relationships, limitations, and decisions.
-   [ ] Complete `docs/data_dictionary.md` for every column used in
    analysis, recording observed types and rules.
-   [ ] Investigate customer identifiers: compare `customer_id` with
    `customer_unique_id` and document the repeat-customer definition.
-   [ ] Keep an issue/decision log for data anomalies; do not silently
    delete or change unusual rows.

### C. Staging and data quality

-   [ ] Review actual raw column names and invalid values before
    casting.
-   [ ] Create and run `sql/03_create_staging.sql` to create typed
    staging tables while preserving raw tables.
-   [ ] Validate staging row counts against raw row counts and
    investigate cast failures.
-   [ ] Create and run `sql/04_quality_checks.sql`.
-   [ ] Test key uniqueness, null/empty identifiers, foreign-key
    coverage/orphan records, date validity, numeric ranges, review
    scores, and aggregate totals.
-   [ ] Create `docs/data_quality_report.md` with test name, purpose,
    SQL/query reference, observed result, expected rule, pass/fail,
    severity, resolution, and unresolved caveats.
-   [ ] Do not proceed with unexplained critical quality failures.

### D. KPI definitions and analytical model

-   [ ] Create `docs/kpi_definitions.md`.
-   [ ] Define revenue precisely (for example, item price versus
    freight/payment value), eligible order statuses, date policy,
    average order value, on-time delivery, late delivery, review
    metrics, and repeat-customer rate.
-   [ ] Create/run `sql/05_build_analytics.sql` for the curated
    analytical views/tables.
-   [ ] Ensure each analytical object has a documented grain and that
    joins do not multiply item/payment/review rows.
-   [ ] Verify order-level views have one row per `order_id` where
    intended.
-   [ ] Save a model diagram and document relationships and exclusions.

### E. SQL business analysis

-   [ ] Save descriptive, rerunnable SQL queries in `sql/` with clear
    filenames/comments.
-   [ ] Analyze monthly revenue and order trends.
-   [ ] Analyze average order value with its definition documented.
-   [ ] Rank product categories and customer states/geographies by
    revenue.
-   [ ] Analyze repeat-customer behavior using the documented identity
    and eligible-order rules.
-   [ ] Analyze delivery timeliness, delivery delays, and seller/region
    performance.
-   [ ] Compare delivery outcomes with review scores without claiming
    causation.
-   [ ] Cross-check totals before and after joins and record the result
    of each validation.
-   [ ] Save query outputs or result notes needed to support final
    findings.

### F. Python EDA

-   [ ] Complete `notebooks/03_exploratory_analysis.ipynb` with
    reproducible code and explanatory Markdown.
-   [ ] Read validated analytical objects, not unvalidated raw tables,
    for final analysis.
-   [ ] Include profile/missing-value summaries.
-   [ ] Include monthly trend visuals with clear axes and units.
-   [ ] Include category/state ranking visuals based on validated
    aggregates.
-   [ ] Include delivery-delay distribution and review-score comparisons
    with exclusions stated.
-   [ ] Reconcile selected Python results against SQL and investigate
    every material mismatch.
-   [ ] Add a short note for each finding: observation, evidence,
    limitation, and next question.

### G. Power BI dashboard

-   [ ] Save the report as `powerbi/Olist_Analytics.pbix`.
-   [ ] Connect only to validated analytical objects or a documented
    validated extract.
-   [ ] Verify the semantic model, data types, relationships, and table
    grain.
-   [ ] Create and mark the date table; ensure date relationships
    support date slicers.
-   [ ] Create explicit DAX measures using the approved KPI definitions.
-   [ ] Build an executive overview page with nonredundant KPI cards,
    revenue/order trend, and category or geography view.
-   [ ] Build a distinct delivery/customer page if feasible and
    supported by validated data.
-   [ ] Add slicers/navigation and test every relevant visual
    interaction.
-   [ ] Validate Top N filters and sorting where used.
-   [ ] Compare Power BI KPI totals to SQL under identical filters.
-   [ ] Check row counts, unique order IDs, totals before/after
    relationships, and unintended duplication.
-   [ ] Create a page-level dashboard QA checklist and record
    issues/resolutions.
-   [ ] Save dashboard notes/screenshots in `powerbi/` or `docs/` as
    appropriate.

### H. Findings and portfolio documentation

-   [ ] Create `docs/executive_summary.md` using actual, validated
    values only.
-   [ ] Include the business question, date period/scope, eligible-order
    policy, key findings with exact metrics, recommended actions,
    limitations, and validation evidence.
-   [ ] Link every material finding to a saved SQL query, notebook cell,
    or dashboard visual.
-   [ ] Complete `README.md` with objective, business questions, dataset
    source/license, tools/architecture, repository structure, setup
    steps, quality checks, KPI definitions, dashboard pages/screenshots,
    validated findings, limitations, reproducibility, and attribution.
-   [ ] Ensure project paths and setup instructions work from the
    project root.
-   [ ] Review all documentation for placeholders, unsupported claims,
    inconsistent metric definitions, and outdated status statements.

### I. Git and final sign-off

-   [ ] Review `git status` and `.gitignore`.
-   [ ] Ensure `.env`, raw data, processed data that should remain
    local, database dumps, secrets, and restricted artifacts are not
    committed.
-   [ ] Commit only reviewed source code and sanitized
    documentation/artifacts.
-   [ ] Review the dataset license and repository visibility before
    publishing to GitHub.
-   [ ] Publish the repository only after the quality checks and
    reproducibility instructions are complete.
-   [ ] Perform a clean final run of the documented workflow and record
    any manual steps.
-   [ ] Mark the project complete only when the final SQL, Python, and
    Power BI outputs reconcile and unresolved limitations are disclosed.

## 3. Suggested status tracker

  -------------------------------------------------------------------------------------------
  Workstream              Evidence / target file                      Status
  ----------------------- ------------------------------------------- -----------------------
  Raw load row-count CSV  `docs/raw_load_validation.csv`              Previously reported as
                                                                      created; recheck

  Raw-load narrative      `docs/raw_load_validation.md`               To verify/complete
  report                                                              

  Profiling               `docs/profiling_report.md`                  To verify

  Data dictionary         `docs/data_dictionary.md`                   To verify/complete

  Staging                 `sql/03_create_staging.sql`                 To verify

  Quality suite/report    `sql/04_quality_checks.sql`,                To verify/complete
                          `docs/data_quality_report.md`               

  KPI definitions         `docs/kpi_definitions.md`                   To verify/complete

  Analytical views/model  `sql/05_build_analytics.sql`, model diagram To verify

  SQL analysis            `sql/` saved queries and result notes       Day 5 focus

  Python EDA              `notebooks/03_exploratory_analysis.ipynb`   Day 5 focus

  Power BI report         `powerbi/Olist_Analytics.pbix`              Day 6 focus

  Executive summary       `docs/executive_summary.md`                 After validated
                                                                      findings

  README / portfolio      `README.md`, repository URL                 Final stage
  -------------------------------------------------------------------------------------------

## 4. Rules for declaring completion

1.  A scheduled task is not complete until its deliverable exists and
    has been checked.
2.  Keep raw data unchanged; perform transformations in
    staging/analytics.
3.  Use identical grain, filters, date logic, and missing-value rules
    when comparing SQL, pandas, and Power BI.
4.  Never claim a result without supporting output.
5.  Document unresolved issues and limitations rather than hiding them.
6.  Do not publish credentials, raw data, database dumps, or unreviewed
    licensed artifacts.
