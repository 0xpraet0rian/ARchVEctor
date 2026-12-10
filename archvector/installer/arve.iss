; Inno Setup script for ARchVEctor (ARVE). Own file, apart from
; packaging/windows/tracedraw.iss, so the fork keeps merging with upstream.
; Its AppId and install folder differ from TraceDraw's on purpose: this
; setup never replaces an installed TraceDraw.
; Build: ISCC.exe /DVersion=0.1.0 /DSrcDir=<dir with tracedraw.exe> archvector\installer\arve.iss
; Writes dist\ARchVEctor-<version>-setup.exe

#ifndef Version
  #define Version "0.1.0"
#endif
#ifndef SrcDir
  #define SrcDir "..\..\target\release"
#endif

[Setup]
AppId={{B3F1A4C2-6D0E-4E57-9A2B-7C41D8E5F6A9}
AppName=ARchVEctor
AppVersion={#Version}
AppPublisher=ARchVEctor
AppPublisherURL=https://arve.afrapp.uk
AppSupportURL=https://github.com/0xpraet0rian/ARchVEctor/issues
DefaultDirName={autopf}\ARchVEctor
DefaultGroupName=ARchVEctor
UninstallDisplayIcon={app}\tracedraw.exe
OutputDir=..\..\dist
OutputBaseFilename=ARchVEctor-{#Version}-setup
SetupIconFile=..\..\assets\icon\tracedraw.ico
LicenseFile=..\..\LICENSE-MIT
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes
SetupLogging=yes
ShowLanguageDialog=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
; Off unless ticked: ARVE then opens .arve files by double click.
Name: "assocarve"; Description: "Open .arve files with ARchVEctor"; GroupDescription: "File types:"; Flags: unchecked

[Files]
Source: "{#SrcDir}\tracedraw.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\LICENSE-MIT"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\LICENSE-APACHE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\ATTRIBUTION.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\PRIVACY.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\ARchVEctor"; Filename: "{app}\tracedraw.exe"
Name: "{group}\{cm:UninstallProgram,ARchVEctor}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\ARchVEctor"; Filename: "{app}\tracedraw.exe"; Tasks: desktopicon

[Registry]
; Its own program id; "Open with" for .cdr and .tdraw without taking the
; default from the program that has it. No Explorer thumbnail or preview
; handlers: those keys belong to TraceDraw and would be overwritten.
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document"; ValueType: string; ValueName: ""; ValueData: "ARchVEctor drawing"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\tracedraw.exe,0"
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\tracedraw.exe"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.cdr\OpenWithProgids"; ValueType: string; ValueName: "ARchVEctor.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.tdraw\OpenWithProgids"; ValueType: string; ValueName: "ARchVEctor.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.arve\OpenWithProgids"; ValueType: string; ValueName: "ARchVEctor.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.arve"; ValueType: string; ValueName: ""; ValueData: "ARchVEctor.Document"; Flags: uninsdeletevalue; Tasks: assocarve

[Run]
Filename: "{app}\tracedraw.exe"; Description: "{cm:LaunchProgram,ARchVEctor}"; Flags: nowait postinstall skipifsilent shellexec runasoriginaluser
