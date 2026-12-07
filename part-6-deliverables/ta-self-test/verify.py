"""Run the frozen Part 5 verification on a disposable local database."""

import os
from pathlib import Path
import subprocess
import sys
import time


ROOT = Path(__file__).resolve().parents[2]
PART5 = ROOT / "part-5-deliverables"
SCRIPTS = PART5 / "scripts"
DATABASE = "part5_test_part6_ta"
PSQL = ["psql", "-X", "-w", "-v", "ON_ERROR_STOP=1"]


def run(command, env, *, check=True):
    result = subprocess.run(
        command, cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        encoding="utf-8", errors="replace", timeout=180,
    )
    if check and result.returncode:
        print(result.stdout, file=sys.stderr, end="")
        raise SystemExit(result.returncode)
    return result


def get_database(env):
    command = PSQL + ["-d", "postgres", "-Atc", (
        "SELECT current_setting('server_version'), EXISTS ("
        f"SELECT 1 FROM pg_database WHERE datname = '{DATABASE}');"
    )]
    if env.get("PART6_DOCKER") == "1":
        for _ in range(30):
            if Path("/proc/1/comm").read_text().strip() == "postgres":
                result = run(command, env, check=False)
                if not result.returncode:
                    return result.stdout.strip().split("|")
            time.sleep(1)
        raise RuntimeError("Local PostgreSQL did not become ready. Check docker logs eecs447-part6-ta.")
    return run(command, env).stdout.strip().split("|")


def main():
    sys.path.insert(0, str(SCRIPTS))
    from build_database import validate_test_target

    validate_test_target(DATABASE)
    env = dict(os.environ, PGCLIENTENCODING="UTF8", PGCONNECT_TIMEOUT="3")
    version, exists = get_database(env)
    print(f"PostgreSQL {version} | disposable database {DATABASE}", flush=True)

    if exists == "f":
        run([sys.executable, "-B", str(SCRIPTS / "build_database.py"), "--database", DATABASE], env)
    else:
        print("Checking the existing disposable database before reuse.", flush=True)

    validate = [sys.executable, "-B", str(SCRIPTS / "run_checks.py"), "--database", DATABASE]
    run(validate, env)
    print("PASS: 223 seeded rows and 41 data checks", flush=True)

    tests = [sys.executable, "-B", "-m", "unittest", "discover", "-s", str(PART5 / "tests"), "-v"]
    results = run(tests, dict(env, PGDATABASE=DATABASE)).stdout
    print(results, end="", flush=True)

    run(PSQL + ["-d", DATABASE, "-c", "BEGIN READ ONLY;", "-f",
                str(PART5 / "sql" / "05_queries_reports.sql"), "-c", "ROLLBACK;"], env)
    print("PASS: catalog searches and all seven reports ran in a read-only transaction", flush=True)

    run(validate, env)
    print("PASS: after testing, all 223 seed rows and 41 data checks still pass", flush=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        raise SystemExit(str(error)) from error
