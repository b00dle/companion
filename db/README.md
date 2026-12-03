# db: the library database

Companion keeps its library (sound and image folders, files, categories, tags, presets) in a SQLite database. The schema is defined here with SQLAlchemy (formerly the repositories companion-db-utility, companion-sqlalchemy-models and companion-db-migrations).

| Path | What it is |
|------|------------|
| `database/` | The models package, imported as `database`: `base.py` (engine and base class), `api.py` (helpers), `models/tables/` (one file per table), `config/dev.py` (default database path) |
| `create_db.py` | Writes an empty database file from the models |
| `requirements.txt` | SQLAlchemy 1.3 (the models use the 1.x API; 1.3.24 is verified on Python 3.13) |
| `migrations/` | Alembic migrations, see its README |

Tables: `sound_file`, `image_file`, `category`, `tag`, `resource_directory`, `image_directory`, `preset`, and the link tables `sound_file_category`, `sound_file_tag`, `image_file_tag`. The app reads and writes them through `app/src/db/`.

All commands below are PowerShell, run from the repository root.

## Set up Python

```powershell
python -m venv .venv-db
.venv-db\Scripts\python -m pip install -r db\requirements.txt
```

## Check the template

Creates a database in a temporary folder and compares its schema with `installer\companion.db`; nothing in the repository changes.

```powershell
$tmp = Join-Path $env:TEMP "companion-db-check\companion.db"
.venv-db\Scripts\python db\create_db.py $tmp
.venv-db\Scripts\python -c "import sqlite3,sys; s=lambda p: sorted(sqlite3.connect(p).execute('select type,name,sql from sqlite_master')); print('same schema:', s(sys.argv[1]) == s(sys.argv[2]))" $tmp installer\companion.db
```

**Check:** the last line is `same schema: True`.

## Recreate the template

Only when the models change; commit the new file together with the model change.

```powershell
.venv-db\Scripts\python db\create_db.py installer\companion.db
```

`installer/companion.db` is the template the Windows build ships; the app copies it to `%LOCALAPPDATA%\CoG\companion` on first start.
