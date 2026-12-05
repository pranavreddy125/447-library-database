-- checks borrowing limits, item availability, and reservation rules
-- run after 01_schema.sql
BEGIN;

-- Keep simultaneous writes from using the same borrowing slot.
CREATE OR REPLACE FUNCTION library.lock_writes() RETURNS VOID
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF current_setting('transaction_isolation') NOT IN ('read committed', 'read uncommitted') THEN
        RAISE EXCEPTION 'Use READ COMMITTED for library writes' USING ERRCODE = '0A000';
    END IF;
    PERFORM pg_advisory_xact_lock(447, 5);
END;
$$;

-- Lock writes before checking borrowing limits.
CREATE OR REPLACE FUNCTION library.serialize_write() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    PERFORM library.lock_writes();
    RETURN NULL;
END;
$$;

-- Item availability and the hold queue
CREATE OR REPLACE FUNCTION library.expected_availability(p_item_id INTEGER) RETURNS TEXT
LANGUAGE sql STABLE SET search_path = pg_catalog, library AS $$
    SELECT CASE
        WHEN EXISTS (SELECT 1 FROM library.loan WHERE item_id = p_item_id AND return_timestamp IS NULL)
            THEN 'on_loan'
        WHEN EXISTS (SELECT 1 FROM library.reservation WHERE item_id = p_item_id AND reservation_status = 'available')
            THEN 'reserved'
        ELSE 'available' END;
$$;

CREATE OR REPLACE FUNCTION library.sync_item(p_item_id INTEGER) RETURNS VOID
LANGUAGE sql SET search_path = pg_catalog, library AS $$
    UPDATE library.library_item SET availability_status = library.expected_availability(p_item_id)
    WHERE item_id = p_item_id AND availability_status <> library.expected_availability(p_item_id);
$$;

CREATE OR REPLACE FUNCTION library.promote_reservation(p_item_id INTEGER) RETURNS VOID
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF library.expected_availability(p_item_id) = 'available' THEN
        -- Earlier requests go first. The ID breaks same-day ties.
        UPDATE library.reservation SET reservation_status = 'available'
        WHERE reservation_id = (
            SELECT reservation_id FROM library.reservation
            WHERE item_id = p_item_id AND reservation_status = 'pending'
            ORDER BY reservation_date, reservation_id
            FETCH FIRST 1 ROW ONLY
        );
    END IF;
    PERFORM library.sync_item(p_item_id);
END;
$$;

-- Checks that run before a row changes
CREATE OR REPLACE FUNCTION library.guard_membership() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF NEW.membership_type_id <> OLD.membership_type_id THEN
        RAISE EXCEPTION 'Membership identifiers cannot be changed' USING ERRCODE = '23514';
    END IF;
    IF NEW.daily_late_fee_rate <> OLD.daily_late_fee_rate AND EXISTS (
        SELECT 1 FROM library.client c JOIN library.loan l USING (client_id)
        WHERE c.membership_type_id = OLD.membership_type_id AND l.return_timestamp IS NULL
    ) THEN
        RAISE EXCEPTION 'Return active loans before changing their fee rate' USING ERRCODE = '23514';
    END IF;
    IF EXISTS (
        SELECT 1 FROM library.client c JOIN library.loan l USING (client_id)
        WHERE c.membership_type_id = OLD.membership_type_id AND l.return_timestamp IS NULL
        GROUP BY c.client_id HAVING count(*) > NEW.borrowing_limit
    ) THEN
        RAISE EXCEPTION 'Borrowing limit is below an existing active loan count' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_client() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF NEW.client_id <> OLD.client_id THEN
        RAISE EXCEPTION 'Client identifiers cannot be changed' USING ERRCODE = '23514';
    END IF;
    IF NEW.membership_type_id <> OLD.membership_type_id AND EXISTS (
        SELECT 1 FROM library.loan WHERE client_id = OLD.client_id AND return_timestamp IS NULL
    ) THEN
        RAISE EXCEPTION 'Return active loans before changing membership' USING ERRCODE = '23514';
    END IF;
    IF NEW.account_status <> 'active' AND EXISTS (
        SELECT 1 FROM library.reservation
        WHERE client_id = OLD.client_id AND reservation_status IN ('pending', 'available')
    ) THEN
        RAISE EXCEPTION 'Cancel open reservations before restricting an account' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_item() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF EXISTS (SELECT 1 FROM library.reservation WHERE item_id = OLD.item_id
                   AND reservation_status IN ('pending', 'available')) THEN
            RAISE EXCEPTION 'Cannot remove an item with an open reservation' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;
    IF TG_OP = 'UPDATE' AND NEW.item_id <> OLD.item_id THEN
        RAISE EXCEPTION 'Item identifiers cannot be changed' USING ERRCODE = '23514';
    END IF;
    IF NEW.availability_status <> library.expected_availability(NEW.item_id) THEN
        RAISE EXCEPTION 'Availability must match loan/reservation records' USING ERRCODE = '23514';
    END IF;
    IF NEW.borrowing_restricted AND EXISTS (
        SELECT 1 FROM library.reservation WHERE item_id = NEW.item_id
        AND reservation_status IN ('pending', 'available')
    ) THEN
        RAISE EXCEPTION 'Cancel open reservations before restricting an item' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_loan() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
