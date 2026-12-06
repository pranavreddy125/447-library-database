# Library Management System

EECS 447 — Part 5: Physical Database, Data Population, and Testing

**Team:** Starting Five — Pranav Reddy, Gabriel Haro-Villa, Daniel Harris, Mo Osby, Karim Lakhani

**Repository:** https://github.com/pranavreddy125/447-library-database (Part 5 files are under `part-5-deliverables/`)

> **Draft status.** The database setup, seed, and acceptance tests match `main` at `53a1983`. Appendix B prints the complete December 5 seed snapshot. The catalog search, seven reports, and their final outputs and timings are pending. Confirm the table exports against the final tested database before submission. [Test evidence](https://github.com/pranavreddy125/447-library-database/tree/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results)

## 1. Introduction

### Project Overview

The Library Management System is a relational database for a small library. It organizes library items, clients, membership policies, loans, reservations, notifications, and late fees. Library staff use these records to maintain the catalog and client accounts, process checkouts and returns, enforce borrowing rules, and monitor overdue items. The system also supports catalog searches, client activity queries, and reports on circulation and popular materials.

Parts 1 and 2 established the project scope and requirements, Part 3 defined the entities and relationships, and Part 4 mapped them into seven relations. Part 5 implements that logical design as a physical database, populates it with realistic sample data, and verifies the required behavior. Part 6 demonstrates the completed system, its interface, and its queries and reports.

### Scope

The database covers books, digital media, magazines, clients, membership types, account status, checkouts, returns, due dates, borrowing limits, item restrictions, late fees and payments, reservations, and notification records. The seven tables are Membership Type, Client, Library Item, Loan, Late Fee, Reservation, and Notification. Sample data includes at least 20 books, 20 digital media items, 20 magazines, and 50 clients, with linked records sufficient to exercise the requirements.

Required outputs include catalog searches and reports for available items, overdue items and fees, client activity, borrowing by membership type, monthly borrowing, pending reservations, and restricted items. Part 5 also includes SQL scripts, full table printouts, test evidence, and the implementation report. Part 6 uses the working database to run prepared and TA-requested queries through a demonstration interface. The project excludes a production website, external library integrations, and real email or text-message delivery; notification records remain in scope.

### Glossary

- **Library Item** — One book, digital media item, or magazine managed by the library.
- **Client** — A registered library user with a membership type and account status.
- **Loan** — A checkout record linking a client and an item, with checkout, due, and return information.
- **Reservation** — A request for an unavailable item, tracked through its permitted statuses.
- **Primary Key** — A value that uniquely identifies a row.
- **Foreign Key** — A reference to an existing row in a related table.
- **Constraint** — A database rule that rejects invalid data, such as a negative fee.
- **DDL** — SQL statements that define tables and other database structures.
- **Transaction** — Related database changes that succeed or fail together, such as recording a checkout and updating availability.
- **Trigger** — Database code that runs automatically in response to a specified data change.
- **Index** — A database structure used to support efficient lookups or enforce a uniqueness rule.
- **Seed Data** — Repeatable sample records used for testing and demonstration.

## 2. Choose Your Platform

The team has selected PostgreSQL hosted through Supabase. PostgreSQL is the relational database engine, while Supabase provides managed hosting and browser-based Table Editor and SQL Editor tools. This choice carries forward the platform identified in the earlier submissions and Pranav’s prior experience with Supabase. It also fits Part 4’s integer keys, numeric fee fields, date and timestamp fields, and relational constraints.

PostgreSQL supports primary and foreign keys, check constraints, indexes, transactions, functions, and triggers. These features suit the library’s requirements: preserving valid references, preventing conflicting active loans, enforcing borrowing restrictions, coordinating checkouts and returns, and maintaining consistent fee, reservation, and notification records. Saved SQL scripts provide a reproducible definition of the database and its operations.

Supabase gives the team a shared hosted database that members can inspect and query through a browser. This reduces the need for each teammate to administer a server and supports collaboration and later demonstration. Database work and testing can also use a PostgreSQL client connected to the hosted instance. The Supabase SQL Editor is the planned Part 6 demo interface.

SQLite with a desktop browser was considered for its simple local setup, but a shared hosted PostgreSQL database better fits the team’s collaboration and remote-verification needs. MariaDB on EECS Cycle is another permitted option, but changing engines would require adapting PostgreSQL-specific types and SQL in the existing design. Keeping PostgreSQL avoids that conversion work.

The main limitations are reliance on network access and Supabase’s service and resource limits, which must be checked for the actual project. Shared database changes also need coordination so one member’s test or reset does not disrupt another’s work. The team will retain schema, population, operation, query, and test scripts in GitHub so the database can be rebuilt and the demonstration repeated.

The shared 447 DB project showed Supabase PostgreSQL build `17.12.0.002` on December 6, 2026. The local GitHub ZIP build passed on PostgreSQL 17.11 with networking disabled. Graders can rebuild and test using local PostgreSQL, `psql`, and Python. [Local testing guide](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/docs/reproducible_testing.md)

Platform references include [PostgreSQL constraints](https://www.postgresql.org/docs/17/ddl-constraints.html), [Supabase database and editors](https://supabase.com/docs/guides/database/overview), [team access](https://supabase.com/docs/guides/platform/access-control), and [PostgreSQL connections](https://supabase.com/docs/guides/database/connecting-to-postgres).

## 3. Create Your Database

### Build order and script organization

The schema, operations, and seed scripts are documented and transactional. Begin with an empty PostgreSQL database and follow the order below.

| Order | File (under `part-5-deliverables/`) | Purpose | Owner |
|---|---|---|---|
| 1 | `sql/01_schema.sql` | Creates the `library` schema and the seven tables with primary keys, foreign keys, CHECK constraints, indexes, and RLS. | Pranav |
| 2 | `sql/02a_library_checks.sql` | Defines the write lock, the availability and reservation-queue helpers, and the "guard" trigger functions that validate rows before they change. | Pranav |
| 3 | `sql/02b_library_operations.sql` | Defines the staff operations (checkout, return, reserve, cancel, assess fee, pay fee, generate notifications), the after-change triggers, and attaches every trigger. | Pranav |
| 4 | `sql/04_seed.sql` | Loads the 223-row sample dataset (generated by `scripts/generate_seed.py`). | Gabe |
| 5 | `evidence/data_validation/validation_queries.sql` | Runs 41 consolidated data checks (generated by `scripts/validate_seed.py`). | Gabe |
| 6 | `sql/05_queries_reports.sql` | Catalog search and the seven reports. **[PENDING — Mo]** | Mo |
| 7 | `sql/06_print_tables.sql` | Prints every table for the report. **[PENDING — Mo]** | Mo |
| — | `scripts/build_database.py`, `scripts/run_checks.py`, `tests/test_acceptance.py` | Builds a disposable test database, runs the seed checks, and runs the acceptance tests (see `docs/reproducible_testing.md`). | Dani |
| — | `tests/constraint_checks.sql` | Karim’s eight rule and invalid-input checks, run by the acceptance suite. | Karim / Dani |

Supabase setup steps are in `part-5-deliverables/README.md`. Local reproducible builds use `python3 part-5-deliverables/scripts/build_database.py --database part5_test_<name>`.

### How the physical schema implements the logical design

The seven relations, attributes, keys, and foreign keys from Part 4 map one-to-one onto the seven tables. Highlights of the physical design:

- **Keys.** Every primary key is a positive identity column. `late_fee.loan_id` is `UNIQUE`, so a loan has at most one fee record.
- **Domains.** Status fields are limited by CHECK constraints (`account_status` ∈ active/inactive/restricted; `availability_status` ∈ available/on_loan/reserved; `reservation_status` ∈ pending/available/fulfilled/cancelled; `notification_type` ∈ upcoming_due/overdue/reservation_available). Required text must contain at least one non-space character.
- **Item subtypes.** One `library_item` table holds all three item types. The `applicable_item_fields` constraint requires author, publication year, and genre for books and digital media, and issue number and publication date for magazines, and forbids the fields that do not apply.
- **Circulation rules as indexes.** `one_active_loan_per_item` (item_id where not returned), `one_open_reservation_per_client_item`, and `one_available_reservation_per_item` are partial unique indexes.
- **Dates.** `valid_due_date` keeps the due date on or after the checkout date (America/Chicago calendar). `valid_return` keeps the return timestamp on or after checkout.
- **Notifications.** Composite foreign keys `(loan_id, client_id)` and `(reservation_id, client_id)` ensure the notice goes to the client on the loan or reservation. `one_notice_source` requires exactly one source that matches the notice type.
- **Deletes.** All foreign keys use `ON DELETE RESTRICT`, so referenced records cannot be removed.
- **Performance.** Indexes support common joins, active-loan lookups by due date, and reservation ordering by item, date, and ID.
- **Business rules beyond declarative constraints.** These are in triggers: borrowing limits and eligibility (`guard_loan`), item and client update rules (`guard_item`, `guard_client`, `guard_membership`), reservation state transitions and queue order (`guard_reservation`), and automatic updates after a loan or reservation changes (`after_loan`, `after_reservation`).

## 4. Print Your Physical Schema

The full text of `sql/01_schema.sql` appears below. It is the DDL used to create the physical schema in the build tested at `53a1983`. **Appendix A** prints the function and trigger definitions from `02a_library_checks.sql` and `02b_library_operations.sql` in full.

```sql
-- Run before 02a_library_checks.sql
BEGIN;
CREATE SCHEMA library;
REVOKE ALL ON SCHEMA library FROM PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA library REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;


-- 1. Membership type
CREATE TABLE library.membership_type (
    membership_type_id INTEGER GENERATED BY DEFAULT AS IDENTITY CHECK (membership_type_id > 0),
    -- [^[:space:]] requires at least one character that is not whitespace.
    name VARCHAR(50) NOT NULL CHECK (name ~ '[^[:space:]]'),
    borrowing_limit INTEGER NOT NULL CHECK (borrowing_limit >= 0),
    daily_late_fee_rate NUMERIC(6,2) NOT NULL
        CHECK (daily_late_fee_rate BETWEEN 0 AND 9999.99),
    PRIMARY KEY (membership_type_id)
);
ALTER TABLE library.membership_type ENABLE ROW LEVEL SECURITY;


-- 2. Client
CREATE TABLE library.client (
    client_id INTEGER GENERATED BY DEFAULT AS IDENTITY CHECK (client_id > 0),
    first_name VARCHAR(100) NOT NULL CHECK (first_name ~ '[^[:space:]]'),
    last_name VARCHAR(100) NOT NULL CHECK (last_name ~ '[^[:space:]]'),
    phone_number VARCHAR(32) NOT NULL CHECK (phone_number ~ '[^[:space:]]'),
    membership_type_id INTEGER NOT NULL,
    account_status VARCHAR(10) NOT NULL DEFAULT 'active',
    PRIMARY KEY (client_id),
    FOREIGN KEY (membership_type_id) REFERENCES library.membership_type (membership_type_id)
        ON DELETE RESTRICT,
    CHECK (account_status IN ('active', 'inactive', 'restricted'))
);

CREATE INDEX client_membership_type_id_idx ON library.client (membership_type_id);
ALTER TABLE library.client ENABLE ROW LEVEL SECURITY;


-- 3. Library item
CREATE TABLE library.library_item (
    item_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY CHECK (item_id > 0),
    title VARCHAR(255) NOT NULL CHECK (title ~ '[^[:space:]]'),
    item_type VARCHAR(13) NOT NULL CHECK (item_type IN ('book', 'digital_media', 'magazine')),
    availability_status VARCHAR(12) NOT NULL DEFAULT 'available'
        CHECK (availability_status IN ('available', 'on_loan', 'reserved')),
    borrowing_restricted BOOLEAN NOT NULL DEFAULT FALSE,
    author_creator VARCHAR(255),
    isbn VARCHAR(13) CHECK (isbn ~ '^([0-9]{9}[0-9X]|[0-9]{13})$'),
    publication_year SMALLINT,
    genre VARCHAR(100),
    issue_number VARCHAR(50),
    publication_date DATE,
    CONSTRAINT applicable_item_fields CHECK (
        (item_type IN ('book', 'digital_media')
         AND author_creator IS NOT NULL AND author_creator ~ '[^[:space:]]'
         AND publication_year IS NOT NULL AND publication_year BETWEEN 1 AND 9999
         AND genre IS NOT NULL AND genre ~ '[^[:space:]]' AND issue_number IS NULL AND publication_date IS NULL)
        OR
        (item_type = 'magazine' AND author_creator IS NULL AND isbn IS NULL
         AND publication_year IS NULL AND genre IS NULL
         AND issue_number IS NOT NULL AND issue_number ~ '[^[:space:]]' AND publication_date IS NOT NULL)
    )
);
ALTER TABLE library.library_item ENABLE ROW LEVEL SECURITY;


-- 4. Loan
CREATE TABLE library.loan (
    loan_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY CHECK (loan_id > 0),
    item_id INTEGER NOT NULL REFERENCES library.library_item ON DELETE RESTRICT,
    client_id INTEGER NOT NULL REFERENCES library.client ON DELETE RESTRICT,
    checkout_timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date DATE NOT NULL,
    return_timestamp TIMESTAMP WITH TIME ZONE,
    UNIQUE (loan_id, client_id),
    CONSTRAINT valid_due_date CHECK (
        due_date >= CAST(checkout_timestamp AT TIME ZONE 'America/Chicago' AS DATE)
    ),
    CONSTRAINT valid_return CHECK (return_timestamp >= checkout_timestamp)
);

-- Only open loans count.
CREATE UNIQUE INDEX one_active_loan_per_item ON library.loan (item_id)
    WHERE return_timestamp IS NULL;
CREATE INDEX loan_client_id_idx ON library.loan (client_id);
CREATE INDEX loan_active_due_date_idx ON library.loan (due_date) WHERE return_timestamp IS NULL;
ALTER TABLE library.loan ENABLE ROW LEVEL SECURITY;


-- 5. Late fee
CREATE TABLE library.late_fee (
    fee_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY CHECK (fee_id > 0),
    loan_id INTEGER NOT NULL REFERENCES library.loan ON DELETE RESTRICT,
    amount_owed NUMERIC(10,2) NOT NULL,
    amount_paid NUMERIC(10,2) NOT NULL DEFAULT 0,
    UNIQUE (loan_id),
    CONSTRAINT valid_fee_amounts CHECK (
        amount_owed >= 0 AND amount_owed < 100000000
        AND amount_paid BETWEEN 0 AND amount_owed
    )
);
ALTER TABLE library.late_fee ENABLE ROW LEVEL SECURITY;


-- 6. Reservation
CREATE TABLE library.reservation (
    reservation_id INTEGER GENERATED BY DEFAULT AS IDENTITY CHECK (reservation_id > 0),
    client_id INTEGER NOT NULL REFERENCES library.client ON DELETE RESTRICT,
    item_id INTEGER NOT NULL REFERENCES library.library_item ON DELETE RESTRICT,
    reservation_date DATE NOT NULL DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE),
    reservation_status VARCHAR(10) NOT NULL DEFAULT 'pending',
    PRIMARY KEY (reservation_id),
    UNIQUE (reservation_id, client_id)
);

ALTER TABLE library.reservation ADD CONSTRAINT valid_reservation_status
    CHECK (reservation_status IN ('pending', 'available', 'fulfilled', 'cancelled'));

CREATE UNIQUE INDEX one_open_reservation_per_client_item ON library.reservation (client_id, item_id)
    WHERE reservation_status IN ('pending', 'available');
CREATE UNIQUE INDEX one_available_reservation_per_item ON library.reservation (item_id)
    WHERE reservation_status = 'available';
CREATE INDEX reservation_queue_idx ON library.reservation (item_id, reservation_date, reservation_id)
    WHERE reservation_status IN ('pending', 'available');
CREATE INDEX reservation_client_id_idx ON library.reservation (client_id);
ALTER TABLE library.reservation ENABLE ROW LEVEL SECURITY;


-- 7. Notification
CREATE TABLE library.notification (
    notification_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY CHECK (notification_id > 0),
    client_id INTEGER NOT NULL REFERENCES library.client ON DELETE RESTRICT,
    loan_id INTEGER,
    reservation_id INTEGER,
    notification_type VARCHAR(21) NOT NULL,
    message TEXT NOT NULL CHECK (message ~ '[^[:space:]]'),
    creation_timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id, client_id) REFERENCES library.loan (loan_id, client_id) ON DELETE RESTRICT,
    FOREIGN KEY (reservation_id, client_id)
        REFERENCES library.reservation (reservation_id, client_id) ON DELETE RESTRICT,
    CONSTRAINT one_notice_source CHECK (
        (notification_type IN ('upcoming_due', 'overdue') AND loan_id IS NOT NULL AND reservation_id IS NULL)
        OR (notification_type = 'reservation_available' AND reservation_id IS NOT NULL AND loan_id IS NULL)
    )
);

CREATE INDEX notification_client_id_idx ON library.notification (client_id);
CREATE UNIQUE INDEX one_loan_notice_per_type_day ON library.notification
    (loan_id, notification_type, CAST(creation_timestamp AT TIME ZONE 'America/Chicago' AS DATE))
    WHERE loan_id IS NOT NULL;
CREATE INDEX notification_reservation_id_idx ON library.notification (reservation_id)
    WHERE reservation_id IS NOT NULL;
ALTER TABLE library.notification ENABLE ROW LEVEL SECURITY;

COMMIT;
```

## 5. Data Population

### How the data was generated

Gabe wrote `scripts/generate_seed.py`, which generates `sql/04_seed.sql`. Its key properties:

- **Reproducible.** It uses a fixed random seed (42). Regenerating the file gave an identical SHA-256 hash.
- **Realistic values.** Item titles, authors, and genres are well-known real works; magazines have issue numbers and dates; clients get first and last names from common-name lists, sequential 785-area phone numbers, and a randomly assigned membership type.
- **Uses the database's own operations.** Loans, returns, reservations, cancellations, fee assessments, payments, and notices go through the stored operations (`checkout_item`, `return_item`, `reserve_item`, `cancel_reservation`, `assess_late_fee`, `pay_late_fee`, `generate_notifications`). Every business-rule trigger therefore checked the sample data as it loaded.
- **Database-generated IDs.** IDs come from the identity columns. Temporary mapping tables link generated IDs across tables.
- **Safe to run.** The whole seed is one transaction that refuses to load into a non-empty database. It was first tested with a rollback in Supabase, then loaded for real.
- **Date-relative.** Checkout and due dates are relative to the load date (America/Chicago), so overdue and "due soon" loans stay current. The printouts in this report come from a load on **2026-12-05**.

No public dataset was needed at this size; the generator covers every scenario the reports and tests need.

### Data composition

| Table | Rows | Scenarios covered |
|---|---:|---|
| membership_type | 3 | Standard (limit 5, $0.25/day), Premium (10, $0.10/day), Student (3, $0.15/day) |
| client | 50 | 40 active, 5 inactive, 5 restricted |
| library_item | 60 | 20 books, 20 digital media, 20 magazines; 6 borrowing-restricted (2 per type) |
| loan | 43 | 17 returned on time, 10 returned late, 6 currently out, 5 due soon, 5 overdue |
| late_fee | 15 | 5 fully paid, 5 partially paid, 5 unpaid |
| reservation | 20 | 10 pending, 4 available for pickup, 3 fulfilled, 3 cancelled |
| notification | 32 | 10 upcoming-due, 15 overdue, 7 reservation-available |
| **Total** | **223** | |

The required minimums are met: 20 books, 20 digital media items, 20 magazines, and 50 clients.

### Validation

`scripts/validate_seed.py` generates `evidence/data_validation/validation_queries.sql`. Its consolidated query reports the expected value, actual value, and PASS/FAIL for **41 checks**:

| Category | Checks |
|---|---:|
| Record counts | 9 |
| Database integrity (duplicate active loans, restricted-item loans, limit violations, invalid payments) | 4 |
| Data scenarios (statuses, loan states, fee states, notice types) | 16 |
| References (loans, reservations, fees, notifications, memberships) | 5 |
| Dates (due and return not before checkout) | 2 |
| Late-fee calculations | 2 |
| Linked states (availability, pickup notices, fulfilled reservations) | 3 |
| **Total** | **41** |

**Result: 41 passed, 0 failed, 223 rows.** The local source-archive build passed validation before and after the acceptance suite. [Seed validation evidence](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results/seed_validation.txt)

During development, the validation caught a generator indentation bug that produced only 5 clients instead of 50. The fix went into the generator, not into hand-edited rows.

## 6. Printing Table Contents

Every table was printed in full using the PostgreSQL equivalents of the commands in the assignment: `\dt library.*` for `show tables`, `SELECT 'table: <name>' AS " "` for the name, `\d library.<name>` for `describe`, and `SELECT * FROM library.<name> ORDER BY <primary key>` for the data.

| Table | Rows printed | Expected |
|---|---:|---:|
| membership_type | 3 | 3 |
| client | 50 | 50 |
| library_item | 60 | 60 |
| loan | 43 | 43 |
| late_fee | 15 | 15 |
| reservation | 20 | 20 |
| notification | 32 | 32 |
| **Total** | **223** | **223** |

**Appendix B** prints all 223 rows from the December 5 local seed snapshot, including the full timestamp values. Compare these printouts with Mo’s final exports against the integrated build.

## 7. Functionality Testing

### 7.1 Operations under test

Staff and system actions are stored functions in the `library` schema:

| Operation | What it does |
|---|---|
| `checkout_item(client, item, [timestamp], [due_date])` | Creates a loan (default 14 days). Triggers check eligibility, limits, holds, and availability, then mark the item `on_loan` and fulfill the client's pickup reservation. |
| `return_item(loan, [timestamp])` | Records the return, finalizes any late fee at the membership rate, promotes the next pending reservation, and updates availability. Returns the fee owed. |
| `reserve_item(client, item, [date])` | Creates a pending reservation for an item that is on loan or awaiting pickup. |
| `cancel_reservation(reservation)` | Cancels a pending or available reservation and promotes the next one. |
| `assess_late_fee(loan, [as_of])` | Calculates overdue days × daily rate and creates or updates the fee record. |
| `pay_late_fee(fee, amount)` | Records a payment; rejects non-positive, sub-cent, and over-balance payments. |
| `generate_notifications([as_of])` | Creates upcoming-due (due within 3 days), overdue, and pickup notices; skips duplicates for the same day. |

Direct `INSERT`/`UPDATE`/`DELETE` statements on the tables go through the same guard triggers, so the rules hold no matter how a change is made.

### 7.2 Catalog search and reports

**[PENDING — Mo.]** `sql/05_queries_reports.sql` will contain the labeled catalog search (by title, author, and item type; returns title, type, and availability) and the seven reports below, each with its parameters, expected results, actual output, the seed load date, and the as-of date. Insert each query and its example output here when it is final:

1. Available items by item type and genre (genre applies to books and digital media)
2. Overdue items and fees, with the responsible client, due date, and fee
3. Client activity: borrowing history, unpaid fees, and reservations
4. Most-borrowed items by current membership type
5. Monthly loan count and most popular items for a selected month
6. Pending reservations with days waiting
7. Items with borrowing restrictions

Edge cases to show: a search with no matches, ties in the most-borrowed and monthly reports, and a month boundary.

### 7.3 Acceptance tests

Dani’s suite (`tests/test_acceptance.py` on `main`) runs eight end-to-end tests against a freshly built database. It first reruns the 41 seed checks as a gate. Each test rolls back its changes except the concurrency test, which removes its own fixture.

| # | Test | What it checks |
|---|---|---|
| T1 | Client and catalog updates, create, delete | Update a client's phone; update an item title; add, update, and remove a magazine |
| T2 | Checkout, availability, limits, restrictions, recovery | Item becomes `on_loan`; borrowing-limit rejection; duplicate checkout rejection; inactive borrower rejection; restricted item rejection; due date before checkout rejected; a valid checkout still succeeds afterward |
| T3 | Late fee assessment, payment, overpayment | 3 days late at $0.50/day = $1.50; overpayment rejected; a valid partial payment still succeeds |
| T4 | Reservation order, pickup, fulfillment | Earliest reservation promoted first; item becomes `reserved`; pickup notice created; wrong-client pickup rejected; pickup checkout fulfills the reservation; next reservation promoted |
| T5 | Unknown IDs, then recovery | Unknown client, item, and loan rejected; a valid checkout still succeeds |
| T6 | Upcoming and overdue notices | Upcoming-due and overdue notices created; running generation twice adds no duplicates |
| T7 | Concurrent checkouts | The second session waits on the first and is rejected when the first uses the client’s last borrowing slot. |
| T8 | Constraint boundaries | Runs checks S1–S8 against the seed and verifies that 223 rows remain. |

**Results:** The corrected suite passed all eight tests on local PostgreSQL 17.11. The original borrowing-limit fixture and `psql` assertions were corrected in the test code. The schema and operations were verified without changes. [Acceptance evidence](https://github.com/pranavreddy125/447-library-database/blob/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results/acceptance_tests.txt)

### 7.4 Error handling and edge cases

The database rejects invalid input with a clear error and leaves existing data unchanged. Valid work succeeds afterward, as T2, T3, T5, and S8 show. The acceptance tests cover unknown IDs, duplicate checkout, an invalid due date, ineligible borrowers, restricted items, overpayment, wrong-client pickup, and repeated notice generation. T8 runs Karim’s eight additional checks from `tests/constraint_checks.sql` in a rolled-back transaction.

| # | Check | Result |
|---|---|---|
| S1 | Removing an item that is on loan | Rejected (foreign key `loan_item_id_fkey`) — PASS |
| S2 | Removing an item with an open reservation | Rejected ("Cannot remove an item with an open reservation") — PASS |
| S3 | Reserving an item that is available | Rejected ("Reserve an item on loan or awaiting pickup") — PASS |
| S4 | Client with a blank first name | Rejected by CHECK — PASS |
| S5 | Account status outside the allowed values | Rejected by CHECK — PASS |
| S6 | Magazine row with an author | Rejected by `applicable_item_fields` — PASS |
| S7 | Negative fee payment | Rejected — PASS |
| S8 | Valid catalog update after the rejections | Succeeded — PASS |

The actual GitHub ZIP at `53a1983` rebuilt successfully on local PostgreSQL 17.11 with networking disabled. All eight acceptance tests passed. The 41 seed checks passed before and after testing, and all 223 rows matched their original values across the seven tables.

### 7.5 Performance

These interim measurements use the 223-row seed on local PostgreSQL 17.11.

| Operation | Time |
|---|---:|
| 41-check validation SQL | 0.042 s |
| Eight acceptance tests, including the concurrency test’s deliberate wait | 3.611 s |
| Search and seven reports | **[PENDING — Mo/Dani: record each report's timing]** |

The validation and test-suite times describe the recorded run. Report execution
times will be added after the final SQL is available.


### 7.6 Open items before submission

1. Mo: `05_queries_reports.sql`, `06_print_tables.sql`, and their outputs (Sections 7.2 and 6, Appendix B).
2. Dani reruns the acceptance suite on the integrated commit and records report timings (Sections 7.3 and 7.5).
3. Pranav merges the reviewed release files and verifies the final GitHub package before submitting on Canvas.
4. Karim: update this report and `docs/requirements_matrix.md` with the final results and commit, then remove the draft notice.

## 8. Requirements Coverage

`docs/requirements_matrix.md` maps every Part 2 requirement to the SQL that implements it and the test that verifies it. Summary:

| Part 2 area | Implemented by | Verified by | Status |
|---|---|---|---|
| Catalog search (title, author, type; shows availability) | `05_queries_reports.sql` (Mo); availability kept in sync by `sync_item` and `guard_item` | Mo's report outputs; check "Incorrect item availability" | Pending Mo |
| Client and membership management | `client`, `membership_type`, `guard_client`, `guard_membership` | T1, T2, S4, S5 | Pass |
| Item management and removal protection | `library_item`, `applicable_item_fields`, `guard_item`, foreign keys | T1, S1, S2, S6 | Pass |
| Checkouts and returns | `checkout_item`, `return_item`, `after_loan`, `valid_due_date`, `valid_return` | T2, T4, T5; date checks | Pass |
| Borrowing limits and restrictions | `guard_loan`, `lock_writes` | T2 and T7, seed integrity checks | Pass |
| Late fees | `assess_late_fee`, `after_loan`, `pay_late_fee`, `late_fee` CHECKs | T3, S7; fee checks | Pass |
| Reservations | `reserve_item`, `cancel_reservation`, `guard_reservation`, `promote_reservation` | T4, S3; reservation checks | Pass |
| Notifications | `generate_notifications`, `after_reservation`, `one_notice_source` | T4, T6; notification checks | Pass |
| Seven reports | `05_queries_reports.sql` (Mo) | Mo's outputs, Dani's comparison | Pending Mo |
| Data constraints (integrity, dates, required fields) | Keys, foreign keys, CHECKs, partial unique indexes | T5, S4–S6; 41 seed checks | Pass |

## 9. GitHub Repository Management

The Part 5 files are under `part-5-deliverables/`. The schema, seed, and acceptance suite are on `main`. This report remains on the draft branch while the team finishes the reports and final outputs.

- `part5-schema-and-operations` — Pranav's schema and operations
- `part5-sample-data` — Gabe's seed and validation
- `rep-build-and-tests` — Dani's build scripts and tests
- Mo's query and print scripts — **[PENDING]**
- `part5-report-karim` — this draft, `docs/requirements_matrix.md`, and `docs/submission_checklist.md`

`docs/submission_checklist.md` records the tested commit for the final submission.

## Appendix A. Trigger and Function DDL

### A.1 `sql/02a_library_checks.sql`

```sql
-- checks borrowing limits, item availability, and reservation rules
-- run after 01_schema.sql
BEGIN;

-- Keep simultaneous writes from using the same borrowing slot.
CREATE OR REPLACE FUNCTION library.lock_writes() RETURNS VOID
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF current_setting('transaction_isolation') NOT IN ('read committed', 'read uncommitted') THEN
        RAISE EXCEPTION 'Use READ COMMITTED for library writes' USING ERRCODE = '0A000';
    END IF;
    PERFORM pg_advisory_xact_lock(447, 5);
END;
$$;

-- Lock writes before checking borrowing limits.
CREATE OR REPLACE FUNCTION library.serialize_write() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    RETURN NULL;
END;
$$;

-- Item availability and the hold queue
CREATE OR REPLACE FUNCTION library.expected_availability(p_item_id INTEGER) RETURNS TEXT
LANGUAGE sql STABLE SET search_path = pg_catalog, library AS $$
    SELECT CASE
        WHEN EXISTS (SELECT 1 FROM library.loan WHERE item_id = p_item_id AND return_timestamp IS NULL)
            THEN 'on_loan'
        WHEN EXISTS (SELECT 1 FROM library.reservation WHERE item_id = p_item_id AND reservation_status = 'available')
            THEN 'reserved'
        ELSE 'available' END;
$$;

CREATE OR REPLACE FUNCTION library.sync_item(p_item_id INTEGER) RETURNS VOID
LANGUAGE sql SET search_path = pg_catalog, library AS $$
    UPDATE library.library_item SET availability_status = library.expected_availability(p_item_id)
    WHERE item_id = p_item_id AND availability_status <> library.expected_availability(p_item_id);
$$;

CREATE OR REPLACE FUNCTION library.promote_reservation(p_item_id INTEGER) RETURNS VOID
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF library.expected_availability(p_item_id) = 'available' THEN
        -- Earlier requests go first. The ID breaks same-day ties.
        UPDATE library.reservation SET reservation_status = 'available'
        WHERE reservation_id = (
            SELECT reservation_id FROM library.reservation
            WHERE item_id = p_item_id AND reservation_status = 'pending'
            ORDER BY reservation_date, reservation_id
            FETCH FIRST 1 ROW ONLY
        );
    END IF;
    PERFORM library.sync_item(p_item_id);
END;
$$;

-- Checks that run before a row changes
CREATE OR REPLACE FUNCTION library.guard_membership() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF NEW.membership_type_id <> OLD.membership_type_id THEN
        RAISE EXCEPTION 'Membership identifiers cannot be changed' USING ERRCODE = '23514';
    END IF;
    IF NEW.daily_late_fee_rate <> OLD.daily_late_fee_rate AND EXISTS (
        SELECT 1 FROM library.client c JOIN library.loan l USING (client_id)
        WHERE c.membership_type_id = OLD.membership_type_id AND l.return_timestamp IS NULL
    ) THEN
        RAISE EXCEPTION 'Return active loans before changing their fee rate' USING ERRCODE = '23514';
    END IF;
    IF EXISTS (
        SELECT 1 FROM library.client c JOIN library.loan l USING (client_id)
        WHERE c.membership_type_id = OLD.membership_type_id AND l.return_timestamp IS NULL
        GROUP BY c.client_id HAVING count(*) > NEW.borrowing_limit
    ) THEN
        RAISE EXCEPTION 'Borrowing limit is below an existing active loan count' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_client() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF NEW.client_id <> OLD.client_id THEN
        RAISE EXCEPTION 'Client identifiers cannot be changed' USING ERRCODE = '23514';
    END IF;
    IF NEW.membership_type_id <> OLD.membership_type_id AND EXISTS (
        SELECT 1 FROM library.loan WHERE client_id = OLD.client_id AND return_timestamp IS NULL
    ) THEN
        RAISE EXCEPTION 'Return active loans before changing membership' USING ERRCODE = '23514';
    END IF;
    IF NEW.account_status <> 'active' AND EXISTS (
        SELECT 1 FROM library.reservation
        WHERE client_id = OLD.client_id AND reservation_status IN ('pending', 'available')
    ) THEN
        RAISE EXCEPTION 'Cancel open reservations before restricting an account' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_item() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF EXISTS (SELECT 1 FROM library.reservation WHERE item_id = OLD.item_id
                   AND reservation_status IN ('pending', 'available')) THEN
            RAISE EXCEPTION 'Cannot remove an item with an open reservation' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;
    IF TG_OP = 'UPDATE' AND NEW.item_id <> OLD.item_id THEN
        RAISE EXCEPTION 'Item identifiers cannot be changed' USING ERRCODE = '23514';
    END IF;
    IF NEW.availability_status <> library.expected_availability(NEW.item_id) THEN
        RAISE EXCEPTION 'Availability must match loan/reservation records' USING ERRCODE = '23514';
    END IF;
    IF NEW.borrowing_restricted AND EXISTS (
        SELECT 1 FROM library.reservation WHERE item_id = NEW.item_id
        AND reservation_status IN ('pending', 'available')
    ) THEN
        RAISE EXCEPTION 'Cancel open reservations before restricting an item' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_loan() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_limit INTEGER;
    v_status TEXT;
    v_restricted BOOLEAN;
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.return_timestamp IS NULL THEN
            RAISE EXCEPTION 'Return the item instead of deleting an active loan' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW.loan_id <> OLD.loan_id OR NEW.item_id <> OLD.item_id OR NEW.client_id <> OLD.client_id
           OR NEW.checkout_timestamp <> OLD.checkout_timestamp OR NEW.due_date <> OLD.due_date
           OR (OLD.return_timestamp IS NOT NULL AND
               (NEW.return_timestamp IS NULL OR NEW.return_timestamp <> OLD.return_timestamp)) THEN
            RAISE EXCEPTION 'Loan identity and dates are fixed; only the first return may be recorded' USING ERRCODE = '23514';
        END IF;
        RETURN NEW;
    END IF;
    SELECT c.account_status, m.borrowing_limit INTO v_status, v_limit
    FROM library.client AS c
    JOIN library.membership_type AS m ON c.membership_type_id = m.membership_type_id
    WHERE c.client_id = NEW.client_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Client does not exist' USING ERRCODE = '23503';
    END IF;
    SELECT borrowing_restricted INTO v_restricted FROM library.library_item WHERE item_id = NEW.item_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Item does not exist' USING ERRCODE = '23503';
    END IF;
    IF v_status <> 'active' OR v_restricted THEN
        RAISE EXCEPTION 'Client or item is not eligible for borrowing' USING ERRCODE = '23514';
    END IF;
    IF NEW.return_timestamp IS NULL THEN
        IF EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND return_timestamp IS NULL) THEN
            RAISE EXCEPTION 'Item already has an active loan' USING ERRCODE = '23514';
        END IF;
        IF (SELECT count(*) FROM library.loan WHERE client_id = NEW.client_id AND return_timestamp IS NULL) >= v_limit THEN
            RAISE EXCEPTION 'Membership borrowing limit reached' USING ERRCODE = '23514';
        END IF;
        -- only the client with the hold can check it out
        IF EXISTS (
            SELECT 1 FROM library.reservation
            WHERE item_id = NEW.item_id AND reservation_status = 'available' AND client_id <> NEW.client_id
        ) THEN
            RAISE EXCEPTION 'Item is held for another client' USING ERRCODE = '23514';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_reservation() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.reservation_status IN ('pending', 'available') THEN
            RAISE EXCEPTION 'Cancel the reservation instead of deleting it' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;
    IF TG_OP = 'INSERT' THEN
        IF NEW.reservation_status <> 'pending' THEN
            RAISE EXCEPTION 'A reservation must start pending' USING ERRCODE = '23514';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM library.client WHERE client_id = NEW.client_id AND account_status = 'active')
           OR NOT EXISTS (SELECT 1 FROM library.library_item WHERE item_id = NEW.item_id AND NOT borrowing_restricted) THEN
            RAISE EXCEPTION 'Client or item is not eligible for reservation' USING ERRCODE = '23514';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM library.library_item
            WHERE item_id = NEW.item_id AND availability_status IN ('on_loan', 'reserved')
        ) THEN
            RAISE EXCEPTION 'Reserve an item on loan or awaiting pickup' USING ERRCODE = '23514';
        END IF;
        IF EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND client_id = NEW.client_id AND return_timestamp IS NULL) THEN
            RAISE EXCEPTION 'Cannot reserve an item you currently have on loan' USING ERRCODE = '23514';
        END IF;
        RETURN NEW;
    END IF;
    IF NEW.reservation_id <> OLD.reservation_id OR NEW.client_id <> OLD.client_id
       OR NEW.item_id <> OLD.item_id OR NEW.reservation_date <> OLD.reservation_date THEN
        RAISE EXCEPTION 'Reservation identity and request date cannot change' USING ERRCODE = '23514';
    END IF;
    IF NEW.reservation_status = OLD.reservation_status THEN RETURN NEW; END IF;
    IF OLD.reservation_status IN ('cancelled', 'fulfilled') THEN
        RAISE EXCEPTION 'A completed reservation cannot be reopened' USING ERRCODE = '23514';
    END IF;
    IF NEW.reservation_status = 'cancelled' THEN RETURN NEW; END IF;
    IF OLD.reservation_status = 'pending' AND NEW.reservation_status = 'available'
       AND NOT EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND return_timestamp IS NULL) THEN
        IF NEW.reservation_id = (
            SELECT reservation_id FROM library.reservation
            WHERE item_id = NEW.item_id AND reservation_status = 'pending'
            ORDER BY reservation_date, reservation_id
            FETCH FIRST 1 ROW ONLY
        ) THEN
            RETURN NEW;
        END IF;
    END IF;
    IF OLD.reservation_status = 'available' AND NEW.reservation_status = 'fulfilled'
       AND EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND client_id = NEW.client_id AND return_timestamp IS NULL) THEN
        RETURN NEW;
    END IF;
    RAISE EXCEPTION 'Invalid reservation transition' USING ERRCODE = '23514';
END;
$$;

REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA library FROM PUBLIC;
COMMIT;
```

### A.2 `sql/02b_library_operations.sql`

```sql
-- run after 02a_library_checks.sql
BEGIN;

-- Calculate the fee from overdue days and the membership rate.
CREATE OR REPLACE FUNCTION library.assess_late_fee(
    p_loan_id INTEGER,
    p_as_of DATE DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE)
) RETURNS NUMERIC
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_amount NUMERIC(10,2);
    v_end DATE;
    v_due DATE;
    v_rate NUMERIC(6,2);
    v_closed BOOLEAN;
    v_days INTEGER;
BEGIN
    PERFORM library.lock_writes();
    IF p_as_of IS NULL THEN RAISE EXCEPTION 'Assessment date is required' USING ERRCODE = '23514'; END IF;
    SELECT COALESCE(CAST(l.return_timestamp AT TIME ZONE 'America/Chicago' AS DATE), p_as_of),
           l.due_date, m.daily_late_fee_rate, l.return_timestamp IS NOT NULL
    INTO v_end, v_due, v_rate, v_closed
    FROM library.loan AS l
    JOIN library.client AS c ON l.client_id = c.client_id
    JOIN library.membership_type AS m ON c.membership_type_id = m.membership_type_id
    WHERE l.loan_id = p_loan_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Loan does not exist' USING ERRCODE = '23503'; END IF;
    -- Keep the amount recorded at return
    IF v_closed THEN
        SELECT amount_owed INTO v_amount FROM library.late_fee WHERE loan_id = p_loan_id;
        IF FOUND THEN RETURN v_amount; END IF;
    END IF;
    v_days := v_end - v_due;
    v_amount := CASE WHEN v_days > 0 THEN v_days * v_rate ELSE 0 END;
    UPDATE library.late_fee SET amount_owed = v_amount WHERE loan_id = p_loan_id;
    IF NOT FOUND AND (v_amount > 0 OR (v_closed AND v_end > v_due)) THEN
        INSERT INTO library.late_fee (loan_id, amount_owed) VALUES (p_loan_id, v_amount);
    END IF;
    RETURN v_amount;
END;
$$;

-- Updates after a hold or loan changes
CREATE OR REPLACE FUNCTION library.after_reservation() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.reservation_status = OLD.reservation_status THEN
        RETURN NEW;
    END IF;
    IF NEW.reservation_status = 'available' AND NOT EXISTS (
        SELECT 1 FROM library.notification WHERE reservation_id = NEW.reservation_id
    ) THEN
        INSERT INTO library.notification (client_id, reservation_id, notification_type, message)
        VALUES (NEW.client_id, NEW.reservation_id, 'reservation_available',
                'Reserved item ' || NEW.item_id || ' is available for pickup.');
    END IF;
    PERFORM library.promote_reservation(NEW.item_id);
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.after_loan() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_return_date DATE;
    v_days INTEGER;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF OLD.return_timestamp IS NOT NULL OR NEW.return_timestamp IS NULL THEN
            RETURN NEW;
        END IF;
    END IF;
    IF NEW.return_timestamp IS NULL THEN
        UPDATE library.reservation SET reservation_status = 'fulfilled'
        WHERE item_id = NEW.item_id AND client_id = NEW.client_id AND reservation_status = 'available';
    ELSE
        -- finalize any provisional fee
        v_return_date := CAST(NEW.return_timestamp AT TIME ZONE 'America/Chicago' AS DATE);
        v_days := v_return_date - NEW.due_date;
        UPDATE library.late_fee
        SET amount_owed = (
            SELECT CASE WHEN v_days > 0 THEN v_days * m.daily_late_fee_rate ELSE 0 END
            FROM library.client c JOIN library.membership_type m USING (membership_type_id)
            WHERE c.client_id = NEW.client_id
        )
        WHERE loan_id = NEW.loan_id;
        PERFORM library.assess_late_fee(NEW.loan_id, v_return_date);
    END IF;
    PERFORM library.promote_reservation(NEW.item_id);
    RETURN NEW;
END;
$$;

-- Operations called from SQL Editor
CREATE OR REPLACE FUNCTION library.checkout_item(
    p_client_id INTEGER, p_item_id INTEGER,
    p_checkout_timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP, p_due_date DATE DEFAULT NULL
) RETURNS INTEGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    IF p_checkout_timestamp IS NULL THEN RAISE EXCEPTION 'Checkout timestamp is required' USING ERRCODE = '23514'; END IF;
    -- use a 14-day loan if no due date is given
    INSERT INTO library.loan (client_id, item_id, checkout_timestamp, due_date)
    VALUES (
        p_client_id, p_item_id, p_checkout_timestamp,
        COALESCE(p_due_date, CAST(p_checkout_timestamp AT TIME ZONE 'America/Chicago' AS DATE) + 14)
    );

    RETURN (
        SELECT loan_id FROM library.loan
        WHERE item_id = p_item_id AND return_timestamp IS NULL
    );
END;
$$;

CREATE OR REPLACE FUNCTION library.return_item(
    p_loan_id INTEGER, p_return_timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
) RETURNS NUMERIC
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    IF p_return_timestamp IS NULL THEN RAISE EXCEPTION 'Return timestamp is required' USING ERRCODE = '23514'; END IF;
    UPDATE library.loan SET return_timestamp = p_return_timestamp
    WHERE loan_id = p_loan_id AND return_timestamp IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'Loan is missing or already returned' USING ERRCODE = '23514'; END IF;
    RETURN COALESCE((SELECT amount_owed FROM library.late_fee WHERE loan_id = p_loan_id), 0);
END;
$$;

CREATE OR REPLACE FUNCTION library.reserve_item(
    p_client_id INTEGER, p_item_id INTEGER,
    p_reservation_date DATE DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE)
) RETURNS INTEGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    INSERT INTO library.reservation (client_id, item_id, reservation_date)
    VALUES (p_client_id, p_item_id, p_reservation_date);
    RETURN (
        SELECT reservation_id FROM library.reservation
        WHERE client_id = p_client_id AND item_id = p_item_id
          AND reservation_status IN ('pending', 'available')
    );
END;
$$;

CREATE OR REPLACE FUNCTION library.cancel_reservation(p_reservation_id INTEGER) RETURNS VOID
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    UPDATE library.reservation SET reservation_status = 'cancelled'
    WHERE reservation_id = p_reservation_id AND reservation_status IN ('pending', 'available');
    IF NOT FOUND THEN RAISE EXCEPTION 'Reservation is missing or already completed' USING ERRCODE = '23514'; END IF;
END;
$$;

CREATE OR REPLACE FUNCTION library.pay_late_fee(p_fee_id INTEGER, p_amount NUMERIC) RETURNS NUMERIC
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    IF p_amount IS NULL OR p_amount <= 0 OR p_amount <> round(p_amount, 2) THEN
        RAISE EXCEPTION 'Payment must be positive with at most two decimal places' USING ERRCODE = '23514';
    END IF;
    UPDATE library.late_fee SET amount_paid = amount_paid + p_amount WHERE fee_id = p_fee_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Fee does not exist' USING ERRCODE = '23503'; END IF;
    RETURN (SELECT amount_owed - amount_paid FROM library.late_fee WHERE fee_id = p_fee_id);
END;
$$;

CREATE OR REPLACE FUNCTION library.generate_notifications(
    p_as_of DATE DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE)
) RETURNS INTEGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_loans INTEGER;
    v_reservations INTEGER;
BEGIN
    PERFORM library.lock_writes();
    IF p_as_of IS NULL THEN RAISE EXCEPTION 'Notification date is required' USING ERRCODE = '23514'; END IF;
    INSERT INTO library.notification (client_id, loan_id, notification_type, message, creation_timestamp)
    SELECT l.client_id, l.loan_id, CASE WHEN l.due_date < p_as_of THEN 'overdue' ELSE 'upcoming_due' END,
           'Item ' || l.item_id || ' is due on ' || l.due_date || '.',
           CAST(p_as_of AS TIMESTAMP) AT TIME ZONE 'America/Chicago'
    FROM library.loan AS l
    WHERE l.return_timestamp IS NULL AND l.due_date <= p_as_of + 3
      AND CAST(l.checkout_timestamp AT TIME ZONE 'America/Chicago' AS DATE) <= p_as_of
      -- skip repeats of the same notice on the same day
      AND NOT EXISTS (
          SELECT 1 FROM library.notification AS n
          WHERE n.loan_id = l.loan_id
            AND CAST(n.creation_timestamp AT TIME ZONE 'America/Chicago' AS DATE) = p_as_of
            AND n.notification_type = CASE WHEN l.due_date < p_as_of THEN 'overdue' ELSE 'upcoming_due' END
      );
    GET DIAGNOSTICS v_loans = ROW_COUNT;

    INSERT INTO library.notification (client_id, reservation_id, notification_type, message, creation_timestamp)
    SELECT r.client_id, r.reservation_id, 'reservation_available',
           'Reserved item ' || r.item_id || ' is available for pickup.',
           CAST(p_as_of AS TIMESTAMP) AT TIME ZONE 'America/Chicago'
    FROM library.reservation AS r
    WHERE r.reservation_status = 'available' AND r.reservation_date <= p_as_of
      AND NOT EXISTS (
          SELECT 1 FROM library.notification AS n WHERE n.reservation_id = r.reservation_id
      );
    GET DIAGNOSTICS v_reservations = ROW_COUNT;
    RETURN v_loans + v_reservations;
END;
$$;

-- Statement triggers take the lock first
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.membership_type
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.client
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.library_item
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.loan
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.late_fee
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.reservation
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.notification
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();

CREATE OR REPLACE TRIGGER membership_rules BEFORE UPDATE ON library.membership_type
    FOR EACH ROW EXECUTE FUNCTION library.guard_membership();
CREATE OR REPLACE TRIGGER client_rules BEFORE UPDATE ON library.client
    FOR EACH ROW EXECUTE FUNCTION library.guard_client();
CREATE OR REPLACE TRIGGER item_rules BEFORE INSERT OR UPDATE OR DELETE ON library.library_item
    FOR EACH ROW EXECUTE FUNCTION library.guard_item();
CREATE OR REPLACE TRIGGER loan_rules BEFORE INSERT OR UPDATE OR DELETE ON library.loan
    FOR EACH ROW EXECUTE FUNCTION library.guard_loan();
CREATE OR REPLACE TRIGGER loan_state AFTER INSERT OR UPDATE ON library.loan
    FOR EACH ROW EXECUTE FUNCTION library.after_loan();
CREATE OR REPLACE TRIGGER reservation_rules BEFORE INSERT OR UPDATE OR DELETE ON library.reservation
    FOR EACH ROW EXECUTE FUNCTION library.guard_reservation();
CREATE OR REPLACE TRIGGER reservation_state AFTER INSERT OR UPDATE ON library.reservation
    FOR EACH ROW EXECUTE FUNCTION library.after_reservation();
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA library FROM PUBLIC;
COMMIT;
```

## Appendix B. Full Table Contents

Every row of all seven tables, in primary-key order, from a fresh build of the tested database (loaded 2026-12-05, America/Chicago). Empty optional fields appear as "—". Timestamp values are printed in America/Chicago with seconds, fractional seconds where present, and their UTC offset.

### B.1 table: membership_type (3 rows)

| membership_type_id | name | borrowing_limit | daily_late_fee_rate |
|---|---|---|---|
| 1 | Standard | 5 | 0.25 |
| 2 | Premium | 10 | 0.10 |
| 3 | Student | 3 | 0.15 |

### B.2 table: client (50 rows)

| client_id | first_name | last_name | phone_number | membership_type_id | account_status |
|---|---|---|---|---|---|
| 1 | David | Smith | 785-555-0100 | 3 | active |
| 2 | Isabella | Davis | 785-555-0101 | 1 | active |
| 3 | Alex | Brown | 785-555-0102 | 3 | active |
| 4 | Grace | Williams | 785-555-0103 | 3 | active |
| 5 | Noah | Johnson | 785-555-0104 | 1 | active |
| 6 | Daniel | Miller | 785-555-0105 | 1 | active |
| 7 | Sarah | Hall | 785-555-0106 | 1 | active |
| 8 | Grace | Miller | 785-555-0107 | 3 | active |
| 9 | Grace | Martin | 785-555-0108 | 1 | active |
| 10 | Liam | Walker | 785-555-0109 | 2 | active |
| 11 | James | Garcia | 785-555-0110 | 3 | active |
| 12 | Noah | Thomas | 785-555-0111 | 2 | active |
| 13 | Alex | Miller | 785-555-0112 | 2 | active |
| 14 | David | Williams | 785-555-0113 | 2 | active |
| 15 | David | Taylor | 785-555-0114 | 2 | active |
| 16 | Ava | Wilson | 785-555-0115 | 1 | active |
| 17 | Liam | Lewis | 785-555-0116 | 1 | active |
| 18 | Ethan | Williams | 785-555-0117 | 3 | active |
| 19 | Mia | Hall | 785-555-0118 | 2 | active |
| 20 | Chloe | Miller | 785-555-0119 | 3 | active |
| 21 | Daniel | Johnson | 785-555-0120 | 3 | active |
| 22 | Sophia | Anderson | 785-555-0121 | 1 | active |
| 23 | Sophia | Brown | 785-555-0122 | 2 | active |
| 24 | Isabella | Lee | 785-555-0123 | 3 | active |
| 25 | Lucas | Garcia | 785-555-0124 | 2 | active |
| 26 | Lucas | Miller | 785-555-0125 | 3 | active |
| 27 | Isabella | Williams | 785-555-0126 | 3 | active |
| 28 | Emma | Lewis | 785-555-0127 | 3 | active |
| 29 | Sophia | Garcia | 785-555-0128 | 2 | active |
| 30 | Ethan | Wilson | 785-555-0129 | 3 | active |
| 31 | Grace | Davis | 785-555-0130 | 3 | active |
| 32 | Carlos | Johnson | 785-555-0131 | 1 | active |
| 33 | Michael | Thomas | 785-555-0132 | 2 | active |
| 34 | Isabella | Williams | 785-555-0133 | 1 | active |
| 35 | Chloe | Thomas | 785-555-0134 | 1 | active |
| 36 | Emily | Moore | 785-555-0135 | 3 | active |
| 37 | Liam | Jones | 785-555-0136 | 2 | active |
| 38 | Alex | Davis | 785-555-0137 | 3 | active |
| 39 | Grace | Lewis | 785-555-0138 | 2 | active |
| 40 | Chloe | Martin | 785-555-0139 | 3 | active |
| 41 | Ethan | Taylor | 785-555-0140 | 1 | inactive |
| 42 | Alex | Clark | 785-555-0141 | 2 | inactive |
| 43 | Daniel | Johnson | 785-555-0142 | 1 | inactive |
| 44 | Alex | Garcia | 785-555-0143 | 3 | inactive |
| 45 | Noah | Hall | 785-555-0144 | 1 | inactive |
| 46 | Ethan | Moore | 785-555-0145 | 3 | restricted |
| 47 | Liam | Clark | 785-555-0146 | 2 | restricted |
| 48 | Grace | Smith | 785-555-0147 | 3 | restricted |
| 49 | David | Lewis | 785-555-0148 | 2 | restricted |
| 50 | Carlos | Brown | 785-555-0149 | 2 | restricted |

### B.3 table: library_item (60 rows)

| item_id | title | item_type | availability_status | borrowing_restricted | author_creator | isbn | publication_year | genre | issue_number | publication_date |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | The Great Gatsby | book | on_loan | f | F. Scott Fitzgerald | — | 1925 | Fiction | — | — |
| 2 | 1984 | book | available | f | George Orwell | — | 1949 | Dystopian | — | — |
| 3 | The Hobbit | book | available | f | J.R.R. Tolkien | — | 1937 | Fantasy | — | — |
| 4 | To Kill a Mockingbird | book | available | f | Harper Lee | — | 1960 | Fiction | — | — |
| 5 | The Hunger Games | book | reserved | f | Suzanne Collins | — | 2008 | Dystopian | — | — |
| 6 | The Martian | book | reserved | f | Andy Weir | — | 2011 | Science Fiction | — | — |
| 7 | Dune | book | on_loan | f | Frank Herbert | — | 1965 | Science Fiction | — | — |
| 8 | The Alchemist | book | available | f | Paulo Coelho | — | 1988 | Fantasy | — | — |
| 9 | The Road | book | available | f | Cormac McCarthy | — | 2006 | Fiction | — | — |
| 10 | The Giver | book | on_loan | f | Lois Lowry | — | 1993 | Dystopian | — | — |
| 11 | Atomic Habits | book | on_loan | f | James Clear | — | 2018 | Self Help | — | — |
| 12 | Deep Work | book | on_loan | f | Cal Newport | — | 2016 | Self Help | — | — |
| 13 | The Psychology of Money | book | available | f | Morgan Housel | — | 2020 | Finance | — | — |
| 14 | Steve Jobs | book | available | f | Walter Isaacson | — | 2011 | Biography | — | — |
| 15 | Clean Code | book | available | f | Robert Martin | — | 2008 | Technology | — | — |
| 16 | The Pragmatic Programmer | book | available | f | Andrew Hunt and David Thomas | — | 1999 | Technology | — | — |
| 17 | The Silent Patient | book | available | f | Alex Michaelides | — | 2019 | Mystery | — | — |
| 18 | Gone Girl | book | available | f | Gillian Flynn | — | 2012 | Mystery | — | — |
| 19 | Educated | book | available | t | Tara Westover | — | 2018 | Memoir | — | — |
| 20 | A Brief History of Time | book | available | t | Stephen Hawking | — | 1988 | Science | — | — |
| 21 | Interstellar | digital_media | available | f | Christopher Nolan | — | 2014 | Science Fiction | — | — |
| 22 | Inception | digital_media | available | f | Christopher Nolan | — | 2010 | Science Fiction | — | — |
| 23 | The Dark Knight | digital_media | on_loan | f | Christopher Nolan | — | 2008 | Action | — | — |
| 24 | Titanic | digital_media | available | f | James Cameron | — | 1997 | Romance | — | — |
| 25 | Avatar | digital_media | available | f | James Cameron | — | 2009 | Science Fiction | — | — |
| 26 | Jurassic Park | digital_media | on_loan | f | Steven Spielberg | — | 1993 | Adventure | — | — |
| 27 | The Social Network | digital_media | on_loan | f | David Fincher | — | 2010 | Drama | — | — |
| 28 | The Matrix | digital_media | available | f | The Wachowskis | — | 1999 | Science Fiction | — | — |
| 29 | Gladiator | digital_media | available | f | Ridley Scott | — | 2000 | Action | — | — |
| 30 | Oppenheimer | digital_media | available | f | Christopher Nolan | — | 2023 | History | — | — |
| 31 | Free Solo | digital_media | available | f | Jimmy Chin and Elizabeth Chai Vasarhelyi | — | 2018 | Documentary | — | — |
| 32 | The Last Dance | digital_media | available | f | Jason Hehir | — | 2020 | Sports | — | — |
| 33 | Planet Earth | digital_media | on_loan | f | BBC | — | 2006 | Nature | — | — |
| 34 | Blue Planet II | digital_media | on_loan | f | BBC | — | 2017 | Nature | — | — |
| 35 | Our Planet | digital_media | available | f | Silverback Films | — | 2019 | Nature | — | — |
| 36 | Becoming Audiobook | digital_media | available | f | Michelle Obama | — | 2018 | Memoir | — | — |
| 37 | Atomic Habits Audiobook | digital_media | available | f | James Clear | — | 2018 | Self Help | — | — |
| 38 | Sapiens Audiobook | digital_media | available | f | Yuval Noah Harari | — | 2015 | History | — | — |
| 39 | Cosmos | digital_media | available | t | Carl Sagan | — | 1980 | Science | — | — |
| 40 | The Vietnam War | digital_media | available | t | Ken Burns and Lynn Novick | — | 2017 | History | — | — |
| 41 | National Geographic | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 42 | National Geographic | magazine | on_loan | f | — | — | — | — | 2 | 2026-02-01 |
| 43 | TIME | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 44 | TIME | magazine | reserved | f | — | — | — | — | 2 | 2026-02-01 |
| 45 | Forbes | magazine | on_loan | f | — | — | — | — | 1 | 2026-01-01 |
| 46 | Forbes | magazine | reserved | f | — | — | — | — | 2 | 2026-02-01 |
| 47 | Sports Illustrated | magazine | on_loan | f | — | — | — | — | 1 | 2026-01-01 |
| 48 | Sports Illustrated | magazine | on_loan | f | — | — | — | — | 2 | 2026-02-01 |
| 49 | Wired | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 50 | Wired | magazine | on_loan | f | — | — | — | — | 2 | 2026-02-01 |
| 51 | Popular Mechanics | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 52 | Popular Mechanics | magazine | on_loan | f | — | — | — | — | 2 | 2026-02-01 |
| 53 | Scientific American | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 54 | Scientific American | magazine | available | f | — | — | — | — | 2 | 2026-02-01 |
| 55 | Vogue | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 56 | Vogue | magazine | available | f | — | — | — | — | 2 | 2026-02-01 |
| 57 | Fortune | magazine | available | f | — | — | — | — | 1 | 2026-01-01 |
| 58 | Fortune | magazine | available | f | — | — | — | — | 2 | 2026-02-01 |
| 59 | Discover | magazine | available | t | — | — | — | — | 1 | 2026-01-01 |
| 60 | Discover | magazine | available | t | — | — | — | — | 2 | 2026-02-01 |

### B.4 table: loan (43 rows)

| loan_id | item_id | client_id | checkout_timestamp | due_date | return_timestamp |
|---|---|---|---|---|---|
| 1 | 8 | 1 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 2 | 28 | 2 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 3 | 3 | 3 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 4 | 30 | 4 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 5 | 9 | 5 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 6 | 13 | 6 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 7 | 41 | 7 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 8 | 14 | 8 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 9 | 25 | 9 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 10 | 21 | 10 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-15 00:00:00-06 |
| 11 | 4 | 11 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 12 | 29 | 12 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 13 | 43 | 13 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 14 | 2 | 14 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 15 | 31 | 15 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 16 | 22 | 16 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 17 | 51 | 17 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 18 | 49 | 18 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 19 | 32 | 19 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 20 | 24 | 20 | 2026-11-05 00:00:00-06 | 2026-11-19 | 2026-11-25 00:00:00-06 |
| 21 | 6 | 21 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 22 | 46 | 22 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 23 | 5 | 23 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 24 | 44 | 24 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 25 | 26 | 25 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 26 | 48 | 26 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 27 | 50 | 27 | 2026-11-30 00:00:00-06 | 2026-12-14 | 2026-12-05 20:25:58.675542-06 |
| 28 | 33 | 28 | 2026-11-30 00:00:00-06 | 2026-12-14 | — |
| 29 | 10 | 29 | 2026-11-30 00:00:00-06 | 2026-12-14 | — |
| 30 | 27 | 30 | 2026-11-30 00:00:00-06 | 2026-12-14 | — |
| 31 | 52 | 31 | 2026-11-23 00:00:00-06 | 2026-12-07 | — |
| 32 | 7 | 32 | 2026-11-23 00:00:00-06 | 2026-12-07 | — |
| 33 | 47 | 33 | 2026-11-23 00:00:00-06 | 2026-12-07 | — |
| 34 | 12 | 34 | 2026-11-23 00:00:00-06 | 2026-12-07 | — |
| 35 | 45 | 35 | 2026-11-23 00:00:00-06 | 2026-12-07 | — |
| 36 | 23 | 36 | 2026-11-15 00:00:00-06 | 2026-11-29 | — |
| 37 | 1 | 37 | 2026-11-15 00:00:00-06 | 2026-11-29 | — |
| 38 | 42 | 38 | 2026-11-15 00:00:00-06 | 2026-11-29 | — |
| 39 | 11 | 39 | 2026-11-15 00:00:00-06 | 2026-11-29 | — |
| 40 | 34 | 40 | 2026-11-15 00:00:00-06 | 2026-11-29 | — |
| 41 | 26 | 5 | 2026-12-05 20:25:58.675542-06 | 2026-12-19 | — |
| 42 | 48 | 6 | 2026-12-05 20:25:58.675542-06 | 2026-12-19 | — |
| 43 | 50 | 7 | 2026-12-05 20:25:58.675542-06 | 2026-12-19 | — |

### B.5 table: late_fee (15 rows)

| fee_id | loan_id | amount_owed | amount_paid |
|---|---|---|---|
| 1 | 11 | 0.90 | 0.90 |
| 2 | 12 | 0.60 | 0.60 |
| 3 | 13 | 0.60 | 0.60 |
| 4 | 14 | 0.60 | 0.60 |
| 5 | 15 | 0.60 | 0.60 |
| 6 | 16 | 1.50 | 0.75 |
| 7 | 17 | 1.50 | 0.75 |
| 8 | 18 | 0.90 | 0.45 |
| 9 | 19 | 0.60 | 0.30 |
| 10 | 20 | 0.90 | 0.45 |
| 11 | 36 | 0.90 | 0.00 |
| 12 | 37 | 0.60 | 0.00 |
| 13 | 38 | 0.90 | 0.00 |
| 14 | 39 | 0.60 | 0.00 |
| 15 | 40 | 0.90 | 0.00 |

### B.6 table: reservation (20 rows)

| reservation_id | client_id | item_id | reservation_date | reservation_status |
|---|---|---|---|---|
| 1 | 1 | 6 | 2026-12-04 | available |
| 2 | 2 | 46 | 2026-12-04 | available |
| 3 | 3 | 5 | 2026-12-04 | available |
| 4 | 4 | 44 | 2026-12-04 | available |
| 5 | 5 | 26 | 2026-12-04 | fulfilled |
| 6 | 6 | 48 | 2026-12-04 | fulfilled |
| 7 | 7 | 50 | 2026-12-04 | fulfilled |
| 8 | 8 | 33 | 2026-12-04 | cancelled |
| 9 | 9 | 10 | 2026-12-04 | cancelled |
| 10 | 10 | 27 | 2026-12-04 | cancelled |
| 11 | 11 | 52 | 2026-12-04 | pending |
| 12 | 12 | 7 | 2026-12-04 | pending |
| 13 | 13 | 47 | 2026-12-04 | pending |
| 14 | 14 | 12 | 2026-12-04 | pending |
| 15 | 15 | 45 | 2026-12-04 | pending |
| 16 | 16 | 23 | 2026-12-04 | pending |
| 17 | 17 | 1 | 2026-12-04 | pending |
| 18 | 18 | 42 | 2026-12-04 | pending |
| 19 | 19 | 11 | 2026-12-04 | pending |
| 20 | 20 | 34 | 2026-12-04 | pending |

### B.7 table: notification (32 rows)

| notification_id | client_id | loan_id | reservation_id | notification_type | message | creation_timestamp |
|---|---|---|---|---|---|---|
| 1 | 1 | — | 1 | reservation_available | Reserved item 6 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 2 | 2 | — | 2 | reservation_available | Reserved item 46 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 3 | 3 | — | 3 | reservation_available | Reserved item 5 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 4 | 4 | — | 4 | reservation_available | Reserved item 44 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 5 | 5 | — | 5 | reservation_available | Reserved item 26 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 6 | 6 | — | 6 | reservation_available | Reserved item 48 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 7 | 7 | — | 7 | reservation_available | Reserved item 50 is available for pickup. | 2026-12-05 20:25:58.675542-06 |
| 8 | 36 | 36 | — | overdue | Item 23 is due on 2026-11-29. | 2026-12-03 00:00:00-06 |
| 9 | 37 | 37 | — | overdue | Item 1 is due on 2026-11-29. | 2026-12-03 00:00:00-06 |
| 10 | 38 | 38 | — | overdue | Item 42 is due on 2026-11-29. | 2026-12-03 00:00:00-06 |
| 11 | 39 | 39 | — | overdue | Item 11 is due on 2026-11-29. | 2026-12-03 00:00:00-06 |
| 12 | 40 | 40 | — | overdue | Item 34 is due on 2026-11-29. | 2026-12-03 00:00:00-06 |
| 13 | 37 | 37 | — | overdue | Item 1 is due on 2026-11-29. | 2026-12-04 00:00:00-06 |
| 14 | 38 | 38 | — | overdue | Item 42 is due on 2026-11-29. | 2026-12-04 00:00:00-06 |
| 15 | 40 | 40 | — | overdue | Item 34 is due on 2026-11-29. | 2026-12-04 00:00:00-06 |
| 16 | 35 | 35 | — | upcoming_due | Item 45 is due on 2026-12-07. | 2026-12-04 00:00:00-06 |
| 17 | 36 | 36 | — | overdue | Item 23 is due on 2026-11-29. | 2026-12-04 00:00:00-06 |
| 18 | 32 | 32 | — | upcoming_due | Item 7 is due on 2026-12-07. | 2026-12-04 00:00:00-06 |
| 19 | 39 | 39 | — | overdue | Item 11 is due on 2026-11-29. | 2026-12-04 00:00:00-06 |
| 20 | 31 | 31 | — | upcoming_due | Item 52 is due on 2026-12-07. | 2026-12-04 00:00:00-06 |
| 21 | 33 | 33 | — | upcoming_due | Item 47 is due on 2026-12-07. | 2026-12-04 00:00:00-06 |
| 22 | 34 | 34 | — | upcoming_due | Item 12 is due on 2026-12-07. | 2026-12-04 00:00:00-06 |
| 23 | 37 | 37 | — | overdue | Item 1 is due on 2026-11-29. | 2026-12-05 00:00:00-06 |
| 24 | 38 | 38 | — | overdue | Item 42 is due on 2026-11-29. | 2026-12-05 00:00:00-06 |
| 25 | 40 | 40 | — | overdue | Item 34 is due on 2026-11-29. | 2026-12-05 00:00:00-06 |
| 26 | 35 | 35 | — | upcoming_due | Item 45 is due on 2026-12-07. | 2026-12-05 00:00:00-06 |
| 27 | 36 | 36 | — | overdue | Item 23 is due on 2026-11-29. | 2026-12-05 00:00:00-06 |
| 28 | 32 | 32 | — | upcoming_due | Item 7 is due on 2026-12-07. | 2026-12-05 00:00:00-06 |
| 29 | 39 | 39 | — | overdue | Item 11 is due on 2026-11-29. | 2026-12-05 00:00:00-06 |
| 30 | 31 | 31 | — | upcoming_due | Item 52 is due on 2026-12-07. | 2026-12-05 00:00:00-06 |
| 31 | 33 | 33 | — | upcoming_due | Item 47 is due on 2026-12-07. | 2026-12-05 00:00:00-06 |
| 32 | 34 | 34 | — | upcoming_due | Item 12 is due on 2026-12-07. | 2026-12-05 00:00:00-06 |

**Total rows across the seven tables: 223.**
