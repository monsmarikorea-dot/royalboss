# ROYALBOSS 개발 기능 요약 (빠르게 읽는 문서)

> 사람과 AI가 함께 읽는 문서입니다. 새 작업을 시작하기 전에 이 파일만 읽으면 지금 무엇이 어떻게 만들어져 있는지 알 수 있게 썼습니다.
> 기준 버전: **v1.4.10 (빌드 29)**, 2026-12-22. 요구 원문은 같은 폴더의 `ROUAL기본기능 설명.txt`.
> 사용 설명은 `ROYALBOSS-manual-ko.md`, FreeLLMAPI 대조는 `feature-parity-2026.md`.

## 1. 한 줄 정의

ROYALBOSS = 온라인 API + 오프라인 AI + Claude Code · Gemini CLI · Codex CLI 프로젝트를 한곳에서 부리는 **AI 통합 컨트롤 타워**.
결과물은 셋: 윈도우 앱(허브), 안드로이드 앱(허브에 붙는 리모컨), 윈도우 관리 프로그램(ROYALBOSS Admin).

## 2. 화면 구조 (v1.4.0)

```
┌ 상단 AI 프레임 바 (파란 띠, 어느 화면에서나 보임) ───────────────────────┐
│ ROYAL 로고 · v버전 · 업데이트 아이콘                 지금: Claude Code + FreeLLMapi │
│ 메인 [Claude Code][Gemini][OpenAI][Free AI]  +  함께 [FreeLLMapi]                  │
├ 왼쪽 메뉴 ─────────┬ 가운데 ──────────────────┬ 오른쪽 상태 패널 ──────┤
│ 새 세션 / 만들기     │ 선택한 메뉴의 화면         │ 전환 순서, 여력, 작업,  │
│ 고정됨(프로젝트)     │                            │ 관리 서버               │
│ 폴더 / 최근 항목     │                            │                         │
│ ─────────────       │                            │                         │
│ 채팅 · 프로젝트      │                            │                         │
│ Free AI · (키·모델)  │                            │                         │
│ 토큰 · 개선 요청·설정│                            │                         │
└─────────────────┴──────────────────────┴───────────────────┘
```

휴대폰은 프레임 바가 두 줄, 메뉴는 아래 탭(아이콘)입니다.

## 3. AI 프레임 규칙 (요구 원문 → 구현)