DECLARE
    v_limit INTEGER;
    v_status TEXT;
    v_restricted BOOLEAN;
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.return_timestamp IS NULL THEN
            RAISE EXCEPTION 'Return the item instead of deleting an active loan' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW.loan_id <> OLD.loan_id OR NEW.item_id <> OLD.item_id OR NEW.client_id <> OLD.client_id
           OR NEW.checkout_timestamp <> OLD.checkout_timestamp OR NEW.due_date <> OLD.due_date
           OR (OLD.return_timestamp IS NOT NULL AND
               (NEW.return_timestamp IS NULL OR NEW.return_timestamp <> OLD.return_timestamp)) THEN
            RAISE EXCEPTION 'Loan identity and dates are fixed; only the first return may be recorded' USING ERRCODE = '23514';
        END IF;
        RETURN NEW;
    END IF;
    SELECT c.account_status, m.borrowing_limit INTO v_status, v_limit
    FROM library.client AS c
    JOIN library.membership_type AS m ON c.membership_type_id = m.membership_type_id
    WHERE c.client_id = NEW.client_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Client does not exist' USING ERRCODE = '23503';
    END IF;
    SELECT borrowing_restricted INTO v_restricted FROM library.library_item WHERE item_id = NEW.item_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Item does not exist' USING ERRCODE = '23503';
    END IF;
    IF v_status <> 'active' OR v_restricted THEN
        RAISE EXCEPTION 'Client or item is not eligible for borrowing' USING ERRCODE = '23514';
    END IF;
    IF NEW.return_timestamp IS NULL THEN
        IF EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND return_timestamp IS NULL) THEN
            RAISE EXCEPTION 'Item already has an active loan' USING ERRCODE = '23514';
        END IF;
        IF (SELECT count(*) FROM library.loan WHERE client_id = NEW.client_id AND return_timestamp IS NULL) >= v_limit THEN
            RAISE EXCEPTION 'Membership borrowing limit reached' USING ERRCODE = '23514';
        END IF;
        -- only the client with the hold can check it out
        IF EXISTS (
            SELECT 1 FROM library.reservation
            WHERE item_id = NEW.item_id AND reservation_status = 'available' AND client_id <> NEW.client_id
        ) THEN
            RAISE EXCEPTION 'Item is held for another client' USING ERRCODE = '23514';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION library.guard_reservation() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = pg_catalog, library AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.reservation_status IN ('pending', 'available') THEN
            RAISE EXCEPTION 'Cancel the reservation instead of deleting it' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;
    IF TG_OP = 'INSERT' THEN
        IF NEW.reservation_status <> 'pending' THEN
            RAISE EXCEPTION 'A reservation must start pending' USING ERRCODE = '23514';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM library.client WHERE client_id = NEW.client_id AND account_status = 'active')
           OR NOT EXISTS (SELECT 1 FROM library.library_item WHERE item_id = NEW.item_id AND NOT borrowing_restricted) THEN
            RAISE EXCEPTION 'Client or item is not eligible for reservation' USING ERRCODE = '23514';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM library.library_item
            WHERE item_id = NEW.item_id AND availability_status IN ('on_loan', 'reserved')
        ) THEN
            RAISE EXCEPTION 'Reserve an item on loan or awaiting pickup' USING ERRCODE = '23514';
        END IF;
        IF EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND client_id = NEW.client_id AND return_timestamp IS NULL) THEN
            RAISE EXCEPTION 'Cannot reserve an item you currently have on loan' USING ERRCODE = '23514';
        END IF;
        RETURN NEW;
    END IF;
    IF NEW.reservation_id <> OLD.reservation_id OR NEW.client_id <> OLD.client_id
       OR NEW.item_id <> OLD.item_id OR NEW.reservation_date <> OLD.reservation_date THEN
        RAISE EXCEPTION 'Reservation identity and request date cannot change' USING ERRCODE = '23514';
    END IF;
    IF NEW.reservation_status = OLD.reservation_status THEN RETURN NEW; END IF;
    IF OLD.reservation_status IN ('cancelled', 'fulfilled') THEN
        RAISE EXCEPTION 'A completed reservation cannot be reopened' USING ERRCODE = '23514';
    END IF;
    IF NEW.reservation_status = 'cancelled' THEN RETURN NEW; END IF;
    IF OLD.reservation_status = 'pending' AND NEW.reservation_status = 'available'
       AND NOT EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND return_timestamp IS NULL) THEN
        IF NEW.reservation_id = (
            SELECT reservation_id FROM library.reservation
            WHERE item_id = NEW.item_id AND reservation_status = 'pending'
            ORDER BY reservation_date, reservation_id
            FETCH FIRST 1 ROW ONLY
        ) THEN
            RETURN NEW;
        END IF;
    END IF;
    IF OLD.reservation_status = 'available' AND NEW.reservation_status = 'fulfilled'
       AND EXISTS (SELECT 1 FROM library.loan WHERE item_id = NEW.item_id AND client_id = NEW.client_id AND return_timestamp IS NULL) THEN
        RETURN NEW;
    END IF;
    RAISE EXCEPTION 'Invalid reservation transition' USING ERRCODE = '23514';
END;
$$;

REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA library FROM PUBLIC;
COMMIT;
