-- run after 02a_library_checks.sql
BEGIN;

-- Calculate the fee from overdue days and the membership rate.
CREATE OR REPLACE FUNCTION library.assess_late_fee(
    p_loan_id INTEGER,
    p_as_of DATE DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE)
) RETURNS NUMERIC
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_amount NUMERIC(10,2);
    v_end DATE;
    v_due DATE;
    v_rate NUMERIC(6,2);
    v_closed BOOLEAN;
    v_days INTEGER;
BEGIN
    PERFORM library.lock_writes();
    IF p_as_of IS NULL THEN RAISE EXCEPTION 'Assessment date is required' USING ERRCODE = '23514'; END IF;
    SELECT COALESCE(CAST(l.return_timestamp AT TIME ZONE 'America/Chicago' AS DATE), p_as_of),
           l.due_date, m.daily_late_fee_rate, l.return_timestamp IS NOT NULL
    INTO v_end, v_due, v_rate, v_closed
    FROM library.loan AS l
    JOIN library.client AS c ON l.client_id = c.client_id
    JOIN library.membership_type AS m ON c.membership_type_id = m.membership_type_id
    WHERE l.loan_id = p_loan_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Loan does not exist' USING ERRCODE = '23503'; END IF;
    -- Keep the amount recorded at return
    IF v_closed THEN
        SELECT amount_owed INTO v_amount FROM library.late_fee WHERE loan_id = p_loan_id;
        IF FOUND THEN RETURN v_amount; END IF;
    END IF;
    v_days := v_end - v_due;
    v_amount := CASE WHEN v_days > 0 THEN v_days * v_rate ELSE 0 END;
    UPDATE library.late_fee SET amount_owed = v_amount WHERE loan_id = p_loan_id;
    IF NOT FOUND AND (v_amount > 0 OR (v_closed AND v_end > v_due)) THEN
        INSERT INTO library.late_fee (loan_id, amount_owed) VALUES (p_loan_id, v_amount);
    END IF;
    RETURN v_amount;
END;
$$;

-- Updates after a hold or loan changes
CREATE OR REPLACE FUNCTION library.after_reservation() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.reservation_status = OLD.reservation_status THEN
        RETURN NEW;
    END IF;
    IF NEW.reservation_status = 'available' AND NOT EXISTS (
        SELECT 1 FROM library.notification WHERE reservation_id = NEW.reservation_id
    ) THEN
        INSERT INTO library.notification (client_id, reservation_id, notification_type, message)
        VALUES (NEW.client_id, NEW.reservation_id, 'reservation_available',
                'Reserved item ' || NEW.item_id || ' is available for pickup.');
    END IF;
    PERFORM library.promote_reservation(NEW.item_id);
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.after_loan() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_return_date DATE;
    v_days INTEGER;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF OLD.return_timestamp IS NOT NULL OR NEW.return_timestamp IS NULL THEN
            RETURN NEW;
        END IF;
    END IF;
    IF NEW.return_timestamp IS NULL THEN
        UPDATE library.reservation SET reservation_status = 'fulfilled'
        WHERE item_id = NEW.item_id AND client_id = NEW.client_id AND reservation_status = 'available';
    ELSE
        -- finalize any provisional fee
        v_return_date := CAST(NEW.return_timestamp AT TIME ZONE 'America/Chicago' AS DATE);
        v_days := v_return_date - NEW.due_date;
        UPDATE library.late_fee
        SET amount_owed = (
            SELECT CASE WHEN v_days > 0 THEN v_days * m.daily_late_fee_rate ELSE 0 END
            FROM library.client c JOIN library.membership_type m USING (membership_type_id)
            WHERE c.client_id = NEW.client_id
        )
        WHERE loan_id = NEW.loan_id;
        PERFORM library.assess_late_fee(NEW.loan_id, v_return_date);
    END IF;
    PERFORM library.promote_reservation(NEW.item_id);
    RETURN NEW;
END;
$$;

-- Operations called from SQL Editor
CREATE OR REPLACE FUNCTION library.checkout_item(
    p_client_id INTEGER, p_item_id INTEGER,
    p_checkout_timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP, p_due_date DATE DEFAULT NULL
) RETURNS INTEGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    IF p_checkout_timestamp IS NULL THEN RAISE EXCEPTION 'Checkout timestamp is required' USING ERRCODE = '23514'; END IF;
    -- use a 14-day loan if no due date is given
    INSERT INTO library.loan (client_id, item_id, checkout_timestamp, due_date)
    VALUES (
        p_client_id, p_item_id, p_checkout_timestamp,
        COALESCE(p_due_date, CAST(p_checkout_timestamp AT TIME ZONE 'America/Chicago' AS DATE) + 14)
    );

    RETURN (
        SELECT loan_id FROM library.loan
        WHERE item_id = p_item_id AND return_timestamp IS NULL
    );
END;
$$;

CREATE OR REPLACE FUNCTION library.return_item(
    p_loan_id INTEGER, p_return_timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
) RETURNS NUMERIC
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    IF p_return_timestamp IS NULL THEN RAISE EXCEPTION 'Return timestamp is required' USING ERRCODE = '23514'; END IF;
    UPDATE library.loan SET return_timestamp = p_return_timestamp
    WHERE loan_id = p_loan_id AND return_timestamp IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'Loan is missing or already returned' USING ERRCODE = '23514'; END IF;
    RETURN COALESCE((SELECT amount_owed FROM library.late_fee WHERE loan_id = p_loan_id), 0);
END;
$$;

