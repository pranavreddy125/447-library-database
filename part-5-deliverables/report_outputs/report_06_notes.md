# Report 6 — Pending Reservations

**Execution date:** December 6, 2026  
**Seed load date:** Pending confirmation from Gabe

## Parameters
- As-of date: 2026-12-06
- Reservation status: pending

## Expected Results
- Only pending reservations should appear.
- Days waiting should equal the as-of date minus the reservation date.
- Reservation ID 41 should be included with 9 days waiting.
- Results should be ordered by days waiting descending, then reservation ID ascending.

## Actual Results
- Total pending reservations: 10
- Reservation IDs: 33–42
- Reservation date for all returned records: 2026-11-27
- Days waiting for all returned records: 9
- Reservation ID 41 was successfully included.

## Validation
- Query execution: Successful
- Reservation status filtering: Correct
- Date calculations: Correct
- Cross-report consistency with Report 3: Passed
- Independent completeness verification: Pending

## Limitations
The query uses currently stored reservation statuses and cannot reconstruct historical status changes.

## Output File
report_06_pending_reservations.csv
