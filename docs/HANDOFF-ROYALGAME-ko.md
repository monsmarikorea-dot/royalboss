# ROYALBOSS 인계 문서 (ROYALGAME 프로젝트로)

작성: 2026-12-23 (KST). 이 문서 하나로 이어서 개발할 수 있게 적었습니다. 자세한 구조는 `docs/DEV-FEATURES-ko.md`, 사용자용 설명은 `docs/ROYALBOSS-manual-ko.md`.

## 1. 지금 상태
- 버전: **v1.4.9 (빌드 28)**. 저장소 `monsmarikorea-dot/royalboss`(비공개). 작업 브랜치 `claude/day3-wip`, 배포 브랜치 `main`(둘은 같은 커밋).
- 무엇인가: FreeLLMAPI 같은 "AI 통합 컨트롤 타워". Flutter 하나로 클라이언트(윈도우 EXE·안드로이드 APK)와 관리자 툴(윈도우 EXE, `lib/admin_main.dart`)을 만든다.
- 자동 테스트 539개 통과(v1.4.9 기준, `flutter test`). `flutter analyze lib test`는 오류·경고 없음.

## 2. 개발·배포 방법
1. 수정 → `flutter analyze lib test` → `flutter test`.
2. 버전은 **두 곳**을 같이 올린다: `pubspec.yaml`의 `version`, `lib/core/updates.dart`의 `appVersion`/`appBuild`(`test/version_test.dart`가 강제).
3. `git push origin claude/day3-wip` 그리고 `git push origin claude/day3-wip:main`. main에 올라가면 GitHub Actions(`.github/workflows/build.yml`)가 테스트 후 윈도우 앱·관리자 툴·APK를 만든다. 결과물은 Actions 실행 화면의 Artifacts(`ROYALBOSS-Windows`, `ROYALBOSS-APK`).
4. 컨테이너에서는 리눅스 빌드만 된다(`flutter build linux --release`, 관리자 툴은 `-t lib/admin_main.dart`). 컨테이너 통과만으로 배포 성공이라 하지 말고 Actions 결과를 확인한다(실제로 APK 잡이 Maven 429로 한 번 실패한 적 있음).
5. 화면 글자는 `T.s('한국어 원문')` + `lib/core/i18n_strings.dart`의 번역(영·일·중·독). 추가는 `python3 tool/i18n/apply.py <batch.py>`. `test/i18n_test.dart`가 누락을 막는다. 키는 한 줄짜리 문자열 하나여야 한다.
6. 화면 테스트에서 `pumpAndSettle`을 쓰지 않는다(프레임 바가 깜빡여 끝나지 않음). 테스트는 외부망을 막는다(`test/support/net.dart`).

