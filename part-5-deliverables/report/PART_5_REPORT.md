# Library Management System

EECS 447 — Part 5: Physical Database, Data Population, and Testing

**Team:** Starting Five — Pranav Reddy, Gabriel Haro-Villa, Daniel Harris, Mo Osby, Karim Lakhani

**Repository:** https://github.com/pranavreddy125/447-library-database (Part 5 files are under `part-5-deliverables/`)

> **Draft.** Mo’s search and report outputs, report timings, and the final integrated check are pending.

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

We chose PostgreSQL hosted on Supabase. Pranav had used Supabase before, and its Table Editor and SQL Editor let the team work in one shared database. PostgreSQL’s constraints, indexes, and triggers fit the library rules, including one active loan per item and borrowing limits by membership type.

The hosted project runs PostgreSQL 17.12 and depends on internet access and Supabase’s service limits. We test changes in a separate local PostgreSQL database to protect the shared data. The same SQL builds from a GitHub download. [Local testing guide](https://github.com/pranavreddy125/447-library-database/blob/main/part-5-deliverables/docs/reproducible_testing.md)

## 3. Create Your Database

The physical design implements the seven relations from Part 4. [01_schema.sql](https://github.com/pranavreddy125/447-library-database/blob/c6eab635c51a4d11367c8140417e079ec18b0e75/part-5-deliverables/sql/01_schema.sql) creates the tables, keys, constraints, and indexes. [02a_library_checks.sql](../sql/02a_library_checks.sql) and [02b_library_operations.sql](../sql/02b_library_operations.sql) define the functions and triggers for circulation, reservations, fees, and notices.

## 4. Print Your Physical Schema

The following is the complete `01_schema.sql` from the reviewed SQL revision `c6eab63`.

```sql
-- Run before 02a_library_checks.sql
BEGIN;
CREATE SCHEMA library;
REVOKE ALL ON SCHEMA library FROM PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA library REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;


-- 1. Membership type
-- sets borrowing limits and daily late fees for each kind of membership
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
-- keeps each member's contact info, membership, and account status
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
-- lists the books, digital media, and magazines in the library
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
-- tracks who borrowed an item and when it is due or returned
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
-- tracks what a borrower owes and has paid for a late return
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
-- tracks who is waiting for an item and whether it is ready for pickup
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
-- saves reminders for due dates, overdue items, and holds ready for pickup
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

Gabe’s seeded Python generator creates repeatable, synthetic library records. [04_seed.sql](https://github.com/pranavreddy125/447-library-database/blob/c6eab635c51a4d11367c8140417e079ec18b0e75/part-5-deliverables/sql/04_seed.sql) loads **223 rows** into the seven tables, including **20 books, 20 digital media items, 20 magazines, and 50 clients**. The linked records cover active and returned loans, overdue fees and payments, reservation states, and all three notice types. [Data scenarios](../docs/data_scenarios/README.md)

The seed passed **41 of 41 checks** for counts, foreign-key references, dates, fees, and consistent circulation states. [Seed validation](https://github.com/pranavreddy125/447-library-database/tree/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results/seed_validation.txt)

## 6. Printing Table Contents

The appendix shows the full `SELECT *` results in primary-key order from the December 5 seed snapshot.

| Table | Rows |
|---|---:|
| membership_type | 3 |
| client | 50 |
| library_item | 60 |
| loan | 43 |
| late_fee | 15 |
| reservation | 20 |
| notification | 32 |
| **Total** | **223** |

## 7. Functionality Testing

A fresh local PostgreSQL 17.11 build from the GitHub ZIP passed **8 of 8 acceptance tests** with networking disabled. All 223 sample rows were preserved after testing. [Acceptance results](https://github.com/pranavreddy125/447-library-database/tree/53a198347590eba1ba437c8f74deb629263c1203/part-5-deliverables/evidence/test_results/acceptance_tests.txt) and [requirements matrix](../docs/requirements_matrix.md)

| Test area | Verified result |
|---|---|
| Checkout, return, and holds | Checkout updates availability. Return promotes the next hold, and pickup fulfills it. |
| Fees and notices | Three overdue days at $0.50 produced a $1.50 fee. Repeating notice generation added no duplicates. |
| Invalid input | Invalid IDs and dates, restricted checkouts, and overpayments were rejected. Valid operations succeeded afterward. |
| Concurrency | Of two checkouts for a client with one remaining borrowing slot, exactly one succeeded. |

### Catalog search and reports

**Pending Mo’s outputs.** Add the verified catalog search and seven reports with their parameters, expected and actual results, and execution timings. Seed validation completed in 0.042 seconds on the 223-row dataset.

## 8. GitHub Repository Management

The [team repository](https://github.com/pranavreddy125/447-library-database) contains the schema, operations, seed, validation, and acceptance scripts under `part-5-deliverables/`. Include the report, report SQL, table print script, and final evidence in the release.

## Appendix. Full Table Contents

Every row of all seven tables, in primary-key order, from a fresh build of the tested database (loaded 2026-12-05, America/Chicago). Empty optional fields appear as "—". Timestamp values are printed in America/Chicago with seconds, fractional seconds where present, and their UTC offset.

### membership_type (3 rows)

| membership_type_id | name | borrowing_limit | daily_late_fee_rate |
|---|---|---|---|
| 1 | Standard | 5 | 0.25 |
| 2 | Premium | 10 | 0.10 |
| 3 | Student | 3 | 0.15 |

### client (50 rows)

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

### library_item (60 rows)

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

### loan (43 rows)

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

### late_fee (15 rows)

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

### reservation (20 rows)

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

### notification (32 rows)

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
