# ROYALBOSS 빌드 안내 (한글)

버전 **1.0.1 (build 2)** 소스입니다. 이 폴더 하나로 미니PC(GamebossMini)에서
안드로이드 APK + 윈도우 EXE + 관리자(Admin) EXE 를 만들 수 있습니다.

---

## 가장 쉬운 방법 (더블클릭)

1. 이 zip을 미니PC의 적당한 폴더(예: `D:\DOWNLOAD\royalboss`)에 **압축 해제**합니다.
   - 탐색기에서 zip 우클릭 → "압축 풀기".
2. 압축 푼 폴더 안의 **`빌드하기.bat`** 를 **더블클릭**합니다.
   - 한글 파일명이 깨져 보이면 같은 폴더의 **`BUILD.bat`** 를 더블클릭하세요(내용 동일).
   - D 드라이브가 없는 PC는 자동으로 사용자 폴더(`내 문서가 있는 곳\ROYALBOSS\…`)에 만듭니다.
3. 검은 창이 뜨면 아무 키나 눌러 시작. 끝날 때까지 창을 닫지 마세요.
   - 처음 한 번은 개발 도구를 자동으로 내려받느라 **10~30분** 걸릴 수 있어요(인터넷 속도에 따라).
   - 안드로이드 없이 **윈도우/Admin만** 빨리 만들려면 `빌드하기(윈도우만).bat` 를 쓰세요.
4. 완료되면 결과물이 **`D:\TEMP\APP`** 에 생깁니다:
   - `ROYALBOSS-1.0.1.apk` (안드로이드)
   - `ROYALBOSS-windows-1.0.1.zip` (윈도우 앱)
   - `ROYALBOSS-Admin-windows-1.0.1.zip` (관리자 프로그램)
   - `ROYALBOSS-매뉴얼-1.0.1.md`, `version.json`, `SHA256SUMS.txt`

> 관리자 권한은 필요 없습니다. 레지스트리나 시스템 설정을 바꾸지 않고, 설치 프로그램(.exe)을
> 돌리지 않습니다. 필요한 도구(git·Flutter·Java·Android SDK)는 모두 `D:\DEV` 폴더에
> zip으로 풀어서만 씁니다. 중간에 멈춰도 다시 더블클릭하면 받은 데까지 **이어서** 진행합니다.

---

## 빌드가 하는 일 (내부 동작)

`빌드하기.bat` → `tools\setup-and-build.ps1` 순서로 실행됩니다.

1. **git** — 없으면 GitHub에서 PortableGit을 받아 `D:\DEV\PortableGit` 에 풂.
2. **Java 17** — 없으면 Microsoft OpenJDK 17 zip을 `D:\DEV` 에 풂.
3. **Flutter 3.50.3** — 없으면 공식 zip을 `D:\DEV\flutter` 에 풂.
4. **Android SDK** — (선택) cmdline-tools를 `D:\DEV\android-sdk` 에 풀고 platform/build-tools 설치.
   실패하면 APK는 건너뛰고 윈도우/Admin만 만듭니다.
5. **빌드** — `tools\publish.ps1` 호출 → 테스트 실행 후 APK/윈도우/Admin 생성, 체크섬·매뉴얼 포함.
   난독화(`--obfuscate`) 적용. 결과물은 "현재 + 바로 이전 버전"만 남기고 정리.

도구가 이미 깔려 있으면(시스템 PATH 또는 `D:\DEV`) 그 단계는 건너뜁니다.

---

## 직접(수동) 하고 싶다면

PowerShell에서:

```powershell
# 전체 자동 (도구 준비 + 빌드)
powershell -ExecutionPolicy Bypass -File tools\setup-and-build.ps1

# 윈도우/Admin만
powershell -ExecutionPolicy Bypass -File tools\setup-and-build.ps1 -NoAndroid

# 도구가 이미 다 있으면 빌드만
powershell -ExecutionPolicy Bypass -File tools\publish.ps1 -Version 1.0.1 -Build 2
```

옵션: `-Dev D:\DEV` (도구 폴더), `-Out D:\TEMP\APP` (결과 폴더), `-Version`, `-Build`.

---

## 자주 겪는 문제

- **"스크립트를 실행할 수 없습니다"** → `.bat`로 실행하면 괜찮습니다(실행정책 우회 포함).
- **다운로드가 안 됨** → 미니PC 인터넷 연결 확인. 회사/공유망 방화벽이 `storage.googleapis.com`,
  `dl.google.com`, `github.com`, `aka.ms` 를 막으면 빌드 도구를 못 받습니다.
- **안드로이드 라이선스** → 스크립트가 자동 동의(`y`)합니다. 그래도 멈추면 `-NoAndroid`로 윈도우만.
- **느려지거나 멈춤** → 창을 닫고 다시 더블클릭. 받은 파일은 재사용하므로 두 번째부터 빠릅니다.

---

## 이번 버전(1.0.1)에 들어간 것

- **관리자 PC 신원 검증(안티-스푸핑)**: 조직 루트키(Ed25519)로 서명한 관리자 인증서 +
  챌린지 서명 증명. 가짜 관리자 PC로 유도되지 않도록 클라이언트가 핀닝한 루트키로 검증.
  업데이트 매니페스트·민감 승인도 서명 검증, 탈취 PC는 폐기목록(CRL)으로 차단.
- **경쟁앱 불만 개선 반영**: 토큰 하드 상한(전환이 아니라 중지) + 호출 전 예산 체크,
  폭주/루프 가드(세션·분당 호출 상한), 키 풀 자동 로테이션(429 시), 요청 재시도+지수 백오프
  (503·Retry-After 존중), 죽은 모델(404) 자동 대체, 답변 품질 피드백 감점, Anthropic 프롬프트
  캐싱 정확 처리.
- 전체 자동화 테스트 **68개 통과**.

> 참고: `version.json` 은 빌드 직후 **서명 전** 상태입니다. 관리 서버(/admin)를 이미 운영 중이라
> 기존 설치 앱에 업데이트를 배포하려면, 관리 콘솔 → "관리자 신원·보안" → "업데이트 서명"에서
> `version.json` 에 서명하세요. (처음 설치본은 서명 없이도 설치됩니다.)
