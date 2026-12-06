#!/usr/bin/env python3
"""Run the seed validation SQL and save a reproducibility/evidence report."""

import argparse
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
VALIDATION_SQL = ROOT / "evidence" / "data_validation" / "validation_queries.sql"
EXPECTED_COUNTS = {
    "membership_type": 3,
    "client": 50,
    "library_item": 60,
    "loan": 43,
    "late_fee": 15,
    "reservation": 20,
    "notification": 32,
}


def psql(arguments: list[str], *, sql: str | None = None) -> str:
    try:
        result = subprocess.run(
            ["psql", "-X", "--set=ON_ERROR_STOP=1", *arguments],
            input=sql,
            text=True,
            capture_output=True,
            check=True,
            timeout=120,
        )
    except FileNotFoundError as error:
        raise RuntimeError("psql was not found; install the PostgreSQL client first.") from error
    except subprocess.CalledProcessError as error:
        detail = error.stderr.strip() if error.stderr else str(error)
        raise RuntimeError(f"psql failed: {detail}") from error
    except subprocess.TimeoutExpired as error:
        raise RuntimeError("psql timed out while running the data checks.") from error
    return result.stdout


def git_commit() -> str:
    try:
        result = subprocess.run(
            ["git", "-C", str(REPOSITORY), "rev-parse", "HEAD"],
            check=True,
            capture_output=True,
            text=True,
            timeout=10,
        )
    except (FileNotFoundError, subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
        raise RuntimeError(f"Unable to record the tested Git commit: {error}") from error
    return result.stdout.strip()


def git_worktree_state() -> str:
    try:
        result = subprocess.run(
            ["git", "-C", str(REPOSITORY), "status", "--porcelain"],
            check=True,
            capture_output=True,
            text=True,
            timeout=10,
        )
    except (FileNotFoundError, subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
        raise RuntimeError(f"Unable to record the Git worktree state: {error}") from error
    return "dirty" if result.stdout.strip() else "clean"


def parse_results(output: str) -> tuple[dict[str, int], list[tuple[str, str, str, str]]]:
    counts: dict[str, int] = {}
    checks: list[tuple[str, str, str, str]] = []
    for line in output.splitlines():
        fields = line.split("\t")
        if len(fields) == 2 and fields[0] in EXPECTED_COUNTS:
            try:
                counts[fields[0]] = int(fields[1])
            except ValueError:
                continue
        elif (
            len(fields) == 4
            and fields[1].isdigit()
            and fields[2].isdigit()
            and fields[3] in {"PASS", "FAIL"}
        ):
            checks.append((fields[0], fields[1], fields[2], fields[3]))
    return counts, checks


def run(database: str, output_path: Path) -> bool:
    if not VALIDATION_SQL.is_file():
        raise RuntimeError(f"Validation SQL is missing: {VALIDATION_SQL}")

    version = psql(
        ["--dbname", database, "--tuples-only", "--no-align", "--command",
         "SELECT current_setting('server_version')"]
    ).strip()
    started = time.perf_counter()
    validation_output = psql(
        [
            "--dbname",
            database,
            "--quiet",
            "--no-align",
            "--tuples-only",
            "--field-separator",
            "\t",
            "--file",
            str(VALIDATION_SQL),
        ]
    )
    elapsed = time.perf_counter() - started
    counts, checks = parse_results(validation_output)
    count_total = sum(counts.values())
    passed = sum(check[3] == "PASS" for check in checks)
    failed = sum(check[3] == "FAIL" for check in checks)
    count_ok = counts == EXPECTED_COUNTS and count_total == 223
    checks_ok = len(checks) == 41 and passed == 41 and failed == 0

    report = [
        "Part 5 reproducible seed validation",
        f"Run timestamp (UTC): {datetime.now(timezone.utc).isoformat()}",
        f"Database: {database}",
        f"PostgreSQL server version: {version}",
        f"Tested Git commit: {git_commit()}",
        f"Git worktree state: {git_worktree_state()}",
        "Expected row counts: " + ", ".join(
            f"{table}={count}" for table, count in EXPECTED_COUNTS.items()
        ),
        "Actual row counts: " + ", ".join(
            f"{table}={counts.get(table, 'MISSING')}" for table in EXPECTED_COUNTS
        ),
        f"Total rows: {count_total} (expected 223)",
        f"Data checks: {passed} passed, {failed} failed (expected 41 passing checks)",
        f"Validation SQL elapsed time: {elapsed:.6f} seconds",
        f"Overall result: {'PASS' if count_ok and checks_ok else 'FAIL'}",
        "",
        "Complete output from evidence/data_validation/validation_queries.sql:",
        validation_output.rstrip(),
        "",
    ]
    report_text = "\n".join(report)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(report_text, encoding="utf-8")
    print(report_text)
    print(f"Evidence saved to {output_path}")
    return count_ok and checks_ok


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--database", required=True, help="seeded disposable database name")
    parser.add_argument(
        "--output",
        type=Path,
        default=ROOT / "evidence" / "test_results" / "seed_validation.txt",
        help="evidence report path",
    )
    args = parser.parse_args()
    try:
        return 0 if run(args.database, args.output) else 1
    except RuntimeError as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
