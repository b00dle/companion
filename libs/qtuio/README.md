# libs/qtuio

TUIO input for Companion (formerly the repository companion-qtuio): receives OSC messages over UDP from a TUIO tracker (touch tables, camera-tracked tokens) and turns them into cursor, token and blob events the app uses on maps.

- `qtuiohandler.*` – listens on a UDP address and port and emits Qt signals for cursors, tokens and blobs. Its default is `127.0.0.1:3333`; the app binds to all interfaces on port 3333 and lets the user change it in **Tools → Tuio Control Panel...**.
- `qoscbundle*`, `qoscmessage*` – OSC parsing; `qtuio_p.h`, `qtuiocursor_p.h`, `qtuiotoken_p.h`, `qtuioblob_p.h` – the TUIO object types.
- Networking comes from [libs/sockets](../sockets/) (`UdpClient`).

## Use

The app includes it with `include(../../libs/qtuio/src/companion-qtuio.pri)`. `src/companion-qtuio.pro` builds a standalone viewer (`main.cpp`, `main_window.*`, `main_widget.*`) for testing a tracker. Any TUIO 1.1 source works, for example the TUIO simulator from <https://www.tuio.org/?software>.

## Licence

The TUIO and OSC files (`qoscbundle*`, `qoscmessage*`, `qtuiohandler*`, `qtuio_p.h`, `qtuiocursor_p.h`, `qtuiotoken_p.h`, `qtuioblob_p.h`) are derived from Qt's TUIO touch plugin and stay under the licence in their headers (LGPL-3.0 or GPL-2.0/3.0). The standalone viewer is MIT, like the rest of the repository.
