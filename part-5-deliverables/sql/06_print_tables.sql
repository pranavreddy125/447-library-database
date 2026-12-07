-- show the name and every row of each table
SET TIME ZONE 'America/Chicago';

SELECT 'table: membership_type' AS table_name;
SELECT * FROM library.membership_type ORDER BY membership_type_id;

SELECT 'table: client' AS table_name;
SELECT * FROM library.client ORDER BY client_id;

SELECT 'table: library_item' AS table_name;
SELECT * FROM library.library_item ORDER BY item_id;

SELECT 'table: loan' AS table_name;
SELECT * FROM library.loan ORDER BY loan_id;

SELECT 'table: late_fee' AS table_name;
SELECT * FROM library.late_fee ORDER BY fee_id;

SELECT 'table: reservation' AS table_name;
SELECT * FROM library.reservation ORDER BY reservation_id;

SELECT 'table: notification' AS table_name;
SELECT * FROM library.notification ORDER BY notification_id;
