# app: the Companion desktop app

Qt 5 / C++ desktop app (qmake). Build it with [SETUP.md](../SETUP.md); how to use it is in the README's [First steps](../README.md#first-steps). This page is a map of the code.

## Code map (`src/`)

| Folder | What it does |
|--------|--------------|
| `main.cpp`, `main_window.*`, `companion_widget.*` | Start-up, main window, and the central widget that wires library, canvas and menus together |
| `tile/` | The canvas (`canvas.*`) and its tiles: playlist (sound) tiles, nested tiles, Spotify tiles, map tiles |
| `playlist/`, `sound/` | Playlists of sound files, their players and settings (loop, shuffle, random intervals) |
| `image/` | Image browser, the "Companion Stage" window, interactive maps with tokens, shapes and fog of war |
| `category/`, `preset/` | Library categories and saved tile presets |
| `db/` | SQLite access: the database API and Qt models for the library views |
| `resources/` | Shared paths and pixmaps (`lib.cpp`), importing files and folders into the library |
| `spotify/` | Spotify Web API (outdated, see [SETUP.md](../SETUP.md#spotify-optional-outdated)); the login only works in builds with `CONFIG+=spotify` |
| `tuio/`, `tracking/` | TUIO input (cursors, tokens, blobs) and trackers that link physical tokens to map tokens |
| `web/` | Remote access: TCP server and UDP discovery (see below) |
| `json/`, `misc/`, `log/` | Drag-and-drop parsing, small widgets, file logger |
| `_TEST/` | Early prototypes, not built; kept for reference |
| `_RES/` | Icons, the dark style sheet, `resources.qrc` (`spotify.qrc` only with `CONFIG+=spotify`) |

## Data

- **Library database:** SQLite at `%LOCALAPPDATA%\CoG\companion\companion.db` on Windows ("CoG" is Children of Gazimba, the team), created on first start from the `companion.db` next to the exe (schema in [db/](../db/)). Linux and macOS use a different location; see [SETUP.md](../SETUP.md#linux-and-macos).
- **Projects:** canvas layouts are saved by the user as JSON files (File → Save Project).
- The app stores references to media files; it never moves or deletes them.

## Remote protocol

The remote server is off until the user opens **Tools → Run Socket Host...**. Then the app listens on TCP port 41736 and announces itself by UDP broadcast on the same port as "Companion Host" (`web/socket_host_widget.cpp`). Messages are JSON objects `{"msg": <name>, "kwargs": {...}, "err": ""}` (`libs/sockets/src/network_message.*`). This is all you need to write your own remote; the Android remote of 2018 was never published.

| Message | Direction | Meaning |
|---------|-----------|---------|
| `set_project` | app → remote | Sent right after a remote connects, and as the reply to `get_project`: the canvas as JSON |
| `get_project` | remote → app | Asks for the project |
| `toggle_tile_activation` `{uuid}` | remote → app | Toggles a tile; the reply is `set_tile_active` `{uuid, state}` |
| `store_layout` `{name, json}` | remote → app | Stores a per-device layout in the project; the reply is `store_layout` `{name}` with `err` set if the layout could not be parsed |
