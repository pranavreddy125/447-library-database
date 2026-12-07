-- catalog search
-- leave a field empty to skip that filter
WITH search_input (title, creator, item_type) AS (
    VALUES ('dune', '', '')
)
SELECT i.item_id, i.title, i.author_creator, i.item_type, i.availability_status
FROM library.library_item i CROSS JOIN search_input s
WHERE (s.title = '' OR LOWER(i.title) LIKE '%' || LOWER(s.title) || '%')
  AND (s.creator = '' OR LOWER(i.author_creator) LIKE '%' || LOWER(s.creator) || '%')
  AND (s.item_type = '' OR i.item_type = LOWER(s.item_type))
ORDER BY i.title, i.item_id;

-- report 1 available items
-- leave type or genre empty to include all values
WITH filters (item_type, genre) AS (
    VALUES ('', '')
),
last_loans AS (
    SELECT item_id, MAX(checkout_timestamp) AS last_checkout
    FROM library.loan
    GROUP BY item_id
)
SELECT i.item_id, i.title, i.item_type, i.genre, i.borrowing_restricted,
       CAST(l.last_checkout AT TIME ZONE 'America/Chicago' AS DATE) AS last_borrowed_date
FROM library.library_item i
CROSS JOIN filters f
LEFT JOIN last_loans l ON i.item_id = l.item_id
WHERE i.availability_status = 'available'
  AND (f.item_type = '' OR i.item_type = LOWER(f.item_type))
  AND (f.genre = '' OR (i.item_type IN ('book', 'digital_media') AND LOWER(i.genre) = LOWER(f.genre)))
ORDER BY i.item_type, i.genre, i.title, i.item_id;

-- report 2 overdue items and fees
-- change as_of_date to select another day for currently open loans
WITH report_date AS (
    SELECT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE) AS as_of_date
)
SELECT l.loan_id, i.title, c.client_id, c.first_name, c.last_name, l.due_date,
       d.as_of_date - l.due_date AS days_overdue,
       (d.as_of_date - l.due_date) * m.daily_late_fee_rate AS calculated_fee
FROM library.loan l
JOIN library.library_item i ON l.item_id = i.item_id
JOIN library.client c ON l.client_id = c.client_id
JOIN library.membership_type m ON c.membership_type_id = m.membership_type_id
CROSS JOIN report_date d
WHERE l.return_timestamp IS NULL AND l.due_date < d.as_of_date
ORDER BY l.due_date, l.loan_id;

-- report 3a client borrowing history
-- use the same client id for all three client activity queries
SELECT l.loan_id, i.title, i.item_type,
       l.checkout_timestamp AT TIME ZONE 'America/Chicago' AS checkout_time,
       l.due_date, l.return_timestamp AT TIME ZONE 'America/Chicago' AS return_time
FROM library.loan l JOIN library.library_item i ON l.item_id = i.item_id
WHERE l.client_id = 19
ORDER BY l.checkout_timestamp, l.loan_id;

-- report 3b client unpaid fees
SELECT f.fee_id, l.loan_id, i.title, f.amount_owed, f.amount_paid,
       f.amount_owed - f.amount_paid AS unpaid_balance
FROM library.late_fee f
JOIN library.loan l ON f.loan_id = l.loan_id
JOIN library.library_item i ON l.item_id = i.item_id
WHERE l.client_id = 19 AND f.amount_owed > f.amount_paid
ORDER BY f.fee_id;

-- report 3c client reservations
SELECT r.reservation_id, i.title, r.reservation_date, r.reservation_status
FROM library.reservation r JOIN library.library_item i ON r.item_id = i.item_id
WHERE r.client_id = 19
ORDER BY r.reservation_date, r.reservation_id;

-- report 4 most borrowed items by current membership
WITH item_counts AS (
    SELECT m.membership_type_id, m.name, l.item_id, COUNT(*) AS loan_count
    FROM library.loan l
    JOIN library.client c ON l.client_id = c.client_id
    JOIN library.membership_type m ON c.membership_type_id = m.membership_type_id
    GROUP BY m.membership_type_id, m.name, l.item_id
)
SELECT a.name AS membership_type, a.item_id, i.title, a.loan_count
FROM item_counts a JOIN library.library_item i ON a.item_id = i.item_id
WHERE a.loan_count = (
    SELECT MAX(b.loan_count) FROM item_counts b
    WHERE b.membership_type_id = a.membership_type_id
)
ORDER BY a.name, a.item_id;

-- report 5a monthly loan count
-- replace month_start with a first-of-month date in both monthly queries
WITH report_month AS (
    SELECT CAST(DATE_TRUNC('month', CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago') AS DATE) AS month_start
)
SELECT m.month_start, COUNT(l.loan_id) AS total_loans
FROM report_month m
LEFT JOIN library.loan l
    ON l.checkout_timestamp >= (CAST(m.month_start AS TIMESTAMP) AT TIME ZONE 'America/Chicago')
   AND l.checkout_timestamp < ((m.month_start + INTERVAL '1 month') AT TIME ZONE 'America/Chicago')
GROUP BY m.month_start;

-- report 5b most popular items for the selected month
WITH report_month AS (
    SELECT CAST(DATE_TRUNC('month', CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago') AS DATE) AS month_start
),
item_counts AS (
    SELECT l.item_id, COUNT(*) AS loan_count
    FROM library.loan l CROSS JOIN report_month m
    WHERE l.checkout_timestamp >= (CAST(m.month_start AS TIMESTAMP) AT TIME ZONE 'America/Chicago')
      AND l.checkout_timestamp < ((m.month_start + INTERVAL '1 month') AT TIME ZONE 'America/Chicago')
    GROUP BY l.item_id
)
SELECT i.item_id, i.title, a.loan_count
FROM item_counts a JOIN library.library_item i ON a.item_id = i.item_id
WHERE a.loan_count = (SELECT MAX(loan_count) FROM item_counts)
ORDER BY i.item_id;

-- report 6 pending reservations
-- change as_of_date to measure days waiting for currently pending holds
WITH report_date AS (
    SELECT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE) AS as_of_date
)
SELECT r.reservation_id, i.title, c.client_id, c.first_name, c.last_name, r.reservation_date,
       d.as_of_date - r.reservation_date AS days_waiting
FROM library.reservation r
JOIN library.library_item i ON r.item_id = i.item_id
JOIN library.client c ON r.client_id = c.client_id
CROSS JOIN report_date d
WHERE r.reservation_status = 'pending' AND r.reservation_date <= d.as_of_date
ORDER BY days_waiting DESC, r.reservation_id;

-- report 7 items with borrowing restrictions
SELECT item_id, title, item_type, availability_status
FROM library.library_item
WHERE borrowing_restricted = TRUE
ORDER BY item_id;
