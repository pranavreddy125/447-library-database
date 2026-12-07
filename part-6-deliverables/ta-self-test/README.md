# EECS 447 Part 6 Demo — TA self-test

This guide lets you verify Starting Five’s library database independently. The database runs in **local PostgreSQL**. You can run the automated checks, browse the tables, try the reports, and step through a checkout and return from your own computer.

The test uses the submitted Part 5 schema, operations, seed, and tests from commit `506b602d08466127f9ae898a4e84d48ee71f8a16`. The primary route uses the files in the repository download and requires no school login, database credentials, or Supabase account.

## What to download

You need the **`part6-demo` branch ZIP from GitHub** and **Docker**. If Docker is already installed and running, just download the ZIP. The first build pulls the public PostgreSQL and Python images automatically. You can test offline after the build finishes, with no separate Git, PostgreSQL, or Python installation.

| Your computer | Docker download and setup |
| --- | --- |
| macOS | Install and start [Docker Desktop for Mac](https://docs.docker.com/desktop/setup/install/mac-install/). The installer page lists Apple silicon and Intel downloads. Use Terminal for the commands below. |
| Linux | Install and start [Docker Engine for your distribution](https://docs.docker.com/engine/install/). Use a terminal with access to the Docker Engine. |
| Windows | Install and start [Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/). Follow the installer’s required setup and use Linux containers. If the Docker Desktop menu offers **Switch to Linux containers**, select it. Run the commands below in PowerShell. |

To check Docker before you start, run `docker info --format '{{.OSType}}'`. The command should print `linux` on all three platforms.

## 1. Download and verify the database

Open the Part 6 link provided by the team. If you start from the [GitHub repository](https://github.com/pranavreddy125/447-library-database), use the branch selector to choose **`part6-demo`**, then choose **Code → Download ZIP**. Extract it and open a terminal in the extracted **repository root**, the folder containing both `part-5-deliverables` and `part-6-deliverables`. Start Docker and run these commands in order. The same commands work on all three operating systems.

```text
docker build -f part-6-deliverables/ta-self-test/Dockerfile -t eecs447-part6-ta .
docker run --rm -d --name eecs447-part6-ta --network none -e POSTGRES_HOST_AUTH_METHOD=trust eecs447-part6-ta
docker exec eecs447-part6-ta python3 -B /demo/part-6-deliverables/ta-self-test/verify.py
```

Expect **223 seeded rows, 41 data checks passing, 8 functional acceptance tests passing**, and confirmation that the catalog and all seven reports executed. The functional suite covers client and catalog updates, checkout rules and concurrent borrowing, returns and late-fee payments, the reservation queue, notification records, and invalid input. A final seed check confirms the original counts and data checks still pass. The running container has no network connection and publishes no ports.

## 2. Browse the schema and run reports

Open the local `psql` interface. The Docker command connects you as the administrator of your disposable database. You can inspect tables, constraints, triggers, and functions, run any report or custom query, and create, update, or delete test records. Changes are confined to your local copy. To inspect a table or list the project’s functions, try `\d+ library.loan` or `\df library.*` at the SQL prompt.

```text
docker exec -it eecs447-part6-ta psql -X -U postgres -d part5_test_part6_ta -P pager=off
```

At the SQL prompt, try the following. The first line lists the seven `library` tables. The query shows five sample catalog rows with their current availability.

```sql
\dt library.*
SELECT item_id, title, item_type, availability_status
FROM library.library_item
ORDER BY item_id
LIMIT 5;
```

To run the full Part 5 query pack from that prompt, enter this command. It shows catalog search, available items, overdue fees, client activity, popular items by membership, monthly borrowing, pending reservations, and borrowing restrictions.

```text
\i /demo/part-5-deliverables/sql/05_queries_reports.sql
```

To try an ad hoc request, copy a query from the pack and change a title, client ID, date, or month in the SQL prompt. The seed dates are relative to when you build the database. Use the dates in your local results when changing date filters. The [requirements matrix](../../part-5-deliverables/docs/requirements_matrix.md) identifies the corresponding tables, SQL, and tests. Type `\q` to return to your terminal.

## 3. Try an end-to-end circulation scenario

This scenario shows how one return can record a late fee, move the next hold to ready for pickup, and create a pickup notification record. Run the interactive walkthrough from your terminal. Press Enter at each prompt to advance.

```text
docker exec -it eecs447-part6-ta psql -X -U postgres -d part5_test_part6_ta -v demo_pause=on -f /demo/part-6-deliverables/circulation_demo.sql
```

| Stage | Expected result |
| --- | --- |
| Starting data | *The Hobbit* is available. *Educated* has its borrowing restriction set. |
| Restricted checkout | The attempted checkout of *Educated* is rejected. |
| Checkout and hold | *The Hobbit* moves to `on_loan`, the loan records a due date, and a second borrower’s hold is `pending`. |
| Late return | Three days at $0.25 per day produce a $0.75 fee. The item becomes `reserved`, the hold is ready for pickup, and a `reservation_available` notification record is created. |

The walkthrough rolls back. Run it again to repeat the same scenario. You can also use the local SQL prompt to try other operations from the requirements matrix. Use `BEGIN;` and `ROLLBACK;` around your own write examples if you want to preserve the starting records.

When you’re done, stop the container. This removes its disposable database. To start again, rerun `docker run` and the verification command from Step 1.

```text
docker stop eecs447-part6-ta
```

## Use your own local PostgreSQL installation

Use PostgreSQL 17, `psql` on your PATH, and Python 3.10 or newer. If any are missing, install the PostgreSQL 17 server and command-line client for your operating system and a supported Python version. [PostgreSQL installers](https://www.postgresql.org/download/) · [Python installers](https://www.python.org/downloads/)

Start your local PostgreSQL server and connect with a local role that can create a database. The examples below use `postgres` on port `5432`. Substitute your local role or port if different. If required, configure your own local PostgreSQL password file before running the commands. Run from the same GitHub ZIP’s extracted repository root.

**macOS or Linux terminal**

```bash
unset PGHOSTADDR PGSERVICE
export PGHOST=127.0.0.1 PGPORT=5432 PGUSER=postgres
python3 -B part-6-deliverables/ta-self-test/verify.py
```

**Windows PowerShell**

```powershell
Remove-Item Env:PGHOSTADDR,Env:PGSERVICE -ErrorAction SilentlyContinue
$env:PGHOST = '127.0.0.1'
$env:PGPORT = '5432'
$env:PGUSER = 'postgres'
py -3 -B part-6-deliverables/ta-self-test/verify.py
```

If your Windows installation provides `python` instead of `py`, replace `py -3` with `python`. Both terminals can then run the commands below. The interactive prompt supports `\dt`, ad hoc SQL, and `\q` as in Step 2. [Part 5 native setup instructions](../../part-5-deliverables/docs/reproducible_testing.md)

```text
psql -X -d part5_test_part6_ta -v ON_ERROR_STOP=1 -P pager=off -f part-5-deliverables/sql/05_queries_reports.sql
psql -X -d part5_test_part6_ta -v demo_pause=on -f part-6-deliverables/circulation_demo.sql
psql -X -d part5_test_part6_ta
```

## Optional hosted view

1. Open the Supabase invitation sent to your KU email and accept it within 24 hours. Sign in with the same email address the invitation was sent to. If the invitation has expired, ask the team to resend it or use the local setup above.
2. Open [447 DB on Supabase](https://supabase.com/dashboard/project/kaidjgcquieybtmtulyx) in the **EECS 447 db prj** organization. In **Table Editor**, choose **`library`** in the schema selector and open **`library_item`** to browse the hosted catalog.
3. Open **SQL Editor → New Query**, paste the query below, and select **Run**. It returns five catalog rows with their item types and availability.

```sql
SELECT item_id, title, item_type, availability_status
FROM library.library_item
ORDER BY item_id
LIMIT 5;
```

For more examples, copy a search or report from the [Part 5 query pack](../../part-5-deliverables/sql/05_queries_reports.sql) into SQL Editor. Use the shared dashboard for browsing and read-only queries. The local setup above supports checkout, return, record changes, and the complete verification suite.

These screenshots show how the team browsed the catalog and ran a title search in Supabase. The hosted sample IDs can differ from the IDs in your local seed.

- [Table Editor showing the library catalog](dashboard-screenshots/table-editor.jpg)
- [SQL Editor showing the search for *Dune* and its result](dashboard-screenshots/sql-editor.jpg)
