# Report 5 — Monthly Loan Count and Popular Items

**Execution date:** December 6, 2026  
**Seed load date:** Pending confirmation from Gabe

## Parameters
- Selected month: 2026-11-01
- Time zone: America/Chicago
- Start boundary: November 1, inclusive
- End boundary: December 1, exclusive

## Expected Results
- November loan count: 23, based on the independent monthly count query.
- Only items borrowed during the selected month should be considered.
- All items tied for first place should be returned.

## Actual Results
- Total monthly loans: 23
- Most popular items:
  - Jurassic Park (item ID 88): 2 loans
  - Sports Illustrated (item ID 110): 2 loans
  - Wired (item ID 112): 2 loans
- All three items received popularity rank 1.

## Validation
- Query execution: Successful
- Monthly loan count: Matches expected result
- Tie handling: Successful based on returned results
- No-matches test: Pending
- Month-boundary test: Pending

## Output Files
- report_05a_monthly_loan_count.csv
- report_05b_monthly_popular_items.csv
