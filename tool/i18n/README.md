# 화면 문구 다국어 도구 (개발용)

화면에 보이는 한국어 문구는 `T.s('한국어 원문', [값])`으로 쓰고, 번역은
`lib/core/i18n_strings.dart`(한국어 → 영·일·중·독)에 둔다. `test/i18n_test.dart`가 누락을 잡는다.

저장소 루트에서 실행:

- `python3 tool/i18n/ui.py list <파일...>` — 아직 번역표에 없는 한국어 문구 목록(JSON)
- `python3 tool/i18n/apply.py <batch.py>` — batch의 `STR`(한국어 → [en, ja, zh, de])를 번역표에 합치고 `REP`(파일 → [(전, 후)]) 치환
- `python3 tool/i18n/ui.py apply <파일...>` — 번역표에 있는 문구를 `T.s(...)`로 바꿈
- `python3 tool/i18n/unconst.py` — 바꾼 뒤 생긴 `const` 오류 정리(flutter가 PATH에 있어야 함)
