# ROYALBOSS 관리자 서버 - 제거 스크립트 (사용자 범위, 관리자 권한 불필요)
$ErrorActionPreference = 'SilentlyContinue'
$dest = Join-Path $env:LOCALAPPDATA 'Programs\ROYALBOSS Admin'

# 자기 자신이 설치 폴더 안에서 실행되면, TEMP로 복사해 거기서 재실행(폴더 삭제 잠금 회피)
$self = $MyInvocation.MyCommand.Path
if ($self -and $self -like "$dest*") {
  $tmp = Join-Path $env:TEMP 'rb-admin-uninstall.ps1'
  Copy-Item $self $tmp -Force
  Start-Process powershell -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',"`"$tmp`""
  return
}

Write-Host "ROYALBOSS 관리자 서버를 제거합니다..."
Get-Process royalboss -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dest*" } | Stop-Process -Force
Start-Sleep -Seconds 1

Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'ROYALBOSS Admin'
Remove-Item -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ROYALBOSS-Admin' -Recurse -Force
Remove-Item -Path (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\ROYALBOSS Admin.lnk') -Force
Remove-Item -Path (Join-Path ([Environment]::GetFolderPath('Desktop')) 'ROYALBOSS Admin.lnk') -Force
Remove-Item -Path $dest -Recurse -Force

Write-Host "제거를 완료했습니다. (설정/계정 데이터는 사용자 폴더에 그대로 남겨 둡니다.)" -ForegroundColor Green
Read-Host "엔터를 누르면 닫힙니다"
