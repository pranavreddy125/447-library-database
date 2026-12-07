# Report 2 — Overdue Items and Fees

**Execution date:** December 6, 2026  
**Seed load date:** Pending confirmation from Gabe

## Parameters
- As-of date: 2026-12-06
- Time zone: America/Chicago

## Expected Results
- Only loans overdue as of the selected date should appear.
- Each record should include the responsible client, item, due date, and recorded fees.
- Overdue loans without recorded fees should still appear.
- Days overdue should equal the as-of date minus the due date.

## Actual Results
- Total overdue loans: 10
- Loans with recorded fees: 5
- Loans with zero recorded fees: 5
- Total recorded fees: $3.90
- Total paid fees: $0.00
- Total unpaid fees: $3.90
- Five loans are 14 days overdue.
- Five loans are 6 days overdue.

## Validation
- Query execution: Successful
- Date calculations: Correct
- Loans without fees included: Yes
- Independent count verification: Pending

## Limitations
Fees reflect stored database balances rather than dynamically calculated late fees or historical payment balances.

## Output File
report_02_overdue_items.csv
