; Inno Setup script for ARchVEctor (ARVE). Own file, apart from
; packaging/windows/tracedraw.iss, so the fork keeps merging with upstream.
; Its AppId and install folder differ from TraceDraw's on purpose: this
; setup never replaces an installed TraceDraw.
; Build: ISCC.exe /DVersion=0.1.0 /DSrcDir=<dir with tracedraw.exe> archvector\installer\arve.iss
; Writes dist\tracedraw-<version>-windows-x86_64-setup.exe

#ifndef Version
  #define Version "1.0.1"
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
; The name the in-app update (Help > Updates) looks for in a release.
OutputBaseFilename=tracedraw-{#Version}-windows-x86_64-setup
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
Source: "{#SrcDir}\tracedraw_thumbnailer.dll"; DestDir: "{app}"; Flags: ignoreversion restartreplace uninsrestartdelete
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
; default from the program that has it.
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document"; ValueType: string; ValueName: ""; ValueData: "ARchVEctor drawing"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\tracedraw.exe,0"
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\tracedraw.exe"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.cdr\OpenWithProgids"; ValueType: string; ValueName: "ARchVEctor.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.tdraw\OpenWithProgids"; ValueType: string; ValueName: "ARchVEctor.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.arve\OpenWithProgids"; ValueType: string; ValueName: "ARchVEctor.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.arve"; ValueType: string; ValueName: ""; ValueData: "ARchVEctor.Document"; Flags: uninsdeletevalue; Tasks: assocarve

; Explorer thumbnails and the Preview Pane for .arve, .tdraw and .cdr: the
; same handlers, with the same class ids, as TraceDraw's (they are tied to
; its setup by tests, so they stay). With both installed the handler is
; registered once, by the setup that ran last.
Root: HKA; Subkey: "Software\Classes\CLSID\{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; ValueType: string; ValueName: ""; ValueData: "ARchVEctor thumbnails"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\CLSID\{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}\InprocServer32"; ValueType: string; ValueName: ""; ValueData: "{app}\tracedraw_thumbnailer.dll"
Root: HKA; Subkey: "Software\Classes\CLSID\{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}\InprocServer32"; ValueType: string; ValueName: "ThreadingModel"; ValueData: "Apartment"
Root: HKA; Subkey: "Software\Classes\CLSID\{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; ValueType: dword; ValueName: "DisableProcessIsolation"; ValueData: "0"
Root: HKA; Subkey: "Software\Classes\.tdraw\ShellEx\{{e357fccd-a995-4576-b01f-234630154e96}"; ValueType: string; ValueName: ""; ValueData: "{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\.arve\ShellEx\{{e357fccd-a995-4576-b01f-234630154e96}"; ValueType: string; ValueName: ""; ValueData: "{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document\ShellEx\{{e357fccd-a995-4576-b01f-234630154e96}"; ValueType: string; ValueName: ""; ValueData: "{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tdraw\ShellEx\{{e357fccd-a995-4576-b01f-234630154e96}"; ValueType: string; ValueName: ""; ValueData: "{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arve\ShellEx\{{e357fccd-a995-4576-b01f-234630154e96}"; ValueType: string; ValueName: ""; ValueData: "{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cdr\ShellEx\{{e357fccd-a995-4576-b01f-234630154e96}"; ValueType: string; ValueName: ""; ValueData: "{{6B1E5D3A-2F41-4C8E-9B7A-1D2C3E4F5A60}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\CLSID\{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; ValueType: string; ValueName: ""; ValueData: "ARchVEctor preview"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\CLSID\{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}\InprocServer32"; ValueType: string; ValueName: ""; ValueData: "{app}\tracedraw_thumbnailer.dll"
Root: HKA; Subkey: "Software\Classes\CLSID\{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}\InprocServer32"; ValueType: string; ValueName: "ThreadingModel"; ValueData: "Apartment"
Root: HKA; Subkey: "Software\Classes\CLSID\{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; ValueType: string; ValueName: "AppID"; ValueData: "{{6d2b5079-2f0b-48dd-ab7f-97cec514d30b}"
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\PreviewHandlers"; ValueType: string; ValueName: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; ValueData: "ARchVEctor preview"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.tdraw\ShellEx\{{8895b1c6-b41f-4c1c-a562-0d564250836f}"; ValueType: string; ValueName: ""; ValueData: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\.arve\ShellEx\{{8895b1c6-b41f-4c1c-a562-0d564250836f}"; ValueType: string; ValueName: ""; ValueData: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ARchVEctor.Document\ShellEx\{{8895b1c6-b41f-4c1c-a562-0d564250836f}"; ValueType: string; ValueName: ""; ValueData: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tdraw\ShellEx\{{8895b1c6-b41f-4c1c-a562-0d564250836f}"; ValueType: string; ValueName: ""; ValueData: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arve\ShellEx\{{8895b1c6-b41f-4c1c-a562-0d564250836f}"; ValueType: string; ValueName: ""; ValueData: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cdr\ShellEx\{{8895b1c6-b41f-4c1c-a562-0d564250836f}"; ValueType: string; ValueName: ""; ValueData: "{{3C9B0727-3F4F-4DFB-9993-68CAF8283667}"; Flags: uninsdeletekey

[Run]
Filename: "{app}\tracedraw.exe"; Description: "{cm:LaunchProgram,ARchVEctor}"; Flags: nowait postinstall skipifsilent shellexec runasoriginaluser
; Help > Updates > Install runs this setup quietly with /relaunch=1: the new version starts by itself.
Filename: "{app}\tracedraw.exe"; Flags: nowait shellexec runasoriginaluser; Check: RelaunchRequested

[Code]
function RelaunchRequested: Boolean;
begin
  Result := ExpandConstant('{param:relaunch|0}') = '1';
end;
