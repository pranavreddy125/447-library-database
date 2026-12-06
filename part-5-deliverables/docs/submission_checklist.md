# Part 5 Submission Checklist

Pranav submits on Canvas. Before submitting, verify that the report, DDL, seed, exports, and results match the tested SQL release.

## Tested versions

| Item | Value |
|---|---|
| Schema, operations, seed SQL | [`main` @ `53a1983`](https://github.com/pranavreddy125/447-library-database/commit/53a198347590eba1ba437c8f74deb629263c1203) |
| Acceptance tests | [`main` @ `53a1983`](https://github.com/pranavreddy125/447-library-database/commit/53a198347590eba1ba437c8f74deb629263c1203) (8/8 passed from GitHub ZIP) |
| Report draft branch | `part5-report-karim` (based on `main` @ `90a447d`) |
| PostgreSQL (local test builds) | 17.11 (public ZIP build) |
| PostgreSQL (Supabase) | `17.12.0.002` (verified December 6, 2026) |
| Seed load date for report printouts | 2026-12-05 (America/Chicago) |
| **Final merged commit tested** | ________ (fill in after the last rerun) |

## Canvas requirements

| Section (points) | Where | Status |
|---|---|---|
| Introduction: overview, scope, glossary (5) | Report §1 | Done |
| Choose Your Platform: choice, factors, limitations (5) | Report §2 | Done |
| Create Your Database: scripts organized, named, commented | Report §3; `sql/` | Done; Mo's 05/06 pending |
| Print Physical Schema DDL (10) | Report §4 (`01_schema.sql`), Appendix A (`02a`, `02b`) | Done |
| Data Population: realistic data, generation, validation | Report §5 | Done |
| Printing Table Contents (10) | Report §6 and Appendix B | Complete December 5 snapshot with full timestamps. Cross-check against final exports. |
| Functionality Testing: correctness, edge cases, performance | Report §7 | Corrected suite passed locally. Search, reports, timings, and final integrated run are pending. |
| GitHub repository updated | Report §9 | Pending merges |

## Before submitting

- [ ] Mo's `05_queries_reports.sql`, `06_print_tables.sql`, `evidence/report_outputs/`, and `evidence/table_outputs/` merged
- [ ] Corrected acceptance suite passes 8/8 on the final SQL commit and report timings are recorded
- [ ] `part5-report-karim` and all other Part 5 branches merged to `main`
- [ ] Final run on one fresh database at the final commit: 223 rows, 41/41 checks, 8/8 tests, search and seven reports match the expected outputs
- [ ] Report §4 and Appendix A DDL identical to the final `01`, `02a`, `02b` (update printed DDL after any SQL change)
- [ ] Report §5–§7 and Appendix B numbers updated from the final run; all **[PENDING]** markers and the draft notice removed
- [ ] Final tested commit recorded above
- [ ] PDF or Word report uploaded to Canvas; GitHub link included
