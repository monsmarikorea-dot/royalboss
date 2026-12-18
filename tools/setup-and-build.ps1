# ROYALBOSS 자동 설치·빌드 스크립트 (GamebossMini PC에서 더블클릭 실행)
# 하는 일: 필요한 개발 도구(git, Flutter, Java, Android SDK)를 사용자 폴더(D:\DEV)에
#          "관리자 권한 없이" 내려받아 풀고, 그걸로 ROYALBOSS 앱을 빌드합니다.
#  - 레지스트리/시스템 설정을 바꾸지 않습니다. .exe 설치 프로그램을 실행하지 않습니다(zip만 풀기).
#  - 이미 설치돼 있으면 그 단계는 건너뜁니다. 중간에 멈춰도 다시 실행하면 이어서 진행합니다.
# 사용: 보통은 "빌드하기.bat" 더블클릭. 직접 실행하려면:
#   powershell -ExecutionPolicy Bypass -File tools\setup-and-build.ps1
# 옵션:
#   -Dev  D:\DEV       (도구 설치 폴더)
#   -Out  D:\TEMP\APP  (결과물 폴더)
#   -NoAndroid         안드로이드 SDK 설치/APK 빌드를 건너뛰고 윈도우/Admin만 만듭니다.
param(
  [string]$Dev = "",
  [string]$Out = "",
  [string]$Version = "1.0.1",
  [int]$Build = 2,
  [switch]$NoAndroid
)
$ErrorActionPreference = "Stop"
# 콘솔 한글 깨짐 방지 (CP949 콘솔에서도 UTF-8 출력)
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}

# D 드라이브가 없으면 자동으로 다른 위치로 대체한다 (요구 폴더는 D:\...이지만 없는 PC 대비).
function Resolve-Base([string]$given, [string]$preferred, [string]$fallbackLeaf) {
  if ($given) { return $given }
  if (Test-Path "D:\") { return $preferred }
  Write-Warning "D: 드라이브가 없어 '$preferred' 대신 사용자 폴더에 만듭니다."
  return (Join-Path $env:USERPROFILE "ROYALBOSS\$fallbackLeaf")
}
if (-not $Dev) { $Dev = Resolve-Base $Dev "D:\DEV" "DEV" }
if (-not $Out) { $Out = Resolve-Base $Out "D:\TEMP\APP" "APP" }
Write-Host "도구 폴더(Dev): $Dev"
Write-Host "결과 폴더(Out): $Out"

# 빌드 내내 보이는 "창 닫지 마세요" 경고 (제목 + 큰 배너). PowerShell이라 한글 안 깨짐.
try { $Host.UI.RawUI.WindowTitle = "ROYALBOSS 빌드 진행 중 — 끝날 때까지 이 창을 닫지 마세요" } catch {}
function Warn-DoNotClose {
  Write-Host ""
  Write-Host "  ####################################################" -ForegroundColor Yellow
  Write-Host "  #  설치가 끝나기 전에 이 창을 닫지 마세요!          #" -ForegroundColor Yellow
  Write-Host "  #  (처음엔 다운로드가 많아 10~30분 걸릴 수 있어요)   #" -ForegroundColor Yellow
  Write-Host "  ####################################################" -ForegroundColor Yellow
  Write-Host ""
}
Warn-DoNotClose
$ProgressPreference = "SilentlyContinue"   # 다운로드 진행바 끔(속도)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$root = Split-Path -Parent $PSScriptRoot
function Say($m) {
  Write-Host "`n==== $m ====" -ForegroundColor Cyan
  Write-Host "   (진행 중… 이 창을 닫지 마세요)" -ForegroundColor DarkYellow
}
function Have($cmd) { $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue) }
function Grab($url, $dest) {
  if (Test-Path $dest) { Write-Host "  (이미 받음) $dest"; return }
  Write-Host "  내려받는 중: $url"
  Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing
}
function Unzip($zip, $to) {
  New-Item -ItemType Directory -Force -Path $to | Out-Null
  Write-Host "  압축 푸는 중: $zip"
  Expand-Archive -Path $zip -DestinationPath $to -Force
}

New-Item -ItemType Directory -Force -Path $Dev | Out-Null
$dl = Join-Path $Dev "_downloads"
New-Item -ItemType Directory -Force -Path $dl | Out-Null

