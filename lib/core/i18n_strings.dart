// 생성 파일: 화면 문구 번역표(한국어 → 영·일·중·독). tools 없이 직접 고쳐도 되지만
// 아래 JSON 주석과 맵을 함께 맞춰야 한다. test/i18n_test.dart가 누락을 잡는다.
/*JSON
{
"자동": [
"Auto",
"自動",
"自动",
"Auto"
],
"수동": [
"Manual",
"手動",
"手动",
"Manuell"
],
"메인 채팅 AI: {0} · 전환 {1} (설정에서 변경)": [
"Main chat AI: {0} · switching {1} (change in Settings)",
"メインチャットAI: {0} · 切替 {1}（設定で変更）",
"主聊天 AI：{0} · 切换 {1}（在设置中更改）",
"Haupt-Chat-KI: {0} · Wechsel {1} (in den Einstellungen ändern)"
],
"관리자가 잠금을 설정했습니다": [
"Locked by the admin",
"管理者がロックしました",
"管理员已锁定",
"Vom Administrator gesperrt"
],
"닫기": [
"Close",
"閉じる",
"关闭",
"Schließen"
],
"관리자가 \"업데이트 시작\"을 승인하면 설치가 진행됩니다.": [
"Installation starts once the admin approves \"Start update\".",
"管理者が「更新開始」を承認するとインストールが始まります。",
"管理员批准“开始更新”后将开始安装。",
"Die Installation beginnt, sobald der Administrator „Update starten“ freigibt."
],
"나중에": [
"Later",
"後で",
"稍后",
"Später"
],
"업데이트 요청": [
"Request update",
"更新を依頼",
"请求更新",
"Update anfordern"
],
"API 키 만료 경고 {0}건 — 키 화면에서 재발급": [
"{0} API key expiry warning(s) — renew on the Keys screen",
"APIキーの期限切れ警告 {0}件 — キー画面で再発行",
"{0} 条 API 密钥到期提醒 — 请在密钥页面重新获取",
"{0} Warnung(en) zu ablaufenden API-Schlüsseln – im Schlüssel-Bereich erneuern"
],
"대화·코드": [
"Chat & code",
"会話・コード",
"对话·代码",
"Chat & Code"
],
"이미지": [
"Images",
"画像",
"图像",
"Bilder"
],
"작곡·음악": [
"Music",
"作曲・音楽",
"作曲·音乐",
"Musik"
],
"동영상": [
"Video",
"動画",
"视频",
"Video"
],
"3D 모델링": [
"3D modeling",
"3Dモデリング",
"3D 建模",
"3D-Modellierung"
],
"애니메이션": [
"Animation",
"アニメーション",
"动画",
"Animation"
],
"전환 순서": [
"Switch order",
"切替の順序",
"切换顺序",
"Wechselreihenfolge"
],
"남은 {0} tok": [
"{0} tok left",
"残り {0} tok",
"剩余 {0} tok",
"{0} Tok übrig"
],
"무료": [
"Free",
"無料",
"免费",
"Kostenlos"
],
"종목별 여력 (같은 종목이 여러 개여야 안 멈춰요)": [
"Capacity by type (several per type keeps work from stopping)",
"種類別の余力（同じ種類が複数あると止まりません）",
"各类型余量（同类型有多个才不会中断）",
"Reserve je Art (mehrere pro Art verhindern Stillstand)"
],
"{0}/{1} 사용가능": [
"{0}/{1} available",
"{0}/{1} 利用可能",
"{0}/{1} 可用",
"{0}/{1} verfügbar"
],
"Claude Code 사용량 (5시간·7일 중 큰 값)": [
"Claude Code usage (higher of 5-hour / 7-day)",
"Claude Code 使用量（5時間・7日の大きい方）",
"Claude Code 用量（5 小时与 7 天中较大者）",
"Claude-Code-Nutzung (höherer Wert aus 5 Std. / 7 Tagen)"
],
"{0}% · {1}%에서 다른 AI로 인계": [
"{0}% · hands over to another AI at {1}%",
"{0}% · {1}%で別のAIに引き継ぎ",
"{0}% · 达到 {1}% 时交给其他 AI",
"{0} % · Übergabe an andere KI bei {1} %"
],
"작업": [
"Jobs",
"作業",
"任务",
"Aufgaben"
],
"실행 중 {0}개 · 프로젝트 {1}개": [
"{0} running · {1} projects",
"実行中 {0}件 · プロジェクト {1}件",
"运行中 {0} 个 · 项目 {1} 个",
"{0} aktiv · {1} Projekte"
],
"글·코드": [
"Text & code",
"文章・コード",
"文本·代码",
"Text & Code"
],
"파일이 너무 큽니다 (200KB까지). 필요한 부분만 붙여 주세요.": [
"The file is too large (max 200 KB). Paste only the part you need.",
"ファイルが大きすぎます（200KBまで）。必要な部分だけ貼り付けてください。",
"文件太大（最大 200KB）。请只粘贴需要的部分。",
"Die Datei ist zu groß (max. 200 KB). Bitte nur den benötigten Teil einfügen."
],
"첨부": [
"Attached",
"添付",
"附件",
"Anhang"
],
"이 기기에서 음성 인식을 쓸 수 없습니다 (마이크 권한 또는 음성 인식 기능 확인).": [
"Voice input is not available on this device (check microphone permission or speech recognition).",
"このデバイスでは音声認識を使用できません（マイクの権限または音声認識機能を確認）。",
"此设备无法使用语音识别（请检查麦克风权限或语音识别功能）。",
"Spracheingabe ist auf diesem Gerät nicht verfügbar (Mikrofonberechtigung oder Spracherkennung prüfen)."
],
"자동 · 최고 품질": [
"Auto · best quality",
"自動 · 最高品質",
"自动 · 最高质量",
"Auto · beste Qualität"
],
"자동 · 빠른 것": [
"Auto · fastest",
"自動 · 速さ優先",
"自动 · 最快",
"Auto · am schnellsten"
],
"자동 · 무료만": [
"Auto · free only",
"自動 · 無料のみ",
"自动 · 仅免费",
"Auto · nur kostenlos"
],
"자동 · 품질만 보고": [
"Auto · quality only",
"自動 · 品質のみ",
"自动 · 只看质量",
"Auto · nur nach Qualität"
],
"자동 · 가장 안정적인": [
"Auto · most reliable",
"自動 · 最も安定",
"自动 · 最稳定",
"Auto · am zuverlässigsten"
],
"내 순서 · {0}": [
"My order · {0}",
"マイ順序 · {0}",
"我的顺序 · {0}",
"Meine Reihenfolge · {0}"
],
"여러 AI 합치기": [
"Combine several AIs",
"複数のAIを統合",
"合并多个 AI",
"Mehrere KIs kombinieren"
],
"도움말": [
"Help",
"ヘルプ",
"帮助",
"Hilfe"
],
"대화 지우기": [
"Clear chat",
"会話を消去",
"清空对话",
"Chat leeren"
],
"무엇이든 말하세요.\n예) 클로드 연동해줘 · 프로젝트 연결해줘 · @프로젝트 할 일": [
"Say anything.\ne.g. \"클로드 연동해줘\" (connect Claude) · \"프로젝트 연결해줘\" (connect project) · @project task",
"何でも話しかけてください。\n例）「클로드 연동해줘」（Claudeを連携）·「프로젝트 연결해줘」（プロジェクトを接続）· @プロジェクト 作業",
"想说什么都可以。\n例如：“클로드 연동해줘”（连接 Claude）·“프로젝트 연결해줘”（连接项目）· @项目 任务",
"Schreiben Sie einfach los.\nz. B. „클로드 연동해줘“ (Claude verbinden) · „프로젝트 연결해줘“ (Projekt verbinden) · @Projekt Aufgabe"
],
"파일 첨부 (글·코드·문서)": [
"Attach file (text, code, documents)",
"ファイルを添付（文章・コード・文書）",
"添加附件（文本·代码·文档）",
"Datei anhängen (Text, Code, Dokumente)"
],
"음성 명령": [
"Voice command",
"音声コマンド",
"语音指令",
"Sprachbefehl"
],
"복사": [
"Copy",
"コピー",
"复制",
"Kopieren"
],
"PC 허브에 연결되어 있습니다.\n채팅에서 \"@프로젝트이름 할 일\" 또는 \"프로젝트 연결해줘\"라고 말하면 PC에서 실행됩니다.": [
"Connected to the PC hub.\nSay \"@project task\" or \"프로젝트 연결해줘\" in chat and it runs on the PC.",
"PCハブに接続しています。\nチャットで「@プロジェクト名 作業」または「프로젝트 연결해줘」と言うとPCで実行されます。",
"已连接到电脑主机。\n在聊天中说“@项目名 任务”或“프로젝트 연결해줘”，就会在电脑上运行。",
"Mit dem PC-Hub verbunden.\nSchreiben Sie im Chat „@Projekt Aufgabe“ oder „프로젝트 연결해줘“ – es läuft dann auf dem PC."
],
"프로젝트는 PC(허브)에서 실행됩니다.\n설정 → 허브 연결에서 PC의 연결 코드를 넣으면 여기서 말로 부릴 수 있습니다.": [
"Projects run on the PC (hub).\nEnter the PC pairing code under Settings → Hub connection to control them from here.",
"プロジェクトはPC（ハブ）で実行されます。\n設定 → ハブ接続でPCの接続コードを入力すると、ここから指示できます。",
"项目在电脑（主机）上运行。\n在 设置 → 连接主机 中输入电脑的配对码，就可以在这里下达指令。",
"Projekte laufen auf dem PC (Hub).\nUnter Einstellungen → Hub-Verbindung den Kopplungscode des PCs eingeben, dann lassen sie sich von hier steuern."
],
"코딩 AI 연동": [
"Coding AI connections",
"コーディングAI連携",
"编程 AI 连接",
"Coding-KI-Anbindungen"
],
"{0} 연동": [
"Connect {0}",
"{0} を連携",
"连接 {0}",
"{0} verbinden"
],
"자동으로 찾기": [
"Find automatically",
"自動で探す",
"自动查找",
"Automatisch suchen"
],
"아직 연결된 프로젝트가 없습니다. \"자동으로 찾기\"를 누르세요.": [
"No projects connected yet. Tap \"Find automatically\".",
"接続されたプロジェクトはまだありません。「自動で探す」を押してください。",
"还没有已连接的项目。请点击“自动查找”。",
"Noch keine Projekte verbunden. Tippen Sie auf „Automatisch suchen“."
],
"AI 순서 (토큰이 떨어지면 다음으로 인계) · 끌어서 바꾸기": [
"AI order (hands over when tokens run out) · drag to reorder",
"AIの順序（トークンが切れたら次へ引き継ぎ）· ドラッグで変更",
"AI 顺序（额度用完后交给下一个）· 拖动调整",
"KI-Reihenfolge (Übergabe, wenn Tokens aufgebraucht sind) · zum Ändern ziehen"
],
"이 프로젝트에 시킬 일": [
"What should this project do?",
"このプロジェクトに頼む作業",
"要让这个项目做的事",
"Aufgabe für dieses Projekt"
],
"멈추기": [
"Stop",
"停止",
"停止",
"Stoppen"
],
"연결 해제": [
"Disconnect",
"接続を解除",
"断开连接",
"Trennen"
],
"취소": [
"Cancel",
"キャンセル",
"取消",
"Abbrechen"
],
"연결": [
"Connect",
"接続",
"连接",
"Verbinden"
],
"접수됨": [
"Received",
"受付済み",
"已收到",
"Eingegangen"
],
"관리자 확인": [
"Seen by admin",
"管理者が確認",
"管理员已查看",
"Vom Administrator gesehen"
],
"반영 예정": [
"Planned",
"反映予定",
"计划采纳",
"Geplant"
],
"반영 완료": [
"Done",
"反映済み",
"已采纳",
"Umgesetzt"
],
"보류": [
"On hold",
"保留",
"暂缓",
"Zurückgestellt"
],
"기능 개선 요청": [
"Feature requests",
"機能改善リクエスト",
"功能改进建议",
"Verbesserungswünsche"
],
"원하는 기능이나 불편한 점을 적어 주세요. 관리 프로그램에 알림으로 전달됩니다. 채팅에서 \"개선 요청: 내용\"이라고 말해도 됩니다.": [
"Describe a feature you want or something that bothers you. It is sent to the admin tool as a notification. You can also say \"개선 요청: ...\" in chat.",
"欲しい機能や不便な点を書いてください。管理ツールに通知として届きます。チャットで「개선 요청: 内容」と言っても送れます。",
"请写下想要的功能或不方便的地方，会以通知形式发送到管理工具。也可以在聊天中说“개선 요청: 内容”。",
"Beschreiben Sie eine gewünschte Funktion oder etwas, das stört. Es wird als Hinweis an das Verwaltungsprogramm gesendet. Im Chat geht auch „개선 요청: ...“."
],
"예) 프로젝트 기록을 파일로 저장하는 버튼이 있으면 좋겠어요": [
"e.g. A button to save the project log to a file would be nice",
"例）プロジェクトの記録をファイルに保存するボタンが欲しいです",
"例如：希望有一个把项目记录保存为文件的按钮",
"z. B. Ein Knopf zum Speichern des Projektprotokolls als Datei wäre schön"
],
"보내기": [
"Send",
"送信",
"发送",
"Senden"
],
"내 요청 목록": [
"My requests",
"自分のリクエスト",
"我的建议",
"Meine Wünsche"
],
"아직 보낸 요청이 없습니다": [
"No requests sent yet",
"送信したリクエストはまだありません",
"还没有发送过建议",
"Noch keine Wünsche gesendet"
],
"보내는 중 (관리 서버 연결 시 자동 전송)": [
"Sending (goes out automatically when the admin server is reachable)",
"送信中（管理サーバー接続時に自動送信）",
"发送中（连接到管理服务器后自动发送）",
"Wird gesendet (automatisch, sobald der Verwaltungsserver erreichbar ist)"
],
"답변: {0}": [
"Reply: {0}",
"回答: {0}",
"回复：{0}",
"Antwort: {0}"
]
}
JSON*/
const Map<String, List<String>> kStrings = {
  '자동': ['Auto', '自動', '自动', 'Auto'],
  '수동': ['Manual', '手動', '手动', 'Manuell'],
  '메인 채팅 AI: {0} · 전환 {1} (설정에서 변경)': ['Main chat AI: {0} · switching {1} (change in Settings)', 'メインチャットAI: {0} · 切替 {1}（設定で変更）', '主聊天 AI：{0} · 切换 {1}（在设置中更改）', 'Haupt-Chat-KI: {0} · Wechsel {1} (in den Einstellungen ändern)'],
  '관리자가 잠금을 설정했습니다': ['Locked by the admin', '管理者がロックしました', '管理员已锁定', 'Vom Administrator gesperrt'],
  '닫기': ['Close', '閉じる', '关闭', 'Schließen'],
  '관리자가 "업데이트 시작"을 승인하면 설치가 진행됩니다.': ['Installation starts once the admin approves "Start update".', '管理者が「更新開始」を承認するとインストールが始まります。', '管理员批准“开始更新”后将开始安装。', 'Die Installation beginnt, sobald der Administrator „Update starten“ freigibt.'],
  '나중에': ['Later', '後で', '稍后', 'Später'],
  '업데이트 요청': ['Request update', '更新を依頼', '请求更新', 'Update anfordern'],
  'API 키 만료 경고 {0}건 — 키 화면에서 재발급': ['{0} API key expiry warning(s) — renew on the Keys screen', 'APIキーの期限切れ警告 {0}件 — キー画面で再発行', '{0} 条 API 密钥到期提醒 — 请在密钥页面重新获取', '{0} Warnung(en) zu ablaufenden API-Schlüsseln – im Schlüssel-Bereich erneuern'],
  '대화·코드': ['Chat & code', '会話・コード', '对话·代码', 'Chat & Code'],
  '이미지': ['Images', '画像', '图像', 'Bilder'],
  '작곡·음악': ['Music', '作曲・音楽', '作曲·音乐', 'Musik'],
  '동영상': ['Video', '動画', '视频', 'Video'],
  '3D 모델링': ['3D modeling', '3Dモデリング', '3D 建模', '3D-Modellierung'],
  '애니메이션': ['Animation', 'アニメーション', '动画', 'Animation'],
  '전환 순서': ['Switch order', '切替の順序', '切换顺序', 'Wechselreihenfolge'],
  '남은 {0} tok': ['{0} tok left', '残り {0} tok', '剩余 {0} tok', '{0} Tok übrig'],
  '무료': ['Free', '無料', '免费', 'Kostenlos'],
  '종목별 여력 (같은 종목이 여러 개여야 안 멈춰요)': ['Capacity by type (several per type keeps work from stopping)', '種類別の余力（同じ種類が複数あると止まりません）', '各类型余量（同类型有多个才不会中断）', 'Reserve je Art (mehrere pro Art verhindern Stillstand)'],
  '{0}/{1} 사용가능': ['{0}/{1} available', '{0}/{1} 利用可能', '{0}/{1} 可用', '{0}/{1} verfügbar'],
  'Claude Code 사용량 (5시간·7일 중 큰 값)': ['Claude Code usage (higher of 5-hour / 7-day)', 'Claude Code 使用量（5時間・7日の大きい方）', 'Claude Code 用量（5 小时与 7 天中较大者）', 'Claude-Code-Nutzung (höherer Wert aus 5 Std. / 7 Tagen)'],
  '{0}% · {1}%에서 다른 AI로 인계': ['{0}% · hands over to another AI at {1}%', '{0}% · {1}%で別のAIに引き継ぎ', '{0}% · 达到 {1}% 时交给其他 AI', '{0} % · Übergabe an andere KI bei {1} %'],
  '작업': ['Jobs', '作業', '任务', 'Aufgaben'],
  '실행 중 {0}개 · 프로젝트 {1}개': ['{0} running · {1} projects', '実行中 {0}件 · プロジェクト {1}件', '运行中 {0} 个 · 项目 {1} 个', '{0} aktiv · {1} Projekte'],
  '글·코드': ['Text & code', '文章・コード', '文本·代码', 'Text & Code'],
  '파일이 너무 큽니다 (200KB까지). 필요한 부분만 붙여 주세요.': ['The file is too large (max 200 KB). Paste only the part you need.', 'ファイルが大きすぎます（200KBまで）。必要な部分だけ貼り付けてください。', '文件太大（最大 200KB）。请只粘贴需要的部分。', 'Die Datei ist zu groß (max. 200 KB). Bitte nur den benötigten Teil einfügen.'],
  '첨부': ['Attached', '添付', '附件', 'Anhang'],
  '이 기기에서 음성 인식을 쓸 수 없습니다 (마이크 권한 또는 음성 인식 기능 확인).': ['Voice input is not available on this device (check microphone permission or speech recognition).', 'このデバイスでは音声認識を使用できません（マイクの権限または音声認識機能を確認）。', '此设备无法使用语音识别（请检查麦克风权限或语音识别功能）。', 'Spracheingabe ist auf diesem Gerät nicht verfügbar (Mikrofonberechtigung oder Spracherkennung prüfen).'],
  '자동 · 최고 품질': ['Auto · best quality', '自動 · 最高品質', '自动 · 最高质量', 'Auto · beste Qualität'],
  '자동 · 빠른 것': ['Auto · fastest', '自動 · 速さ優先', '自动 · 最快', 'Auto · am schnellsten'],
  '자동 · 무료만': ['Auto · free only', '自動 · 無料のみ', '自动 · 仅免费', 'Auto · nur kostenlos'],
  '자동 · 품질만 보고': ['Auto · quality only', '自動 · 品質のみ', '自动 · 只看质量', 'Auto · nur nach Qualität'],
  '자동 · 가장 안정적인': ['Auto · most reliable', '自動 · 最も安定', '自动 · 最稳定', 'Auto · am zuverlässigsten'],
  '내 순서 · {0}': ['My order · {0}', 'マイ順序 · {0}', '我的顺序 · {0}', 'Meine Reihenfolge · {0}'],
  '여러 AI 합치기': ['Combine several AIs', '複数のAIを統合', '合并多个 AI', 'Mehrere KIs kombinieren'],
  '도움말': ['Help', 'ヘルプ', '帮助', 'Hilfe'],
  '대화 지우기': ['Clear chat', '会話を消去', '清空对话', 'Chat leeren'],
  '무엇이든 말하세요.\n예) 클로드 연동해줘 · 프로젝트 연결해줘 · @프로젝트 할 일': ['Say anything.\ne.g. "클로드 연동해줘" (connect Claude) · "프로젝트 연결해줘" (connect project) · @project task', '何でも話しかけてください。\n例）「클로드 연동해줘」（Claudeを連携）·「프로젝트 연결해줘」（プロジェクトを接続）· @プロジェクト 作業', '想说什么都可以。\n例如：“클로드 연동해줘”（连接 Claude）·“프로젝트 연결해줘”（连接项目）· @项目 任务', 'Schreiben Sie einfach los.\nz. B. „클로드 연동해줘“ (Claude verbinden) · „프로젝트 연결해줘“ (Projekt verbinden) · @Projekt Aufgabe'],
  '파일 첨부 (글·코드·문서)': ['Attach file (text, code, documents)', 'ファイルを添付（文章・コード・文書）', '添加附件（文本·代码·文档）', 'Datei anhängen (Text, Code, Dokumente)'],
  '음성 명령': ['Voice command', '音声コマンド', '语音指令', 'Sprachbefehl'],
  '복사': ['Copy', 'コピー', '复制', 'Kopieren'],
  'PC 허브에 연결되어 있습니다.\n채팅에서 "@프로젝트이름 할 일" 또는 "프로젝트 연결해줘"라고 말하면 PC에서 실행됩니다.': ['Connected to the PC hub.\nSay "@project task" or "프로젝트 연결해줘" in chat and it runs on the PC.', 'PCハブに接続しています。\nチャットで「@プロジェクト名 作業」または「프로젝트 연결해줘」と言うとPCで実行されます。', '已连接到电脑主机。\n在聊天中说“@项目名 任务”或“프로젝트 연결해줘”，就会在电脑上运行。', 'Mit dem PC-Hub verbunden.\nSchreiben Sie im Chat „@Projekt Aufgabe“ oder „프로젝트 연결해줘“ – es läuft dann auf dem PC.'],
  '프로젝트는 PC(허브)에서 실행됩니다.\n설정 → 허브 연결에서 PC의 연결 코드를 넣으면 여기서 말로 부릴 수 있습니다.': ['Projects run on the PC (hub).\nEnter the PC pairing code under Settings → Hub connection to control them from here.', 'プロジェクトはPC（ハブ）で実行されます。\n設定 → ハブ接続でPCの接続コードを入力すると、ここから指示できます。', '项目在电脑（主机）上运行。\n在 设置 → 连接主机 中输入电脑的配对码，就可以在这里下达指令。', 'Projekte laufen auf dem PC (Hub).\nUnter Einstellungen → Hub-Verbindung den Kopplungscode des PCs eingeben, dann lassen sie sich von hier steuern.'],
  '코딩 AI 연동': ['Coding AI connections', 'コーディングAI連携', '编程 AI 连接', 'Coding-KI-Anbindungen'],
  '{0} 연동': ['Connect {0}', '{0} を連携', '连接 {0}', '{0} verbinden'],
  '자동으로 찾기': ['Find automatically', '自動で探す', '自动查找', 'Automatisch suchen'],
  '아직 연결된 프로젝트가 없습니다. "자동으로 찾기"를 누르세요.': ['No projects connected yet. Tap "Find automatically".', '接続されたプロジェクトはまだありません。「自動で探す」を押してください。', '还没有已连接的项目。请点击“自动查找”。', 'Noch keine Projekte verbunden. Tippen Sie auf „Automatisch suchen“.'],
  'AI 순서 (토큰이 떨어지면 다음으로 인계) · 끌어서 바꾸기': ['AI order (hands over when tokens run out) · drag to reorder', 'AIの順序（トークンが切れたら次へ引き継ぎ）· ドラッグで変更', 'AI 顺序（额度用完后交给下一个）· 拖动调整', 'KI-Reihenfolge (Übergabe, wenn Tokens aufgebraucht sind) · zum Ändern ziehen'],
  '이 프로젝트에 시킬 일': ['What should this project do?', 'このプロジェクトに頼む作業', '要让这个项目做的事', 'Aufgabe für dieses Projekt'],
  '멈추기': ['Stop', '停止', '停止', 'Stoppen'],
  '연결 해제': ['Disconnect', '接続を解除', '断开连接', 'Trennen'],
  '취소': ['Cancel', 'キャンセル', '取消', 'Abbrechen'],
  '연결': ['Connect', '接続', '连接', 'Verbinden'],
  '접수됨': ['Received', '受付済み', '已收到', 'Eingegangen'],
  '관리자 확인': ['Seen by admin', '管理者が確認', '管理员已查看', 'Vom Administrator gesehen'],
  '반영 예정': ['Planned', '反映予定', '计划采纳', 'Geplant'],
  '반영 완료': ['Done', '反映済み', '已采纳', 'Umgesetzt'],
  '보류': ['On hold', '保留', '暂缓', 'Zurückgestellt'],
  '기능 개선 요청': ['Feature requests', '機能改善リクエスト', '功能改进建议', 'Verbesserungswünsche'],
  '원하는 기능이나 불편한 점을 적어 주세요. 관리 프로그램에 알림으로 전달됩니다. 채팅에서 "개선 요청: 내용"이라고 말해도 됩니다.': ['Describe a feature you want or something that bothers you. It is sent to the admin tool as a notification. You can also say "개선 요청: ..." in chat.', '欲しい機能や不便な点を書いてください。管理ツールに通知として届きます。チャットで「개선 요청: 内容」と言っても送れます。', '请写下想要的功能或不方便的地方，会以通知形式发送到管理工具。也可以在聊天中说“개선 요청: 内容”。', 'Beschreiben Sie eine gewünschte Funktion oder etwas, das stört. Es wird als Hinweis an das Verwaltungsprogramm gesendet. Im Chat geht auch „개선 요청: ...“.'],
  '예) 프로젝트 기록을 파일로 저장하는 버튼이 있으면 좋겠어요': ['e.g. A button to save the project log to a file would be nice', '例）プロジェクトの記録をファイルに保存するボタンが欲しいです', '例如：希望有一个把项目记录保存为文件的按钮', 'z. B. Ein Knopf zum Speichern des Projektprotokolls als Datei wäre schön'],
  '보내기': ['Send', '送信', '发送', 'Senden'],
  '내 요청 목록': ['My requests', '自分のリクエスト', '我的建议', 'Meine Wünsche'],
  '아직 보낸 요청이 없습니다': ['No requests sent yet', '送信したリクエストはまだありません', '还没有发送过建议', 'Noch keine Wünsche gesendet'],
  '보내는 중 (관리 서버 연결 시 자동 전송)': ['Sending (goes out automatically when the admin server is reachable)', '送信中（管理サーバー接続時に自動送信）', '发送中（连接到管理服务器后自动发送）', 'Wird gesendet (automatisch, sobald der Verwaltungsserver erreichbar ist)'],
  '답변: {0}': ['Reply: {0}', '回答: {0}', '回复：{0}', 'Antwort: {0}'],
};
