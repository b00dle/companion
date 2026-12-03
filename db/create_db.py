"""Create an empty Companion library database (SQLite) from the SQLAlchemy models.

Usage (from the repo root, in a virtual environment with db/requirements.txt installed):
    python db/create_db.py installer/companion.db

The models package is db/database (imported as `database`, as in the original repos).
An existing file at the target path is replaced.
"""
import os
import sys

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    target = os.path.abspath(sys.argv[1])
    os.makedirs(os.path.dirname(target), exist_ok=True)
    if os.path.exists(target):
        os.remove(target)

    # point the models at the target before the engine is created on import
    from database.config import dev
    dev.SQLALCHEMY_DATABASE_DEBUG_URI = "sqlite:///" + target.replace("\\", "/")

    import database.base
    from database.api import Api
    from database.models import tables  # noqa: F401 (registers the tables)

    database.base.create_database()
    Api(bind=database.base.engine).close()
    database.base.engine.dispose()
    print("created", target)
    return 0


if __name__ == "__main__":
    sys.exit(main())