# ---------- 1) git (PortableGit, 설치 불필요) ----------
Say "1/5 git 확인"
$gitExe = Join-Path $Dev "PortableGit\cmd\git.exe"
if (Have "git") {
  Write-Host "  시스템 git 사용"
} elseif (Test-Path $gitExe) {
  $env:Path = (Split-Path $gitExe) + ";" + $env:Path
  Write-Host "  기존 PortableGit 사용"
} else {
  # GitHub 최신 릴리스에서 PortableGit 7z 자동 탐색
  $rel = Invoke-RestMethod "https://api.github.com/repos/git-for-windows/git/releases/latest" -UseBasicParsing `
          -Headers @{ "User-Agent" = "royalboss-build" }
  $asset = $rel.assets | Where-Object { $_.name -like "PortableGit-*-64-bit.7z.exe" } | Select-Object -First 1
  if (-not $asset) { throw "PortableGit 다운로드 주소를 찾지 못했습니다. 인터넷/깃허브 접속을 확인하세요." }
  $pg = Join-Path $dl $asset.name
  Grab $asset.browser_download_url $pg
  # 7z.exe 자가압축: -y -o 로 조용히 풀기(설치가 아니라 지정 폴더에 풀기만 함)
  $pgDir = Join-Path $Dev "PortableGit"
  New-Item -ItemType Directory -Force -Path $pgDir | Out-Null
  & $pg -y "-o$pgDir" | Out-Null
  $env:Path = (Join-Path $pgDir "cmd") + ";" + $env:Path
  if (-not (Have "git")) { throw "git 준비 실패" }
  Write-Host "  PortableGit 준비 완료"
}

# ---------- 2) Java (Microsoft OpenJDK 17, zip) ----------
Say "2/5 Java(JDK 17) 확인"
$jdkHome = Get-ChildItem -Directory $Dev -Filter "jdk-17*" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
  Write-Host "  기존 JAVA_HOME 사용: $env:JAVA_HOME"
} elseif ($jdkHome) {
  $env:JAVA_HOME = $jdkHome.FullName
  $env:Path = (Join-Path $env:JAVA_HOME "bin") + ";" + $env:Path
  Write-Host "  기존 JDK 사용: $($jdkHome.FullName)"
} else {
  $jz = Join-Path $dl "microsoft-jdk-17.zip"
  Grab "https://aka.ms/download-jdk/microsoft-jdk-17-windows-x64.zip" $jz
  Unzip $jz $Dev
  $jdkHome = Get-ChildItem -Directory $Dev -Filter "jdk-17*" | Select-Object -First 1
  $env:JAVA_HOME = $jdkHome.FullName
  $env:Path = (Join-Path $env:JAVA_HOME "bin") + ";" + $env:Path
  Write-Host "  JDK 17 준비 완료: $($jdkHome.FullName)"
}

# ---------- 3) Flutter SDK (stable zip) ----------
Say "3/5 Flutter 확인"
$flutterBin = Join-Path $Dev "flutter\bin\flutter.bat"
if (Have "flutter") {
  Write-Host "  시스템 Flutter 사용"
} elseif (Test-Path $flutterBin) {
  $env:Path = (Split-Path $flutterBin) + ";" + $env:Path
  Write-Host "  기존 Flutter 사용"
} else {
  $fz = Join-Path $dl "flutter-stable.zip"
  Grab "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.3-stable.zip" $fz
  Unzip $fz $Dev    # -> $Dev\flutter
  $env:Path = (Join-Path $Dev "flutter\bin") + ";" + $env:Path
  if (-not (Have "flutter")) { throw "flutter 준비 실패" }
  Write-Host "  Flutter 준비 완료"
}
# 분석 데이터 수집 끄기(선택)
flutter config --no-analytics 2>$null | Out-Null

# ---------- 4) Android SDK (cmdline-tools, 선택) ----------
$doApk = -not $NoAndroid
if ($doApk) {
  Say "4/5 Android SDK 확인"
  $sdk = Join-Path $Dev "android-sdk"
  $sdkmgr = Join-Path $sdk "cmdline-tools\latest\bin\sdkmanager.bat"
  try {
    if (-not (Test-Path $sdkmgr)) {
      $cz = Join-Path $dl "cmdline-tools.zip"
      Grab "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip" $cz
      $tmp = Join-Path $Dev "_cmdtmp"
      Unzip $cz $tmp
      New-Item -ItemType Directory -Force -Path (Join-Path $sdk "cmdline-tools\latest") | Out-Null
      Move-Item (Join-Path $tmp "cmdline-tools\*") (Join-Path $sdk "cmdline-tools\latest") -Force
      Remove-Item $tmp -Recurse -Force
    }
    $env:ANDROID_SDK_ROOT = $sdk
    $env:ANDROID_HOME = $sdk
    $env:Path = (Join-Path $sdk "cmdline-tools\latest\bin") + ";" + (Join-Path $sdk "platform-tools") + ";" + $env:Path
    Write-Host "  SDK 구성요소 설치(라이선스 자동 동의)..."
    "y`n" * 20 | & $sdkmgr --sdk_root=$sdk "platform-tools" "platforms;android-34" "build-tools;34.0.0" | Out-Null
    "y`n" * 20 | & $sdkmgr --sdk_root=$sdk --licenses | Out-Null
    flutter config --android-sdk $sdk 2>$null | Out-Null
    Write-Host "  Android SDK 준비 완료"
  } catch {
    Write-Warning "  Android SDK 준비 실패($($_.Exception.Message)). APK는 건너뛰고 윈도우/Admin만 만듭니다."
    $doApk = $false
  }
} else {
  Say "4/5 Android SDK (건너뜀 -NoAndroid)"
}

# ---------- 5) 빌드 ----------
Say "5/5 ROYALBOSS 빌드"
flutter doctor
$pub = Join-Path $root "tools\publish.ps1"
if ($doApk) {
  & powershell -ExecutionPolicy Bypass -File $pub -Version $Version -Build $Build -Out $Out
} else {
  & powershell -ExecutionPolicy Bypass -File $pub -Version $Version -Build $Build -Out $Out -SkipApk
}
try { $Host.UI.RawUI.WindowTitle = "ROYALBOSS 빌드 완료 — 이제 창을 닫아도 됩니다" } catch {}
Write-Host ""
Write-Host "  ====================================================" -ForegroundColor Green
Write-Host "   빌드 완료! 이제 이 창을 닫아도 됩니다." -ForegroundColor Green
Write-Host "  ====================================================" -ForegroundColor Green
Say "끝! 결과물: $Out"
