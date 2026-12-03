# Companion

**Website:** [companion.digital](https://companion.digital) · **Paper:** [UIST 2018 poster paper](https://doi.org/10.1145/3266037.3266097) · **Download:** [releases](../../releases)

Companion is a desktop toolkit for game masters of pen & paper role-playing games. It keeps the digital side of a session in the background: sound scapes, images and interactive maps are prepared on a canvas and played with a click or a hotkey while the game goes on.

Built 2016–2019 with Qt and C++ by a small team (Children of Gazimba). The concept and a user study are in the [UIST 2018 poster paper](https://doi.org/10.1145/3266037.3266097). This repository is the complete, buildable source, released as open source. Its ideas live on in the newer products at [companion.digital](https://companion.digital).

## Features

- **Sound tiles:** drag audio files onto a 2D canvas; each tile plays on click or hotkey. Per tile: size, position, background image, volume, loop, shuffle and playback at random intervals.
- **Nested tiles:** tiles can be grouped; toggling a group toggles everything inside it, with a master volume.
- **Library:** sounds and images from your folders, sorted into categories, with presets for reusable tiles.
- **Projects:** layouts are saved as JSON; one project can hold several layouts, one per device.
- **Images and maps:** an image display for a second screen facing the players, with hover thumbnails so the game master can preview safely; map tokens with a fog of war that clears along each token's path.
- **Tangibles:** physical tokens and touch input via TUIO (touch tables, tracked tokens).
- **Remote:** an Android remote finds the desktop app in the local network, receives the project and toggles tiles (the Android app is not part of this repository).
- **Spotify tiles:** play Spotify playlists and tracks. Written for the Spotify Web API of 2018 and most likely broken today (see [Help wanted](#help-wanted)); needs your own Spotify API credentials at build time and is off in the prebuilt binary.

## Download

Windows 10/11 (64-bit): get `companion-setup-<version>-win64.exe` from the [releases](../../releases). The installer needs no admin rights. Your library is stored in `%LOCALAPPDATA%\CoG\companion`; uninstalling asks before removing it, and your media files are never touched.

## Build from source

[SETUP.md](SETUP.md) covers the toolchain, the build, the installer and the database, step by step and with checks, for people and AI coding agents alike. In short, on Windows:

```powershell
pip install aqtinstall
python -m aqt install-qt windows desktop 5.15.2 win64_mingw81 -m qtnetworkauth -O C:\Qt
python -m aqt install-tool windows desktop tools_mingw qt.tools.win64_mingw810 -O C:\Qt
winget install JRSoftware.InnoSetup
powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt
```

## Repository map

| Path | What it is |
|------|------------|
| [app/](app/) | The Qt desktop app (C++, qmake project `app/src/companion-qt-tool.pro`) |
| [libs/sockets/](libs/sockets/) | TCP and UDP networking used by the remote (server, broadcast discovery) |
| [libs/qtuio/](libs/qtuio/) | TUIO/OSC input for touch tables and tracked tokens |
| [db/](db/) | SQLAlchemy models of the library database and the script that creates it |
| [db/migrations/](db/migrations/) | Alembic migrations (set up, never needed in practice) |
| [installer/](installer/) | Windows build script, Inno Setup script and the empty database template |
| [SETUP.md](SETUP.md) | Setup and build guide |
| [AGENTS.md](AGENTS.md) | Notes for AI coding agents |

## History

This repository merges the six original repositories of the [Children of Gazimba](https://github.com/children-of-gazimba) organisation: companion-qt-tool (`app/`), companion-qt-sockets (`libs/sockets/`), companion-qtuio (`libs/qtuio/`), companion-db-utility (`db/`), companion-sqlalchemy-models (`db/database/`) and companion-db-migrations (`db/migrations/`). Their commits and authors are kept, from the `develop` line of each repository.

**The original history was culled for security before publishing.** Removed from every commit: a vendored copy of the third-party QtWebApp library, which included a demo private key, and any credential files (`*secret.json`, `*.key`, `*.pem`). Unmerged feature branches were not carried over. Commit hashes therefore differ from the original repositories, and commits from October 2017 to May 2018, when the app still used QtWebApp, no longer build.

## Status

Legacy software, kept buildable. Windows is built and tested (Qt 5.15.2, MinGW 8.1, 64-bit). Linux and macOS builds worked in 2018 but are untested today; see [SETUP.md](SETUP.md#linux-and-macos). Issues and pull requests are welcome, see [Help wanted](#help-wanted); new ideas go into the products at [companion.digital](https://companion.digital).

## Help wanted

Companion is old and maintained only to keep it building. Contributions from the community are welcome, especially:

- **Spotify integration:** it targets the Spotify Web API of 2018. Playlist endpoints, scopes and developer-app rules have changed since; [SETUP.md](SETUP.md#spotify-optional-outdated) lists what changed and where the code lives. A port to the current API, ideally with PKCE so no client secret is compiled in, would bring Spotify tiles back.
- **Linux and macOS builds:** untested since 2018.
- **Qt 6:** the app builds on Qt 5.15, which is out of support.

Open an issue before larger changes, and keep [SETUP.md](SETUP.md) true when the build changes.

## Credits

Companion was made 2016–2019 by the Children of Gazimba team:

| Person | GitHub | Commit names | Work |
|--------|--------|--------------|------|
| Sebastian Mühlhaus (formerly Stickert) | [@b00dle](https://github.com/b00dle) | b00dle, sebastianWV, basticirca, basti_circa | Lead developer: app, tiles and audio, database, remote, installer |
| Hagen Hiller | [@hG3n](https://github.com/hG3n) | Hagen Hiller | Spotify integration, image browser and thumbnails, interactive maps, networking (`libs/sockets`), TUIO input (`libs/qtuio`) |
| Ephraim | [@EphTron](https://github.com/EphTron) | EphTron, Ephra | Linux port, playlist settings, database setup |
| wassabivl | – | wassabivl | Map shapes and token colours, TUIO menu (2018) |

Many thanks to Florian Echtler (Bauhaus-Universität Weimar) for supporting the project as academic supervisor.

The paper is by Sebastian Stickert, Hagen Hiller and Florian Echtler (Bauhaus-Universität Weimar). To cite it:

> Sebastian Stickert, Hagen Hiller and Florian Echtler. 2018. [Companion – A Software Toolkit for Digitally Aided Pen-and-Paper Tabletop Roleplaying](https://doi.org/10.1145/3266037.3266097). In *Adjunct Proceedings of the 31st Annual ACM Symposium on User Interface Software and Technology (UIST '18 Adjunct)*, Berlin, Germany. ACM.

## Licence

MIT, see [LICENSE](LICENSE). Exceptions: the OSC and TUIO files in `libs/qtuio/src` come from the Qt Toolkit and stay under their LGPL-3.0 headers. The Windows binary ships Qt 5.15 libraries under the LGPL-3.0; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
