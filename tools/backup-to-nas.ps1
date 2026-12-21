# ROYALBOSS NAS 백업 스크립트 (GamebossMini PC 등에서 실행)
# 서버+클라이언트 실행파일을 zip 하나로 묶어 NAS 의 Temp\ROYALBOSS 에 백업하고, 최신 2개만 남긴다.
# 사용: powershell -ExecutionPolicy Bypass -File tools\backup-to-nas.ps1 -Version 1.2.0
#   -Src : 빌드 결과 폴더(윈도우 zip·Admin zip·APK 가 있는 곳). 기본 D:\TEMP\APP
#   -Nas : NAS 대상 폴더. 비우면 매핑 드라이브/네트워크 공유에서 Temp 공유를 자동으로 찾는다.
#   -Keep: 남길 버전 수(기본 2)
param([string]$Version = "", [string]$Src = "D:\TEMP\APP", [string]$Nas = "", [int]$Keep = 2)
$ErrorActionPreference = "Stop"

# 1) NAS 경로 자동 탐색: 매핑 드라이브(UNC) 또는 공유에서 Temp 폴더를 찾는다.
function Find-NasTemp {
  # (a) 매핑된 네트워크 드라이브들
  foreach ($d in (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.DisplayRoot -like "\\*" })) {
    foreach ($cand in @("$($d.Root)Temp", "$($d.DisplayRoot)\Temp")) {
      if (Test-Path $cand) { return $cand }
    }
  }
  # (b) net use 로 연결된 원격 경로
  foreach ($line in (net use)) {
    if ($line -match "\\\\[^\s]+") {
      $unc = $Matches[0]
      if (Test-Path "$unc\Temp") { return "$unc\Temp" }
    }
  }
  return ""
}

if ([string]::IsNullOrWhiteSpace($Nas)) {
  $found = Find-NasTemp
  if ([string]::IsNullOrWhiteSpace($found)) {
    throw "NAS 의 Temp 공유를 찾지 못했습니다. -Nas '\\NAS이름\Temp' 또는 매핑 드라이브 경로를 지정하세요."
  }
  $Nas = $found
}
$target = Join-Path $Nas "ROYALBOSS"
New-Item -ItemType Directory -Force -Path $target | Out-Null

# 2) 서버+클라이언트 실행파일을 임시로 모아 하나의 zip 으로 묶는다.
if (-not (Test-Path $Src)) { throw "빌드 결과 폴더가 없습니다: $Src" }
if ([string]::IsNullOrWhiteSpace($Version)) {
  $vf = Join-Path $Src "version.json"
  if (Test-Path $vf) { $Version = (Get-Content $vf -Raw | ConvertFrom-Json).version }
  if ([string]::IsNullOrWhiteSpace($Version)) { $Version = (Get-Date -Format "yyyyMMdd-HHmm") }
}
$stage = Join-Path $env:TEMP "rb-backup-$Version"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stage | Out-Null
# 클라이언트(윈도우)·서버(Admin)·APK·버전/체크섬을 담는다(있는 것만).
$items = @(
  "ROYALBOSS-windows-$Version.zip",
  "ROYALBOSS-Admin-windows-$Version.zip",
  "ROYALBOSS-$Version.apk",
  "version.json",
  "SHA256SUMS.txt"
)
$copied = 0
foreach ($it in $items) {
  $p = Join-Path $Src $it
  if (Test-Path $p) { Copy-Item $p $stage -Force; $copied++ }
}
if ($copied -eq 0) { throw "백업할 파일을 $Src 에서 찾지 못했습니다 (버전 $Version)." }

$zip = Join-Path $target "ROYALBOSS-backup-$Version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path "$stage\*" -DestinationPath $zip -Force
Remove-Item $stage -Recurse -Force
Write-Host "백업 완료: $zip"

# 3) 최신 $Keep 개 버전만 남기고 이전 백업 삭제.
$backups = Get-ChildItem $target -Filter "ROYALBOSS-backup-*.zip" | Sort-Object LastWriteTime -Descending
$backups | Select-Object -Skip $Keep | ForEach-Object {
  Write-Host "이전 백업 정리: $($_.Name)"
  Remove-Item $_.FullName -Force
}
Write-Host "NAS 백업 폴더: $target (최신 $Keep 개 유지)"
Get-ChildItem $target -Filter "ROYALBOSS-backup-*.zip" | Format-Table Name, Length, LastWriteTime
