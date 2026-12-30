; ROYALBOSS 사용자 프로그램 - Inno Setup 설치 파일 (ROYALBOSS-Setup.exe)
; 클라우드 빌드(GitHub Actions)가 만든다. 사용자는 이 파일 하나만 실행하면 된다.
;   ISCC /DAppVersion=1.5.5 /DSrcDir=..\build\windows\x64\runner\Release installer\royalboss-client.iss
; 관리자 권한이 필요 없는 사용자 폴더 설치(%LOCALAPPDATA%\Programs\ROYALBOSS).
; 윈도우 보안(Defender/방화벽/SmartScreen) 설정은 건드리지 않는다.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SrcDir
  #define SrcDir "..\build\windows\x64\runner\Release"
#endif
#define AppName "ROYALBOSS"
#define AppExe "royalboss.exe"

[Setup]
AppId=ROYALBOSS-Client-7F3A
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=ROYALBOSS
VersionInfoVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\ROYALBOSS
DefaultGroupName=ROYALBOSS
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=ROYALBOSS-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName={#AppName}
UninstallDisplayIcon={app}\{#AppExe}
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl"

[CustomMessages]
korean.Desktop=바탕화면 바로가기 만들기
english.Desktop=Create a desktop shortcut
japanese.Desktop=デスクトップにショートカットを作成
german.Desktop=Desktop-Verknüpfung erstellen
korean.AutoStart=윈도우를 켜면 ROYALBOSS 자동 실행
english.AutoStart=Start ROYALBOSS when Windows starts
japanese.AutoStart=Windows 起動時に ROYALBOSS を起動
german.AutoStart=ROYALBOSS beim Windows-Start ausführen
korean.RunNow=지금 ROYALBOSS 실행 (처음 실행 때 구글 로그인)
english.RunNow=Run ROYALBOSS now (sign in with Google on first run)
japanese.RunNow=今すぐ ROYALBOSS を起動(初回は Google でログイン)
german.RunNow=ROYALBOSS jetzt starten (beim ersten Start mit Google anmelden)

[Tasks]
Name: "desktopicon"; Description: "{cm:Desktop}"
Name: "autostart"; Description: "{cm:AutoStart}"; Flags: unchecked

[Files]
Source: "{#SrcDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "..\build\THIRD_PARTY_LICENSES.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ROYALBOSS"; ValueData: """{app}\{#AppExe}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:RunNow}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; 자동 업데이트가 남긴 예전 파일(.rbold 등)까지 지운다. 사용자 설정·대화 기록(문서·AppData)은 남긴다.
Type: filesandordirs; Name: "{app}"

#define OldKind "client"
#define RunValue "ROYALBOSS"
#include "remove_old.iss"
