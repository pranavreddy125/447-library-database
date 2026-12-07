# Report 3 — Client Activity

**Execution date:** December 6, 2026  
**Seed load date:** Pending confirmation from Gabe

## Parameters
- Client ID: 73
- Client name: Mia Hall

## Expected Results
Based on the independent client activity count query:
- Borrowing history: 1 row
- Unpaid fees: 1 row
- Reservations: 1 row
- Unpaid fee balance should be positive.

## Actual Results

### Borrowing History
- Loan ID: 67
- Item: The Last Dance
- Item type: digital_media
- Checkout date: 2026-10-29
- Due date: 2026-11-12
- Return date: 2026-11-18

### Unpaid Fees
- Fee ID: 26
- Amount owed: $0.60
- Amount paid: $0.30
- Unpaid balance: $0.30

### Reservations
- Reservation ID: 41
- Item: Atomic Habits
- Reservation date: 2026-11-27
- Status: pending

## Validation
- All three queries executed successfully.
- Expected and actual row counts match.
- Unpaid fee calculation is correct.
- Additional edge-case testing is pending.

## Output Files
- report_03a_borrowing_history.csv
- report_03b_unpaid_fees.csv
- report_03c_reservations.csv