| 요구 | 구현 | 코드 |
|---|---|---|
| 상단에 프레임 선택, 항상 보이고 현재 프레임 강조 | 파란 띠. 고른 칩은 흰색, 오른쪽에 "지금: …" | `lib/ui/frame_bar.dart` |
| 맨 앞 ROYAL 로고, 옆에 작은 버전 + 업데이트 아이콘 자리 | 왕관 로고, `v1.4.0`, 새 버전이 있으면 반짝이는 업데이트 아이콘 | `lib/ui/royal_logo.dart`, `frame_bar.dart` |
| 슬롯1: Claude Code / Gemini / OpenAI / Free AI | `settings.frameMain` = `claude` `gemini` `openai` `free` (빈 값 = 미선택, 예전 자동 연결) | `lib/core/frame.dart` |
| 슬롯2: 메이저 옆 FreeLLMapi | `settings.frameCompanion` = `freellmapi` `direct`(Free API 켰을 때만) | `frame.dart` |
| 메이저 + Free AI: 개발은 메이저, 리서치·회의·토론·아이디어·간단한 일은 Free AI | 마지막 사용자 말을 `AiFrame.classify`가 heavy/light로 나눔. heavy = 메이저 먼저, light = Free AI 먼저, 막히면 서로 이어받음 | `frame.dart`, `lib/core/router.dart` (`frame:heavy`, `frame:light`) |
| Free AI 미선택이면 메이저만 | 풀에 메이저만 들어감 | `AiFrame.pool` |
| 슬롯1 = Free AI: FreeLLMapi 사용, 슬롯2 비활성 | 풀: FreeLLMapi(켜져 있을 때) → (Free API 켰으면 직결 키) | `AiFrame.pool` |
| 로컬 AI 모델 | **추후 추가 예정.** 지금은 메뉴에 없음 (`AiFrame.localModelsReady = false`) | `frame.dart` |
| 미연결이면 연결 아이콘 반짝, 한 번 클릭으로 설치·연결 | 연결 마법사. 설치·실행은 묻지 않고 먼저 다 하고, 사람만 할 수 있는 단계에서만 안내 | `lib/app/connect_flow.dart`, `lib/ui/connect_wizard.dart` |
| 키·모델 메뉴 기본 숨김, 그 자리에 Free AI 메뉴 | 왼쪽 메뉴: Free AI. 키·모델은 Free API를 켜야 보임 | `lib/ui/shell.dart` (`navDests`), `lib/ui/free_ai_screen.dart` |
| Free AI 메뉴 위쪽 = 설정의 AI 고급 | 추론 강도, JSON 모드 | `lib/ui/ai_advanced.dart` |
| FreeLLMapi 상태, 따로 실행, 켜기·끄기 | 카드 1개 + 스위치. 끄면 그 프로그램도 닫음 | `free_ai_screen.dart`, `lib/core/free_ai.dart` |
| FreeLLMapi를 끄면 Free API를 켤 수 있음 → 키·모델 표시, 메이저와 직결 | `freeApiActive = freeApiEnabled && FreeLLMapi 꺼짐` | `frame.dart` |
| 메이저 토큰 메뉴(남은 토큰, 예상 사용 가능 시간) | 5시간·7일 한도의 남은 %, 리셋 시각, 지금 속도 기준 예상 시간 | `lib/ui/usage_screen.dart`, `lib/core/major_usage.dart` |
| 클라이언트 정지·오동작 로그를 관리자 메뉴에, 다음 패치에 자동 개선 | 자동 수집 → 관리자 "클라이언트 로그" → `patch_queue.json` → 새 빌드에서 재발 여부 자동 판정 | `lib/core/incidents.dart`, `lib/admin/client_logs_page.dart` |

### 연결 마법사 단계

- 메이저(Claude Code·Gemini·OpenAI): Node.js 준비 → CLI 설치 → **계정 로그인(안내)** → 연결 확인 → (Claude만) 사용량 표시 켜기
- FreeLLMapi: 설치(Microsoft Store 판, winget) → 실행 → **통합 키(트레이 창에서 Copy Key만 누르면 자동 인식)** → 무료 업체 키 넣기(선택 안내) → 연결 확인
- 이미 돼 있는 단계는 건너뜁니다. 자동 설치가 실패한 PC에서만 직접 설치 바로가기가 나옵니다.

## 4. 핵심 구조 (어디를 고치면 되는가)

| 영역 | 파일 | 역할 |
|---|---|---|
| 프레임 규칙 | `lib/core/frame.dart` | 설정만 읽는 순수 로직. 풀 순서·라벨·분류·Free API 조건 |
| 라우터 | `lib/core/router.dart` | 업체 순서, 자동 전환, 개인정보·코드 보호, 예산, 구독 CLI 대화(`ApiKind.cli`) |
| 업체 목록 | `lib/core/catalog.dart` | 내장 업체 + 프레임 관리 업체(`cli-*`, `freellmapi`) |
| Free AI 찾기 | `lib/core/free_ai.dart` | FreeLLMapi 탐색, 설치, 실행, 종료 |
| 문제 수집 | `lib/core/incidents.dart` | 같은 문제 묶기, 개인정보 제거, 화면 멈춤 감시 |
| 사용량 | `lib/core/major_usage.dart` | Claude Code 상태줄·Codex 기록에서 한도 읽기 |
| 앱 상태 | `lib/app/app_state.dart` | 모든 기능을 잇는 중심. 프레임 선택, 연결 상태, 허브 게이트웨이 |
| 채팅 명령 | `lib/app/commands.dart` | "클로드 연동해줘", "제미나이 + FreeLLMapi 프레임" 등 |
| CLI 실행 | `lib/hub/cli.dart` | 프로젝트 실행, 인계, 구독 CLI에 묻기 |
| 허브 | `lib/hub/gateway.dart` | 로컬 API(OpenAI·Anthropic 호환), 휴대폰 원격, 프레임 동기화 |
| 관리 서버 | `lib/admin/admin_server.dart` | 계정·그룹·승인·업데이트·클라이언트 로그 |
| 화면 | `lib/ui/*.dart` | shell(틀), frame_bar, free_ai_screen, usage_screen, keys_screen 등 |
| 번역 | `lib/core/i18n_strings.dart` | 한국어 원문 → 영·일·중·독. `tool/i18n/apply.py`로 추가 |

