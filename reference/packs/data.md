# Pack: data

For projects with a database or stored formats that must survive upgrades.
Enable it with `data` under `packs:`.

## Configuration

- `commands.migrations` (fast gate): a check that the models and the
  migrations agree, for example `python manage.py makemigrations --check
  --dry-run`, `alembic check`, `prisma migrate diff --exit-code`.

## Rules the pack adds

- Every change of the data model comes with its migration, in the same commit.
- An applied migration is never edited; a correction is a new migration.
- A migration is reversible, or says why not and is preceded by a backup step.
- Renaming or dropping something live data uses expand and contract: add the
  new form, backfill, switch reads and writes, and remove the old form in a
  later slice.
- Stored formats (JSON columns, files, messages) only gain fields; a field is
  removed through expand and contract.
- Writes that must succeed together run in one transaction.
- Queries use the ORM or parameters, never text built from input.
- A new query pattern on a large table states its index.
- Seeds and fixtures use fictional data.

## Steps by skill

- **init:** detect the ORM, the migrations folder and the database; propose
  `commands.migrations`, the rules above in the constitution, and data folders
  under `protected_paths`.
- **shape:** a change of the data model is an expensive decision: state it,
  and for live data add a "Data migration" note (expand, backfill, contract,
  rollback).
- **build:** migrations written with the model change; tests of the
  migration's effect on existing rows when it transforms data.
- **review:** migrations read like code: destructive steps, locks on large
  tables, missing transactions, missing indexes, queries in loops (N+1),
  personal data stored beyond the spec.
- **close:** when the product has released data, the upgrade from the last
  release's database is tested (a fixture database of the previous version
  migrated forward).

## Kinds of decision

`destructive-migration` in `control.ask_on`: dropping or renaming tables or
columns, or rewriting existing data.
