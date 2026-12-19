# ROYALBOSS 관리자 서버 - 무(無)관리자권한 설치 스크립트
# 이 스크립트는 컴파일러 없이 바로 쓰는 설치기입니다. 관리자 권한이 필요 없고,
# 윈도우 보안(Defender/방화벽/SmartScreen)을 건드리지 않습니다.
#  - 관리자 앱 파일을 사용자 폴더(%LOCALAPPDATA%\Programs\ROYALBOSS Admin)로 복사
#  - 시작 메뉴 + 바탕화면 바로가기 생성
#  - 윈도우 시작 시 자동 실행(사용자 범위 HKCU, 관리자 권한 불필요)
#  - 프로그램 추가/제거에 등록 + 제거 스크립트 설치
#  - 관리 서버 실행 + 콘솔(http://localhost:31600) 열기
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Find-Source($start) {
  if (Test-Path (Join-Path $start 'royalboss.exe')) { return $start }
  $hit = Get-ChildItem -Path $start -Recurse -Filter 'royalboss.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($hit) { return $hit.Directory.FullName }
  return $null
}

# 1) 설치 원본 찾기: 스크립트 폴더(=관리자 zip 푼 곳) → 없으면 폴더 선택창
$src = Find-Source $here
if (-not $src) {
  Write-Host "관리자 앱(royalboss.exe)을 자동으로 찾지 못했습니다. 압축을 푼 폴더를 골라 주세요." -ForegroundColor Yellow
  try {
    $shell = New-Object -ComObject Shell.Application
    $folder = $shell.BrowseForFolder(0, 'ROYALBOSS 관리자 압축을 푼 폴더를 선택하세요', 0)
    if ($folder) { $src = Find-Source $folder.Self.Path }
  } catch {}
}
if (-not $src) {
  Write-Host "royalboss.exe 를 찾지 못해 설치를 멈춥니다. 'ROYALBOSS-Admin-windows.zip' 을 먼저 압축 해제한 뒤 다시 실행하세요." -ForegroundColor Red
  Read-Host "엔터를 누르면 닫힙니다"
  exit 1
}

$dest = Join-Path $env:LOCALAPPDATA 'Programs\ROYALBOSS Admin'
Write-Host "설치 원본: $src"
Write-Host "설치 위치: $dest"

# 2) 실행 중인 기존 관리자 종료 (업데이트 설치 대비)
Get-Process royalboss -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dest*" } | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

# 3) 파일 복사
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Path (Join-Path $src '*') -Destination $dest -Recurse -Force
# 제거 스크립트 동봉
Copy-Item -Path (Join-Path $here 'Uninstall-RoyalbossAdmin.ps1') -Destination (Join-Path $dest 'Uninstall-RoyalbossAdmin.ps1') -Force -ErrorAction SilentlyContinue

$target = Join-Path $dest 'royalboss.exe'

# 4) 바로가기 (시작 메뉴 + 바탕화면)
$ws = New-Object -ComObject WScript.Shell
function Make-Shortcut($lnk) {
  $sc = $ws.CreateShortcut($lnk)
  $sc.TargetPath = $target
  $sc.WorkingDirectory = $dest
  $sc.Description = 'ROYALBOSS 관리자 서버'
  $sc.Save()
}
$startDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
Make-Shortcut (Join-Path $startDir 'ROYALBOSS Admin.lnk')
Make-Shortcut (Join-Path ([Environment]::GetFolderPath('Desktop')) 'ROYALBOSS Admin.lnk')

# 5) 윈도우 시작 시 자동 실행 (사용자 범위 — 관리자 권한 불필요)
New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'ROYALBOSS Admin' -Value "`"$target`"" -PropertyType String -Force | Out-Null

# 6) 프로그램 추가/제거 등록 (사용자 범위). 제거는 TEMP에서 돌려 자기 폴더 삭제 잠금 회피.
$unKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ROYALBOSS-Admin'
New-Item -Path $unKey -Force | Out-Null
Set-ItemProperty -Path $unKey -Name 'DisplayName' -Value 'ROYALBOSS 관리자 서버'
Set-ItemProperty -Path $unKey -Name 'DisplayVersion' -Value '1.0.3'
Set-ItemProperty -Path $unKey -Name 'Publisher' -Value 'ROYALBOSS'
Set-ItemProperty -Path $unKey -Name 'InstallLocation' -Value $dest
Set-ItemProperty -Path $unKey -Name 'UninstallString' -Value ("powershell -NoProfile -ExecutionPolicy Bypass -File `"$dest\Uninstall-RoyalbossAdmin.ps1`"")
Set-ItemProperty -Path $unKey -Name 'NoModify' -Value 1 -Type DWord
Set-ItemProperty -Path $unKey -Name 'NoRepair' -Value 1 -Type DWord

# 7) 실행 + 콘솔 열기
Start-Process $target
Start-Sleep -Seconds 2
try { Start-Process 'http://localhost:31600' } catch {}

Write-Host ""
Write-Host "설치 완료! 관리자 서버가 실행되었고 관리 콘솔(http://localhost:31600)을 열었습니다." -ForegroundColor Green
Write-Host "바탕화면/시작 메뉴의 'ROYALBOSS Admin' 으로 다시 열 수 있습니다. 윈도우를 켜면 자동 실행됩니다."
Write-Host "콘솔 주소가 다르면 관리자 앱 화면에 표시된 주소를 사용하세요."
Read-Host "엔터를 누르면 닫힙니다"
