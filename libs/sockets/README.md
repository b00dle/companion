# libs/sockets

Small Qt networking layer used by Companion's remote access (formerly the repository companion-qt-sockets).

- `server.*`, `client.*` – TCP server and client exchanging `NetworkMessage`s.
- `network_message.*` – a message is a JSON object `{"msg": <name>, "kwargs": {...}, "err": <error or "">}`.
- `udp_broadcast_server.*`, `udp_broadcast_client.*`, `udp_client.*` – UDP broadcast so clients find the host in the local network, and a plain UDP client (also used by `libs/qtuio`).

## Use

The app includes the library with `include(../../libs/sockets/src/companion-qt-sockets.pri)`. `src/companion-qt-sockets.pro` builds a standalone test app (`main.cpp`, `main_window.*`, `client_widget.*`) for trying server and client by hand: open it in Qt Creator or run `qmake` and `mingw32-make` in a build folder.

Licence: MIT (see the repository [LICENSE](../../LICENSE)).