## 3. 사용자가 정한 규칙 (전부 유효)
- **묻지 말고 알아서 진행.** 결정 질문은 최소로, 기본값을 골라 진행하고 무엇을 골랐는지만 알린다.
- **사용자에게 빌드·테스트를 시키지 않는다.** 클라우드 빌드 후 내려받기 링크만 전달.
- **개인정보는 절대 무료 AI로 넘기지 않는다(강제, 2026-12-23).** FreeLLMAPI 규칙보다 우선. 앱에서는 구독 CLI와 관리자가 허용한 메이저 3사 직결만 원문을 받고 나머지는 가린다(`lib/core/pii.dart`, `LlmRouter.piiAllowed`). 개발 중 리서치를 FreeLLMAPI로 돌릴 때도 같다.
- **테스트·리서치·회의 등은 FreeLLMAPI로 실행(강제, 2026-12-21).** 앱의 Free AI는 FreeLLMapi만. Ollama는 모든 메뉴·규칙에서 뺐다. 로컬 AI 모델은 나중에(`AiFrame.localModelsReady=false` 스위치).
- **구조 설계 검증·초기 개발·검증은 Fable(claude-fable-5-2)로.**
- **앱 언어 5종**: 한국어·영어·중국어·일본어·독일어.
- **배포할 때마다 NAS 백업**: 윈도우 앱 + 관리자 툴 + APK를 zip 하나로 `\\bbs\M3\Temp\ROYALBOSS\ROYALBOSS-v<버전>.zip`. **최신 2개만 그 폴더에 둔다.** NAS는 GamebossMini PC에서만 닿으므로 그 PC의 원격 세션으로 한다. **영구 삭제는 사용자 승인 없이는 하지 않는다.** 지금까지 밀려난 zip은 `\\bbs\M3\Temp\ROYALBOSS\_old-20261222\`로 옮겨만 두었다(삭제 승인 대기).
- **테스트가 끝나면 쓴 도구·프로세스·창을 항상 닫는다.**
- 반복 테스트는 매번 방식·패턴을 바꾼다. 새로 고친 기능은 집중 테스트.
- 사용자 PC의 윈도우 보안 설정·환경 변수·Claude 설정은 바꾸지 않는다.
- 개발 기능 요약은 PC의 `D:\PROJECT\MONEY PROJECT\ROYALBOSS\ROYALBOSS 개발 기능 요약.md`에도 저장(원본은 `docs/DEV-FEATURES-ko.md`).
- `.github/workflows/` 수정은 Claude 쪽에서 막혀 있다. 워크플로를 바꿔야 하면 사용자가 직접 하거나 잠금을 풀어야 한다.

## 4. 구조 한눈에
| 위치 | 내용 |
|---|---|
| `lib/core/` | 라우터(`router.dart`), 설정, 개인정보 가림(`pii.dart`), 업데이트, 번역, 그룹·구글 확인(`group_auth.dart`), 하드웨어 코드, 프레임 메뉴, 언리얼(`unreal.dart`) |
| `lib/app/` | `app_state.dart`(화면이 쓰는 모든 상태·동작), 명령 해석, `unreal_session.dart` |
| `lib/hub/` | 로컬 API 게이트웨이(기본 포트 31500), 구독 CLI 실행(`cli.dart`) |
| `lib/admin/` | 관리 서버(`admin_server.dart`), 그룹·멤버 화면, 계정별 프레임 메뉴 카드 |
| `lib/ui/` | `shell.dart`(프레임 바, 상단 탭, 좌측 메뉴), 각 화면 |
| `test/` | 기능별 테스트. 종단 테스트는 실제 관리 서버를 루프백에 띄운다 |

## 5. 최근에 넣은 것 (12/23)
- v1.4.4~1.4.5 개인정보 무료 AI 차단 강화, 계정별·프레임별 클라이언트 메뉴 열기(관리자 툴).
- v1.4.6 설치할 때 구글 계정 확인(관리자 툴 제외), 관리자 툴에 구글 계정·PC 이름·IP·하드웨어 코드 표시.
- v1.4.7 잠금 화면 작은 휴대폰 대응, 남용·뒤섞기 테스트.
- v1.4.9 한국어 윈도우에서 명령 출력(CP949)을 UTF-8로 읽다 CLI 확인이 통째로 실패하던 문제 수정(실기기 errors.log에서 발견, `procText`).
- v1.4.9 아주 긴 글에서 개인정보 검사가 느려지던 문제 수정(30,000자에 10초 → 수십 ms, `test/pii_speed_test.dart`). 첫 v1.4.9 빌드(7b992a5)는 이 때문에 클라우드 테스트가 시간 초과로 실패해 산출물이 없다.
- v1.4.8 상단 탭 "언리얼 엔진 게임 테스트"(한 페이지: 종목 입력, 끝나는 시각, 크로스 체크, 보안 체크, 테스트 중 추가·연장, 결과 두 칸, 개선 의견, 방법 안내).

## 6. 아직 확인하지 못한 것 (중요)
- **언리얼 엔진 테스트 전체**: 실제 엔진으로 한 번도 돌려 보지 않았다(사용자 지시로 건너뜀, GamebossMini에는 엔진이 없음). 가짜 출력으로 코드 흐름만 확인. 실제 엔진에서 볼 것: 명령 인자, `index.json` 형식, UE4의 `-ReportOutputPath`, 에디터가 같은 프로젝트를 연 상태에서 두 번째 실행 충돌.
- **실제 구글 로그인**: OAuth 클라이언트 ID·보안 비밀(Google Cloud, "데스크톱 앱" 유형)을 사용자에게서 받지 못했다. 가짜 구글 서버로만 종단 확인. 휴대폰 구글 로그인도 실기기 미확인. ID를 관리자 툴 → 그룹 → 구글 로그인 설정에 넣는 순간부터 클라이언트가 잠긴다.
- 앱 안 업데이트 전체 흐름(아이콘 → 내려받기 → 교체 → 재실행)의 실기기 확인.
- winget으로 FreeLLMapi·Node 설치, Codex 사용량 형식.
- 매일 무료 AI 리서치는 결과를 화면에 보여 주기까지다. 그 내용을 코드에 반영하는 일은 다음 패치 작업에서 사람·Claude가 한다.

## 7. 알려진 한계
- 이름처럼 형식이 없는 개인정보는 가리지 못한다. Free AI에 붙인 Claude Code가 읽는 프로젝트 파일 내용은 검사하지 못한다.
- 구글 확인을 요구하는 서버를 같은 네트워크에서 찾지 못한 클라이언트(밖에서 처음 설치)는 잠기지 않는다.
- 윈도우 서명이 없다. 스마트 앱 컨트롤이 켜진 PC에서는 막힐 수 있다(GamebossMini는 평가 모드라 통과). 해결 방식은 사용자 결정 대기(추천: Microsoft Store MSIX).
- 관리자 툴을 실행하면 윈도우 방화벽이 "네트워크 액세스 허용"을 묻는다. 다른 PC가 관리 서버에 붙으려면 사용자가 직접 허용을 눌러야 한다(Claude가 대신 누르지 않는다). GamebossMini에는 이 창 3개가 떠 있고, 예전 임시 폴더 실행분의 인바운드 차단 규칙 6개가 남아 있다.
- 관리자 툴 창 제목이 클라이언트와 같은 "ROYALBOSS".

## 8. 사용자 답을 기다리는 것 (다시 조르지 말 것)
1. 구글 OAuth 클라이언트 ID·보안 비밀.
2. NAS `_old-20261222` 폴더의 옛 zip 영구 삭제 여부.
3. 윈도우 서명 방식(Store / OV 인증서).

## 9. 다음 할 일 후보
1. 언리얼 엔진이 있는 PC에서 6절 첫 항목 확인 후 고치기.
2. OAuth ID를 받으면 실제 구글 로그인 종단 확인.
3. 클라이언트 문제 로그의 패치 대기열을 다음 패치 입력으로 쓰기.
4. 휴대폰에서 PC 연결 마법사 원격 시작.