### 포트

| 포트 | 주인 |
|---|---|
| 31500 (잡혀 있으면 31501~31509) | ROYALBOSS 허브 게이트웨이. **v1.3.5까지는 31415였음** |
| 31415~31420 | FreeLLMAPI 데스크톱 앱(31415부터 빈 포트를 찾아 올라감) |
| 3001 | FreeLLMAPI 서버·도커 설치 |
| 31600 | ROYALBOSS Admin 관리 서버 |
| 31601 (UDP) | 같은 망 자동 탐색 |

## 5. 개발·배포 방법

```
flutter analyze lib test
flutter test                      # 전체
flutter build linux --release     # 컨테이너에서 화면 확인용
```

- 배포: `pubspec.yaml`의 version과 `lib/core/updates.dart`의 appVersion/appBuild를 함께 올리고 `main`에 올리면 GitHub Actions가 윈도우 앱·관리 프로그램·APK를 만듭니다.
- 화면 문구는 `T.s('한국어 원문')`로 쓰고 번역표에 5개 언어를 넣어야 합니다(`test/i18n_test.dart`가 누락을 잡습니다).
- 배포 때마다 NAS `\\bbs\M3\Temp\ROYALBOSS`에 zip 백업, 최신 2개 유지.

### 테스트 파일 (프레임 관련)

| 파일 | 내용 |
|---|---|
| `test/frame_test.dart` | 프레임 규칙, 라우터 순서, 구독 CLI 대화, 연결 마법사, Free AI 탐색, 문제 수집, 사용량 계산 |
| `test/frame_ui_test.dart` | 프레임 바(너비 1024~1920, 휴대폰 5개 언어), 마법사 화면, Free AI 메뉴, 토큰 메뉴 |
| `test/frame_e2e_test.dart` | 실제 관리 서버 + 실제 클라이언트: 문제 보고, 휴대폰 ↔ PC 프레임 동기화 |
| `test/admin_incidents_test.dart` | 클라이언트 로그 집계, 패치 대기열, 재발 판정, 관리자 화면 5개 언어 |

## 6. 지금 상태 (솔직하게)

### 자동 테스트와 실제 실행으로 확인한 것
- 프레임 규칙 전부, 라우터 배분과 인계, 좌측 메뉴 구성, 5개 언어 화면, 휴대폰·PC 너비별 배치
- 관리 서버와 클라이언트를 실제로 붙인 문제 보고, 휴대폰 ↔ PC 프레임 동기화
- 리눅스 빌드를 실제로 띄워 프레임 바·Free AI·토큰·연결 마법사 화면을 눈으로 확인

### 윈도우 실기기에서 아직 확인하지 못한 것
- winget으로 FreeLLMapi(Microsoft Store 판)·Node.js가 실제로 설치되는지
- 시작 메뉴 이름으로 FreeLLMapi를 띄우는 동작
- Claude Code·Gemini CLI·Codex CLI에 표준 입력으로 물어 답을 받는 동작(명령 형태는 맞췄으나 로그인된 PC에서 미확인)
- Codex 사용량 기록의 실제 형식, FreeLLMapi 모델 이름 `auto`

### 한계
- Gemini는 남은 한도를 기기에 알려주지 않아 숫자 대신 공식 사용량 페이지를 엽니다.
- "다음 패치에 자동 개선"은 **자동 수집 → 패치 대기열 → 새 빌드에서 재발 여부 자동 판정**까지입니다. 코드를 고치는 일은 패치 작업 때 대기열을 보고 합니다.
- FreeLLMapi 통합 키는 그 앱 안에 암호화돼 있어 ROYALBOSS가 직접 읽지 못합니다. Copy Key를 한 번 눌러야 합니다.
- 구글 로그인은 보류(나중에), 윈도우 스마트 앱 컨트롤 서명은 방식 결정 대기.

