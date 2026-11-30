from pathlib import Path

sql = []

# Validate table record counts
sql.append("""
SELECT 'membership_type' AS table_name, COUNT(*) AS total
FROM library.membership_type
UNION ALL
SELECT 'client', COUNT(*) FROM library.client
UNION ALL
SELECT 'library_item', COUNT(*) FROM library.library_item
UNION ALL
SELECT 'loan', COUNT(*) FROM library.loan
UNION ALL
SELECT 'reservation', COUNT(*) FROM library.reservation
UNION ALL
SELECT 'late_fee', COUNT(*) FROM library.late_fee
UNION ALL
SELECT 'notification', COUNT(*) FROM library.notification;
""")

# Validate library item types
sql.append("""
SELECT
    item_type,
    COUNT(*) AS total,
    CASE
        WHEN COUNT(*) >= 20 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_result
FROM library.library_item
GROUP BY item_type;
""")

# Validate client account statuses
sql.append("""
SELECT account_status, COUNT(*) AS total
FROM library.client
GROUP BY account_status;
""")

# Validate borrowing restrictions
sql.append("""
SELECT item_type, borrowing_restricted, COUNT(*) AS total
FROM library.library_item
GROUP BY item_type, borrowing_restricted
ORDER BY item_type, borrowing_restricted;
""")

# Validate loan scenarios
sql.append("""
SELECT
    CASE
        WHEN return_timestamp IS NOT NULL THEN
            CASE
                WHEN (return_timestamp AT TIME ZONE 'America/Chicago')::date <= due_date
                THEN 'Returned on time'
                ELSE 'Returned late'
            END
        WHEN due_date < (CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date
            THEN 'Overdue'
        WHEN due_date <= (CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date + 3
            THEN 'Due soon'
        ELSE 'Currently borrowed'
    END AS loan_status,
    COUNT(*) AS total
FROM library.loan
GROUP BY loan_status;
""")

# Validate reservation statuses
sql.append("""
SELECT reservation_status, COUNT(*) AS total
FROM library.reservation
GROUP BY reservation_status;
""")

# Validate late-fee payments
sql.append("""
SELECT
    CASE
        WHEN amount_paid = amount_owed THEN 'Fully paid'
        WHEN amount_paid = 0 THEN 'Unpaid'
        ELSE 'Partially paid'
    END AS payment_status,
    COUNT(*) AS total
FROM library.late_fee
GROUP BY payment_status;
""")

# Validate notification types
sql.append("""
SELECT notification_type, COUNT(*) AS total
FROM library.notification
GROUP BY notification_type;
""")

# Check for multiple active loans on the same item
sql.append("""
SELECT item_id, COUNT(*) AS active_loans
FROM library.loan
WHERE return_timestamp IS NULL
GROUP BY item_id
HAVING COUNT(*) > 1;
""")

# Check for restricted items being borrowed
sql.append("""
SELECT l.loan_id, l.item_id
FROM library.loan l
JOIN library.library_item i ON l.item_id = i.item_id
WHERE i.borrowing_restricted = TRUE
AND l.return_timestamp IS NULL;
""")

# Check client borrowing limits
sql.append("""
SELECT c.client_id, m.borrowing_limit,
       COUNT(l.loan_id) AS active_loans
FROM library.client c
JOIN library.membership_type m
    ON c.membership_type_id = m.membership_type_id
JOIN library.loan l ON c.client_id = l.client_id
WHERE l.return_timestamp IS NULL
GROUP BY c.client_id, m.borrowing_limit
HAVING COUNT(l.loan_id) > m.borrowing_limit;
""")

# Check for invalid late-fee payments
sql.append("""
SELECT fee_id, amount_owed, amount_paid
FROM library.late_fee
WHERE amount_owed < 0
OR amount_paid < 0
OR amount_paid > amount_owed;
""")

