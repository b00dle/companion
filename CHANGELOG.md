# Changelog

## 0.77.23 (2026-12-03)

First open-source release of Companion, the 2016–2019 desktop toolkit, merged into one repository and made buildable again.

- Builds with Qt 5.15.2 and MinGW 8.1 (64-bit) on Windows; one script builds the app and an Inno Setup installer ([SETUP.md](SETUP.md)).
- Windows installer: per user, no admin rights; the app creates its library database in `%LOCALAPPDATA%\CoG\companion` on first start; uninstalling asks before removing it.
- The six original repositories are merged with their history (see [README.md](README.md#history)); the submodules are gone.
- Spotify integration is outdated and left out of the default build (it needs a GPL-only Qt module); see [SETUP.md](SETUP.md#spotify-optional-outdated).
- Opening a damaged project file no longer crashes the app; it reports that the file holds no valid project.
- Projects and presets keep each sound tile's picture; a picture whose file is gone leaves the default background.
- Loading a project no longer turns on playback at random intervals for every sound tile.
- On Windows, the open and save dialogs start in the Documents folder instead of a folder from the 2018 development setup.
- Fix for Linux and macOS builds: the database API class had an outdated name (untested).
- Licence: MIT, with the third-party notices and licence texts shipped in the binary.
- Windows only for now; Linux and macOS are untested.