## 7. 다음에 할 일 후보

1. 윈도우 실기기에서 6절의 미확인 항목 확인 후 고치기
2. 클라이언트 로그의 패치 대기열을 다음 패치 작업의 입력으로 쓰기
3. 휴대폰 프레임 바에서 PC 연결 마법사를 원격으로 시작하기

## 윈도우 보안 (v1.4.1)

- 배포물은 서명이 없다. SmartScreen은 "추가 정보 → 실행", 받은 zip은 풀기 전 속성에서 "차단 해제".
- 스마트 앱 컨트롤(SAC)은 서명·평판만 본다. 서명 없이는 통과 못 한다 → 코드 서명 또는 Store 배포가 유일한 근본 해결(사용자 결정 대기).
- 앱이 한 일: 업데이트를 PowerShell 스크립트 없이 제자리 교체(`Updates.swapInPlace`, 실패하면 전부 되돌리고 예전 스크립트 방식으로). 압축은 윈도우 기본 `tar`. 옛 파일 `*.rbold`는 다음 실행 때 `Updates.cleanupOld`가 치운다. 테스트 `test/update_swap_test.dart`.
- 설치용 .bat·.ps1(`installer/`)은 SAC에서 실행 버튼 없이 막히므로 권하지 않는다. 압축 풀고 `royalboss.exe` 실행이 기본.
- 실제 윈도우(미니PC, 26H2)에서 확인함(12/23): 실행 중에도 `royalboss.exe`·`flutter_windows.dll`·`data\app.so`·`data\icudtl.dat`·플러그인 dll 이름 바꾸기 성공, `C:\Windows\System32\tar.exe`로 zip 풀기 성공. 업데이트 전체 흐름(관리자 승인→교체→재실행)은 아직 실기기 미확인.

## v1.4.2 (12/23) 검증에서 나온 것

- **구독 Claude는 깨끗한 환경으로 실행**: PC 환경변수(`ANTHROPIC_BASE_URL`이 127.0.0.1/localhost)가 Claude Code를 FreeLLMapi로 돌려놓은 PC에서는 "Claude Code" 프레임이 실제로는 무료 AI로 돌았다. `CliManager.subscriptionEnv`가 그 변수들을 빼고 실행한다(`claude@free` 항목은 일부러 무료로). **v1.4.3**: 미니PC는 환경변수가 아니라 `~/.claude/settings.json`의 env(localhost, 모델 auto)에 적혀 있었다(실측). 그런 PC에서는 구독 Claude 실행에 `--setting-sources project,local`을 붙여 그 파일을 읽지 않게 한다(`CliManager.subscriptionFlags`, 파일은 고치지 않음). 미니PC 실측(12/23): 이 옵션으로 `claude -p`가 원래 로그인으로 정상 응답(종료 코드 0).
- **테스트는 바깥 인터넷을 쓰지 않는다**: `test/flutter_test_config.dart` + `test/support/net.dart`(LoopbackOnly). 클라우드 빌드에서만 테스트가 흔들리던 원인(실제 업체 응답이 섞임)을 없앰. 새 테스트에서 실제 서버가 필요하면 127.0.0.1에 띄운다.
- 새 테스트: `connect_flow_fuzz_test.dart`(마법사 무작위 실패 400판), `cli_env_test.dart`, `net_guard_test.dart`.
- 미니PC 실측: winget 1.30, node 26, claude·gemini 있음, codex 없음, FreeLLMAPI 스토어판 설치됨(AppID `TashAhmed.FreeLLMAPI_6nczed04ys4da!FreeLLMAPI`, 포트 31415, 설정 파일은 Packages\…\LocalCache\Roaming 아래 — 앱이 이미 그 경로를 찾는다). PowerShell은 FullLanguage, 스마트 앱 컨트롤은 평가 모드.

