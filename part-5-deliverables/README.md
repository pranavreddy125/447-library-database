# Part 5 library database

The database runs on PostgreSQL. For a local build from a GitHub download, follow
the [reproducible testing guide](docs/reproducible_testing.md). The team can also
inspect the `library` schema in the shared Supabase project.

See the [Part 5 report](report/PART_5_REPORT.md) for the printed schema, table contents, and test results.

## Fresh setup

Use these steps when setting up a new database.

1. Run [01_schema.sql](sql/01_schema.sql) to create the seven tables.
2. Run [02a_library_checks.sql](sql/02a_library_checks.sql) to define the checks.
3. Run [02b_library_operations.sql](sql/02b_library_operations.sql) to add the
   operations and triggers.
4. Run [04_seed.sql](sql/04_seed.sql) to load sample data into the empty library tables.

## After loading the seed

- Run [05_queries_reports.sql](sql/05_queries_reports.sql) for the read-only catalog search and seven reports.
- Run [06_print_tables.sql](sql/06_print_tables.sql) to print all seven tables in primary-key order.
- See the [report results](evidence/report_outputs/report_results.txt) for tested examples and timings.
