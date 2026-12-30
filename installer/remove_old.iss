; 예전 ROYALBOSS 사본 정리(이중 설치 막기). royalboss-client.iss / royalboss-admin.iss 가 #include 한다.
; 미리 정의할 것: AppExe, OldKind("client" 또는 "admin"), RunValue(자동 실행 레지스트리 이름)
; - 설치 프로그램으로 깐 예전 버전은 같은 AppId라 그 자리에서 덮어쓴다(여기서 할 일 없음).
; - zip을 풀어 쓰던 사본(예: D:\ROYALBOSS\app)과 자동 실행이 가리키는 다른 폴더를 찾아,
;   폴더 이름을 먼저 보여 주고 "예"를 누를 때만 지운다. 설정·대화 기록(AppData)은 건드리지 않는다.
; - 조용한 설치(/SILENT)에서는 묻지 않고 지우지도 않는다.

[Code]
var
  OldDirs: TStringList;

function RbKo: Boolean;
begin
  Result := ActiveLanguage = 'korean';
end;

function RbSame(A, B: String): Boolean;
begin
  Result := CompareText(RemoveBackslashUnlessRoot(A), RemoveBackslashUnlessRoot(B)) = 0;
end;

procedure RbAdd(Dir: String);
var
  I: Integer;
  L: String;
begin
  Dir := RemoveBackslashUnlessRoot(Trim(Dir));
  if Dir = '' then exit;
  if Length(Dir) <= 3 then exit; { 드라이브 루트는 절대 안 지움 }
  if not FileExists(AddBackslash(Dir) + '{#AppExe}') then exit;
  if RbSame(Dir, ExpandConstant('{app}')) then exit;
  L := Lowercase(Dir);
  { 사용자용 설치가 관리자 서버 사본을, 관리자 설치가 사용자용 사본을 지우지 않게 }
  if ('{#OldKind}' = 'client') and (Pos('admin', L) > 0) then exit;
  if ('{#OldKind}' = 'admin') and (Pos('admin', L) = 0) then exit;
  { 다른 폴더를 품은 상위 폴더(백업 등)는 지우지 않는다 }
  if DirExists(AddBackslash(Dir) + 'admin') or DirExists(AddBackslash(Dir) + 'app') then exit;
  for I := 0 to OldDirs.Count - 1 do
    if RbSame(OldDirs[I], Dir) then exit;
  OldDirs.Add(Dir);
end;

function RbRunDir: String;
var
  S: String;
begin
  Result := '';
  if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', '{#RunValue}', S) then
  begin
    StringChangeEx(S, '"', '', True);
    Result := ExtractFileDir(Trim(S));
  end;
end;

procedure RbFind;
var
  D: Integer;
  Drive: String;
begin
  OldDirs := TStringList.Create;
  RbAdd(RbRunDir);
  for D := Ord('C') to Ord('H') do
  begin
    Drive := Chr(D) + ':\';
    if not DirExists(Drive) then continue;
    if '{#OldKind}' = 'admin' then
    begin
      RbAdd(Drive + 'ROYALBOSS\admin');
      RbAdd(Drive + 'ROYALBOSS-Admin');
      RbAdd(Drive + 'ROYALBOSS-Admin-windows');
    end else begin
      RbAdd(Drive + 'ROYALBOSS\app');
      RbAdd(Drive + 'ROYALBOSS\client');
      RbAdd(Drive + 'ROYALBOSS-windows');
    end;
  end;
  if '{#OldKind}' = 'admin' then
  begin
    RbAdd(ExpandConstant('{userdesktop}\ROYALBOSS-Admin-windows'));
    RbAdd(ExpandConstant('{%USERPROFILE}\Downloads\ROYALBOSS-Admin-windows'));
  end else begin
    RbAdd(ExpandConstant('{userdesktop}\ROYALBOSS-windows'));
    RbAdd(ExpandConstant('{%USERPROFILE}\Downloads\ROYALBOSS-windows'));
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  I: Integer;
  List, Left, RunDir: String;
begin
  Result := '';
  RbFind;
  if OldDirs.Count = 0 then exit;
  List := '';
  for I := 0 to OldDirs.Count - 1 do
    List := List + #13#10 + '  ' + OldDirs[I];
  if RbKo then
    I := SuppressibleMsgBox('이 PC에 예전 ROYALBOSS가 따로 있어요(이중 설치):' + List + #13#10#13#10 +
      '이 폴더들을 지우고 새 버전 하나만 남길까요?' + #13#10 + '설정과 대화 기록은 그대로 남아요.', mbConfirmation, MB_YESNO, IDNO)
  else
    I := SuppressibleMsgBox('Older ROYALBOSS copies were found on this PC:' + List + #13#10#13#10 +
      'Delete these folders and keep only the new version?' + #13#10 + 'Your settings and chat history are kept.', mbConfirmation, MB_YESNO, IDNO);
  if I <> IDYES then exit;
  RunDir := RbRunDir;
  Left := '';
  for I := 0 to OldDirs.Count - 1 do
  begin
    DelTree(OldDirs[I], True, True, True);
    if DirExists(OldDirs[I]) then
      Left := Left + #13#10 + '  ' + OldDirs[I]
    else if (RunDir <> '') and RbSame(RunDir, OldDirs[I]) then
      RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', '{#RunValue}');
  end;
  if Left <> '' then
  begin
    if RbKo then
      SuppressibleMsgBox('열려 있어서 다 지우지 못한 폴더가 있어요:' + Left + #13#10 + '예전 ROYALBOSS를 닫은 뒤 이 폴더를 지워 주세요. 설치는 계속해요.', mbInformation, MB_OK, IDOK)
    else
      SuppressibleMsgBox('Some folders could not be fully deleted because they are in use:' + Left + #13#10 + 'Close the old ROYALBOSS and delete them. Installation continues.', mbInformation, MB_OK, IDOK);
  end;
end;
