\set ON_ERROR_STOP on
\pset pager off

BEGIN;

DO $$
BEGIN
    IF current_database() NOT IN ('part6_demo', 'part5_test_part6_ta') THEN
        RAISE EXCEPTION 'Run this script in part6_demo or part5_test_part6_ta.';
    END IF;
END;
$$;

\echo '1. Show the starting item and the restricted item'
SELECT item_id, title, availability_status, borrowing_restricted
FROM library.library_item
WHERE item_id IN (3, 19)
ORDER BY item_id;

\if :{?demo_pause}
\prompt 'Press Enter to attempt the restricted checkout. ' advance
\endif

\echo '2. Try to check out the restricted item'
DO $$
BEGIN
    PERFORM library.checkout_item(2, 19);
    RAISE EXCEPTION 'Expected the restricted checkout to fail.';
EXCEPTION WHEN check_violation THEN
    IF SQLERRM <> 'Client or item is not eligible for borrowing' THEN
        RAISE;
    END IF;
    RAISE NOTICE 'Expected rejection: %', SQLERRM;
END;
$$;

\if :{?demo_pause}
\prompt 'Press Enter to check out The Hobbit and place a hold. ' advance
\endif

\echo '3. Check out The Hobbit and put a second borrower in the hold queue'
SELECT library.checkout_item(
    2, 3, TIMESTAMPTZ '2026-01-05 10:00:00-06', DATE '2026-01-19'
) AS demo_loan_id \gset

SELECT library.reserve_item(3, 3, DATE '2026-01-20') AS demo_reservation_id \gset

SELECT i.title, i.availability_status, l.loan_id, l.client_id,
       l.due_date, r.reservation_status
FROM library.loan AS l
JOIN library.library_item AS i USING (item_id)
JOIN library.reservation AS r ON r.reservation_id = :demo_reservation_id
WHERE l.loan_id = :demo_loan_id;

\if :{?demo_pause}
\prompt 'Press Enter to return the item three days late. ' advance
\endif

\echo '4. Return it and show the fee, pickup status, and notice'
SELECT library.return_item(
    :demo_loan_id, TIMESTAMPTZ '2026-01-22 10:00:00-06'
) AS fee_charged;

SELECT (l.return_timestamp AT TIME ZONE 'America/Chicago')::date - l.due_date AS days_late,
       m.daily_late_fee_rate AS daily_rate, f.amount_owed,
       i.availability_status, r.reservation_status, n.notification_type
FROM library.loan AS l
JOIN library.library_item AS i USING (item_id)
JOIN library.client AS c ON c.client_id = l.client_id
JOIN library.membership_type AS m ON m.membership_type_id = c.membership_type_id
JOIN library.late_fee AS f ON f.loan_id = l.loan_id
JOIN library.reservation AS r ON r.reservation_id = :demo_reservation_id
JOIN library.notification AS n ON n.reservation_id = r.reservation_id
WHERE l.loan_id = :demo_loan_id;

ROLLBACK;
