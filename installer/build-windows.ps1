# Builds the Companion desktop app and its Windows installer. Full guide: SETUP.md
#
# Needs Qt 5.15.2 for MinGW 8.1 64-bit, the MinGW 8.1 toolchain, and Inno Setup 6 for the installer
# (see SETUP.md for how to install them without a Qt account).
#
# Usage, from the repository root in PowerShell:
#   powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt [-Version 0.77.23] [-SkipInstaller] [-Clean] [-Spotify]
#
#   -SkipInstaller  build the portable app folder only (build-win64\dist)
#   -Clean          delete build-win64 first (use this for a verification build)
#   -Spotify        include the (outdated) Spotify integration; needs app\src\_RES\spotify_credentials.json.
#                   Such a build contains your Spotify secret and GPL-only Qt code: for personal use only,
#                   so the installer step is refused.
#
# Output: build-win64\dist (portable app folder) and build-win64\installer\companion-setup-<version>-win64.exe
# Side effect outside the repository: writes qt.conf next to qmake.exe if it is missing (see SETUP.md, Troubleshooting).

param(
    [string]$QtRoot = "C:\Qt",
    [string]$Version = "0.77.23",
    [string]$Iscc = "",
    [switch]$SkipInstaller,
    [switch]$Clean,
    [switch]$Spotify
)
$ErrorActionPreference = "Stop"

$repo = Split-Path -Parent $PSScriptRoot
$qtBin = Join-Path $QtRoot "5.15.2\mingw81_64\bin"
$mingwBin = Join-Path $QtRoot "Tools\mingw810_64\bin"
foreach ($p in @($qtBin, $mingwBin)) { if (-not (Test-Path $p)) { throw "Missing $p (see SETUP.md, step 2)" } }
$env:PATH = "$mingwBin;$qtBin;$env:PATH"

# aqtinstall can fail to patch qmake.exe; a qt.conf next to it sets the same paths
$qtConf = Join-Path $qtBin "qt.conf"
if (-not (Test-Path $qtConf)) { Set-Content -Path $qtConf -Value "[Paths]`nPrefix=.." -Encoding ASCII }

$qmakeArgs = @((Join-Path $repo "app\src\companion-qt-tool.pro"), "CONFIG+=release")
if ($Spotify) {
    $creds = Join-Path $repo "app\src\_RES\spotify_credentials.json"
    if (-not (Test-Path $creds)) { throw "-Spotify needs $creds (see SETUP.md, Spotify)" }
    if (-not $SkipInstaller) { throw "-Spotify builds are for personal use only; add -SkipInstaller" }
    $qmakeArgs += "CONFIG+=spotify"
}

$build = Join-Path $repo "build-win64"
if ($Clean -and (Test-Path $build)) { Remove-Item -Recurse -Force $build }
New-Item -ItemType Directory -Force $build | Out-Null
Push-Location $build
try {
    & qmake.exe @qmakeArgs
    if ($LASTEXITCODE) { throw "qmake failed" }
    & mingw32-make.exe -j $env:NUMBER_OF_PROCESSORS
    if ($LASTEXITCODE) { throw "build failed" }

    $dist = Join-Path $build "dist"
    if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
    New-Item -ItemType Directory $dist | Out-Null
    Copy-Item "release\companion-desktop.exe" $dist
    # No --release: windeployqt 5.15.2 misreads the MinGW release plugins as debug builds and skips them.
    # The app draws with the raster engine, so the OpenGL fallbacks (ANGLE, Mesa) are left out.
    & windeployqt.exe --no-translations --compiler-runtime --no-angle --no-opengl-sw (Join-Path $dist "companion-desktop.exe")
    if ($LASTEXITCODE) { throw "windeployqt failed" }
    # only SQLite is used
    Remove-Item (Join-Path $dist "sqldrivers\qsqlodbc.dll"), (Join-Path $dist "sqldrivers\qsqlpsql.dll") -ErrorAction SilentlyContinue
    # empty library database; the app copies it to %LOCALAPPDATA%\CoG\companion on first start
    Copy-Item (Join-Path $PSScriptRoot "companion.db") $dist
    # licence texts travel with the binary (Qt is LGPL-3.0)
    Copy-Item (Join-Path $repo "LICENSE"), (Join-Path $repo "THIRD_PARTY_NOTICES.md") $dist
    Copy-Item -Recurse (Join-Path $repo "licenses") (Join-Path $dist "licenses")
} finally { Pop-Location }

if ($SkipInstaller) { Write-Host "Built $dist"; return }

if (-not $Iscc) {
    $Iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Iscc) { throw "Inno Setup 6 not found (winget install JRSoftware.InnoSetup)" }
& $Iscc "/DAppVersion=$Version" (Join-Path $PSScriptRoot "companion.iss")
if ($LASTEXITCODE) { throw "installer build failed" }
Write-Host "Built $(Join-Path $build "installer\companion-setup-$Version-win64.exe")"
