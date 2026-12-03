# db/migrations

[Alembic](https://alembic.sqlalchemy.org/) environment for changing an existing Companion database without losing data. It was set up in 2018 and never needed: the three revisions in `alembic/versions/` (initial tables, image directories, presets) describe how the schema grew, and the current models in [../database](../database/) already contain all of them.

To use it:

- Use a **separate virtual environment**: `requirements.txt` here pins the 2018 versions (SQLAlchemy 1.1, Alembic 0.9), which conflict with `../requirements.txt` and may need updating on a current Python.
- Run Alembic from this folder with `..` on the Python path, so that `import database` finds the models.
- Set `sqlalchemy.url` in `alembic.ini` to the database you want to migrate (the default points at `../companion-shared-files/companion.db`).
- A database made by `create_db.py` or shipped with the installer has no `alembic_version` table yet; mark it as current once with `stamp head`.

```powershell
cd db\migrations
python -m venv .venv-migrations
.venv-migrations\Scripts\python -m pip install -r requirements.txt
$env:PYTHONPATH = ".."
.venv-migrations\Scripts\python -m alembic stamp head    # once per database
.venv-migrations\Scripts\python -m alembic current
```
