; Inno Setup script for Offline Horizon Client Installer (Windows x64 / ARM64)
#define MyAppName "Horizon Launcher"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Horizon Project"
#define MyAppExeName "HorizonLauncher.exe"

[Setup]
AppId={{9B7E4F28-09F2-4826-BD5C-E05DE681B43A}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\HorizonClient
DefaultGroupName={#MyAppName}
OutputDir=..\dist
OutputBaseFilename=HorizonClient_Setup_Windows
Compression=lzma2/ultra64
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64 arm64
PrivilegesRequired=lowest

[Files]
Source: "..\..\launcher\bin\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\emulator_bin\*"; DestDir: "{app}\emulator"; Flags: ignoreversion recursesubdirs
Source: "..\..\avd_payload\*"; DestDir: "{userappdata}\Horizon\avd"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
