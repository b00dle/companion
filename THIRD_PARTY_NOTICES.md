# Third-party notices

Companion's own code is under the MIT licence ([LICENSE](LICENSE)). The source and the Windows binary also contain the third-party software below. The full licence texts are in [licenses/](licenses/), which every binary build includes.

## In the Windows binary

### Qt 5.15.2

The binary ships these Qt libraries unmodified, as separate DLLs that you may replace with your own build of Qt 5.15: Qt5Core, Qt5Gui, Qt5Widgets, Qt5Multimedia, Qt5Network, Qt5Sql, Qt5Svg, and the plugins in `platforms`, `imageformats`, `iconengines`, `styles`, `audio`, `mediaservice`, `playlistformats`, `bearer` and `sqldrivers` (SQLite only).

- Licence: GNU Lesser General Public License v3 ([licenses/LGPL-3.0.txt](licenses/LGPL-3.0.txt), which builds on [licenses/GPL-3.0.txt](licenses/GPL-3.0.txt)).
- Copyright (C) The Qt Company Ltd. and other contributors.
- Third-party code inside these Qt libraries (zlib, PCRE2, HarfBuzz, FreeType, libpng, libjpeg-turbo, libtiff, libwebp, SQLite, double-conversion, MD4C, TinyCBOR and others), each with its copyright and licence text: [licenses/Qt-third-party.txt](licenses/Qt-third-party.txt), generated from Qt's own `qt_attribution.json` files.
- Corresponding source code: <https://download.qt.io/archive/qt/5.15/5.15.2/single/> (`qt-everywhere-src-5.15.2`). The binary was built from that release without changes.

Builds made with `-Spotify` (CONFIG+=spotify) also link Qt Network Authorization, which Qt 5 licenses under the GPL-3.0 only; such a binary is GPL-3.0 as a whole. The default build and the published installer do not include it.

### MinGW-w64 runtime

The binary ships `libgcc_s_seh-1.dll`, `libstdc++-6.dll` and `libwinpthread-1.dll` from MinGW-w64 8.1.

- libgcc and libstdc++: GNU GPL v3 with the GCC Runtime Library Exception ([licenses/GCC-runtime-exception-3.1.txt](licenses/GCC-runtime-exception-3.1.txt)), which allows distributing them with programs under any licence.
- winpthreads: MIT and BSD-style licences ([licenses/winpthreads.txt](licenses/winpthreads.txt)).

## In the source (and compiled into the binary)

### Qt TUIO and OSC code (libs/qtuio/src)

`qoscbundle*`, `qoscmessage*`, `qtuiohandler*`, `qtuio_p.h`, `qtuiocursor_p.h`, `qtuiotoken_p.h` and `qtuioblob_p.h` are derived from the TUIO touch plugin of the Qt Toolkit.

- Copyright (C) 2014 Robin Burchell, (C) 2016 The Qt Company Ltd., and modifications by the Companion contributors.
- Licence: LGPL-3.0, or GPL-2.0 / GPL-3.0, as stated in each file's header ([licenses/](licenses/)).

### Material icons (app/src/_RES)

`ic_view_list_24px.svg` and `ic_view_module_24px.svg` are Material Design icons by Google.

- Licence: Apache License 2.0 ([licenses/Apache-2.0.txt](licenses/Apache-2.0.txt)).

## Build and database tools (not in the binary)

- Inno Setup, <https://jrsoftware.org/files/is/license.txt>, builds the installer.
- SQLAlchemy (MIT) and Alembic (MIT) are used by the scripts in `db/`.
