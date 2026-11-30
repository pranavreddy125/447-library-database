# Package D - Sample Dataset and Data Validation

## 1. Overview

The purpose of this package is to generate a reproducible sample dataset for the library database system. The dataset populates all seven database tables and includes different scenarios to demonstrate the functionality of the database and its business rules.

The generated data and validation checks follow the database contract established by Package A.

## 2. Dataset Composition

| Table | Number of Records |
|---|---:|
| membership_type | 3 |
| client | 50 |
| library_item | 60 |
| loan | 43 |
| reservation | 20 |
| late_fee | 15 |
| notification | 32 |
| **Total** | **223** |

The dataset meets the minimum requirements of 20 books, 20 digital media items, 20 magazines, and 50 clients.

## 3. Data Scenarios

The following scenarios were generated and verified when the sample data was loaded.

### Membership Types

| Membership | Borrowing Limit | Daily Late Fee |
|---|---:|---:|
| Standard | 5 | $0.25 |
| Premium | 10 | $0.10 |
| Student | 3 | $0.15 |

### Client Accounts

- 40 active accounts
- 5 inactive accounts
- 5 restricted accounts

### Library Items

- 20 books
- 20 digital media items
- 20 magazines
- 6 borrowing-restricted items (2 per item type)

### Loans

- 17 loans returned on time
- 10 loans returned late
- 6 currently borrowed items not due soon
- 5 loans due soon
- 5 overdue loans

Loan statuses may change over time because checkout and due dates are based on the date the seed SQL is executed.

### Reservations

- 10 pending reservations
- 4 available reservations
- 3 fulfilled reservations
- 3 cancelled reservations

### Late Fees

- 5 fully paid fees
- 5 partially paid fees
- 5 unpaid fees

### Notifications

- 10 upcoming due notifications
- 15 overdue notifications
- 7 reservation availability notifications

## 4. Seed Generation

The `generate_seed.py` script generates the `04_seed.sql` file using a fixed random seed of 42.

Run the following command from the repository root:

```
python part-5-deliverables/scripts/generate_seed.py
```

The generated SQL uses database-generated identifiers and temporary mapping tables to maintain relationships between records.

The seed SQL should be executed after the database schema and operations have been installed.

The seed requires an empty library database and prevents duplicate loading by rejecting execution when existing records are detected.

Reproducible SQL generation was verified by comparing SHA-256 file hashes before and after regenerating the SQL file. Both hashes matched.

The seed is reproducible on an empty database but is not designed to be rerun successfully on an already populated database.

## 5. Data Validation

The `validate_seed.py` script generates SQL validation queries without requiring database credentials.

Run the following command from the repository root:

```
python part-5-deliverables/scripts/validate_seed.py
```

The generated validation file is located at:

```
part-5-deliverables/evidence/data_validation/validation_queries.sql
```

Execute the generated queries in the Supabase SQL Editor to validate the dataset. The consolidated query at the bottom of the file provides the expected count, actual count, and PASS or FAIL result for each check.

The consolidated validation report contains 40 checks:

| Validation Category | Number of Checks |
|---|---:|
| Record counts | 8 |
| Database integrity | 4 |
| Data scenarios | 16 |
| References | 5 |
| Dates | 2 |
| Late-fee calculations | 2 |
| Linked states | 3 |
| **Total** | **40** |

## 6. Database Integrity and Business Rules

The following integrity and business-rule checks were performed:

### Database Integrity

- No duplicate active loans for the same library item.
- No active loans involving borrowing-restricted library items.
- No clients exceeding their membership borrowing limits.
- No negative or excessive late-fee payments.

### References

- Valid loan references to clients and library items.
- Valid reservation references to clients and library items.
- Valid late-fee references to loans.
- Valid notification references to clients, loans, and reservations.
- Valid client references to membership types.

### Dates

- No due dates before checkout dates.
- No return timestamps before checkout timestamps.

### Balances

- Correct late-fee calculations for returned late loans using the seed membership rates.
- No late fees associated with loans returned on time.
- Valid paid and remaining balances.

### Linked States

- Library item availability matches associated active loans and available reservations.
- Available reservations have corresponding reservation availability notifications.
- Fulfilled reservations have corresponding loan records.

All checks passed during validation.

## 7. Representative Linked Scenarios

Representative linked scenarios were reviewed in Supabase to verify relationships between multiple database tables.

### Returned Late Loans and Late Fees

Returned loan records were reviewed alongside their associated clients, library items, and late fees.

The reviewed scenarios included fully paid and partially paid fees, with remaining balances calculated using the amount owed minus the amount paid.

### Available Reservations and Notifications

Available reservations were reviewed alongside their associated clients, library items, and notifications.

The expected linked states were:

- Library item availability: `reserved`
- Reservation status: `available`
- Notification type: `reservation_available`

These scenarios provide representative cases for report generation and system demonstrations.

## 8. Generator Corrections

During development, an indentation error in the client generation loop caused only five clients to be generated instead of the required 50.

The indentation was corrected in `generate_seed.py`, and `04_seed.sql` was regenerated. Subsequent validation confirmed that all 50 clients were generated successfully.

The correction was made directly to the Python generator rather than manually modifying database records.

The corrected seed was successfully loaded and validated.

## 9. Validation Results

All 40 consolidated validation checks passed during testing.

| Result | Count |
|---|---:|
| Passed | 40 |
| Failed | 0 |

The seed SQL was also tested using a rollback transaction before permanently loading the dataset into Supabase. The rollback was verified by confirming that all seven tables remained empty following the test.

The final dataset was then successfully loaded with 223 records.

Validation evidence is stored in the `evidence/data_validation/` directory.

## 10. Final Data Handoff

### Package B - Reports

The sample dataset provides the following report cases:

- Active, inactive, and restricted client accounts.
- Current, overdue, and returned loans.
- Fully paid, partially paid, and unpaid late fees.
- Pending, available, fulfilled, and cancelled reservations.
- Restricted and unrestricted library items.
- Returned late loans with associated late fees.
- Available reservations with associated notifications.

These scenarios can be used to test and demonstrate database reports.

### Package E - Full System Validation

Generate the validation SQL using the following command:

```
python part-5-deliverables/scripts/validate_seed.py
```

Execute the consolidated query in:

```
part-5-deliverables/evidence/data_validation/validation_queries.sql
```

Expected results for the unchanged seed dataset:

- 223 total database records.
- All seven tables populated.
- 40 passing validation checks.
- Zero failed validation checks.

The validator generates SQL for execution against the database rather than establishing a direct database connection. Package E must execute the generated SQL as part of its full validation run.

The seed requires an empty library database before loading.

## 11. Deliverables

- [Sample dataset generator](../../scripts/generate_seed.py)
- [Data validator](../../scripts/validate_seed.py)
- [Generated seed SQL](../../sql/04_seed.sql)
- [Validation queries](../../evidence/data_validation/validation_queries.sql)
- [Validation evidence](../../evidence/data_validation/)
- [Database contract](../database_contract.md)