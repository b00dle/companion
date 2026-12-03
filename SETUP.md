# Setup and build

This guide takes a Windows machine to a running Companion and a Windows installer. Every step says what to run and how to check that it worked; go on only when the check passes, otherwise see [Troubleshooting](#troubleshooting). AI coding agents: read [AGENTS.md](AGENTS.md) first.

Verified on Windows 11 with Qt 5.15.2, MinGW 8.1 (64-bit), Inno Setup 6 and Python 3.13 (December 2026).

**Conventions:** all commands are PowerShell (Windows PowerShell 5.1 or PowerShell 7) and run from the repository root. They use one variable for the Qt folder; set it in every new shell:

```powershell
$QtRoot = "C:\Qt"   # any folder without spaces; Qt is installed there in step 2
```

## What you need

| Tool | Needed for | Size |
|------|------------|------|
| Git | cloning | – |
| Python 3.8+ with pip | installing Qt (aqtinstall); optional: recreating the database | – |
| Qt 5.15.2 and MinGW 8.1, 64-bit | building the app | about 1.5 GB |
| Inno Setup 6 | building the installer (optional) | about 10 MB |

No Qt account is needed: [aqtinstall](https://github.com/miurahr/aqtinstall) downloads the official Qt packages directly. Qt Creator is optional.

## 1. Clone

```powershell
git clone https://github.com/b00dle/companion.git
cd companion
```

There are no submodules; everything is in this repository.

**Check:** `Test-Path app\src\companion-qt-tool.pro, libs\sockets\src, libs\qtuio\src` prints `True` three times.

## 2. Install Qt and the compiler

```powershell
python -m pip install aqtinstall
python -m aqt install-qt windows desktop 5.15.2 win64_mingw81 -O $QtRoot
python -m aqt install-tool windows desktop tools_mingw qt.tools.win64_mingw810 -O $QtRoot
```

**Check:**
```powershell
& "$QtRoot\5.15.2\mingw81_64\bin\qmake.exe" -query QT_INSTALL_PREFIX   # prints your Qt folder + /5.15.2/mingw81_64
Test-Path "$QtRoot\Tools\mingw810_64\bin\g++.exe"                     # True
```
If `QT_INSTALL_PREFIX` prints a different path (aqtinstall logged `Permission denied … qmake.exe`), that is fine: the build script fixes it in step 3 with a `qt.conf`.

## 3. Build and run

```powershell
powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot $QtRoot -SkipInstaller
```

The script compiles into `build-win64\` and collects the app, the Qt libraries it needs, the MinGW runtime, the licence texts and the empty library database into `build-win64\dist\`, a portable copy of Companion. It builds incrementally; add `-Clean` for a build from scratch (do that when verifying). About 50 compiler warnings are expected: they are Qt 5.15 deprecation notices in the 2018 code. Side effect outside `build-win64\`: it writes `qt.conf` next to `qmake.exe` if missing.

**Check:** the script's last line is `Built <repo>\build-win64\dist`, and `Test-Path build-win64\dist\companion-desktop.exe, build-win64\dist\platforms\qwindows.dll, build-win64\dist\sqldrivers\qsqlite.dll, build-win64\dist\companion.db, build-win64\dist\licenses\LGPL-3.0.txt` prints `True` five times.

Run it:
```powershell
$hadData = Test-Path "$env:LOCALAPPDATA\CoG"   # remember whether Companion data existed before
.\build-win64\dist\companion-desktop.exe
```

**Check:** a maximised dark window titled "Companion" opens with the tabs Sounds, Images and Presets on the left. On first start the app creates `%LOCALAPPDATA%\CoG\companion\companion.db`.

Without a screen (e.g. as an agent), check that the process stays up:
```powershell
$p = Start-Process "$PWD\build-win64\dist\companion-desktop.exe" -PassThru; Start-Sleep 6; $p.Refresh()
"running: $(-not $p.HasExited), window: $($p.MainWindowTitle)"   # running: True, window: Companion
$p | Stop-Process
```

## 4. Build the installer (optional)

```powershell
winget install JRSoftware.InnoSetup
powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot $QtRoot -Version 0.77.23
```

**Check:** the output contains `Successful compile`, the last line is `Built <repo>\build-win64\installer\companion-setup-0.77.23-win64.exe`, and that file is about 14 MB.

What the installer does: installs per user into `%LOCALAPPDATA%\Programs\Companion` without admin rights (users may choose "all users" instead), adds a start menu entry and, if ticked, a desktop shortcut. Uninstalling removes the app and asks whether to also remove the library database in `%LOCALAPPDATA%\CoG\companion`; a silent uninstall keeps it.

Test it without clicking:
```powershell
$setup = "$PWD\build-win64\installer\companion-setup-0.77.23-win64.exe"
$app = "$env:LOCALAPPDATA\Programs\Companion"
Start-Process $setup -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/CURRENTUSER','/NORESTART','/MERGETASKS="!desktopicon"' -Wait
Test-Path "$app\companion-desktop.exe"   # True
Start-Process "$app\unins000.exe" -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES' -Wait; Start-Sleep 3
Test-Path $app                           # False
```

## 5. Clean up

Close Companion first; its database stays locked for a second or two after `Stop-Process`. If `$hadData` was `False` before step 3, remove the test data again: `Remove-Item -Recurse -Force "$env:LOCALAPPDATA\CoG"`.

## The library database

Companion keeps its library in SQLite. `installer\companion.db` is an empty database made from the SQLAlchemy models in [db/](db/); the build ships it next to the exe, and the app copies it to `%LOCALAPPDATA%\CoG\companion` on first start. You only need Python here when the models change: [db/README.md](db/README.md) shows how to recreate the template and how to check it.

## Spotify (optional, outdated)

**Status (checked December 2026): the Spotify integration is written against the Spotify Web API of 2018 and is most likely broken today.** It has not been tested with a current Spotify account, and it is not part of the default build. Fixing it is a good first contribution.

<details>
<summary>What changed at Spotify, and how to build with Spotify anyway</summary>

What the code does (`app/src/spotify/`): it logs in with the OAuth 2.0 authorization code flow (client ID and secret, Qt Network Authorization), receives the callback on `http://127.0.0.1:8080/`, loads dropped playlists and tracks, and remote-controls playback on the user's active Spotify device (`me/player/play`, `pause`, `next`, `previous`, `repeat`, `shuffle`, `volume`).

What changed at Spotify since 2018 (per the [Spotify for Developers](https://developer.spotify.com/) docs and blog, as of December 2026):

| Area | Today | Effect on Companion |
|------|-------|---------------------|
| Playlists | `GET /users/{user_id}/playlists/{playlist_id}` and `GET /playlists/{id}/tracks` are gone; the replacement `GET /playlists/{id}/items` returns items only for playlists the user owns or collaborates on. Spotify-owned editorial and algorithmic playlists are closed to new apps since November 2024. | Loading playlist tiles very likely fails. Needs a port to the current endpoints (`spotify_remote_controller.cpp`). |
| Scopes | `user-read-birthdate` no longer exists; the app still requests it (`spotify_authenticator.cpp`). | Login may be rejected. Request only the scopes in use. |
| Redirect URIs | Plain HTTP is allowed only for loopback literals (`http://127.0.0.1:PORT`), not `localhost`. | The app's `http://127.0.0.1:8080/` is still valid. |
| Auth flow | Authorization code with client secret still works; PKCE is recommended for desktop apps. | Works, but a binary must never be shared with a secret inside. A port to PKCE (Qt 6.8+) or a per-user client ID setting would fix that. |
| Developer apps | Development mode allows few users (five allow-listed accounts), the app owner needs Premium, and extended quota is only for organisations. | Everyone builds with their own Spotify developer app. |
| Playback control | The player endpoints still exist and need Spotify Premium and an active device. | Playback control should still work once login does. |

Licensing: the Spotify login uses Qt Network Authorization, which Qt 5 offers under the GPL-3.0 only. That is why it is off by default; a binary built with it is GPL-3.0 as a whole.

To build with Spotify:

1. Install the extra Qt module: `python -m aqt install-qt windows desktop 5.15.2 win64_mingw81 -m qtnetworkauth -O $QtRoot`.
2. Create an app in the [Spotify developer dashboard](https://developer.spotify.com/dashboard), select the Web API, add the redirect URI `http://127.0.0.1:8080/` and your Spotify account under User Management.
3. Put its keys into `app\src\_RES\spotify_credentials.json` (ignored by git; never commit it):
   ```json
   { "client_id": "<your client id>", "client_secret": "<your client secret>" }
   ```
4. Build with `-Spotify -SkipInstaller` (the script refuses to make an installer from such a build). Start the Spotify app on the same account so there is an active device, then use **Tools → Spotify → Connect to Spotify** and drop a Spotify playlist or track link onto the canvas.

In the default build the Spotify menu entries stay visible, but connecting only shows a message that Spotify is not built in.

</details>

## Qt Creator (optional)

Open `app\src\companion-qt-tool.pro` and choose the kit "Desktop Qt 5.15.2 MinGW 64-bit". If Qt Creator does not list it, add it under Preferences → Kits: Qt version `$QtRoot\5.15.2\mingw81_64\bin\qmake.exe`, compiler `$QtRoot\Tools\mingw810_64\bin\g++.exe`. To run from Qt Creator, copy `installer\companion.db` next to the built exe once.

## Linux and macOS

Untested since 2018; contributions welcome. The same qmake project should build with Qt 5.15 (`python -m aqt install-qt linux desktop 5.15.2 gcc_64`, then `qmake app/src/companion-qt-tool.pro && make`). On these systems the app does not use a data folder (`app/src/resources/lib.cpp`, `Lib::init`):

- **Database:** `companion-shared-files/companion.db`, two folders above the folder of the executable on Linux (five on macOS, counted from inside the `.app` bundle). Create it with `db/create_db.py` ([db/README.md](db/README.md)).
- **Style sheet:** loaded from the source tree (`../src/_RES/dark_style.css` relative to the working directory on Linux), so run the app from a build folder next to `app/src`.

## Troubleshooting

| Symptom | Cause and fix |
|---------|---------------|
| `qmake -query QT_INSTALL_PREFIX` shows a wrong path, or aqtinstall logged `Permission denied … qmake.exe` | aqtinstall could not patch qmake. A file `qt.conf` with `[Paths]` and `Prefix=..` next to `qmake.exe` fixes it; the build script creates it. |
| `windeployqt` says `Unable to find the platform plugin` | windeployqt 5.15.2 treats the MinGW release plugins as debug builds when called with `--release`. The build script calls it without that flag. |
| Running a `.ps1` fails with an execution policy error | Call it through `powershell -ExecutionPolicy Bypass -File …` as shown. The commands in this guide are PowerShell; in bash or cmd, start `powershell` first. |
| A build finishes in seconds but behaves like an old one | The build is incremental; run it again with `-Clean`. |
| The app starts but the library stays empty and nothing can be imported | No database: check `%LOCALAPPDATA%\CoG\companion\companion.db`, and that `companion.db` sits next to the exe for the first start. |
| `mingw32-make` is not found | `$QtRoot\Tools\mingw810_64\bin` is missing; repeat the `install-tool` line of step 2. |