## 강제 규칙: 개인정보는 절대 무료 AI로 넘기지 않는다 (v1.4.4, 12/23)
사용자 지시. 설정·관리자 허용·동의 어느 것으로도 풀 수 없다.
- **원문이 갈 수 있는 곳**: 내 구독 CLI(Claude Code·Gemini CLI·Codex CLI), 메이저 3사 직결(api.anthropic.com·api.openai.com·Google). 그 밖은 전부 무료·외부로 본다(FreeLLMapi, Free API 키 업체, Anthropic 호환 프록시 포함).
- **채팅·게이트웨이·관리자 AI**(`LlmRouter.chat`): 무료·외부 업체로 갈 때는 항상 가린 뒤 보낸다. `piiAllowed(p)`는 관리자 허용 **그리고** `isMajor3(p)`일 때만 참.
- **프로젝트 실행**(`CliManager.run`): 명령에 개인정보가 있으면 `claude@free`(Claude Code를 FreeLLMapi에 붙인 항목)를 건너뛰고 메이저로만 돌린다. 메이저가 없으면 실행하지 않는다. 감사 로그 `pii_blocked_free`.
- **이미지·음성 생성 프롬프트**: 항상 가린다(예전부터).
- **관리자**: `allowPii`는 claude·chatgpt·gemini만 받는다. 다른 업체는 오류, 승인 요청은 거절로 닫힌다.
- **감지 종류**(`PiiGuard`, v1.4.5에서 표기 변형까지): 주민·외국인등록번호(대시 없음·점·별표 포함), 카드(아멕스 포함), 휴대폰·유선전화(점·괄호·+82), 이메일(한글·“at … dot”), 계좌(은행명+숫자), 여권, 운전면허, 차량번호, 생년월일, 비밀번호, 주소(시도 약칭·동호수), API 키·토큰(GitHub·AWS·HF·JWT·Bearer), IP, 10자리 이상 숫자 덩어리. 전각 숫자는 반각으로 바꿔 검사.
- **한계(알고 있을 것)**: 사람 이름처럼 형식이 없는 정보는 규칙으로 못 잡는다. Free AI에 붙인 Claude Code가 작업 중 프로젝트 폴더의 파일을 읽으면 그 내용은 검사하지 못한다 → 개인정보가 든 폴더의 프로젝트는 메이저 프레임으로만 돌릴 것.
- 테스트: `test/pii_free_test.dart`, `test/core_test.dart`.

## 계정별·프레임별 메뉴 열기 (v1.4.5, 12/23)
관리자 툴 → 계정 → 계정 카드의 **프레임별 메뉴 열기**. 큰 프레임(Claude Code·Gemini·OpenAI·Free AI·프레임 미선택)마다 그 계정의 클라이언트에 열어 줄 메뉴(프로젝트·Free AI·키·모델·토큰·개선 요청)를 칩으로 고른다. 채팅·설정은 항상 열림.
- 저장: 계정 `perms.frameMenus = {프레임: [메뉴…]}`. 프레임 키가 없으면 전부 열림(예전 계정 호환). 규칙은 `lib/core/frame_menus.dart`.
- 서버: `AdminServer.setFrameMenus(id, frame, menus|null)`, 원격 `/admin/api/frame_menus`. 클라이언트는 `/api/me`·heartbeat의 perms로 받아 `settings.frameMenus`에 저장(오프라인에도 유지), `AppState.menuOpen(id)`로 `shell.dart`가 메뉴를 거른다.
- **구글 계정**: 그룹에 구글로 로그인해 허용된 사람은 계정 목록에 `g:이메일`로 생기므로 똑같이 설정된다(`google_login_e2e_test`에서 가짜 구글로 종단 검증). 실제 구글 연결은 관리자 툴 그룹 화면에 OAuth 클라이언트 ID·보안 비밀을 넣어야 켜지며, 실제 구글로는 아직 미검증. 휴대폰 구글 로그인은 미지원.
- 화면: `lib/admin/frame_menus_card.dart`. 테스트: `test/frame_menus_test.dart`.

