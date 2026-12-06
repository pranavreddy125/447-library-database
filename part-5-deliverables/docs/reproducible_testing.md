# Reproducible build and acceptance tests

Download the repository from GitHub using **Code → Download ZIP** and extract it,
or use a Git clone. Run the commands from the extracted repository root. A local
PostgreSQL server, its `psql` client, and Python are sufficient. Supabase and Git
are optional.

## Prerequisites

- Python 3.10 or newer
- A running local PostgreSQL server, the `psql` client, and a local account with
  permission to create a database via the `postgres` maintenance database.
- Connection settings for that local account. For example, use the following for
  a server on the default local port, replacing the port and user as needed.

```sh
unset PGHOSTADDR PGSERVICE
export PGHOST=127.0.0.1 PGPORT=5432 PGUSER=postgres
psql -d postgres -c 'SELECT version();'
```

If local authentication requires a password, use a local PostgreSQL password file
or an environment variable. Keep credentials out of GitHub.

## Build and validate the seed

From the repository root, choose a new name beginning with `part5_test_`:

```sh
python3 -B part-5-deliverables/scripts/build_database.py \
  --database part5_test_dani
python3 -B part-5-deliverables/scripts/run_checks.py \
  --database part5_test_dani
```

The builder applies `01_schema.sql`, `02a_library_checks.sql`,
`02b_library_operations.sql`, and `04_seed.sql` in that order. It refuses to use
an existing database and never runs a reset or drop command. If a build fails
after database creation, inspect the named test database and manually remove only
that disposable database before retrying.

The validation command runs
[`validation_queries.sql`](../evidence/data_validation/validation_queries.sql)
and requires the expected seven-table counts (3, 50, 60, 43, 15, 20, and 32), 223
total rows, and all 41 consolidated checks to pass. It prints the PostgreSQL
version, source revision if available, row counts, pass/fail counts, elapsed
validation-query time, and full SQL output. Add `--output /tmp/part5-seed.txt` to
save a copy. A ZIP download reports `source archive` for the revision.

## Run functional acceptance tests

Set `PGDATABASE` to the freshly built database, then run the standard-library
`unittest` suite:

```sh
export PGDATABASE=part5_test_dani
set -o pipefail
python3 -B -m unittest discover \
  -s part-5-deliverables/tests \
  -v 2>&1 | tee /tmp/part5-acceptance.txt
```

The suite covers client/catalog changes, checkout availability, borrowing limits,
restricted and ineligible borrowers, returns and late-fee payments, reservation
ordering and pickup, upcoming/overdue/pickup notices, invalid identifiers and
dates, overpayment, recovery after expected rejections, and concurrent checkouts.
It also runs the additional constraint checks in `tests/constraint_checks.sql`.
Except for the concurrency test's temporary committed fixture (which it removes
afterward), test data is enclosed in transactions that roll back.

Run the seed validation before the functional suite. The suite also reruns
`run_checks.py` as a gate, so no functional test starts unless all 41 checks and
the 223-row baseline pass. Run `run_checks.py` again afterward to confirm that
the seed counts remain unchanged.

## Report-query results

Mo's search/report SQL and expected outputs were not present when this test
package was prepared. Once those files are available, run them against the same
database and commit, compare the actual results with Mo's expected outputs, and
record each report's elapsed time and parameters in
`evidence/test_results/`. The timing from `run_checks.py` measures the data
validation SQL only; it is not a substitute for report timings.

## Dispose of the test database

After confirming the database name is the dedicated test database, remove only
that database with the local PostgreSQL administration tool, for example:

```sh
dropdb part5_test_dani
```
