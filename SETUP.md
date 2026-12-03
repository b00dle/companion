# Setup and build

This guide takes a fresh machine to a running Companion and a Windows installer. It is written for people and for AI coding agents alike: every step says what to run and how to check that it worked. Agents: work through the steps in order, run each **Check**, and stop at the first check that fails (see [Troubleshooting](#troubleshooting)) instead of improvising. Ask the user before installing system software if your instructions require it.

Verified on Windows 11 with Qt 5.15.2, MinGW 8.1 (64-bit), Inno Setup 6 and Python 3.13 (December 2026).

## What you need

| Tool | Needed for | Size |
|------|------------|------|
| Git | cloning | – |
| Python 3.8+ with pip | installing Qt (aqtinstall); optional: recreating the database | – |
| Qt 5.15.2, MinGW 8.1 64-bit, module Qt Network Authorization | building the app | about 1.5 GB |
| Inno Setup 6 | building the installer (optional) | about 10 MB |

No Qt account is needed: [aqtinstall](https://github.com/miurahr/aqtinstall) downloads the official Qt packages directly. Qt Creator is optional; the build runs from the command line.

## 1. Clone

```powershell
git clone <repo-url> companion
cd companion
```

There are no submodules; everything is in this repository.

**Check:** `Test-Path app\src\companion-qt-tool.pro, libs\sockets\src, libs\qtuio\src` prints `True` three times.

## 2. Install Qt and the compiler

Pick a folder for Qt; this guide uses `C:\Qt` (any path without spaces works, then pass it as `-QtRoot` in step 3).

```powershell
python -m pip install aqtinstall
python -m aqt install-qt windows desktop 5.15.2 win64_mingw81 -m qtnetworkauth -O C:\Qt
python -m aqt install-tool windows desktop tools_mingw qt.tools.win64_mingw810 -O C:\Qt
```

**Check:**
```powershell
C:\Qt\5.15.2\mingw81_64\bin\qmake.exe -query QT_INSTALL_PREFIX   # prints C:/Qt/5.15.2/mingw81_64
Test-Path C:\Qt\Tools\mingw810_64\bin\g++.exe                     # True
Test-Path C:\Qt\5.15.2\mingw81_64\lib\libQt5NetworkAuth.a          # True
```
If `QT_INSTALL_PREFIX` prints a different path (aqtinstall could not patch `qmake.exe`), the build script fixes it with a `qt.conf`; see [Troubleshooting](#troubleshooting).

## 3. Build and run

```powershell
powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt -SkipInstaller
```

The script compiles into `build-win64\`, then collects the app, the Qt libraries it needs, the MinGW runtime and the empty library database into `build-win64\dist\`. That folder is a portable copy of Companion.

**Check:** the output ends without an error, and `build-win64\dist\companion-desktop.exe` exists together with `Qt5Core.dll`, `platforms\qwindows.dll`, `sqldrivers\qsqlite.dll`, `mediaservice\dsengine.dll` and `companion.db`.

Run it:
```powershell
.\build-win64\dist\companion-desktop.exe
```

**Check:** a maximised dark window titled "Companion" opens with the tabs Sounds, Images and Presets on the left. On first start the app creates `%LOCALAPPDATA%\CoG\companion\companion.db` (`Test-Path $env:LOCALAPPDATA\CoG\companion\companion.db` prints `True`).

Agents without a screen can check that the process stays up:
```powershell
$p = Start-Process .\build-win64\dist\companion-desktop.exe -PassThru; Start-Sleep 6; $p.Refresh()
"running: $(-not $p.HasExited), window: $($p.MainWindowTitle)"   # running: True, window: Companion
$p | Stop-Process
```

## 4. Build the installer (optional)

```powershell
winget install JRSoftware.InnoSetup
powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt -Version 1.0.0
```

**Check:** the output ends with `Successful compile` and `build-win64\installer\companion-setup-1.0.0-win64.exe` exists (about 22 MB).

What the installer does: installs per user into `%LOCALAPPDATA%\Programs\Companion` without admin rights (users may choose "all users" instead), adds a start menu entry and an optional desktop shortcut. Uninstalling removes the app and asks whether to also remove the library database in `%LOCALAPPDATA%\CoG\companion`; a silent uninstall keeps it.

Test it without clicking (agents included):
```powershell
$setup = "build-win64\installer\companion-setup-1.0.0-win64.exe"
Start-Process $setup -ArgumentList /VERYSILENT,/SUPPRESSMSGBOXES,/CURRENTUSER,/NORESTART -Wait
Test-Path "$env:LOCALAPPDATA\Programs\Companion\companion-desktop.exe"     # True
Start-Process "$env:LOCALAPPDATA\Programs\Companion\unins000.exe" -ArgumentList /VERYSILENT,/SUPPRESSMSGBOXES -Wait
```
Afterwards remove `%LOCALAPPDATA%\CoG` if it did not exist before you started.

## Spotify (optional, outdated)

> **Status (checked December 2026): the Spotify integration is written against the Spotify Web API of 2018 and is most likely broken today.** It has not been tested with a current Spotify account. Fixing it is a good first contribution; see [Help wanted](README.md#help-wanted) in the README.

What the code does (`app/src/spotify/`): it logs in with the OAuth 2.0 authorization code flow (client ID and secret, Qt Network Authorization), receives the callback on `http://127.0.0.1:8080/`, loads dropped playlists and tracks, and remote-controls playback on the user's active Spotify device (`me/player/play`, `pause`, `next`, `previous`, `repeat`, `shuffle`, `volume`).

What changed at Spotify since 2018 (per the [Spotify for Developers](https://developer.spotify.com/) docs and blog, as of December 2026):

| Area | Today | Effect on Companion |
|------|-------|---------------------|
| Playlists | `GET /users/{user_id}/playlists/{playlist_id}` and `GET /playlists/{id}/tracks` are gone; the replacement `GET /playlists/{id}/items` returns items only for playlists the user owns or collaborates on. Spotify-owned editorial and algorithmic playlists are closed to new apps since November 2024. | Loading playlist tiles very likely fails. Needs a port to the current endpoints (`spotify_remote_controller.cpp`). |
| Scopes | `user-read-birthdate` no longer exists; the app still requests it (`spotify_authenticator.cpp`). | Login may be rejected. Request only the scopes in use. |
| Redirect URIs | Plain HTTP is allowed only for loopback literals (`http://127.0.0.1:PORT`), not `localhost`. | The app's `http://127.0.0.1:8080/` is still valid. |
| Auth flow | Authorization code with client secret still works; PKCE is recommended for desktop apps. | Works, but a public binary must never contain a secret. A port to PKCE (Qt 6.8+) or a per-user client ID setting would fix that. |
| Developer apps | Development mode allows few users (five allow-listed accounts), the app owner needs Premium, and extended quota is only for organisations. | Everyone builds with their own Spotify developer app. |
| Playback control | The player endpoints still exist and need Spotify Premium and an active device. | Playback control should still work once login does. |

To try it anyway:

1. Create an app in the [Spotify developer dashboard](https://developer.spotify.com/dashboard), select the Web API, and add the redirect URI `http://127.0.0.1:8080/`. Add your Spotify account under User Management.
2. Put its keys into `app\src\_RES\spotify_credentials.json` before building (the file is ignored by git; never commit it, and never share a binary built with it):
   ```json
   { "client_id": "<your client id>", "client_secret": "<your client secret>" }
   ```
3. Build (step 3), start the Spotify app on the same account so there is an active device, then drop a Spotify playlist or track link onto the canvas.

Without the file the build script compiles in an empty one, and Spotify tiles stay off.

## The library database

Companion keeps its library (sound and image folders, categories, tags, presets) in SQLite. The schema is defined by the SQLAlchemy models in [db/database](db/database). `installer\companion.db` is an empty database made from them; the build copies it next to the exe, and the app copies it to `%LOCALAPPDATA%\CoG\companion` on first start. Only recreate it when the models change:

```powershell
python -m venv .venv-db
.venv-db\Scripts\python -m pip install -r db\requirements.txt
.venv-db\Scripts\python db\create_db.py installer\companion.db
```

**Check:** the output says `created …\installer\companion.db`. More in [db/README.md](db/README.md).

## Qt Creator (optional)

Open `app\src\companion-qt-tool.pro`, choose the kit "Desktop Qt 5.15.2 MinGW 64-bit" (add it under Preferences → Kits if Qt Creator does not find it: Qt version `C:\Qt\5.15.2\mingw81_64\bin\qmake.exe`, compiler `C:\Qt\Tools\mingw810_64\bin\g++.exe`) and build. To run from Qt Creator, copy `installer\companion.db` next to the built exe once, or into `%LOCALAPPDATA%\CoG\companion\`.

## Linux and macOS

Untested since 2018; contributions welcome. The same qmake project should build with Qt 5.15 (`python -m aqt install-qt linux desktop 5.15.2 gcc_64 -m qtnetworkauth`, then `qmake app/src/companion-qt-tool.pro && make`). On these systems the app does not use the data folder: it expects the database at `../companion-shared-files/companion.db` relative to the binary (`app/src/resources/lib.cpp`, `Lib::init`), and the dark style at a path relative to the source tree. Create the database with `db/create_db.py` and put it there.

## Troubleshooting

| Symptom | Cause and fix |
|---------|---------------|
| `qmake -query QT_INSTALL_PREFIX` shows a wrong path, or aqtinstall logged `Permission denied … qmake.exe` | aqtinstall could not patch qmake. A file `qt.conf` with `[Paths]` and `Prefix=..` next to `qmake.exe` fixes it; the build script creates it. |
| `windeployqt` says `Unable to find the platform plugin` | windeployqt 5.15.2 treats the MinGW release plugins as debug builds when called with `--release`. The build script calls it without that flag. |
| Running a `.ps1` fails with an execution policy error | Call it through `powershell -ExecutionPolicy Bypass -File …` as shown. |
| Build stops at `spotify_credentials.json` | The resource file is missing; run the build script once (it creates an empty one) or create `{}` there. |
| The app starts but the library stays empty and nothing can be imported | No database: check `%LOCALAPPDATA%\CoG\companion\companion.db`, and that `companion.db` sits next to the exe for the first start. |
| `mingw32-make` is not found | `C:\Qt\Tools\mingw810_64\bin` is missing; repeat the `install-tool` line of step 2. |
