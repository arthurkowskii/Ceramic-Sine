; Ceramic Sine 0.1.0 — Windows VST3 installer (Inno Setup 6)
#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif
#ifndef BuildDir
  #define BuildDir "..\build\CeramicSine_artefacts\Release\VST3"
#endif

[Setup]
AppId={{D3F14D3A-46E5-4B02-9B86-5A17A6D013E1}
AppName=Ceramic Sine
AppVersion={#AppVersion}
AppVerName=Ceramic Sine {#AppVersion}
AppPublisher=Arthur Kowskii
AppPublisherURL=https://github.com/arthurkowskii/Ceramic-Sine
AppSupportURL=https://github.com/arthurkowskii/Ceramic-Sine
AppUpdatesURL=https://github.com/arthurkowskii/Ceramic-Sine/releases
VersionInfoVersion={#AppVersion}.0
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
DefaultDirName={autopf}\Ceramic Sine
DisableDirPage=yes
DefaultGroupName=Ceramic Sine
DisableProgramGroupPage=yes
AllowNoIcons=yes
UninstallDisplayName=Ceramic Sine {#AppVersion}
UninstallDisplayIcon={app}\setup.ico
SetupIconFile=..\assets\icon.ico
OutputDir=..\dist
OutputBaseFilename=Ceramic-Sine-{#AppVersion}-Windows-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes
CloseApplications=no
RestartApplications=no
ChangesAssociations=no
MinVersion=10.0

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Code]
function Vst3Dir(Param: String): String;
var
  I: Integer;
  P: String;
begin
  Result := ExpandConstant('{localappdata}\Programs\Common\VST3');
  for I := 1 to ParamCount do
  begin
    P := ParamStr(I);
    if CompareText(Copy(P, 1, 9), '/VST3DIR=') = 0 then
      if Length(P) > 9 then
        Result := Copy(P, 10, MaxInt);
  end;
end;

[Files]
Source: "{#BuildDir}\Ceramic Sine.vst3\*"; DestDir: "{code:Vst3Dir}\Ceramic Sine.vst3"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\README.md"; DestDir: "{code:Vst3Dir}\Ceramic Sine.vst3"; Flags: ignoreversion
Source: "..\docs\Quick Start.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\assets\icon.ico"; DestDir: "{app}"; DestName: "setup.ico"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Ceramic Sine\Quick Start"; Filename: "{app}\Quick Start.md"
Name: "{userprograms}\Ceramic Sine\Uninstall Ceramic Sine"; Filename: "{uninstallexe}"
