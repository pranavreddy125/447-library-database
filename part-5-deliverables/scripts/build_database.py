#!/usr/bin/env python3
"""Create and populate a new, disposable Part 5 PostgreSQL database."""

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
BUILD_FILES = (
    "sql/01_schema.sql",
    "sql/02a_library_checks.sql",
    "sql/02b_library_operations.sql",
    "sql/04_seed.sql",
)
DATABASE_NAME = re.compile(r"part5_test_[a-z0-9_]{1,51}\Z")
MAINTENANCE_NAME = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,62}\Z")


def validate_test_target(database: str) -> None:
    if not DATABASE_NAME.fullmatch(database):
        raise RuntimeError(
            "The database name must start with 'part5_test_' and contain only "
            "lowercase letters, digits, or underscores."
        )
    host = os.environ.get("PGHOST", "")
    if os.environ.get("PGHOSTADDR") or os.environ.get("PGSERVICE") or not (
        "," not in host and (host in ("", "localhost", "127.0.0.1", "::1") or host.startswith("/"))
    ):
        raise RuntimeError(
            "Use a local PostgreSQL socket or loopback host and unset PGHOSTADDR and PGSERVICE."
        )


def run_psql(arguments: list[str], *, capture_output: bool = False) -> str:
    command = ["psql", "-X", "--set=ON_ERROR_STOP=1", *arguments]
    try:
        result = subprocess.run(
            command,
            check=True,
            text=True,
            capture_output=capture_output,
            timeout=120,
        )
    except FileNotFoundError as error:
        raise RuntimeError("psql was not found; install the PostgreSQL client first.") from error
    except subprocess.CalledProcessError as error:
        detail = error.stderr.strip() if error.stderr else str(error)
        raise RuntimeError(f"psql failed: {detail}") from error
    except subprocess.TimeoutExpired as error:
        raise RuntimeError("psql timed out while building the database.") from error
    return result.stdout.strip() if capture_output else ""


def build(database: str, admin_database: str) -> None:
    validate_test_target(database)
    if not MAINTENANCE_NAME.fullmatch(admin_database):
        raise RuntimeError("Use a maintenance database name such as 'postgres'.")
    if database == admin_database:
        raise RuntimeError("The target database cannot be the maintenance database.")
    for relative_path in BUILD_FILES:
        if not (ROOT / relative_path).is_file():
            raise RuntimeError(f"Required SQL file is missing: {relative_path}")

    existing = run_psql(
        [
            "--dbname",
            admin_database,
            "--tuples-only",
            "--no-align",
            "--command",
            "SELECT 1 FROM pg_database WHERE datname = "
            + "'" + database + "'",
        ],
        capture_output=True,
    )
    if existing:
        raise RuntimeError(
            f"Database {database!r} already exists. The builder never resets or "
            "drops databases; choose a new disposable database name."
        )

    run_psql(
        [
            "--dbname",
            admin_database,
            "--command",
            f'CREATE DATABASE "{database}" TEMPLATE template0 ENCODING \'UTF8\'',
        ]
    )
    print(f"Created fresh disposable database: {database}")

    for relative_path in BUILD_FILES:
        sql_path = ROOT / relative_path
        print(f"Applying {relative_path}")
        run_psql(["--dbname", database, "--file", str(sql_path)])

    print(f"Database {database!r} is built and seeded.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--database",
        required=True,
        help="new disposable database name (must start with part5_test_)",
    )
    parser.add_argument(
        "--admin-database",
        default="postgres",
        help="existing maintenance database used only to create the target (default: postgres)",
    )
    args = parser.parse_args()

    try:
        build(args.database, args.admin_database)
    except RuntimeError as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
