# Limits

A proof rests on what makes a whole condition true, and on built-in functions and operators named with their exact argument types (`src/trusted.blood`). `lower(text)` is on that list, `lower(anyrange)` is not. Without a proof the answer is "can be null" or `:many`.

## Not proven

- `NOT (x IS NULL)`, `x IN (SELECT ...)`, `NOT IN` and row comparisons do not prove a value.
- A scalar subquery, a function in `FROM` and most functions can be null. A user function is never taken for "never null", whatever it is declared as.
- Columns of a view can be null and have no id type. A `@brand` comment on the view column adds the id type.
- `VALUES` in `FROM`, `UNION`, an expression index and `id = (SELECT ...)` never give one row.
- A key counts only with the built-in equality of its own type, or between integer types. So not `timestamp = timestamptz`, not `date = timestamp`, and not a `citext` key.
- A key that equals a `STABLE` function other than `now()` gives `:many`, because `set_config` can change a setting between two rows.
- A key that equals a column of a subquery gives `:many`, unless everything in that subquery is known to stay the same between two runs of it.
- `RETURNING` on a table with rules can be null in every column.

## Refused by name

`WITH RECURSIVE`, `MERGE`, `XMLTABLE`, `JSON_TABLE`, row constructors, XML and JSON constructors, and columns of a type without a Blood type, such as `interval`, `point`, `integer[]` or a domain.

## Not checked

- `LIKE` and functions read an id as text, so `id LIKE $1` and `lower(id) = $1` take a `str`.
- An id next to plain text in `COALESCE`, `CASE` or `UNION` gives a plain `str`.
- A calculated value that is stored in an id column (`$1 || '-copy'`).
- The shape of `jsonb`, the length of `varchar`, a `CHECK`, and nulls inside an array (elements are optional).
- A column without a brand or a foreign key is a plain `str`. Nothing warns that it should have an id type.
- That the `FromVal` of an enum maps each label to the right variant.
- Values that `pg` cannot decode, such as `infinity` in a `timestamptz` or a nested array in a `text[]`. The query then fails when it runs.

Queries are checked with `search_path = public` and the default settings of the server.

## Migrations

A migration is a `.sql` file, or a folder with one `migration.sql`. They run in the order of their names, byte for byte, so `10_x` comes before `2_x`.

Each file is one transaction. Allowed are statements that change only their own database (`src/migration_guard.blood`). Refused are, among others, `BEGIN` and `COMMIT`, `SET` (except `SET LOCAL lock_timeout` and `statement_timeout`), `COPY`, `LOAD`, `ALTER SYSTEM`, databases, roles, tablespaces and foreign servers, and calls such as `dblink`, `lo_export` and `pg_read_file`. Postgres refuses what cannot run in a transaction, such as `CREATE INDEX CONCURRENTLY`.

The body of a `DO` block or a function is not looked at, and `CREATE EXTENSION` runs the script of the extension.

## Left behind after a crash

A check that is killed leaves its scratch database. This drops the ones nobody is connected to, in `psql`:

```sql
SELECT format('DROP DATABASE %I', datname) FROM pg_database d
WHERE datname ~ '^reylo_blood_[0-9a-f]{16}$'
  AND NOT EXISTS (SELECT 1 FROM pg_stat_activity a WHERE a.datname = d.datname) \gexec
```
