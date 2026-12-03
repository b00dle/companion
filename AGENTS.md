# Notes for AI coding agents

Companion is a Qt 5 / C++ desktop app from 2016–2019, kept buildable. Read [README.md](README.md) for what it is and [SETUP.md](SETUP.md) before building anything.

## Setting up a machine

Follow [SETUP.md](SETUP.md) step by step and run every **Check**. Stop and report at the first failing check; the [Troubleshooting](SETUP.md#troubleshooting) table covers the known problems. Ask the user before installing system software (Python, Qt, Inno Setup) unless they already told you to. Qt goes into a folder of the user's choice (default `C:\Qt`) and never into this repository.

## Build, run, verify

| Task | Command (PowerShell, repo root) |
|------|---------------------------------|
| Build the app | `powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt -SkipInstaller` |
| Build app and installer | `powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt -Version <x.y.z>` |
| Smoke test | start `build-win64\dist\companion-desktop.exe`, wait 6 s, expect the process alive with window title `Companion` (snippet in SETUP.md step 3) |
| Recreate the empty database | `python db\create_db.py installer\companion.db` in a venv with `db\requirements.txt` |

There are no automated tests. A change is verified when the app builds without new warnings in the code you touched and the smoke test passes; for UI changes also look at a screenshot.

## Layout

- `app/src/` – the app; `companion-qt-tool.pro` lists every source file (add new files there). Entry point `main.cpp`, main UI `companion_widget.cpp`, paths and shared resources `resources/lib.cpp`, icons and styles in `_RES/` (registered in `_RES/resources.qrc`).
- `libs/sockets/`, `libs/qtuio/` – included into the app through their `.pri` files.
- `db/database/` – SQLAlchemy models, imported as the package `database`; `db/create_db.py` writes an empty SQLite file.
- `installer/` – `build-windows.ps1`, `companion.iss` (Inno Setup) and the database template `companion.db`.
- `build-win64/` – build output, ignored by git.

## Rules

- Never commit credentials. `app/src/_RES/spotify_credentials.json` is ignored on purpose; the build creates an empty one.
- The app must not delete or move the user's media files; it only stores references in its database.
- Keep the database schema and `installer/companion.db` in step: change the models in `db/database/models/tables/`, then recreate the template.
- Keep `SETUP.md` true: when a build step, tool version or path changes, update the guide and its checks in the same commit.