# Consolidated validation report
sql.append("""
WITH checks AS (
    SELECT 'Membership types' AS validation_check,
           3 AS expected, COUNT(*) AS actual
    FROM library.membership_type

    UNION ALL
    SELECT 'Clients', 50, COUNT(*)
    FROM library.client

    UNION ALL
    SELECT 'Books', 20, COUNT(*)
    FROM library.library_item
    WHERE item_type = 'book'

    UNION ALL
    SELECT 'Digital media', 20, COUNT(*)
    FROM library.library_item
    WHERE item_type = 'digital_media'

    UNION ALL
    SELECT 'Magazines', 20, COUNT(*)
    FROM library.library_item
    WHERE item_type = 'magazine'

    UNION ALL
    SELECT 'Loans', 43, COUNT(*)
    FROM library.loan

    UNION ALL
    SELECT 'Reservations', 20, COUNT(*)
    FROM library.reservation

    UNION ALL
    SELECT 'Late fees', 15, COUNT(*)
    FROM library.late_fee

    UNION ALL
    SELECT 'Notifications', 32, COUNT(*)
    FROM library.notification
    UNION ALL
    SELECT 'Duplicate active loans', 0, COUNT(*)
    FROM (
        SELECT item_id
        FROM library.loan
        WHERE return_timestamp IS NULL
        GROUP BY item_id
        HAVING COUNT(*) > 1
    ) AS duplicates

    UNION ALL
    SELECT 'Restricted item violations', 0, COUNT(*)
    FROM library.loan l
    JOIN library.library_item i ON l.item_id = i.item_id
    WHERE i.borrowing_restricted = TRUE
    AND l.return_timestamp IS NULL

    UNION ALL
    SELECT 'Borrowing limit violations', 0, COUNT(*)
    FROM (
        SELECT c.client_id
        FROM library.client c
        JOIN library.membership_type m
            ON c.membership_type_id = m.membership_type_id
        JOIN library.loan l ON c.client_id = l.client_id
        WHERE l.return_timestamp IS NULL
        GROUP BY c.client_id, m.borrowing_limit
        HAVING COUNT(*) > m.borrowing_limit
    ) AS violations

    UNION ALL
    SELECT 'Invalid fee payments', 0, COUNT(*)
    FROM library.late_fee
    WHERE amount_owed < 0
    OR amount_paid < 0
    OR amount_paid > amount_owed

    UNION ALL
    SELECT 'Active clients', 40, COUNT(*)
    FROM library.client
    WHERE account_status = 'active'

    UNION ALL
    SELECT 'Inactive clients', 5, COUNT(*)
    FROM library.client
    WHERE account_status = 'inactive'

    UNION ALL
    SELECT 'Restricted clients', 5, COUNT(*)
    FROM library.client
    WHERE account_status = 'restricted'

    UNION ALL
    SELECT 'Restricted items', 6, COUNT(*)
    FROM library.library_item
    WHERE borrowing_restricted = TRUE

    UNION ALL
    SELECT 'Active loans', 16, COUNT(*)
    FROM library.loan
    WHERE return_timestamp IS NULL

    UNION ALL
    SELECT 'Returned loans', 27, COUNT(*)
    FROM library.loan
    WHERE return_timestamp IS NOT NULL

    UNION ALL
    SELECT 'Pending reservations', 10, COUNT(*)
    FROM library.reservation
    WHERE reservation_status = 'pending'

    UNION ALL
    SELECT 'Available reservations', 4, COUNT(*)
    FROM library.reservation
    WHERE reservation_status = 'available'

    UNION ALL
    SELECT 'Fulfilled reservations', 3, COUNT(*)
    FROM library.reservation
    WHERE reservation_status = 'fulfilled'

    UNION ALL
    SELECT 'Cancelled reservations', 3, COUNT(*)
    FROM library.reservation
    WHERE reservation_status = 'cancelled'

    UNION ALL
    SELECT 'Fully paid fees', 5, COUNT(*)
    FROM library.late_fee
    WHERE amount_paid = amount_owed

    UNION ALL
    SELECT 'Partially paid fees', 5, COUNT(*)
    FROM library.late_fee
    WHERE amount_paid > 0 AND amount_paid < amount_owed

    UNION ALL
    SELECT 'Unpaid fees', 5, COUNT(*)
    FROM library.late_fee
    WHERE amount_paid = 0 AND amount_owed > 0

    UNION ALL
    SELECT 'Upcoming due notifications', 10, COUNT(*)
    FROM library.notification
    WHERE notification_type = 'upcoming_due'

    UNION ALL
    SELECT 'Overdue notifications', 15, COUNT(*)
    FROM library.notification
    WHERE notification_type = 'overdue'

    UNION ALL
    SELECT 'Reservation notifications', 7, COUNT(*)
    FROM library.notification
    WHERE notification_type = 'reservation_available'

    UNION ALL
    SELECT 'Invalid loan references', 0, COUNT(*)
    FROM library.loan l
    LEFT JOIN library.client c ON l.client_id = c.client_id
    LEFT JOIN library.library_item i ON l.item_id = i.item_id
    WHERE c.client_id IS NULL OR i.item_id IS NULL

    UNION ALL
    SELECT 'Invalid reservation references', 0, COUNT(*)
    FROM library.reservation r
    LEFT JOIN library.client c ON r.client_id = c.client_id
    LEFT JOIN library.library_item i ON r.item_id = i.item_id
    WHERE c.client_id IS NULL OR i.item_id IS NULL

    UNION ALL
    SELECT 'Invalid late fee references', 0, COUNT(*)
    FROM library.late_fee f
    LEFT JOIN library.loan l ON f.loan_id = l.loan_id
    WHERE l.loan_id IS NULL

    UNION ALL
    SELECT 'Invalid notification references', 0, COUNT(*)
    FROM library.notification n
    LEFT JOIN library.client c ON n.client_id = c.client_id
    LEFT JOIN library.loan l ON n.loan_id = l.loan_id
        AND n.client_id = l.client_id
    LEFT JOIN library.reservation r
        ON n.reservation_id = r.reservation_id
        AND n.client_id = r.client_id
    WHERE c.client_id IS NULL
    OR (n.loan_id IS NOT NULL AND l.loan_id IS NULL)
    OR (n.reservation_id IS NOT NULL AND r.reservation_id IS NULL)

    UNION ALL
    SELECT 'Invalid membership references', 0, COUNT(*)
    FROM library.client c
    LEFT JOIN library.membership_type m
        ON c.membership_type_id = m.membership_type_id
    WHERE m.membership_type_id IS NULL

    UNION ALL
    SELECT 'Invalid due dates', 0, COUNT(*)
    FROM library.loan
    WHERE due_date <
        (checkout_timestamp AT TIME ZONE 'America/Chicago')::date

    UNION ALL
    SELECT 'Invalid return dates', 0, COUNT(*)
    FROM library.loan
    WHERE return_timestamp < checkout_timestamp

    UNION ALL
    SELECT 'Incorrect returned loan fees', 0, COUNT(*)
    FROM library.loan l
    JOIN library.client c ON l.client_id = c.client_id
    JOIN library.membership_type m
        ON c.membership_type_id = m.membership_type_id
    LEFT JOIN library.late_fee f ON l.loan_id = f.loan_id
    WHERE l.return_timestamp IS NOT NULL
    AND (l.return_timestamp AT TIME ZONE 'America/Chicago')::date > l.due_date
    AND (
        f.fee_id IS NULL
        OR f.amount_owed <>
            ((l.return_timestamp AT TIME ZONE 'America/Chicago')::date
            - l.due_date) * m.daily_late_fee_rate
    )

    UNION ALL
    SELECT 'On-time returns with fees', 0, COUNT(*)
    FROM library.loan l
    JOIN library.late_fee f ON l.loan_id = f.loan_id
    WHERE l.return_timestamp IS NOT NULL
    AND (l.return_timestamp AT TIME ZONE 'America/Chicago')::date <= l.due_date

    UNION ALL
    SELECT 'Incorrect item availability', 0, COUNT(*)
    FROM library.library_item i
    WHERE i.availability_status <>
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM library.loan l
                WHERE l.item_id = i.item_id
                AND l.return_timestamp IS NULL
            ) THEN 'on_loan'

            WHEN EXISTS (
                SELECT 1
                FROM library.reservation r
                WHERE r.item_id = i.item_id
                AND r.reservation_status = 'available'
            ) THEN 'reserved'

            ELSE 'available'
        END

    UNION ALL
    SELECT 'Missing reservation notifications', 0, COUNT(*)
    FROM library.reservation r
    WHERE r.reservation_status = 'available'
    AND NOT EXISTS (
        SELECT 1
        FROM library.notification n
        WHERE n.reservation_id = r.reservation_id
        AND n.client_id = r.client_id
        AND n.notification_type = 'reservation_available'
    )

    UNION ALL
    SELECT 'Fulfilled reservations without loans', 0, COUNT(*)
    FROM library.reservation r
    WHERE r.reservation_status = 'fulfilled'
    AND NOT EXISTS (
        SELECT 1
        FROM library.loan l
        WHERE l.item_id = r.item_id
        AND l.client_id = r.client_id
        AND (l.checkout_timestamp AT TIME ZONE 'America/Chicago')::date
            >= r.reservation_date
    )
)
SELECT validation_check, expected, actual,
    CASE
        WHEN actual = expected THEN 'PASS'
        ELSE 'FAIL'
    END AS result
FROM checks;
""")

# Generate validation SQL file
output_path = Path(__file__).resolve().parent.parent / "evidence" / "data_validation" / "validation_queries.sql"

output_path.parent.mkdir(parents=True, exist_ok=True)

output_path.write_text("\n".join(sql), encoding="utf-8")

print("Validation SQL generated successfully!")