# Part 5 library database

Use the shared **447 DB** project in Supabase. Open **Table Editor** and select
the `library` schema to inspect the data. Use **SQL Editor** to run queries.

## Fresh setup

Use these steps when setting up a new database.

1. Run [01_schema.sql](sql/01_schema.sql) to create the seven tables.
2. Run [02a_library_checks.sql](sql/02a_library_checks.sql) to define the checks.
3. Run [02b_library_operations.sql](sql/02b_library_operations.sql) to add the
   operations and triggers.
4. Load Gabe's seed data into the empty library tables.

## Reproducible build and acceptance tests

See [the reproducible testing guide](docs/reproducible_testing.md) for a
non-destructive local PostgreSQL build, seed validation, and functional acceptance
tests.
