# db/migrations

[Alembic](https://alembic.sqlalchemy.org/) environment for changing an existing Companion database without losing data. It was set up in 2018 and never needed: the three revisions in `alembic/versions/` (initial tables, image directories, presets) describe how the schema grew, and the current models in [../database](../database/) already contain all of them.

To use it, run Alembic from this folder with `../` on the Python path so that `import database` finds the models, and set `sqlalchemy.url` in `alembic.ini` to the database you want to migrate (the default points at `../companion-shared-files/companion.db`):

```powershell
cd db\migrations
python -m pip install -r requirements.txt
$env:PYTHONPATH = ".."
python -m alembic current
```

The pinned versions in `requirements.txt` are from 2018 and may need updating on a current Python.
