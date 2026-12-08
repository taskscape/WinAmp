; ============================================================================
; Winamp.iss - Inno Setup installer for the x64 Windows build of Winamp.
;
; Packages the staged release payload produced by scripts\build-winamp.ps1:
;   Build\Winamp_x64_Release\  (winamp.exe, System, Plugins, Skins, ...)
;
; Compile with:
;   ISCC.exe installer\Winamp.iss
; Override the payload location or output folder when needed:
;   ISCC.exe /DPayloadDir=..\..\stage\x64 installer\Winamp.iss
; ============================================================================

#ifndef PayloadDir
  #define PayloadDir "..\Build\Winamp_x64_Release"
#endif

#ifndef OutputDir
  #define OutputDir "..\Build\installer"
#endif

; The version comes from the built executable, so the installer can never
; drift out of sync with the payload (same pattern as PeerSync's installer).
#define AppExe PayloadDir + "\winamp.exe"
#define AppVer GetVersionNumbersString(AppExe)
#if AppVer == ""
  #error Build Winamp x64 Release first; winamp.exe not found or has no version info
#endif

[Setup]
AppId={{6D8B1FF8-73E7-42B8-9622-D1FD6286B46D}
AppName=Winamp
AppVersion={#AppVer}
AppPublisher=Winamp SA
AppPublisherURL=https://www.winamp.com/
AppSupportURL=https://www.winamp.com/
AppCopyright=(c) 1997-2023 Winamp SA
VersionInfoVersion={#AppVer}
VersionInfoProductVersion={#AppVer}
DefaultDirName={autopf}\Winamp
DefaultGroupName=Winamp
DisableProgramGroupPage=yes
LicenseFile={#PayloadDir}\license\license.rtf
SetupIconFile=..\Src\Winamp\resource\WinampIcon.ico
UninstallDisplayIcon={app}\winamp.exe
OutputDir={#OutputDir}
OutputBaseFilename=Winamp-{#AppVer}-x64-Setup
; This build is x64 only; refuse to run on anything else and keep the
; {app} path out of the 32-bit WOW6432Node (PeerSync/SecureNotes pattern).
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=commandline dialog
CloseApplications=yes
RestartApplications=no
ChangesAssociations=yes
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop icon"; GroupDescription: "Additional icons:"
Name: "agent"; Description: "Start the Winamp &Agent when I sign in (tray icon, keeps file associations)"; GroupDescription: "Integration:"
Name: "assoc_audio"; Description: "Make Winamp the default player for &audio files"; GroupDescription: "File associations:"
Name: "assoc_video"; Description: "Make Winamp the default player for &video files"; GroupDescription: "File associations:"
Name: "assoc_playlist"; Description: "Make Winamp the default player for &playlists"; GroupDescription: "File associations:"

[Files]
; User-editable state: ship defaults, but never clobber settings or playlists
; from an earlier installation (SecureNotes appsettings.json pattern).
Source: "{#PayloadDir}\Winamp.ini"; DestDir: "{app}"; Flags: onlyifdoesntexist
Source: "{#PayloadDir}\Winamp.m3u"; DestDir: "{app}"; Flags: onlyifdoesntexist
Source: "{#PayloadDir}\Winamp.m3u8"; DestDir: "{app}"; Flags: onlyifdoesntexist
Source: "{#PayloadDir}\*"; DestDir: "{app}"; Excludes: "Winamp.ini,Winamp.m3u,Winamp.m3u8,Winamp.q1"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Winamp"; Filename: "{app}\winamp.exe"; WorkingDir: "{app}"
Name: "{group}\What's new?"; Filename: "{app}\whatsnew.txt"
Name: "{autodesktop}\Winamp"; Filename: "{app}\winamp.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Registry]
; Classic App Paths registration so "start winamp" and shell lookups resolve.
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\App Paths\winamp.exe"; ValueType: string; ValueData: "{app}\winamp.exe"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\App Paths\winamp.exe"; ValueType: string; ValueName: "Path"; ValueData: "{app}"; Flags: uninsdeletekey

; Winamp Agent autostart (mirrors the official installer's agent component).
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "WinampAgent"; ValueData: """{app}\winampa.exe"""; Tasks: agent; Flags: uninsdeletevalue

; ProgIDs are always registered (harmless, enables the "Open with" list);
; only the default-value takeover below is task gated. The ProgID tree is
; removed on uninstall with the root key.
Root: HKCR; Subkey: "Winamp.File.Audio"; ValueType: string; ValueData: "Winamp Media File (Audio)"; Flags: uninsdeletekey
Root: HKCR; Subkey: "Winamp.File.Audio\DefaultIcon"; ValueType: string; ValueData: "{app}\winamp.exe,0"
Root: HKCR; Subkey: "Winamp.File.Audio\shell\open\command"; ValueType: string; ValueData: """{app}\winamp.exe"" ""%1"""
Root: HKCR; Subkey: "Winamp.File.Audio\shell\enqueue\command"; ValueType: string; ValueData: """{app}\winamp.exe"" /ADD ""%1"""
Root: HKCR; Subkey: "Winamp.File.Video"; ValueType: string; ValueData: "Winamp Media File (Video)"; Flags: uninsdeletekey
Root: HKCR; Subkey: "Winamp.File.Video\DefaultIcon"; ValueType: string; ValueData: "{app}\winamp.exe,0"
Root: HKCR; Subkey: "Winamp.File.Video\shell\open\command"; ValueType: string; ValueData: """{app}\winamp.exe"" ""%1"""
Root: HKCR; Subkey: "Winamp.File.Video\shell\enqueue\command"; ValueType: string; ValueData: """{app}\winamp.exe"" /ADD ""%1"""
Root: HKCR; Subkey: "Winamp.Playlist"; ValueType: string; ValueData: "Winamp Playlist File"; Flags: uninsdeletekey
Root: HKCR; Subkey: "Winamp.Playlist\DefaultIcon"; ValueType: string; ValueData: "{app}\winamp.exe,0"
Root: HKCR; Subkey: "Winamp.Playlist\shell\open\command"; ValueType: string; ValueData: """{app}\winamp.exe"" ""%1"""
Root: HKCR; Subkey: "Winamp.Playlist\shell\enqueue\command"; ValueType: string; ValueData: """{app}\winamp.exe"" /ADD ""%1"""

[Run]
Filename: "{app}\winamp.exe"; WorkingDir: "{app}"; Description: "Launch Winamp"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/f /im winampa.exe"; Flags: runhidden; RunOnceId: "KillWinampAgent"

[Code]
const
  AudioExts = '.mp3 .wav .flac .ogg .oga .m4a .aac .wma .mid .midi .rmi ' +
    '.mod .s3m .it .xm .mtm .aif .aiff .au .cda .voc .w64';
  VideoExts = '.avi .mkv .mp4 .m4v .flv .wmv .mov .mpg .mpeg .ogv .nsv';
  PlaylistExts = '.m3u .m3u8 .pls .b4s';

{ Register every extension in Exts for the given ProgID: always add an
  OpenWithProgids entry so Winamp shows up in Explorer's "Open with" list,
  and - when MakeDefault is set - take over the extension's default ProgID. }
procedure RegisterExtensions(const Exts, ProgID: String; const MakeDefault: Boolean);
var
  ExtList, Ext: String;
begin
  ExtList := Exts + ' ';
  while Pos(' ', ExtList) > 0 do
  begin
    Ext := Copy(ExtList, 1, Pos(' ', ExtList) - 1);
    ExtList := Copy(ExtList, Pos(' ', ExtList) + 1, MaxInt);
    if Ext <> '' then
    begin
      RegWriteStringValue(HKCR, Ext + '\OpenWithProgids', ProgID, '');
      if MakeDefault then
        RegWriteStringValue(HKCR, Ext, '', ProgID);
    end;
  end;
end;

{ Undo exactly what this installer did, without destroying the user's later
  choices: drop the Winamp OpenWith entries, and clear a default value only
  if it still points at a Winamp ProgID. }
procedure UnregisterExtensions(const Exts, ProgID: String);
var
  ExtList, Ext, Current: String;
begin
  ExtList := Exts + ' ';
  while Pos(' ', ExtList) > 0 do
  begin
    Ext := Copy(ExtList, 1, Pos(' ', ExtList) - 1);
    ExtList := Copy(ExtList, Pos(' ', ExtList) + 1, MaxInt);
    if Ext <> '' then
    begin
      if RegValueExists(HKCR, Ext + '\OpenWithProgids', ProgID) then
        RegDeleteValue(HKCR, Ext + '\OpenWithProgids', ProgID);
      if RegQueryStringValue(HKCR, Ext, '', Current) and
         ((Current = 'Winamp.File.Audio') or (Current = 'Winamp.File.Video') or
          (Current = 'Winamp.Playlist')) then
        RegDeleteValue(HKCR, Ext, '');
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep <> ssPostInstall then Exit;
  RegisterExtensions(AudioExts, 'Winamp.File.Audio', WizardIsTaskSelected('assoc_audio'));
  RegisterExtensions(VideoExts, 'Winamp.File.Video', WizardIsTaskSelected('assoc_video'));
  RegisterExtensions(PlaylistExts, 'Winamp.Playlist', WizardIsTaskSelected('assoc_playlist'));
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep <> usUninstall then Exit;
  UnregisterExtensions(AudioExts, 'Winamp.File.Audio');
  UnregisterExtensions(VideoExts, 'Winamp.File.Video');
  UnregisterExtensions(PlaylistExts, 'Winamp.Playlist');
end;
