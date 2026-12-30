# ROYALBOSS 빌드·배포 스크립트 (GamebossMini PC에서 실행)
# 사용: powershell -ExecutionPolicy Bypass -File tools\publish.ps1 -Version 1.0.1 -Build 2
# 결과: D:\TEMP\APP 에 APK, 윈도우 zip, Admin zip, 한글 매뉴얼, version.json, SHA256SUMS.txt
# 보관 규칙: 앱 파일과 매뉴얼 모두 "현재 + 바로 이전 버전"만 남기고 나머지는 삭제
param([string]$Version = "1.0.1", [int]$Build = 2, [string]$Out = "D:\TEMP\APP", [string]$Notes = "", [switch]$SkipApk, [ValidateSet("private","public")][string]$SourceMode = "private")
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
New-Item -ItemType Directory -Force -Path $Out | Out-Null

flutter pub get
flutter test
if ($LASTEXITCODE -ne 0) { throw "테스트 실패 - 배포 중단" }

# 1) 안드로이드 APK (Android SDK 없으면 -SkipApk 로 건너뜀 → 윈도우/Admin만 빌드)
$obf = "--obfuscate --split-debug-info=$root\build\symbols\$Version"
if (-not $SkipApk) {
  flutter build apk --release --build-name $Version --build-number $Build $obf.Split(' ')
  Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "$Out\ROYALBOSS-$Version.apk" -Force
} else {
  Write-Host "[건너뜀] Android SDK가 없어 APK는 만들지 않습니다 (윈도우/Admin만)."
}

# 2) 윈도우 앱
flutter build windows --release --build-name $Version --build-number $Build $obf.Split(' ')
Compress-Archive -Path "build\windows\x64\runner\Release\*" -DestinationPath "$Out\ROYALBOSS-windows-$Version.zip" -Force

# 3) 관리 프로그램
flutter build windows --release -t lib\admin_main.dart --build-name $Version --build-number $Build $obf.Split(' ')
Compress-Archive -Path "build\windows\x64\runner\Release\*" -DestinationPath "$Out\ROYALBOSS-Admin-windows-$Version.zip" -Force

# 4) 한글 매뉴얼
Copy-Item "docs\ROYALBOSS-manual-ko.md" "$Out\ROYALBOSS-매뉴얼-$Version.md" -Force

# 5) version.json + 체크섬
function Sha($f) { (Get-FileHash $f -Algorithm SHA256).Hash.ToLower() }
$win = "ROYALBOSS-windows-$Version.zip"; $apk = "ROYALBOSS-$Version.apk"; $adm = "ROYALBOSS-Admin-windows-$Version.zip"
$info = [ordered]@{
  version = $Version; build = $Build; notes = $Notes; date = (Get-Date -Format "yyyy-MM-dd"); sourceMode = $SourceMode
  windows = @{ file = $win; sha256 = (Sha "$Out\$win") }
  android = @{ file = $apk; sha256 = (Sha "$Out\$apk") }
  admin   = @{ file = $adm; sha256 = (Sha "$Out\$adm") }
  manual  = "ROYALBOSS-매뉴얼-$Version.md"
}
$info | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 "$Out\version.json"
Get-ChildItem $Out -File | Where-Object { $_.Name -ne "SHA256SUMS.txt" -and $_.Name -ne "version.json" } |
  ForEach-Object { "$(Sha $_.FullName)  $($_.Name)" } | Set-Content -Encoding UTF8 "$Out\SHA256SUMS.txt"

# 6) 현재 + 이전 버전만 보관
$patterns = @("ROYALBOSS-*.apk", "ROYALBOSS-windows-*.zip", "ROYALBOSS-Admin-windows-*.zip", "ROYALBOSS-매뉴얼-*.md")
foreach ($p in $patterns) {
  $files = Get-ChildItem $Out -Filter $p | Sort-Object {
    [version](($_.BaseName -replace '^.*-(\d+\.\d+\.\d+)$', '$1'))
  } -Descending
  $files | Select-Object -Skip 2 | ForEach-Object { Write-Host "이전 버전 정리: $($_.Name)"; Remove-Item $_.FullName -Force }
}
Write-Host "난독화 기호는 build\symbols\$Version 에 보관됩니다 (크래시 역추적용, 배포하지 마세요)."
Write-Host "[보안] version.json 은 아직 서명 전입니다. 관리 서버를 이미 운영 중이라면, 기존 앱이 이 업데이트를 받으려면"
Write-Host "       관리 콘솔(/admin) → '관리자 신원·보안' → '업데이트 서명'에서 $Out\version.json 에 서명하세요."
Write-Host "       (처음 설치본은 서명 없이도 설치됩니다.)"
Write-Host "완료: $Out"
Get-ChildItem $Out | Format-Table Name, Length, LastWriteTime
