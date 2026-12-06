# Part 5 Submission Checklist

Pranav submits on Canvas. Before submitting, confirm that the report, DDL, seed, exports, and test results all come from the same tested commit.

## Tested versions

| Item | Value |
|---|---|
| Schema, operations, seed SQL | `main` @ `90a447d443b28161b1c9004eea462360478c92ae` ("Add sample data") |
| Acceptance tests | [`rep-build-and-tests` @ `3d0561d`](https://github.com/pranavreddy125/447-library-database/tree/3d0561d164aedc92391d41694064af097e544656/part-5-deliverables) (8/8 passing) |
| Report draft branch | `part5-report-karim` (based on `main` @ `90a447d`) |
| PostgreSQL (local test builds) | 17.11 (corrected suite) |
| PostgreSQL (Supabase) | ________ (Pranav to fill in) |
| Seed load date for report printouts | 2026-12-05 (America/Chicago) |
| **Final merged commit tested** | ________ (fill in after the last rerun) |

## Canvas requirements

| Section (points) | Where | Status |
|---|---|---|
| Introduction: overview, scope, glossary (5) | Report §1 | Done |
| Choose Your Platform: choice, factors, limitations (5) | Report §2 | Done; Supabase version blank |
| Create Your Database: scripts organized, named, commented | Report §3; `sql/` | Done; Mo's 05/06 pending |
| Print Physical Schema DDL (10) | Report §4 (`01_schema.sql`), Appendix A (`02a`, `02b`) | Done |
| Data Population: realistic data, generation, validation | Report §5 | Done |
| Printing Table Contents (10) | Report §6 and Appendix B | Interim counts verified. Replace with the final full-precision exports. |
| Functionality Testing: correctness, edge cases, performance | Report §7 | Corrected suite passed locally. Search, reports, timings, and final integrated run are pending. |
| GitHub repository updated | Report §9 | Pending merges |

## Before submitting

- [ ] Mo's `05_queries_reports.sql`, `06_print_tables.sql`, `evidence/report_outputs/`, and `evidence/table_outputs/` merged
- [ ] Corrected acceptance suite passes 8/8 on the final SQL commit and report timings are recorded
- [ ] `part5-report-karim` and all other Part 5 branches merged to `main`
- [ ] Final run on one fresh database at the final commit: 223 rows, 41/41 checks, 8/8 tests, search and seven reports match the expected outputs
- [ ] Report §4 and Appendix A DDL identical to the final `01`, `02a`, `02b` (update printed DDL after any SQL change)
- [ ] Report §5–§7 and Appendix B numbers updated from the final run; all **[PENDING]** markers and the draft notice removed
- [ ] Final commit hash and Supabase version filled in above
- [ ] PDF or Word report uploaded to Canvas; GitHub link included
