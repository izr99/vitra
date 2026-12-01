; ============================================================
;  PDF Pro — Instalador Windows (Inno Setup 6)
;  Español e inglés · Per-user o todo el equipo · Asociación
;  opcional de .pdf · Desinstalación limpia
;
;  Build:  scripts/build_installer.ps1  (o ISCC installer.iss)
; ============================================================

#ifndef AppVersion
#define AppVersion "1.0.0"
#endif

#define AppName "VITRA"
#define AppExe "vitra.exe"
#define AppPublisher "VITRA"
#define AppId "{{8A5C2E40-9B7D-4C6E-9F31-A1B2C3D4E5F6}"

[Setup]
AppId={#AppId}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
; Español predeterminado (sin diálogo de selección; inglés sigue soportado).
ShowLanguageDialog=no
DefaultDirName={autopf}\{#AppName}
; Modo por defecto: por usuario (sin pedir admin); el diálogo permite
; elegir "para todo el equipo".
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog commandline
AppendDefaultDirName=yes
DirExistsWarning=no
DisableProgramGroupPage=yes
OutputDir=..\..\dist\installer
OutputBaseFilename=vitra-setup-{#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; El exe de Flutter ya lleva manifiesto dpiAware
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
ChangesAssociations=yes
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; \
  GroupDescription: "{cm:AdditionalIcons}"
Name: "associate"; Description: "{cm:AssocFileExtension,{#AppName},.pdf}"; \
  GroupDescription: "{cm:FileAssociations}"; Flags: checkedonce

[CustomMessages]
english.InstallingVcRedist=Installing Visual C++ Redistributable…
english.DeleteUserDataPrompt=Do you also want to delete your VITRA user data (settings, recents, signatures)?
english.FileAssociations=File associations:
spanish.InstallingVcRedist=Instalando Visual C++ Redistributable…
spanish.DeleteUserDataPrompt=¿Quieres borrar también los datos de usuario de VITRA (ajustes, recientes, firmas)?
spanish.FileAssociations=Asociaciones de archivos:

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; \
  DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; Icono para los archivos .pdf (asociacion en Explorer)
Source: "pdf_file.ico"; DestDir: "{app}"; Flags: ignoreversion
; Redistribuible VC++ (si se incluye en packaging/windows/redist/)
Source: "redist\vc_redist.x64.exe"; DestDir: "{tmp}"; \
  Flags: deleteafterinstall; Check: NeedsVcRedist and IsAdmin

[Registry]
; ProgID de la app (por usuario: no requiere admin)
Root: HKCU; Subkey: "Software\Classes\PDFPro.pdf"; \
  ValueType: string; ValueName: ""; ValueData: "VITRA PDF Document"; \
  Flags: uninsdeletekey; Tasks: associate
Root: HKCU; Subkey: "Software\Classes\PDFPro.pdf\DefaultIcon"; \
  ValueType: string; ValueName: ""; ValueData: "{app}\pdf_file.ico,0"; \
  Flags: uninsdeletekey; Tasks: associate
Root: HKCU; Subkey: "Software\Classes\PDFPro.pdf\shell\open\command"; \
  ValueType: string; ValueName: ""; \
  ValueData: """{app}\{#AppExe}"" ""%1"""; \
  Flags: uninsdeletekey; Tasks: associate
Root: HKCU; Subkey: "Software\Classes\.pdf\OpenWithProgids"; \
  ValueType: string; ValueName: "PDFPro.pdf"; ValueData: ""; \
  Flags: uninsdeletevalue; Tasks: associate
Root: HKCU; Subkey: "Software\Classes\Applications\{#AppExe}\shell\open\command"; \
  ValueType: string; ValueName: ""; \
  ValueData: """{app}\{#AppExe}"" ""%1"""; \
  Flags: uninsdeletekey; Tasks: associate

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; \
  Tasks: desktopicon

[Run]
; VC++ Redistributable si falta y hay permisos
Filename: "{tmp}\vc_redist.x64.exe"; \
  Parameters: "/install /quiet /norestart"; \
  StatusMsg: "{cm:InstallingVcRedist}"; \
  Check: NeedsVcRedist and IsAdmin; Flags: skipifdoesntexist
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; \
  Flags: nowait postinstall skipifsilent

[UninstallRun]

[Code]
// ¿Está instalado el runtime de VC++ 2015-2022 (x64)?
function NeedsVcRedist(): Boolean;
var
  version: String;
begin
  Result := True;
  if RegQueryStringValue(HKLM,
      'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
      'Version', version) then
    Result := False
  else if RegQueryStringValue(HKLM,
      'SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
      'Version', version) then
    Result := False;
end;

// Desinstalación: opción de borrar los datos de usuario (modo instalado).
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  dataDir: String;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    dataDir := ExpandConstant('{userappdata}\com.pdfpro\pdf_pro');
    if DirExists(dataDir) then
    begin
      if MsgBox(
           ExpandConstant('{cm:DeleteUserDataPrompt}'),
           mbConfirmation, MB_YESNO) = IDYES then
        DelTree(dataDir, True, True, True);
    end;
  end;
end;
