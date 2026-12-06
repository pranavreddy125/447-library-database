"""Transactional acceptance tests for the Part 5 PostgreSQL operations."""

import os
import subprocess
import sys
import threading
import time
import unittest
from pathlib import Path


MEMBERSHIP_ID = 990001
CLIENT_IDS = (990001, 990002, 990003)
ITEM_IDS = (990001, 990002)

FIXTURE = f"""
INSERT INTO library.membership_type
    (membership_type_id, name, borrowing_limit, daily_late_fee_rate)
VALUES ({MEMBERSHIP_ID}, 'Acceptance membership', 5, 0.50);

INSERT INTO library.client
    (client_id, first_name, last_name, phone_number, membership_type_id)
VALUES
    ({CLIENT_IDS[0]}, 'Acceptance', 'One', '555-0101', {MEMBERSHIP_ID}),
    ({CLIENT_IDS[1]}, 'Acceptance', 'Two', '555-0102', {MEMBERSHIP_ID}),
    ({CLIENT_IDS[2]}, 'Acceptance', 'Three', '555-0103', {MEMBERSHIP_ID});

INSERT INTO library.library_item
    (item_id, title, item_type, author_creator, publication_year, genre)
VALUES
    ({ITEM_IDS[0]}, 'Acceptance Item One', 'book', 'Test Author', 2025, 'Testing'),
    ({ITEM_IDS[1]}, 'Acceptance Item Two', 'book', 'Test Author', 2025, 'Testing');
"""

PSQL = ["psql", "-X", "--set=ON_ERROR_STOP=1", "--set=VERBOSITY=verbose", "-qAt"]


def psql_command(database: str) -> list[str]:
    return [*PSQL, "--dbname", database, "--command", "SET TIME ZONE 'America/Chicago'", "--file", "-"]


def run_sql(script: str, database: str, timeout: int = 20) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        psql_command(database),
        input=script,
        text=True,
        capture_output=True,
        timeout=timeout,
    )


def transaction(body: str) -> str:
    return f"BEGIN;\n{FIXTURE}\nDO $$\n{body}\n$$;\nROLLBACK;\n"


class LibraryAcceptanceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.database = os.environ.get("PGDATABASE")
        if not cls.database:
            raise RuntimeError("Set PGDATABASE to the fresh database built by build_database.py.")
        if not cls.database.startswith("part5_test_"):
            raise RuntimeError("Acceptance tests only run against a part5_test_ disposable database.")
        repository_root = Path(__file__).resolve().parents[2]
        checks_script = Path(__file__).resolve().parents[1] / "scripts" / "run_checks.py"
        try:
            subprocess.run(
                [
                    sys.executable,
                    str(checks_script),
                    "--database",
                    cls.database,
                ],
                check=True,
                capture_output=True,
                text=True,
                timeout=150,
                cwd=repository_root,
            )
        except subprocess.CalledProcessError as error:
            raise RuntimeError(
                "The seeded database must pass all 41 data checks before functional "
                f"tests run.\n{error.stdout}{error.stderr}"
            ) from error
        except subprocess.TimeoutExpired as error:
            raise RuntimeError("Seed validation timed out before the functional tests.") from error

    def assert_transaction_passes(self, body: str) -> None:
        result = run_sql(transaction(body), self.database)
        self.assertEqual(result.returncode, 0, result.stderr or result.stdout)

    def test_client_and_catalog_updates_and_catalog_create_delete(self) -> None:
        self.assert_transaction_passes(
            f"""
            BEGIN
            UPDATE library.client SET phone_number = '555-0199'
            WHERE client_id = {CLIENT_IDS[0]};
            UPDATE library.library_item SET title = 'Updated Acceptance Item'
            WHERE item_id = {ITEM_IDS[0]};
            INSERT INTO library.library_item
                (item_id, title, item_type, issue_number, publication_date)
            VALUES (990003, 'Acceptance Magazine', 'magazine', '1', DATE '2025-01-01');
            UPDATE library.library_item SET title = 'Updated Acceptance Magazine'
            WHERE item_id = 990003;
            IF NOT EXISTS (
                SELECT 1 FROM library.client
                WHERE client_id = {CLIENT_IDS[0]} AND phone_number = '555-0199'
            ) THEN RAISE EXCEPTION 'client update was not saved'; END IF;
            IF NOT EXISTS (
                SELECT 1 FROM library.library_item
                WHERE item_id = {ITEM_IDS[0]} AND title = 'Updated Acceptance Item'
            ) THEN RAISE EXCEPTION 'catalog update was not saved'; END IF;
            DELETE FROM library.library_item WHERE item_id = 990003;
            IF EXISTS (SELECT 1 FROM library.library_item WHERE item_id = 990003) THEN
                RAISE EXCEPTION 'catalog item delete failed';
            END IF;
            END;
            """
        )

    def test_checkout_availability_limits_restrictions_and_recovery(self) -> None:
        self.assert_transaction_passes(
            f"""
            DECLARE v_loan_id INTEGER;
            BEGIN
                UPDATE library.membership_type SET borrowing_limit = 1
                WHERE membership_type_id = {MEMBERSHIP_ID};
                v_loan_id := library.checkout_item(
                    {CLIENT_IDS[0]}, {ITEM_IDS[0]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                IF (SELECT availability_status FROM library.library_item
                    WHERE item_id = {ITEM_IDS[0]}) IS DISTINCT FROM 'on_loan' THEN
                    RAISE EXCEPTION 'checkout did not update availability';
                END IF;

                BEGIN
                    PERFORM library.checkout_item(
                        {CLIENT_IDS[0]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                    );
                    RAISE EXCEPTION 'borrowing limit rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;

                BEGIN
                    PERFORM library.checkout_item(
                        {CLIENT_IDS[1]}, {ITEM_IDS[0]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                    );
                    RAISE EXCEPTION 'duplicate checkout rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;

                PERFORM library.return_item(v_loan_id, CURRENT_TIMESTAMP);
                UPDATE library.client SET account_status = 'inactive'
                WHERE client_id = {CLIENT_IDS[1]};
                BEGIN
                    PERFORM library.checkout_item(
                        {CLIENT_IDS[1]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                    );
                    RAISE EXCEPTION 'inactive borrower rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;
                UPDATE library.client SET account_status = 'active'
                WHERE client_id = {CLIENT_IDS[1]};

                UPDATE library.library_item SET borrowing_restricted = TRUE
                WHERE item_id = {ITEM_IDS[1]};
                BEGIN
                    PERFORM library.checkout_item(
                        {CLIENT_IDS[1]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                    );
                    RAISE EXCEPTION 'restricted item rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;
                UPDATE library.library_item SET borrowing_restricted = FALSE
                WHERE item_id = {ITEM_IDS[1]};

                BEGIN
                    PERFORM library.checkout_item(
                        {CLIENT_IDS[1]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE - 1
                    );
                    RAISE EXCEPTION 'invalid due date rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;

                v_loan_id := library.checkout_item(
                    {CLIENT_IDS[1]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                IF v_loan_id IS NULL OR (SELECT availability_status
                    FROM library.library_item WHERE item_id = {ITEM_IDS[1]}) IS DISTINCT FROM 'on_loan' THEN
                    RAISE EXCEPTION 'valid checkout failed after rejected operations';
                END IF;
            END;
            """
        )

    def test_late_fee_assessment_payment_and_overpayment_rejection(self) -> None:
        self.assert_transaction_passes(
            f"""
            DECLARE v_loan_id INTEGER;
                    v_fee_id INTEGER;
                    v_remaining NUMERIC;
            BEGIN
                v_loan_id := library.checkout_item(
                    {CLIENT_IDS[0]}, {ITEM_IDS[0]},
                    TIMESTAMPTZ '2025-01-01 10:00:00-06', DATE '2025-01-01'
                );
                PERFORM library.return_item(
                    v_loan_id, TIMESTAMPTZ '2025-01-04 10:00:00-06'
                );
                IF (SELECT amount_owed FROM library.late_fee WHERE loan_id = v_loan_id) IS DISTINCT FROM 1.50 THEN
                    RAISE EXCEPTION 'late fee should be 3 days at $0.50/day';
                END IF;
                SELECT fee_id INTO v_fee_id FROM library.late_fee WHERE loan_id = v_loan_id;

                BEGIN
                    PERFORM library.pay_late_fee(v_fee_id, 2.00);
                    RAISE EXCEPTION 'overpayment rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;

                v_remaining := library.pay_late_fee(v_fee_id, 0.50);
                IF v_remaining IS DISTINCT FROM 1.00 THEN
                    RAISE EXCEPTION 'valid partial payment failed after overpayment rejection';
                END IF;
            END;
            """
        )

    def test_reservation_order_pickup_and_fulfillment(self) -> None:
        self.assert_transaction_passes(
            f"""
            DECLARE v_loan_id INTEGER;
                    v_first INTEGER;
                    v_second INTEGER;
                    v_next_loan INTEGER;
            BEGIN
                v_loan_id := library.checkout_item(
                    {CLIENT_IDS[0]}, {ITEM_IDS[0]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                v_first := library.reserve_item(
                    {CLIENT_IDS[1]}, {ITEM_IDS[0]}, DATE '2025-01-02'
                );
                v_second := library.reserve_item(
                    {CLIENT_IDS[2]}, {ITEM_IDS[0]}, DATE '2025-01-01'
                );
                PERFORM library.return_item(v_loan_id, CURRENT_TIMESTAMP);

                IF (SELECT reservation_status FROM library.reservation
                    WHERE reservation_id = v_second) IS DISTINCT FROM 'available' THEN
                    RAISE EXCEPTION 'earliest reservation was not promoted first';
                END IF;
                IF (SELECT availability_status FROM library.library_item
                    WHERE item_id = {ITEM_IDS[0]}) IS DISTINCT FROM 'reserved' THEN
                    RAISE EXCEPTION 'pickup reservation did not update availability';
                END IF;
                IF NOT EXISTS (
                    SELECT 1 FROM library.notification
                    WHERE reservation_id = v_second
                      AND notification_type = 'reservation_available'
                ) THEN RAISE EXCEPTION 'pickup notice was not created'; END IF;

                BEGIN
                    PERFORM library.checkout_item(
                        {CLIENT_IDS[1]}, {ITEM_IDS[0]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                    );
                    RAISE EXCEPTION 'wrong-client pickup rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;

                v_next_loan := library.checkout_item(
                    {CLIENT_IDS[2]}, {ITEM_IDS[0]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                IF (SELECT reservation_status FROM library.reservation
                    WHERE reservation_id = v_second) IS DISTINCT FROM 'fulfilled' THEN
                    RAISE EXCEPTION 'pickup checkout did not fulfill the reservation';
                END IF;
                PERFORM library.return_item(v_next_loan, CURRENT_TIMESTAMP);
                IF (SELECT reservation_status FROM library.reservation
                    WHERE reservation_id = v_first) IS DISTINCT FROM 'available' THEN
                    RAISE EXCEPTION 'next reservation was not promoted';
                END IF;
            END;
            """
        )

    def test_upcoming_overdue_notices_and_idempotent_generation(self) -> None:
        self.assert_transaction_passes(
            f"""
            DECLARE v_upcoming INTEGER;
                    v_overdue INTEGER;
                    v_created INTEGER;
            BEGIN
                INSERT INTO library.loan
                    (item_id, client_id, checkout_timestamp, due_date)
                VALUES
                    ({ITEM_IDS[0]}, {CLIENT_IDS[0]},
                     TIMESTAMPTZ '2025-04-01 10:00:00-05', DATE '2025-04-12')
                RETURNING loan_id INTO v_upcoming;
                INSERT INTO library.loan
                    (item_id, client_id, checkout_timestamp, due_date)
                VALUES
                    ({ITEM_IDS[1]}, {CLIENT_IDS[1]},
                     TIMESTAMPTZ '2025-04-01 10:00:00-05', DATE '2025-04-09')
                RETURNING loan_id INTO v_overdue;

                v_created := library.generate_notifications(DATE '2025-04-10');
                IF NOT EXISTS (
                    SELECT 1 FROM library.notification
                    WHERE loan_id = v_upcoming AND notification_type = 'upcoming_due'
                ) THEN RAISE EXCEPTION 'upcoming-due notice is missing'; END IF;
                IF NOT EXISTS (
                    SELECT 1 FROM library.notification
                    WHERE loan_id = v_overdue AND notification_type = 'overdue'
                ) THEN RAISE EXCEPTION 'overdue notice is missing'; END IF;
                IF library.generate_notifications(DATE '2025-04-10') <> 0 THEN
                    RAISE EXCEPTION 'notice generation was not idempotent';
                END IF;
            END;
            """
        )

    def test_unknown_ids_are_rejected_then_valid_checkout_recovers(self) -> None:
        self.assert_transaction_passes(
            f"""
            DECLARE v_loan_id INTEGER;
            BEGIN
                BEGIN
                    PERFORM library.checkout_item(999999, {ITEM_IDS[0]});
                    RAISE EXCEPTION 'unknown client rejection did not occur';
                EXCEPTION WHEN foreign_key_violation THEN NULL;
                END;
                BEGIN
                    PERFORM library.checkout_item({CLIENT_IDS[0]}, 999999);
                    RAISE EXCEPTION 'unknown item rejection did not occur';
                EXCEPTION WHEN foreign_key_violation THEN NULL;
                END;
                BEGIN
                    PERFORM library.return_item(999999);
                    RAISE EXCEPTION 'unknown loan rejection did not occur';
                EXCEPTION WHEN check_violation THEN NULL;
                END;
                v_loan_id := library.checkout_item(
                    {CLIENT_IDS[0]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                IF v_loan_id IS NULL THEN
                    RAISE EXCEPTION 'valid checkout failed after invalid identifiers';
                END IF;
            END;
            """
        )

    def test_concurrent_checkouts_respect_one_item_borrowing_limit(self) -> None:
        database = self.database
        setup = f"""
            BEGIN;
            INSERT INTO library.membership_type
                (membership_type_id, name, borrowing_limit, daily_late_fee_rate)
            VALUES ({MEMBERSHIP_ID}, 'Concurrent acceptance membership', 1, 0.50);
            INSERT INTO library.client
                (client_id, first_name, last_name, phone_number, membership_type_id)
            VALUES ({CLIENT_IDS[0]}, 'Concurrent', 'Client', '555-0101', {MEMBERSHIP_ID});
            INSERT INTO library.library_item
                (item_id, title, item_type, author_creator, publication_year, genre)
            VALUES
                ({ITEM_IDS[0]}, 'Concurrent Item One', 'book', 'Test Author', 2025, 'Testing'),
                ({ITEM_IDS[1]}, 'Concurrent Item Two', 'book', 'Test Author', 2025, 'Testing');
            COMMIT;
        """
        setup_result = run_sql(setup, database)
        self.assertEqual(setup_result.returncode, 0, setup_result.stderr)

        children: list[subprocess.Popen[str]] = []
        completed: dict[str, tuple[str, str] | Exception] = {}
        first_name = f"part5_first_checkout_{os.getpid()}"
        second_name = f"part5_second_checkout_{os.getpid()}"

        def communicate(
            name: str, child: subprocess.Popen[str], script: str
        ) -> None:
            try:
                completed[name] = child.communicate(script, timeout=10)
            except (OSError, ValueError, subprocess.TimeoutExpired) as error:
                completed[name] = error

        def wait_for_session(predicate: str, message: str) -> None:
            deadline = time.monotonic() + 4
            while time.monotonic() < deadline:
                result = run_sql(f"SELECT EXISTS ({predicate});", database, timeout=5)
                self.assertEqual(result.returncode, 0, result.stderr)
                if result.stdout.strip() == "t":
                    return
                time.sleep(0.05)
            self.fail(message)

        cleanup = f"""
            BEGIN;
            UPDATE library.loan SET return_timestamp = GREATEST(CURRENT_TIMESTAMP, checkout_timestamp)
            WHERE client_id = {CLIENT_IDS[0]} AND item_id IN ({ITEM_IDS[0]}, {ITEM_IDS[1]})
              AND return_timestamp IS NULL;
            DELETE FROM library.late_fee WHERE loan_id IN (
                SELECT loan_id FROM library.loan WHERE client_id = {CLIENT_IDS[0]}
            );
            DELETE FROM library.loan WHERE client_id = {CLIENT_IDS[0]};
            DELETE FROM library.library_item WHERE item_id IN ({ITEM_IDS[0]}, {ITEM_IDS[1]});
            DELETE FROM library.client WHERE client_id = {CLIENT_IDS[0]};
            DELETE FROM library.membership_type WHERE membership_type_id = {MEMBERSHIP_ID};
            COMMIT;
        """
        try:
            first_script = f"""
                SET application_name = '{first_name}';
                BEGIN;
                SELECT library.checkout_item(
                    {CLIENT_IDS[0]}, {ITEM_IDS[0]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                SELECT pg_sleep(3);
                COMMIT;
            """
            second_script = f"""
                SET application_name = '{second_name}';
                BEGIN;
                SELECT library.checkout_item(
                    {CLIENT_IDS[0]}, {ITEM_IDS[1]}, CURRENT_TIMESTAMP, CURRENT_DATE + 14
                );
                COMMIT;
            """
            first = subprocess.Popen(
                psql_command(database),
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
            )
            children.append(first)
            first_thread = threading.Thread(
                target=communicate, args=("first", first, first_script)
            )
            first_thread.start()
            wait_for_session(
                f"SELECT 1 FROM pg_stat_activity WHERE datname = current_database() "
                f"AND application_name = '{first_name}' AND wait_event = 'PgSleep'",
                "first checkout did not reach its open transaction",
            )
            second = subprocess.Popen(
                psql_command(database),
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
            )
            children.append(second)
            second_thread = threading.Thread(
                target=communicate, args=("second", second, second_script)
            )
            second_thread.start()
            wait_for_session(
                "SELECT 1 FROM pg_stat_activity AS first JOIN pg_stat_activity AS second "
                "ON first.pid = ANY(pg_blocking_pids(second.pid)) "
                f"WHERE first.application_name = '{first_name}' AND second.application_name = '{second_name}'",
                "second checkout did not wait for the first checkout",
            )
            first_thread.join(timeout=11)
            second_thread.join(timeout=11)
            self.assertFalse(first_thread.is_alive(), "first checkout process timed out")
            self.assertFalse(second_thread.is_alive(), "second checkout process timed out")
            first_result = completed["first"]
            second_result = completed["second"]
            self.assertIsInstance(first_result, tuple, repr(first_result))
            self.assertIsInstance(second_result, tuple, repr(second_result))
            self.assertEqual(first.returncode, 0, first_result[1])
            self.assertEqual(second.returncode, 3, second_result[1])
            self.assertIn("23514", second_result[1])
            self.assertIn("Membership borrowing limit reached", second_result[1])
            active_count = run_sql(
                f"SELECT count(*) FROM library.loan WHERE client_id = {CLIENT_IDS[0]} "
                "AND return_timestamp IS NULL;",
                database,
            )
            self.assertEqual(active_count.returncode, 0, active_count.stderr)
            self.assertEqual(active_count.stdout.strip(), "1")
        finally:
            for child in children:
                if child.poll() is None:
                    child.kill()
                    child.wait(timeout=5)
            cleanup_result = run_sql(cleanup, database)
            self.assertEqual(cleanup_result.returncode, 0, cleanup_result.stderr)

    def test_additional_constraint_boundaries(self) -> None:
        sql = Path(__file__).with_name("constraint_checks.sql").read_text(encoding="utf-8")
        result = run_sql(sql, self.database)
        self.assertEqual(result.returncode, 0, result.stderr)
        for number in range(1, 9):
            self.assertIn(f"S{number} PASS", result.stderr)
        self.assertEqual(result.stdout.strip(), "223")


if __name__ == "__main__":
    unittest.main(verbosity=2)
