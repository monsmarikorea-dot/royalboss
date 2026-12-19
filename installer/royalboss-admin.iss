; ROYALBOSS 관리자 서버 - Inno Setup 설치 스크립트 (정식 단일 Setup.exe)
; 컴파일: 윈도우에서 Inno Setup 6+ 설치 후
;   1) flutter build windows --release -t lib/admin_main.dart --obfuscate --split-debug-info=build\symbols-admin
;   2) ISCC installer\royalboss-admin.iss
;   -> installer\ROYALBOSS-Admin-Setup.exe 생성 (관리자 권한 불필요, 사용자 설치)
; 윈도우 보안(Defender/방화벽/SmartScreen)을 건드리지 않습니다.

#define AppName "ROYALBOSS 관리자 서버"
#define AppVersion "1.0.3"
#define AppExe "royalboss.exe"

[Setup]
AppId={{B0A1C2D3-9E4F-4A5B-8C6D-ROYALBOSSADM}}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=ROYALBOSS
DefaultDirName={userpf}\ROYALBOSS Admin
DefaultGroupName=ROYALBOSS Admin
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=.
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
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\제거"; Filename: "{uninstallexe}"
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ROYALBOSS Admin"; ValueData: """{app}\{#AppExe}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\{#AppExe}"; Description: "지금 관리자 서버 실행"; Flags: nowait postinstall skipifsilent
Filename: "http://localhost:31600"; Description: "관리 콘솔 열기"; Flags: shellexec nowait postinstall skipifsilent
