# Companion

**Website:** [companion.digital](https://companion.digital) · **Paper:** [UIST 2018 poster paper](https://doi.org/10.1145/3266037.3266097) · **Download:** [releases](../../releases)

Companion is a desktop toolkit for game masters of pen & paper role-playing games. It keeps the digital side of a session in the background: sounds, images and maps are laid out as **tiles** (buttons that play or show something) on a **canvas**, and the game master triggers them with a click or a hotkey while the game goes on.

[![Companion in 2018: a dungeon map projected onto a touch table with a tracked token, the desktop app beside it. Click to watch the video.](docs/video-table.jpg)](https://companion.digital/open-source#video)

**Video:** the 2018 interaction video shown with the UIST '18 poster (4½ minutes, from building sound tiles to a touch table with tracked tokens): [watch it on companion.digital](https://companion.digital/open-source#video), with chapters, or [download the MP4](https://companion.digital/media/companion-uist-2018.mp4) (46 MB).

Built 2016–2019 with Qt and C++ by a small team, Children of Gazimba (CoG). The concept and a user study are in the [UIST 2018 poster paper](https://doi.org/10.1145/3266037.3266097). This repository is the complete, buildable source, released as open source. Its ideas live on in the newer products at [companion.digital](https://companion.digital).

## Features

- **Sound tiles:** drag audio files onto the canvas; each tile plays a playlist on click or hotkey. Per tile: size, position, background image, volume, loop, shuffle and playback at random intervals.
- **Nested tiles:** tiles can be grouped; toggling a group toggles everything inside it, with a master volume.
- **Library:** sound and image folders, sorted into categories, with presets for reusable tiles.
- **Projects:** layouts are saved as JSON; one project can hold several layouts, one per device.
- **Images and maps:** images open in a second window, "Companion Stage", meant for a screen facing the players; map tiles with tokens and a fog of war that clears along each token's path.
- **Tangibles:** physical tokens and touch input via TUIO (touch tables, tracked tokens).
- **Remote:** the app can host a session in the local network for a remote control app ([protocol](app/README.md#remote-protocol)). The Android remote of 2018 was never published and is not part of this repository.
- **Spotify tiles:** written for the Spotify Web API of 2018 and most likely broken today. Not included in the prebuilt binary; see [Status and help wanted](#status-and-help-wanted).

## In pictures

| | |
|---|---|
| ![Three groups of sound tiles on the canvas, the library with categories on the left](docs/video-groups.jpg) | ![The Android remote asks to connect to the Companion host it found in the network](docs/video-remote.jpg) |
| Groups of sound tiles (video 1:02) | The 2018 Android remote finds the desktop app (2:26) |
| ![A dungeon map in the Companion Stage window, the screen facing the players](docs/video-map.jpg) | ![Registering a tracked token while the map is projected onto a touch table](docs/video-table.jpg) |
| A map on the players' screen (3:08) | A touch table with a tracked token via TUIO (3:56) |

Today's build, 0.77.23, with a demo library:

![Companion 0.77.23: the sound library on the left, sound tiles with hotkeys on the canvas](docs/screenshot.png)

## First steps

1. **File → Import Resource Folder...** adds a folder of sounds to the library (Sounds tab).
2. Drag sounds from the Sounds tab onto the canvas: each drop creates a sound tile. Click a tile to play or stop it. Right-click the canvas for **Create Empty** (playlist, nested or map tile).
3. Right-click a tile for its options: **Set Key...** (hotkey), size, **Contents...**, **Configure...**, **Save As Preset**. Select several tiles and use **Nest Selected Tiles...** to group them.
4. In the **Images** tab, **Browse** to an image folder; clicking a thumbnail shows it in the "Companion Stage" window. Move that window to the players' screen.
5. **File → Save Project** stores the canvas as a JSON file; **Save View as Layout...** adds a layout for another device. **Window → Full Screen** (Ctrl+Shift+F11) hides everything else.
6. Optional: **Tools → Run Socket Host...** starts the remote server, **Tools → Tuio Control Panel...** connects a TUIO tracker.

## Download

Windows 10 or 11, 64-bit (tested on Windows 11): get `companion-setup-<version>-win64.exe` from the [releases](../../releases). The installer needs no admin rights. Your library is stored in `%LOCALAPPDATA%\CoG\companion`; uninstalling asks before removing it, and your media files are never touched. The installer is not code-signed, so Windows SmartScreen may warn before running it.

## Build from source

[SETUP.md](SETUP.md) takes a Windows machine from nothing to a running build and an installer, with a check after every step. AI coding agents start at [AGENTS.md](AGENTS.md).

## Repository map

| Path | What it is |
|------|------------|
| [app/](app/) | The Qt desktop app (C++, qmake project `app/src/companion-qt-tool.pro`) |
| [libs/sockets/](libs/sockets/) | TCP and UDP networking for the remote (server, broadcast discovery) |
| [libs/qtuio/](libs/qtuio/) | TUIO/OSC input for touch tables and tracked tokens |
| [db/](db/) | SQLAlchemy models of the library database and the script that creates it |
| [db/migrations/](db/migrations/) | Alembic migrations (set up, never needed in practice) |
| [installer/](installer/) | Windows build script, Inno Setup script and the empty database template |
| [licenses/](licenses/) | Licence texts shipped with the binary |
| [SETUP.md](SETUP.md), [AGENTS.md](AGENTS.md) | Setup and build guide; notes for AI coding agents |
| [CHANGELOG.md](CHANGELOG.md) | Release notes |

## History

This repository merges the six original repositories of the [Children of Gazimba](https://github.com/children-of-gazimba) organisation: companion-qt-tool (`app/`), companion-qt-sockets (`libs/sockets/`), companion-qtuio (`libs/qtuio/`), companion-db-utility (`db/`), companion-sqlalchemy-models (`db/database/`) and companion-db-migrations (`db/migrations/`). Their commits and authors are kept, from the `develop` line of each repository.

**The original history was culled for security before publishing.** Removed from every commit: a vendored copy of the third-party QtWebApp library, which included a demo private key, any credential files (`*secret.json`, `*.key`, `*.pem`), and local file paths. A few unprofessional resource names and strings were also cleaned up throughout the history, and commit email addresses were replaced by GitHub noreply addresses. Unmerged feature branches were not carried over. Commit hashes therefore differ from the original repositories, and commits from October 2017 to May 2018, when the app still used QtWebApp, no longer build.

## Status and help wanted

Legacy software, kept buildable: Windows is built and tested (Qt 5.15.2, MinGW 8.1, 64-bit). Issues and pull requests are welcome, especially for:

- **Spotify integration:** it targets the Spotify Web API of 2018. Playlist endpoints, scopes and developer-app rules have changed since; [SETUP.md](SETUP.md#spotify-optional-outdated) lists what changed and where the code lives. A port to the current API, ideally with PKCE so no client secret is compiled in, would bring Spotify tiles back.
- **Linux and macOS builds:** untested since 2018; see [SETUP.md](SETUP.md#linux-and-macos).
- **Qt 6:** the app builds on Qt 5.15, which is out of support.

Open an issue before larger changes, and keep [SETUP.md](SETUP.md) true when the build changes.

## Credits

Companion was made 2016–2019 by the Children of Gazimba team:

| Person | GitHub | Commit names | Work |
|--------|--------|--------------|------|
| Sebastian Mühlhaus (formerly Stickert) | [@b00dle](https://github.com/b00dle) | b00dle, sebastianWV, basticirca, basti_circa | Lead developer: app, tiles and audio, interactive maps, Spotify, networking and remote, TUIO tracking, database, installer |
| Hagen Hiller | [@hG3n](https://github.com/hG3n) | Hagen Hiller | TUIO input (`libs/qtuio`), Spotify integration (started it), image browser and thumbnails, map tokens, networking |
| Ephraim Schott | [@EphTron](https://github.com/EphTron) | EphTron, Ephra | Linux port, Python 3 support for the database tools |
| wassabivl | – | wassabivl | Map shapes and token colours, TUIO menu (2018) |

Many thanks to Florian Echtler (Bauhaus-Universität Weimar) for supporting the project as academic supervisor.

The 2018 interaction video: camera and editing by Lucas Zimmermann, Sebastian Stickert and Hagen Hiller. Its music credits are in the video's end titles.

The paper is by Sebastian Stickert, Hagen Hiller and Florian Echtler (Bauhaus-Universität Weimar). To cite it:

> Sebastian Stickert, Hagen Hiller and Florian Echtler. 2018. [Companion – A Software Toolkit for Digitally Aided Pen-and-Paper Tabletop Roleplaying](https://doi.org/10.1145/3266037.3266097). In *Adjunct Proceedings of the 31st Annual ACM Symposium on User Interface Software and Technology (UIST '18 Adjunct)*, Berlin, Germany. ACM.

## Licence

MIT, see [LICENSE](LICENSE). Exceptions: the TUIO and OSC files in `libs/qtuio/src` are derived from the Qt Toolkit and stay under the licence in their headers (LGPL-3.0 or GPL-2.0/3.0), and two icons in `app/src/_RES` are Google Material icons (Apache-2.0). The Windows binary ships Qt 5.15 libraries under the LGPL-3.0; [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [licenses/](licenses/) list everything it contains.