## 설치 때 구글 계정 확인 + 관리자 툴 기기 정보 (v1.4.6, 12/23)
사용자 지시: 관리자 툴은 제외, **모든 클라이언트는 설치할 때 구글 계정으로 확인**. 관리자 툴에는 구글 계정·PC 이름·IP·하드웨어 고유 코드를 보여 준다.
- **켜는 법**: 관리자 툴 → 그룹 → 구글 로그인 설정에 OAuth 클라이언트 ID·보안 비밀(Google Cloud, "데스크톱 앱" 유형)을 넣는다. 그 순간부터 `googleRequired=true`, 그룹이 없어도 `groupGate=true`.
- **클라이언트**: 처음 실행하면(서버 주소 없음) 같은 PC·같은 네트워크에서 구글 확인을 요구하는 관리 서버를 찾는다(`GroupAuth.findVerifyServer`, 관리자 툴 빌드는 안 함). 찾으면 붙고 잠근다 → 설정 화면만 열리고 나머지는 확인 화면. "구글로 신청"을 누르면 브라우저 로그인(loopback+PKCE) → 서버에 신청(그룹 이름을 비우면 `기본` 그룹, 없으면 자동 생성) → 관리자가 허용하면 열린다.
- **아직 강제가 아닌 경우**: 구글 설정을 넣기 전, 그리고 같은 네트워크에서 서버를 못 찾는 클라이언트(밖에서 처음 설치)는 지금처럼 열려 있다. 무조건 잠그려면 `GroupAuth.chatUnlocked`의 첫 줄(서버 주소 없으면 열림)을 바꾸면 되지만, 구글 설정 없이 켜면 아무도 못 쓴다.
- **휴대폰**: PC와 같은 브라우저 로그인 방식을 켰다. 실기기 미검증.
- **관리자 툴 표시**: 그룹 화면의 멤버 줄 = 구글 계정(이메일) · 그룹 · IP · 위치 / PC 이름 · 하드웨어 코드. IP·PC 이름·코드는 접속할 때마다(1분) 갱신.
- **하드웨어 코드**(`lib/core/hardware_id.dart`): 윈도우 MachineGuid·리눅스 machine-id·맥 IOPlatformUUID를 읽기만 해서 해시 앞 16자리만 보낸다(`HW-XXXX-XXXX-XXXX-XXXX`). 못 읽으면 앱 기기 ID로 대신하고 `SW-`로 표시. 서버는 이 모양만 받는다.
- 실제 구글로는 미검증(OAuth ID 없음). 가짜 구글 서버로 설치 직후 → 잠금 → 로그인 → 기본 그룹 → 허용 → 열림까지 종단 테스트(`google_login_e2e_test`).

