; Installer of the folder plugins for Windows, made by tools/build.py with Inno Setup:
;     ISCC /DAppVersion=0.0.2 /DStageDir=<staged files> /DOutputDir=<dist> tools/installer.iss
; The plugins are copied into the plugins folder of the OpenLP the user chooses, next to OpenLP's own plugins, so a
; portable OpenLP keeps them when it is moved. Administrator rights are only needed for an OpenLP in Program Files.

[Setup]
AppId={{6F0B3C3E-2E55-4C8B-9C0F-6D1C5E7A9B21}
AppName={cm:AppName}
AppVersion={#AppVersion}
AppPublisher=takutta
AppPublisherURL=https://github.com/takutta/openlp-media
VersionInfoProductName=OpenLP Folder Plugins
VersionInfoDescription=OpenLP Folder Plugins Setup
DefaultDirName={commonpf64}\OpenLP
DisableDirPage=no
DirExistsWarning=no
AppendDefaultDirName=no
DisableProgramGroupPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog commandline
; The uninstaller is kept out of the plugins folder, which OpenLP searches for plugins
UninstallFilesDir={app}\folder-plugins-uninstall
UninstallDisplayName={cm:AppName}
OutputDir={#OutputDir}
OutputBaseFilename=openlp-folder-plugins-{#AppVersion}-setup
WizardStyle=modern
; The language is asked first, the language of Windows is preselected
ShowLanguageDialog=yes
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"; InfoAfterFile: "{#StageDir}\INSTALL.txt"
Name: "fi"; MessagesFile: "compiler:Languages\Finnish.isl"; InfoAfterFile: "{#StageDir}\ASENNUSOHJE.txt"

[CustomMessages]
en.AppName=OpenLP Folder Plugins
fi.AppName=OpenLP:n kansiopluginit
en.OpenLPRunning=Close OpenLP and run the installer again.
fi.OpenLPRunning=Sulje OpenLP ja käynnistä asennus uudelleen.
en.SelectOpenLP=Choose the folder of OpenLP: the folder of a portable OpenLP (the one with OpenLPPortable.exe) or the folder where OpenLP is installed (the one with OpenLP.exe).
fi.SelectOpenLP=Valitse OpenLP:n kansio: siirrettävän OpenLP:n kansio (jossa on OpenLPPortable.exe) tai kansio, johon OpenLP on asennettu (jossa on OpenLP.exe).
en.NotOpenLP=This is not an OpenLP folder: OpenLP 3 with its _internal and plugins folders was not found in it. Choose the folder with OpenLPPortable.exe or OpenLP.exe.
fi.NotOpenLP=Tämä ei ole OpenLP:n kansio: siitä ei löytynyt OpenLP 3:a ja sen _internal- ja plugins-kansioita. Valitse kansio, jossa on OpenLPPortable.exe tai OpenLP.exe.
en.NoWriteAccess=You have no permission to write to this folder. Run the installer again and choose to install for all users, or choose another folder.
fi.NoWriteAccess=Sinulla ei ole oikeutta kirjoittaa tähän kansioon. Käynnistä asennus uudelleen ja valitse asennus kaikille käyttäjille tai valitse toinen kansio.
en.OldCopyLeft=An earlier version of the plugins is still in the folder %1 of the Windows user who started the installer: the folders filesystem_library, media_folder, image_folder, presentation_folder and song_folder. Delete these five folders (type the path in the address bar of File Explorer), otherwise OpenLP loads every plugin twice.
fi.OldCopyLeft=Pluginien vanha versio on yhä asennuksen käynnistäneen Windows-käyttäjän kansiossa %1: kansiot filesystem_library, media_folder, image_folder, presentation_folder ja song_folder. Poista nämä viisi kansiota (kirjoita polku Resurssienhallinnan osoiteriville), muuten OpenLP lataa jokaisen pluginin kahdesti.

[InstallDelete]
; Remove the files of an earlier version first, so that no stale modules are left behind
Type: filesandordirs; Name: "{code:CodeDir}\filesystem_library"
Type: filesandordirs; Name: "{code:CodeDir}\media_folder"
Type: filesandordirs; Name: "{code:CodeDir}\image_folder"
Type: filesandordirs; Name: "{code:CodeDir}\presentation_folder"
Type: filesandordirs; Name: "{code:CodeDir}\song_folder"
Type: filesandordirs; Name: "{code:PluginDir}\media_folder"
Type: filesandordirs; Name: "{code:PluginDir}\image_folder"
Type: filesandordirs; Name: "{code:PluginDir}\presentation_folder"
Type: filesandordirs; Name: "{code:PluginDir}\song_folder"
; An old copy in the community plugin folder is removed by RemoveOldCopy below

[Files]
; The official build has OpenLP's own modules inside OpenLP.exe and looks for plugins by their *plugin.py files in
; the plugins folder next to it. The code goes where Python finds openlp.plugins.* modules on disk, and a copy of each
; *plugin.py file goes into the plugins folder, so that OpenLP finds the plugin. The copy itself is never run.
Source: "{#StageDir}\plugins\*"; DestDir: "{code:CodeDir}"; Flags: recursesubdirs ignoreversion
Source: "{#StageDir}\plugins\media_folder\media_folder_plugin.py"; DestDir: "{code:PluginDir}\media_folder"; Flags: ignoreversion
Source: "{#StageDir}\plugins\image_folder\image_folder_plugin.py"; DestDir: "{code:PluginDir}\image_folder"; Flags: ignoreversion
Source: "{#StageDir}\plugins\presentation_folder\presentation_folder_plugin.py"; DestDir: "{code:PluginDir}\presentation_folder"; Flags: ignoreversion
Source: "{#StageDir}\plugins\song_folder\song_folder_plugin.py"; DestDir: "{code:PluginDir}\song_folder"; Flags: ignoreversion

[UninstallDelete]
; Python writes __pycache__ folders next to the plugins when OpenLP runs
Type: filesandordirs; Name: "{code:CodeDir}\filesystem_library"
Type: filesandordirs; Name: "{code:CodeDir}\media_folder"
Type: filesandordirs; Name: "{code:CodeDir}\image_folder"
Type: filesandordirs; Name: "{code:CodeDir}\presentation_folder"
Type: filesandordirs; Name: "{code:CodeDir}\song_folder"
Type: filesandordirs; Name: "{code:PluginDir}\media_folder"
Type: filesandordirs; Name: "{code:PluginDir}\image_folder"
Type: filesandordirs; Name: "{code:PluginDir}\presentation_folder"
Type: filesandordirs; Name: "{code:PluginDir}\song_folder"

[Code]
const
  // Versions before 0.0.1 (and the zip) went into the community plugin folder of the user's profile. OpenLP would
  // load them a second time. %APPDATA% is expanded by cmd.exe run as the user who started the installer.
  OldDir = '%APPDATA%\openlp\data\contrib';
  OldUninstallKey = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\{6F0B3C3E-2E55-4C8B-9C0F-6D1C5E7A9B21}_is1';
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall';

// The folder of OpenLP.exe: App\OpenLP in a portable OpenLP, the chosen folder itself in an installed one.
// Only the official build (with its _internal and plugins folders) is accepted, because the files are put inside it.
function OpenLPAppDir(Folder: String): String;
begin
  Folder := RemoveBackslashUnlessRoot(Folder);
  if FileExists(Folder + '\App\OpenLP\OpenLP.exe') then
    Folder := Folder + '\App\OpenLP';
  if FileExists(Folder + '\OpenLP.exe') and DirExists(Folder + '\_internal') and DirExists(Folder + '\plugins') then
    Result := Folder
  else
    Result := '';
end;

// OpenLP looks for plugins in the plugins folder next to OpenLP.exe
function PluginDir(Param: String): String;
begin
  Result := OpenLPAppDir(ExpandConstant('{app}')) + '\plugins';
end;

// Python finds the openlp.plugins.* modules of the official build on disk in this folder
function CodeDir(Param: String): String;
begin
  Result := OpenLPAppDir(ExpandConstant('{app}')) + '\_internal\openlp\plugins';
end;

// The InstallLocation of an uninstall entry named OpenLP..., if it is an OpenLP folder
function RegisteredOpenLP(RootKey: Integer): String;
var
  Keys: TArrayOfString;
  Name, Location: String;
  I: Integer;
begin
  Result := '';
  if RegGetSubkeyNames(RootKey, UninstallKey, Keys) then
    for I := 0 to GetArrayLength(Keys) - 1 do
      if RegQueryStringValue(RootKey, UninstallKey + '\' + Keys[I], 'DisplayName', Name) and (Pos('OpenLP', Name) = 1)
         and RegQueryStringValue(RootKey, UninstallKey + '\' + Keys[I], 'InstallLocation', Location)
         and (OpenLPAppDir(Location) <> '') then begin
        Result := Location;
        exit;
      end;
end;

function FoundOpenLP(): String;
begin
  Result := ExpandConstant('{commonpf64}\OpenLP');
  if OpenLPAppDir(Result) <> '' then exit;
  Result := ExpandConstant('{commonpf32}\OpenLP');
  if OpenLPAppDir(Result) <> '' then exit;
  Result := RegisteredOpenLP(HKLM64);
  if Result = '' then Result := RegisteredOpenLP(HKLM32);
  if Result = '' then Result := RegisteredOpenLP(HKCU);
  if Result = '' then Result := ExpandConstant('{commonpf64}\OpenLP');
end;

procedure InitializeWizard();
begin
  WizardForm.SelectDirLabel.Caption := CustomMessage('SelectOpenLP');
  // Earlier versions remembered the community plugin folder, which is not an OpenLP folder
  if OpenLPAppDir(WizardForm.DirEdit.Text) = '' then
    WizardForm.DirEdit.Text := FoundOpenLP();
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  AppDir, TestFile: String;
begin
  Result := True;
  if CurPageID <> wpSelectDir then
    exit;
  AppDir := OpenLPAppDir(WizardDirValue());
  if AppDir = '' then begin
    MsgBox(CustomMessage('NotOpenLP'), mbError, MB_OK);
    Result := False;
    exit;
  end;
  TestFile := AppDir + '\plugins\.folder-plugins-write-test';
  if SaveStringToFile(TestFile, '', False) then
    DeleteFile(TestFile)
  else begin
    MsgBox(CustomMessage('NoWriteAccess'), mbError, MB_OK);
    Result := False;
  end;
end;

function IsOpenLPRunning(): Boolean;
var
  Locator, Service, Processes: Variant;
begin
  try
    Locator := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Locator.ConnectServer('.', 'root\CIMV2');
    Processes := Service.ExecQuery('SELECT ProcessId FROM Win32_Process WHERE Name = ''OpenLP.exe''');
    Result := Processes.Count > 0;
  except
    Result := False;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  if IsOpenLPRunning() then
    Result := CustomMessage('OpenLPRunning')
  else
    Result := '';
end;

// ' & ' + Template for each folder of the old copy, with <name> replaced by the folder name
function ForEachOldFolder(Template: String): String;
var
  Names, Item: String;
  P: Integer;
begin
  Result := '';
  Names := 'filesystem_library media_folder image_folder presentation_folder song_folder ';
  while Names <> '' do begin
    P := Pos(' ', Names);
    Item := Template;
    StringChangeEx(Item, '<name>', Copy(Names, 1, P - 1), True);
    Result := Result + ' & ' + Item;
    Delete(Names, 1, P);
  end;
end;

// Removes the old copy and its Windows Apps entry from the profile of the user who started the installer, not
// from {userappdata}, which is the administrator's profile when the installer was elevated as another user.
// A failure is reported with the folder to delete by hand.
procedure RemoveOldCopy();
var
  Cmd: String;
  ResultCode: Integer;
begin
  // The outer parentheses are needed: without them a false "if" swallows the rest of the line (cmd parses
  // everything after it, "&" included, as its command), so a zip install without an uninstaller was left in place.
  Cmd := '(if exist "' + OldDir + '\folder-plugins-uninstall" (rmdir /s /q "' + OldDir + '\folder-plugins-uninstall"'
    + ' & reg delete "' + OldUninstallKey + '" /f))'
    + ForEachOldFolder('rmdir /s /q "' + OldDir + '\plugins\<name>"')
    + ForEachOldFolder('(if exist "' + OldDir + '\plugins\<name>" exit 1)') + ' & exit 0';
  if not ExecAsOriginalUser(ExpandConstant('{cmd}'), '/c ' + Cmd, '', SW_HIDE, ewWaitUntilTerminated, ResultCode)
     or (ResultCode <> 0) then
    SuppressibleMsgBox(FmtMessage(CustomMessage('OldCopyLeft'), [OldDir + '\plugins']), mbError, MB_OK, IDOK);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
    RemoveOldCopy();
end;
