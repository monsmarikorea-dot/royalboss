; ROYALBOSS 관리자 서버 - Inno Setup 설치 스크립트 (정식 단일 Setup.exe)
; 클라우드 빌드(GitHub Actions)가 만든다:
;   ISCC /DAppVersion=1.5.5 /DSrcDir=<관리자 빌드 폴더> installer\royalboss-admin.iss
;   -> dist\ROYALBOSS-Admin-Setup.exe (관리자 권한 불필요, 사용자 설치)
; 설치 뒤 처음 실행하면 구글 계정으로 로그인 → 그 계정이 관리자. 복구 메일도 함께 등록.
; 윈도우 보안(Defender/방화벽/SmartScreen)을 건드리지 않습니다.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SrcDir
  #define SrcDir "..\build\windows\x64\runner\Release"
#endif
#define AppName "ROYALBOSS 관리자 서버"
#define AppExe "royalboss.exe"

[Setup]
AppId={{B0A1C2D3-9E4F-4A5B-8C6D-ROYALBOSSADM}}
AppName={#AppName}
AppVersion={#AppVersion}
VersionInfoVersion={#AppVersion}
UninstallDisplayIcon={app}\{#AppExe}
CloseApplications=yes
AppPublisher=ROYALBOSS
DefaultDirName={userpf}\ROYALBOSS Admin
DefaultGroupName=ROYALBOSS Admin
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=ROYALBOSS-Admin-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName={#AppName}

[Languages]
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "바탕화면 바로가기 만들기"
Name: "autostart"; Description: "윈도우를 켜면 관리자 서버 자동 실행"; Flags: unchecked

[Files]
Source: "{#SrcDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

Source: "..\build\THIRD_PARTY_LICENSES.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\제거"; Filename: "{uninstallexe}"
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ROYALBOSS Admin"; ValueData: """{app}\{#AppExe}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\{#AppExe}"; Description: "지금 관리자 서버 실행 (처음 실행 때 구글 로그인)"; Flags: nowait postinstall skipifsilent
Filename: "http://localhost:31600"; Description: "관리 콘솔 열기"; Flags: shellexec nowait postinstall skipifsilent

#define OldKind "admin"
#define RunValue "ROYALBOSS Admin"
#include "remove_old.iss"