## 언리얼 엔진 게임 테스트 탭 (v1.4.8, 12/23)
사용자 지시: 상단 탭 "언리얼 엔진 게임 테스트"를 만들고, 입력한 종목을 지정한 시각까지 자동으로 테스트. 기능은 그 한 페이지에 전부(개선 의견 넣기 포함). **실제 언리얼 엔진으로 돌려 보는 검증은 사용자 지시로 건너뜀. 가짜 엔진 출력으로만 확인했다.**
- **화면**: 프레임 바 아래 상단 탭 띠(`shell.dart` `_topTabs`, 키 `top.main`/`top.unreal`). 페이지는 `lib/ui/unreal_test_screen.dart` 하나. 프로젝트 찾기, 1 종목 입력(채팅식), 2 끝나는 날짜·시각(날짜를 비우면 오늘, 이미 지난 시각이면 내일, "2시간" 같은 길이도 가능), 크로스 체크 AI, 보안 위험 체크, 시작. 테스트 중에는 화면이 바뀌고 종목 추가·10/30/60분 연장·중지. 끝나면 왼쪽 칸에 목적별 결과, 오른쪽 칸에 오류 항목과 검토할 부분.
- **프로젝트·엔진 찾기**(`lib/core/unreal.dart` `Unreal.find`, 윈도우 전용, 읽기만): ① 켜져 있는 `UnrealEditor*`/`UE4Editor*` 프로세스의 실행 정보에서 `.uproject`와 실행 파일 위치 → 같은 폴더의 `UnrealEditor-Cmd.exe` ② `%LOCALAPPDATA%\UnrealEngine\<버전>\Saved\Config\WindowsEditor\EditorSettings.ini`의 최근 연 프로젝트 ③ `문서\Unreal Projects` ④ 엔진 위치는 `C:\ProgramData\Epic\UnrealEngineLauncher\LauncherInstalled.dat`와 `.uproject`의 `EngineAssociation`.
- **테스트 방법**: 에디터 화면을 조작하지 않고 `UnrealEditor-Cmd.exe <프로젝트> -ExecCmds="Automation RunTests A+B;Quit" -TestExit="Automation Test Queue Empty" -ReportExportPath=<폴더> -unattended -nopause -nullrhi`를 따로 실행하고 `index.json`과 로그를 읽는다. 목록은 `Automation List`. 종목에 맞는 테스트는 이름 대조(`pickTests`) → 없으면 메이저 AI에게 목록에서 고르게 함 → 그래도 없으면 프로젝트가 뜨는지 기본 점검. 플러그인이 필요한 방식(Remote Control API, Python 원격 실행)은 쓰지 않았다.
- **진행**(`lib/app/unreal_session.dart` `UnrealSession`): 끝나는 시각까지 종목을 돌아가며 반복, 통과/실패/불안정(오락가락) 집계, 로그의 오류·경고·크래시 수집. 실행기·AI·시계를 주입할 수 있어 테스트에서 가짜로 바꾼다.
- **AI 역할**: 무료 AI = 리서치만(크로스 체크의 시장 조사, 매일 한 번 "이 기능 개선 리서치" `AppState.unrealDailyResearch`, 결과는 페이지 아래 표시). 메이저(Claude 우선) = 결과 정리, 오류 검토, 보안 검토(Fable). 무료 AI로 가는 글은 기존 개인정보 가림을 거친다. **리서치 결과를 코드에 반영하는 일은 사람·Claude가 다음 패치에서 한다(자동으로 코드가 바뀌지 않음).**
- **개선 의견**: 페이지 아래 입력 → `[언리얼 엔진 게임 테스트]` 머리말로 기존 개선 요청(관리자 툴 알림)에 들어간다.
- **미확인**: 실제 엔진에서의 명령 인자, `index.json` 실제 형식(5.x 문서 기준), UE4의 `-ReportOutputPath` 차이, 에디터가 같은 프로젝트를 열고 있을 때 두 번째 실행의 충돌 여부, 휴대폰(이 탭은 윈도우 PC 전용 안내만 표시). 테스트는 `test/unreal_test.dart`.

