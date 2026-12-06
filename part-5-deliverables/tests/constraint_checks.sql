-- additional constraint checks on a disposable seeded database
BEGIN;
DO $$
DECLARE
    v_item INTEGER;
    v_free_item INTEGER;
    v_client INTEGER;
    v_msg TEXT;
BEGIN
    -- S1. An item that is currently on loan cannot be removed from the catalog.
    SELECT item_id INTO v_item FROM library.loan WHERE return_timestamp IS NULL ORDER BY loan_id LIMIT 1;
    BEGIN
        DELETE FROM library.library_item WHERE item_id = v_item;
        RAISE EXCEPTION 'S1 FAIL: on-loan item % was deleted', v_item;
    EXCEPTION WHEN foreign_key_violation OR check_violation THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE 'S1 PASS: delete of on-loan item % rejected (%)', v_item, v_msg;
    END;

    -- S2. An item with a pending or available reservation cannot be removed.
    SELECT item_id INTO v_item FROM library.reservation
    WHERE reservation_status IN ('pending', 'available') ORDER BY reservation_id LIMIT 1;
    BEGIN
        DELETE FROM library.library_item WHERE item_id = v_item;
        RAISE EXCEPTION 'S2 FAIL: reserved item % was deleted', v_item;
    EXCEPTION WHEN foreign_key_violation OR check_violation THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE 'S2 PASS: delete of reserved item % rejected (%)', v_item, v_msg;
    END;

    -- S3. A reservation is only for unavailable items: reserving an available item is rejected.
    SELECT item_id INTO v_free_item FROM library.library_item
    WHERE availability_status = 'available' AND NOT borrowing_restricted ORDER BY item_id LIMIT 1;
    SELECT client_id INTO v_client FROM library.client WHERE account_status = 'active' ORDER BY client_id LIMIT 1;
    BEGIN
        PERFORM library.reserve_item(v_client, v_free_item);
        RAISE EXCEPTION 'S3 FAIL: available item % was reserved', v_free_item;
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE 'S3 PASS: reservation of available item % rejected (%)', v_free_item, v_msg;
    END;

    -- S4. Unexpected input: a blank client name violates the nonblank CHECK.
    BEGIN
        INSERT INTO library.client (first_name, last_name, phone_number, membership_type_id)
        VALUES ('   ', 'Blank', '555-0000', 1);
        RAISE EXCEPTION 'S4 FAIL: blank first name accepted';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'S4 PASS: blank first name rejected';
    END;

    -- S5. Unexpected input: an account status outside the allowed domain is rejected.
    BEGIN
        UPDATE library.client SET account_status = 'banned' WHERE client_id = v_client;
        RAISE EXCEPTION 'S5 FAIL: invalid account status accepted';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'S5 PASS: invalid account status rejected';
    END;

    -- S6. Unexpected input: a magazine row with an author fails the item-type field rule.
    BEGIN
        INSERT INTO library.library_item (title, item_type, author_creator, issue_number, publication_date)
        VALUES ('Bad Magazine', 'magazine', 'Someone', '1', DATE '2026-01-01');
        RAISE EXCEPTION 'S6 FAIL: magazine with author accepted';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'S6 PASS: magazine with author rejected';
    END;

    -- S7. Unexpected input: a negative payment is rejected.
    BEGIN
        PERFORM library.pay_late_fee((SELECT min(fee_id) FROM library.late_fee), -1.00);
        RAISE EXCEPTION 'S7 FAIL: negative payment accepted';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'S7 PASS: negative payment rejected';
    END;

    -- S8. Valid work still succeeds after the rejections above: a normal catalog update.
    UPDATE library.library_item SET title = title || ' (rev)' WHERE item_id = v_free_item;
    IF NOT FOUND THEN RAISE EXCEPTION 'S8 FAIL: valid update failed'; END IF;
    RAISE NOTICE 'S8 PASS: valid catalog update succeeded after rejected operations';
END;
$$;
ROLLBACK;

-- Confirms the rollback left the seed unchanged (expected 223).
SELECT (SELECT count(*) FROM library.membership_type) + (SELECT count(*) FROM library.client)
     + (SELECT count(*) FROM library.library_item) + (SELECT count(*) FROM library.loan)
     + (SELECT count(*) FROM library.late_fee) + (SELECT count(*) FROM library.reservation)
     + (SELECT count(*) FROM library.notification) AS total_rows_after_rollback;
