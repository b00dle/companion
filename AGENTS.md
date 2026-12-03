# Notes for AI coding agents

Companion is a Qt 5 / C++ desktop app from 2016–2019, kept buildable. [README.md](README.md) says what it is; [SETUP.md](SETUP.md) is the build guide you follow.

## Setting up a machine

- Follow [SETUP.md](SETUP.md) step by step, in PowerShell, from the repository root, with `$QtRoot` set as its Conventions section says. Run every **Check** and stop at the first one that fails; the [Troubleshooting](SETUP.md#troubleshooting) table covers the known problems. Do not improvise workarounds.
- Ask the user before installing system software (Python packages, Qt, Inno Setup) unless they already told you to. Qt goes into a folder of the user's choice, never into this repository. If Qt is already installed, skip the install lines and run the checks against that folder.
- Record `Test-Path "$env:LOCALAPPDATA\CoG"` before you start the app the first time; if it was `False`, remove that folder when you are done (SETUP.md step 5).

## Build, run, verify

| Task | Command (PowerShell, repository root) |
|------|---------------------------------|
| Build the app | `powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot $QtRoot -SkipInstaller` |
| Verification build | the same with `-Clean` |
| Build app and installer | `powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot $QtRoot -Version <x.y.z>` |
| Smoke test | SETUP.md step 3, "Without a screen": expect `running: True, window: Companion` |
| Installer test | SETUP.md step 4, "Test it without clicking" |
| Check the database template | [db/README.md](db/README.md), "Check the template" (writes to a temp folder, not to the repository) |

There are no automated tests. A change is verified when a `-Clean` build adds no warnings beyond the about 50 known Qt deprecation warnings, the smoke test passes, and for UI changes a screenshot looks right.

## Layout

- `app/src/` – the app; `companion-qt-tool.pro` lists every source file (add new files there). Entry point `main.cpp`, main UI and menus `companion_widget.cpp`, paths and shared resources `resources/lib.cpp`, icons and styles in `_RES/` (registered in `_RES/resources.qrc`). Map in [app/README.md](app/README.md).
- `libs/sockets/`, `libs/qtuio/` – included into the app through their `.pri` files.
- `db/database/` – SQLAlchemy models, imported as the package `database`; `db/create_db.py` writes an empty SQLite file.
- `installer/` – `build-windows.ps1`, `companion.iss` (Inno Setup) and the database template `companion.db`.
- `licenses/` – licence texts copied into every binary build. `build-win64/` – build output, ignored by git.

## Rules

- Never commit credentials. `app/src/_RES/spotify_credentials.json` is ignored on purpose and only used with `-Spotify` (CONFIG+=spotify), which is off by default because Qt Network Authorization is GPL-only.
- The app must not delete or move the user's media files; it only stores references in its database.
- Keep the database schema and `installer/companion.db` in step: change the models in `db/database/models/tables/`, then recreate the template (db/README.md).
- New third-party code, icons or images need their licence in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) (and the text in `licenses/` if the binary ships it).
- Keep SETUP.md true: when a build step, tool version, path or expected output changes, update the guide and its checks in the same commit.
