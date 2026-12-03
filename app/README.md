# app: the Companion desktop app

Qt 5 / C++ desktop app (qmake). Build it with [SETUP.md](../SETUP.md); this page is a map of the code.

## Code map (`src/`)

| Folder | What it does |
|--------|--------------|
| `main.cpp`, `main_window.*`, `companion_widget.*` | Start-up, main window and the central widget that wires library, canvas and menus together |
| `tile/` | The canvas (`canvas.*`) and its tiles: playlist (sound) tiles, nested tiles, Spotify tiles, map tiles |
| `playlist/`, `sound/` | Playlists of sound files, their players and settings (loop, shuffle, random intervals) |
| `image/` | Image browser, the second-screen image display, interactive maps with tokens, shapes and fog of war |
| `category/`, `preset/` | Library categories and saved tile presets |
| `db/` | SQLite access: the database API and Qt models for the library views |
| `resources/` | Shared paths and pixmaps (`lib.cpp`), importing files and folders into the library |
| `spotify/` | Spotify Web API: OAuth2 login, remote control and the tile configuration dialog |
| `tuio/`, `tracking/` | TUIO input (cursors, tokens, blobs) and trackers that link physical tokens to map tokens |
| `web/` | Remote access: TCP server and UDP discovery for the Android remote (see below) |
| `json/`, `misc/`, `log/` | Drag-and-drop parsing, small widgets, file logger |
| `_TEST/` | Early prototypes, still compiled |
| `_RES/` | Icons, the dark style sheet, `resources.qrc` |

## Data

- **Library database:** SQLite at `%LOCALAPPDATA%\CoG\companion\companion.db` on Windows, created on first start from the `companion.db` next to the exe (schema in [db/](../db/)). Linux and macOS: `../companion-shared-files/companion.db` relative to the binary.
- **Projects:** canvas layouts are saved by the user as JSON files (File → Save Project).
- The app stores references to media files; it never moves or deletes them.

## Remote protocol

The app listens on TCP port 41736 and announces itself by UDP broadcast on the same port as "Companion Host" (`web/socket_host_widget.cpp`). Messages are JSON objects `{"msg": <name>, "kwargs": {...}, "err": ""}` (`libs/sockets/src/network_message.*`):

| Message (remote → app) | Reply |
|------------------------|-------|
| `get_project` | `set_project` with the canvas as JSON |
| `toggle_tile_activation` `{uuid}` | `set_tile_active` `{uuid, state}` |
| `store_layout` `{name, json}` | stores a per-device layout in the project |
