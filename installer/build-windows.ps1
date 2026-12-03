# Builds the Companion desktop app and its Windows installer.
#
# Needs: Qt 5.15.2 for MinGW 8.1 64-bit with the Qt Network Authorization module, the MinGW 8.1 toolchain
# and Inno Setup 6 (not needed with -SkipInstaller). Without a Qt account, aqtinstall gets Qt (see SETUP.md):
#   pip install aqtinstall
#   python -m aqt install-qt windows desktop 5.15.2 win64_mingw81 -m qtnetworkauth -O C:\Qt
#   python -m aqt install-tool windows desktop tools_mingw qt.tools.win64_mingw810 -O C:\Qt
#   winget install JRSoftware.InnoSetup
#
# Usage (from the repo root): powershell -ExecutionPolicy Bypass -File installer\build-windows.ps1 -QtRoot C:\Qt [-Version 1.0.0] [-SkipInstaller]
# Full guide: SETUP.md
# Output: build-win64\dist (portable app folder) and build-win64\installer\companion-setup-<version>-win64.exe

param(
    [string]$QtRoot = "C:\Qt",
    [string]$Version = "1.0.0",
    [string]$Iscc = "",
    [switch]$SkipInstaller
)
$ErrorActionPreference = "Stop"

$repo = Split-Path -Parent $PSScriptRoot
$qtBin = Join-Path $QtRoot "5.15.2\mingw81_64\bin"
$mingwBin = Join-Path $QtRoot "Tools\mingw810_64\bin"
foreach ($p in @($qtBin, $mingwBin)) { if (-not (Test-Path $p)) { throw "Missing $p (see the header of this script)" } }
$env:PATH = "$mingwBin;$qtBin;$env:PATH"

# aqtinstall can fail to patch qmake.exe; a qt.conf next to it sets the same paths
$qtConf = Join-Path $qtBin "qt.conf"
if (-not (Test-Path $qtConf)) { Set-Content -Path $qtConf -Value "[Paths]`nPrefix=.." -Encoding ASCII }

# Spotify credentials are compiled in as a resource; public builds ship without them (Spotify tiles stay off)
$creds = Join-Path $repo "app\src\_RES\spotify_credentials.json"
if (-not (Test-Path $creds)) { Set-Content -Path $creds -Value "{}" -Encoding ASCII }

$build = Join-Path $repo "build-win64"
New-Item -ItemType Directory -Force $build | Out-Null
Push-Location $build
try {
    & qmake.exe (Join-Path $repo "app\src\companion-qt-tool.pro") "CONFIG+=release"
    if ($LASTEXITCODE) { throw "qmake failed" }
    & mingw32-make.exe -j $env:NUMBER_OF_PROCESSORS
    if ($LASTEXITCODE) { throw "build failed" }

    $dist = Join-Path $build "dist"
    if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
    New-Item -ItemType Directory $dist | Out-Null
    Copy-Item "release\companion-desktop.exe" $dist
    # no --release: windeployqt 5.15.2 misreads the MinGW release plugins as debug builds and skips them
    & windeployqt.exe --no-translations --compiler-runtime (Join-Path $dist "companion-desktop.exe")
    if ($LASTEXITCODE) { throw "windeployqt failed" }
    # only SQLite is used
    Remove-Item (Join-Path $dist "sqldrivers\qsqlodbc.dll"), (Join-Path $dist "sqldrivers\qsqlpsql.dll") -ErrorAction SilentlyContinue
    # empty library database; the app copies it to %LOCALAPPDATA%\CoG\companion on first start
    Copy-Item (Join-Path $PSScriptRoot "companion.db") $dist
    # licence texts travel with the binary (Qt is LGPL-3.0)
    Copy-Item (Join-Path $repo "LICENSE"), (Join-Path $repo "THIRD_PARTY_NOTICES.md") $dist
} finally { Pop-Location }

if ($SkipInstaller) { Write-Host "Built $dist"; return }

if (-not $Iscc) {
    $Iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Iscc) { throw "Inno Setup 6 not found (winget install JRSoftware.InnoSetup)" }
& $Iscc "/DAppVersion=$Version" (Join-Path $PSScriptRoot "companion.iss")
if ($LASTEXITCODE) { throw "installer build failed" }
