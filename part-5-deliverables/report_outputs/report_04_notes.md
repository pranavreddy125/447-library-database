# Report 4 — Most-Borrowed Items by Current Membership Type

**Execution date:** December 6, 2026  
**Seed load date:** Pending confirmation from Gabe

## Parameters
- Membership types: All
- Loan history: All
- Membership classification: Current client membership type
- Ranking: Highest borrowing count per membership type

## Expected Results
- Items should be grouped by current membership type.
- Only the highest-ranked items within each membership type should appear.
- All items tied for first place should be included.
- Items with different item IDs should remain separate, even if their titles match.

## Actual Results
- Premium: 12 items tied at 1 borrowing each.
- Standard: 14 items tied at 1 borrowing each.
- Student: 17 items tied at 1 borrowing each.
- Total result rows: 43.

## Validation
- Query execution: Successful
- All three membership types represented: Yes
- Tie handling: Successful based on returned results
- Independent count verification: Pending

## Output File
report_04_most_borrowed_items.csv