## 관리자 로그인 복구: 복구 메일 (v1.4.10, 12/23) — 모든 프로젝트 관리자 메뉴의 최상위 규칙
사용자 지시: 관리자를 만들 때 복구 메일을 미리 등록하고, 잃어버리면 그 메일로 8자리 숫자를 보내 그걸로 로그인. **모든 프로젝트의 관리자 메뉴에 반드시 넣는다. 새 빌드·배포마다 빠지면 안 된다.**
- **구조 사실**: 관리자 PC의 관리자 툴(데스크톱)은 로그인 없이 열린다. 관리자 비밀번호 + 2단계 코드는 브라우저 원격 관리 화면(`/admin`)에서 쓴다.
- **등록**: 처음 설정 화면에 복구 메일 칸(필수). 관리자 툴 → 접속 탭 맨 위 "관리자 로그인 복구" 카드(`lib/admin/recovery_card.dart`)에서 복구 메일, 보내는 메일 서버(SMTP 주소·포트·계정·앱 비밀번호, Gmail/Naver/Daum/Outlook 버튼), "저장하고 확인 메일 보내기", "관리자 비밀번호 다시 정하기"(그 PC에서 바로).
- **복구**: 원격 관리 로그인 화면의 "잃어버렸어요" → `POST /admin/api/recover_send` → 복구 메일로 8자리 숫자 → `POST /admin/api/recover_login {code}` → 로그인됨 → 새 비밀번호 입력(`POST /admin/api/reset_admin`) → 새 인증 앱 키 표시. 예전 로그인은 모두 끊긴다.
- **막아 둔 것**: 코드는 10분·한 번만, 5번 틀리면 폐기, 발송은 1분에 한 번·한 시간 5번, 같은 곳에서 5번 틀리면 10분 차단. 코드는 파일에 저장하지 않고 응답에도 없다(메일로만). 메일 주소는 가려서 표시. 암호화 안 되는 바깥 메일 서버로는 보내지 않는다. 모든 단계가 로그에 남는다.
- **메일 발송**: `mailer` 패키지(`lib/admin/recovery_mail.dart` `sendSmtp`). 사용자가 넣은 메일 계정으로 보낸다. Gmail·네이버는 "앱 비밀번호"가 필요하다. **메일 서버 비밀번호는 관리자 PC의 설정 파일에 암호화 없이 저장된다**(구글 보안 비밀과 같은 방식). 개인정보(메일 주소)는 그 메일 서버로만 가고 AI로는 가지 않는다.
- **미확인**: 실제 Gmail/네이버 서버로의 발송(가짜 메일 서버로 실제 SMTP 대화까지만 확인). 테스트 `test/admin_recovery_test.dart`.

## 화면을 기획대로: 로컬 AI 최상위·가져온 세션·접는 상단 (v1.5.6, 12/30)
- 목업: https://claude.ai/artifact/DbzvZjCmzR3T2rnM8dYCZG · 요구 전체 표: https://claude.ai/artifact/MHZAskDWhuuHXpUWL8GTLW
- 상단 `lib/ui/command_bar.dart`: 최상위 줄(로컬 AI 총괄·둘째 로컬 AI·규칙 상위/하위·이 세션 아낀 토큰·지휘판·접기) 아래에 기존 프레임 바(유료·무료). 지휘판을 열면 로컬 AI → 유료·무료 연결 그림, AI마다 역할·상태·규칙 수, 누르면 그 자리에서 연결·유료 메인·규칙 보기·세션 배정. 첫 설정이 끝나면 위로 접어 한 줄(지금 AI·규칙·연결 수·아낀 토큰) + 5번 메뉴(토큰 표시·AI 배정·지휘판). 위로 밀면 접힘, 아래로 밀면 펼침. 휴대폰은 예전 프레임 바.
- 지휘판 모델 `lib/core/ai_board.dart`(순수): 하위 규칙은 유료 3사에만 셈. `SessionAssign`: 세션별 자동/수동(기획·이미지·쉬운/어려운 코딩·리서치 → 로컬/무료/유료), 위험한 일은 절대 낮추지 않음. `LlmRouter.planOverride`로 분류 뒤에 적용.
- 가져오기 `lib/core/session_import.dart`(읽기만): Claude Code `~/.claude/projects/*/*.jsonl`(프로젝트→세션, 요약 줄/첫 사용자 말), Codex `~/.codex/sessions/**.jsonl`(작업 폴더별), Gemini `~/.gemini/tmp/*/chats|logs.json`, 웹은 내보내기 conversations.json(claude.ai는 projects.json으로 프로젝트 이름). 10분마다 다시 읽음. 왼쪽 "쓰던 프로젝트·세션".
- 첫 실행 `lib/ui/first_run.dart`: 구글 로그인(서버가 요구할 때만) → 사양·로컬 AI 몸체(설치된 것 먼저) → 둘째 로컬 AI·가져오기 → 무료 API(반자동). `setup.done`이 있으면 다시 안 나옴. 테스트에서는 `FirstRun.enabled=false`.
- 채팅 위 세션 바: 세션 이름 · 이 세션 아낀 토큰(추정) · AI 배정 버튼.
- 아직: 가져온 세션을 눌렀을 때 그 대화를 이어서(예: `claude --resume`) 실행하는 것은 다음 단계. 지금은 세션 선택·배정·절약 표시까지.
