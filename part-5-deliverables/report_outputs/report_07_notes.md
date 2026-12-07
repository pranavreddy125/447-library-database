# Report 7 — Items with Borrowing Restrictions

**Execution date:** December 6, 2026  
**Seed load date:** Pending confirmation from Gabe

## Parameters
- Borrowing restricted: TRUE
- Item types: All
- Availability statuses: All

## Expected Results
- Only items with borrowing_restricted = TRUE should appear.
- Restricted items should appear regardless of availability status.
- Results should be ordered by item ID.

## Actual Results
- Total restricted items: 6
- Restricted books: 2
- Restricted digital media: 2
- Restricted magazines: 2
- Percentage of catalog restricted: 10%
- All six restricted items have an availability status of available.
- Restricted item IDs: 81, 82, 101, 102, 121, 122.

## Validation
- Query execution: Successful
- Restriction filtering: Correct for returned records
- Primary key ordering: Correct
- Independent completeness verification: Pending

## Output File
report_07_borrowing_restrictions.csv
