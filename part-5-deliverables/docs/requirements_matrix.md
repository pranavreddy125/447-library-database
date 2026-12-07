# Part 5 Requirements Matrix

Maps each Part 2 requirement ([PART_2_REQUIREMENTS.md](../../part-2-deliverables/PART_2_REQUIREMENTS.md)) to the SQL that implements it and the evidence that verifies it.

**Tested against:** [`main` at `53a1983`](https://github.com/pranavreddy125/447-library-database/commit/53a198347590eba1ba437c8f74deb629263c1203) (schema, operations, seed, and tests) using the public GitHub ZIP and fresh local PostgreSQL 17.11. Update this header and every status after the final merged run.

**Evidence keys**

- **V** — seed validation, 41 checks: `evidence/data_validation/validation_queries.sql`, results in [seed_validation.txt](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results/seed_validation.txt) (41/41 PASS)
- **T1–T8** — acceptance tests in [tests/test_acceptance.py](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/tests/test_acceptance.py) (Dani).
  - T1 client/catalog updates
  - T2 checkout, limits, and restrictions
  - T3 late fees
  - T4 reservations
  - T5 unknown IDs
  - T6 notices
  - T7 concurrency
  - T8 constraint boundaries
- **S1–S8** — Karim’s additional checks in [tests/constraint_checks.sql](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/tests/constraint_checks.sql), run by T8.
- **R** — Mo's search and report outputs: `sql/05_queries_reports.sql`, `evidence/report_outputs/` (pending)

[Corrected acceptance run](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results/acceptance_tests.txt) passed all eight tests.

## Functional requirements

| ID | Part 2 requirement | Implemented by | Verified by | Status |
|---|---|---|---|---|
| FR-1 | Clients and staff can search the catalog by title, author, or item type | Catalog search in `05_queries_reports.sql` over `library_item.title`, `author_creator`, `item_type` | R (search, including no-match case) | Pending Mo |
| FR-2 | Search results show title, item type, and availability | Same query; `availability_status` kept correct by `sync_item`, `promote_reservation`, `guard_item` (02a) | R; V "Incorrect item availability" = 0; T2, T4 | Pending Mo (availability: Pass) |
| FR-3 | Staff create and update client records (name, contact, membership, status) | `client` table (01); `guard_client`, `guard_membership` (02a) | T1 (update phone); S4 blank name rejected; S5 invalid status rejected | Pass |
| FR-4 | Inactive or restricted clients cannot check out | `guard_loan` eligibility check (02a) | T2 inactive borrower rejected; V 40/5/5 status counts | Pass |
| FR-5 | Staff add, update, and remove catalog items | `library_item` (01), `applicable_item_fields`, `guard_item` (02a) | T1 add/update/delete magazine; S6 invalid subtype fields rejected | Pass |
| FR-6 | Items on loan or with an active reservation cannot be removed | `loan_item_id_fkey` ON DELETE RESTRICT (01); `guard_item` DELETE branch (02a) | S1 on-loan delete rejected; S2 reserved delete rejected | Pass |
| FR-7 | Checkout records date/time, due date, and client | `checkout_item` (02b); `loan` table and `valid_due_date` (01) | T2 (availability → `on_loan`; due date before checkout rejected); T5 | Pass |
| FR-8 | Return records date/time and updates availability | `return_item`, `after_loan` (02b); `valid_return` (01); `promote_reservation` (02a) | T2 (return then re-checkout); T4 (return promotes hold); V invalid return dates = 0 | Pass |
| FR-9 | Borrowing limits by membership type | `guard_loan` count vs `membership_type.borrowing_limit`; `lock_writes` advisory lock (02a) | T2 limit rejection; T7 concurrent checkout; V borrowing-limit violations = 0 | Pass |
| FR-10 | No checkout at the limit, for a restricted client, or for a restricted item | `guard_loan` (02a) | T2 restricted item and inactive client rejected; V restricted-item violations = 0 | Pass |
| FR-11 | Identify overdue items; calculate fees by membership rate | `assess_late_fee`, `after_loan` (02b); `loan_active_due_date_idx` (01) | T3 (3 days × $0.50 = $1.50); V incorrect returned-loan fees = 0, on-time returns with fees = 0; R overdue report | Pass (report pending Mo) |
| FR-12 | Keep a record of each client's late fees | `late_fee` (01), `valid_fee_amounts`; `pay_late_fee` (02b) | T3 overpayment rejected, partial payment works; S7 negative payment rejected; V invalid fee payments = 0; R client activity | Pass (report pending Mo) |
| FR-13 | Reserve unavailable items; status updates when available | `reserve_item` (02b); `guard_reservation`, `promote_reservation` (02a); `after_reservation` (02b) | T4 queue order, pickup, fulfillment, next promoted; S3 reserving an available item rejected | Pass |
| FR-14 | Record client, item, date, and status for each reservation | `reservation` table, `valid_reservation_status`, open-reservation unique indexes (01) | V 10/4/3/3 status counts, reference checks | Pass |
| FR-15 | Identify loans due soon, overdue loans, and available reservations needing notice | `generate_notifications` (02b) | T6 upcoming and overdue notices | Pass |
| FR-16 | Create notification records for the three notice types | `notification` table, `one_notice_source`, composite FKs (01); `after_reservation`, `generate_notifications` (02b) | T4 pickup notice; T6 idempotent generation; V missing reservation notifications = 0 | Pass |

## Queries and reports

| ID | Report | Implemented by | Verified by | Status |
|---|---|---|---|---|
| RP-1 | Available items by genre and item type (genre for books and digital media) | `05_queries_reports.sql` | R | Pending Mo |
| RP-2 | Overdue items with client, due date, and calculated fee | `05_queries_reports.sql` | R (record as-of date) | Pending Mo |
| RP-3 | Client activity: borrowing history, unpaid fees, reservations | `05_queries_reports.sql` | R | Pending Mo |
| RP-4 | Most-borrowed items by membership type | `05_queries_reports.sql` | R (ties) | Pending Mo |
| RP-5 | Monthly loan count and most popular items | `05_queries_reports.sql` | R (month boundary) | Pending Mo |
| RP-6 | Pending reservations with days waiting | `05_queries_reports.sql` | R (record as-of date) | Pending Mo |
| RP-7 | Items with borrowing restrictions | `05_queries_reports.sql` | R; V restricted items = 6 | Pending Mo |

## Data constraints (Part 2 §3 "Constraints")

| ID | Constraint | Implemented by | Verified by | Status |
|---|---|---|---|---|
| DC-1 | Each client has exactly one membership type | `client.membership_type_id NOT NULL` + FK (01) | V invalid membership references = 0 | Pass |
| DC-2 | One active loan per item | `one_active_loan_per_item` partial unique index (01); `guard_loan` (02a) | T2 duplicate checkout rejected; V duplicate active loans = 0 | Pass |
| DC-3 | Limits and restrictions enforced at checkout | See FR-9 and FR-10 | See FR-9 and FR-10 | Pass |
| DC-4 | Loans, reservations, notifications, and fees reference existing records | Foreign keys with ON DELETE RESTRICT (01) | T5 unknown IDs rejected; V 5 reference checks = 0 | Pass |
| DC-5 | Due date and return not before checkout | `valid_due_date`, `valid_return` (01) | T2 invalid due date rejected; V date checks = 0 | Pass |
| DC-6 | Required attributes present; ISBN optional and not unique | NOT NULL + nonblank CHECKs, `applicable_item_fields`, ISBN format CHECK with no UNIQUE (01) | S4, S6; schema DDL | Pass |
| DC-7 | Fee totals and last-borrowed date are derived, not stored | Totals and last-borrowed date can be derived from fee and loan records | Schema DDL; R client activity and loan-history check | Schema verified; output checks pending Mo |

## Non-functional

| ID | Requirement (Part 5 brief) | Evidence | Status |
|---|---|---|---|
| NF-1 | Queries and reports produce correct results | V 41/41; T1–T8 8/8; R expected and actual results compared by Mo | Pending reports and final integrated run |
| NF-2 | Handles unexpected input without crashing | T2, T3, T5, S1–S8; recovery after rejection in T2, T3, T5, S8 | Pass |
| NF-3 | Performs well | Validation 0.042 s; full suite 3.611 s including a deliberate concurrency wait | Pending report timings |
| NF-4 | Simultaneous checkouts cannot exceed limits | `lock_writes` advisory lock; T7 | Pass |
