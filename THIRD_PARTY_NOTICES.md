# Third-party notices

Companion's own code is under the MIT licence ([LICENSE](LICENSE)). The source and the Windows binary also contain the following third-party software.

## Qt 5.15.2

The Windows binary ships these Qt libraries and plugins unmodified, as separate DLLs: Qt5Core, Qt5Gui, Qt5Widgets, Qt5Multimedia, Qt5Network, Qt5NetworkAuth, Qt5Sql, Qt5Svg and plugins (platforms, imageformats, iconengines, styles, audio, mediaservice, playlistformats, bearer, sqldrivers), plus ANGLE (libEGL, libGLESv2), d3dcompiler_47 and opengl32sw (Mesa llvmpipe).

- Licence: GNU Lesser General Public License v3 (LGPL-3.0), <https://www.gnu.org/licenses/lgpl-3.0.html>. Some bundled components carry additional permissive licences, listed at <https://doc.qt.io/qt-5/licenses-used-in-qt.html>.
- Copyright (C) The Qt Company Ltd. and other contributors.
- Source code: <https://download.qt.io/archive/qt/5.15/5.15.2/single/>. Because the libraries are dynamically linked, you may replace them with your own build of Qt 5.15.

## Qt TUIO and OSC sources (libs/qtuio/src)

`qoscbundle*`, `qoscmessage*`, `qtuio_p.h`, `qtuiocursor_p.h` and `qtuiotoken_p.h` are adapted from the TUIO touch plugin of the Qt Toolkit.

- Copyright (C) 2014 Robin Burchell, (C) 2016 The Qt Company Ltd.
- Licence: LGPL-3.0, or GPL-2.0 / GPL-3.0, as stated in each file's header.

## MinGW-w64 runtime

The Windows binary ships `libgcc_s_seh-1.dll`, `libstdc++-6.dll` and `libwinpthread-1.dll` from MinGW-w64 8.1.

- libgcc and libstdc++: GNU GPL v3 with the GCC Runtime Library Exception, <https://www.gnu.org/licenses/gcc-exception-3.1.html>.
- winpthreads: MIT and BSD-style licences, <https://sourceforge.net/p/mingw-w64/mingw-w64/ci/master/tree/mingw-w64-libraries/winpthreads/COPYING>.

## Build and database tools (not shipped in the binary)

- Inno Setup, <https://jrsoftware.org/files/is/license.txt>, builds the installer.
- SQLAlchemy (MIT) and Alembic (MIT) are used by the scripts in `db/`.
