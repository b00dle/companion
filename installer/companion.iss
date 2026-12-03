; Inno Setup script for the Companion desktop app (Windows, 64-bit).
; Built by installer\build-windows.ps1, which stages the app into build-win64\dist first.
; Compile by hand: ISCC.exe /DAppVersion=0.77.23 installer\companion.iss

#ifndef AppVersion
  #define AppVersion "0.77.23"
#endif
#define AppName "Companion"
#define AppExe "companion-desktop.exe"
#define DistDir "..\build-win64\dist"

[Setup]
AppId={{F76B7EE2-EC01-42C3-A3C4-B443149EDD9A}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=companion.digital
AppPublisherURL=https://companion.digital
AppSupportURL=https://companion.digital
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
; installs per user without admin rights; users may still choose "install for all users"
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\app\src\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
OutputDir=..\build-win64\installer
OutputBaseFilename=companion-setup-{#AppVersion}-win64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; the app, its Qt runtime and the empty database template (copied to the user's data folder on first start)
Source: "{#DistDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[Code]
// The library database lives in %LOCALAPPDATA%\CoG\companion. It holds the user's own data,
// so the uninstaller asks before removing it.
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir: String;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    DataDir := ExpandConstant('{localappdata}\CoG\companion');
    if DirExists(DataDir) then
      if (not UninstallSilent) and (MsgBox('Also remove your Companion library (sound, image and preset entries) from' + #13#10 + DataDir + '?' + #13#10#13#10 + 'Your media files themselves are never touched.', mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES) then
      begin
        DelTree(DataDir, True, True, True);
        RemoveDir(ExpandConstant('{localappdata}\CoG'));
      end;
  end;
end;