CREATE OR REPLACE FUNCTION library.reserve_item(
    p_client_id INTEGER, p_item_id INTEGER,
    p_reservation_date DATE DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE)
) RETURNS INTEGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    INSERT INTO library.reservation (client_id, item_id, reservation_date)
    VALUES (p_client_id, p_item_id, p_reservation_date);
    RETURN (
        SELECT reservation_id FROM library.reservation
        WHERE client_id = p_client_id AND item_id = p_item_id
          AND reservation_status IN ('pending', 'available')
    );
END;
$$;

CREATE OR REPLACE FUNCTION library.cancel_reservation(p_reservation_id INTEGER) RETURNS VOID
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    UPDATE library.reservation SET reservation_status = 'cancelled'
    WHERE reservation_id = p_reservation_id AND reservation_status IN ('pending', 'available');
    IF NOT FOUND THEN RAISE EXCEPTION 'Reservation is missing or already completed' USING ERRCODE = '23514'; END IF;
END;
$$;

CREATE OR REPLACE FUNCTION library.pay_late_fee(p_fee_id INTEGER, p_amount NUMERIC) RETURNS NUMERIC
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    IF p_amount IS NULL OR p_amount <= 0 OR p_amount <> round(p_amount, 2) THEN
        RAISE EXCEPTION 'Payment must be positive with at most two decimal places' USING ERRCODE = '23514';
    END IF;
    UPDATE library.late_fee SET amount_paid = amount_paid + p_amount WHERE fee_id = p_fee_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Fee does not exist' USING ERRCODE = '23503'; END IF;
    RETURN (SELECT amount_owed - amount_paid FROM library.late_fee WHERE fee_id = p_fee_id);
END;
$$;

CREATE OR REPLACE FUNCTION library.generate_notifications(
    p_as_of DATE DEFAULT CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago' AS DATE)
) RETURNS INTEGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_loans INTEGER;
    v_reservations INTEGER;
BEGIN
    PERFORM library.lock_writes();
    IF p_as_of IS NULL THEN RAISE EXCEPTION 'Notification date is required' USING ERRCODE = '23514'; END IF;
    INSERT INTO library.notification (client_id, loan_id, notification_type, message, creation_timestamp)
    SELECT l.client_id, l.loan_id, CASE WHEN l.due_date < p_as_of THEN 'overdue' ELSE 'upcoming_due' END,
           'Item ' || l.item_id || ' is due on ' || l.due_date || '.',
           CAST(p_as_of AS TIMESTAMP) AT TIME ZONE 'America/Chicago'
    FROM library.loan AS l
    WHERE l.return_timestamp IS NULL AND l.due_date <= p_as_of + 3
      AND CAST(l.checkout_timestamp AT TIME ZONE 'America/Chicago' AS DATE) <= p_as_of
      -- skip repeats of the same notice on the same day
      AND NOT EXISTS (
          SELECT 1 FROM library.notification AS n
          WHERE n.loan_id = l.loan_id
            AND CAST(n.creation_timestamp AT TIME ZONE 'America/Chicago' AS DATE) = p_as_of
            AND n.notification_type = CASE WHEN l.due_date < p_as_of THEN 'overdue' ELSE 'upcoming_due' END
      );
    GET DIAGNOSTICS v_loans = ROW_COUNT;

    INSERT INTO library.notification (client_id, reservation_id, notification_type, message, creation_timestamp)
    SELECT r.client_id, r.reservation_id, 'reservation_available',
           'Reserved item ' || r.item_id || ' is available for pickup.',
           CAST(p_as_of AS TIMESTAMP) AT TIME ZONE 'America/Chicago'
    FROM library.reservation AS r
    WHERE r.reservation_status = 'available' AND r.reservation_date <= p_as_of
      AND NOT EXISTS (
          SELECT 1 FROM library.notification AS n WHERE n.reservation_id = r.reservation_id
      );
    GET DIAGNOSTICS v_reservations = ROW_COUNT;
    RETURN v_loans + v_reservations;
END;
$$;

-- Statement triggers take the lock first
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.membership_type
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.client
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.library_item
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.loan
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.late_fee
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.reservation
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();
CREATE OR REPLACE TRIGGER serialize_write
    BEFORE INSERT OR UPDATE OR DELETE ON library.notification
    FOR EACH STATEMENT EXECUTE FUNCTION library.serialize_write();

CREATE OR REPLACE TRIGGER membership_rules BEFORE UPDATE ON library.membership_type
    FOR EACH ROW EXECUTE FUNCTION library.guard_membership();
CREATE OR REPLACE TRIGGER client_rules BEFORE UPDATE ON library.client
    FOR EACH ROW EXECUTE FUNCTION library.guard_client();
CREATE OR REPLACE TRIGGER item_rules BEFORE INSERT OR UPDATE OR DELETE ON library.library_item
    FOR EACH ROW EXECUTE FUNCTION library.guard_item();
CREATE OR REPLACE TRIGGER loan_rules BEFORE INSERT OR UPDATE OR DELETE ON library.loan
    FOR EACH ROW EXECUTE FUNCTION library.guard_loan();
CREATE OR REPLACE TRIGGER loan_state AFTER INSERT OR UPDATE ON library.loan
    FOR EACH ROW EXECUTE FUNCTION library.after_loan();
CREATE OR REPLACE TRIGGER reservation_rules BEFORE INSERT OR UPDATE OR DELETE ON library.reservation
    FOR EACH ROW EXECUTE FUNCTION library.guard_reservation();
CREATE OR REPLACE TRIGGER reservation_state AFTER INSERT OR UPDATE ON library.reservation
    FOR EACH ROW EXECUTE FUNCTION library.after_reservation();
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA library FROM PUBLIC;
COMMIT;
