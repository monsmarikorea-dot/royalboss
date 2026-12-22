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
],
"업데이트 검색 중… 남은 약 {0}분": [
"Searching for updates… about {0} min left",
"更新を検索中… 残り約{0}分",
"正在搜索更新… 大约还需 {0} 分钟",
"Suche nach Updates… noch ca. {0} Min."
],
"더 나은 무료 업체·조건을 찾아 바로 설치합니다": [
"Finds better free providers and terms and installs them right away",
"より良い無料プロバイダー・条件を探してすぐに導入します",
"查找更好的免费服务商和条件并立即安装",
"Sucht bessere kostenlose Anbieter und Konditionen und richtet sie sofort ein"
],
"업데이트 검색": [
"Search updates",
"更新を検索",
"搜索更新",
"Updates suchen"
],
"신뢰성": [
"Reliability",
"信頼性",
"可靠性",
"Zuverlässigkeit"
],
"속도": [
"Speed",
"速度",
"速度",
"Tempo"
],
"지능": [
"Intelligence",
"知能",
"智能",
"Intelligenz"
],
"새 API 업체 {0}곳 (관리자 승인)": [
"{0} new API provider(s) (admin approved)",
"新しいAPIプロバイダー {0}件（管理者承認）",
"{0} 个新的 API 服务商（管理员已批准）",
"{0} neue API-Anbieter (vom Administrator freigegeben)"
],
"업체 찾기": [
"Find provider",
"プロバイダーを検索",
"查找服务商",
"Anbieter suchen"
],
"업체 직접 추가": [
"Add provider manually",
"プロバイダーを手動で追加",
"手动添加服务商",
"Anbieter manuell hinzufügen"
],
".env 가져오기": [
"Import .env",
".env を取り込む",
"导入 .env",
".env importieren"
],
"키 내보내기": [
"Export keys",
"キーを書き出す",
"导出密钥",
"Schlüssel exportieren"
],
"표시할 업체가 없습니다": [
"No providers to show",
"表示するプロバイダーがありません",
"没有可显示的服务商",
"Keine Anbieter vorhanden"
],
"업체 직접 추가 (OpenAI 호환)": [
"Add provider manually (OpenAI-compatible)",
"プロバイダーを手動で追加（OpenAI互換）",
"手动添加服务商（兼容 OpenAI）",
"Anbieter manuell hinzufügen (OpenAI-kompatibel)"
],
"이름 (예: 내 PC Ollama)": [
"Name (e.g. My PC Ollama)",
"名前（例: 自分のPCのOllama）",
"名称（例如：我的电脑 Ollama）",
"Name (z. B. Mein PC Ollama)"
],
"주소 (예: http://localhost:11434/v1)": [
"Address (e.g. http://localhost:11434/v1)",
"アドレス（例: http://localhost:11434/v1）",
"地址（例如：http://localhost:11434/v1）",
"Adresse (z. B. http://localhost:11434/v1)"
],
"API 키가 필요함": [
"Requires an API key",
"APIキーが必要",
"需要 API 密钥",
"API-Schlüssel erforderlich"
],
"추가": [
"Add",
"追加",
"添加",
"Hinzufügen"
],
"{0}을(를) 추가했습니다": [
"Added {0}",
"{0} を追加しました",
"已添加 {0}",
"{0} hinzugefügt"
],
".env 붙여넣기": [
"Paste .env",
".env を貼り付け",
"粘贴 .env",
".env einfügen"
],
"가져오기": [
"Import",
"取り込む",
"导入",
"Importieren"
],
"알아본 키가 없습니다": [
"No keys recognized",
"認識できるキーがありません",
"没有识别到密钥",
"Keine Schlüssel erkannt"
],
"{0}개 저장: {1}": [
"Saved {0}: {1}",
"{0}件保存: {1}",
"已保存 {0} 个：{1}",
"{0} gespeichert: {1}"
],
"저장된 키가 그대로 보입니다. 다른 사람이 보지 않는 곳에서만 복사하세요.": [
"Saved keys will be shown in plain text. Copy them only where nobody else can see.",
"保存されたキーがそのまま表示されます。他人に見られない場所でのみコピーしてください。",
"已保存的密钥会以明文显示。请只在无人旁观时复制。",
"Gespeicherte Schlüssel werden im Klartext angezeigt. Nur kopieren, wenn niemand zusieht."
],
".env 형식으로 클립보드에 복사했습니다": [
"Copied to the clipboard in .env format",
".env 形式でクリップボードにコピーしました",
"已按 .env 格式复制到剪贴板",
"Im .env-Format in die Zwischenablage kopiert"
],
"위에서부터 먼저 씁니다. 끌어서 순서를 바꾸세요. 사용량이 {0}%가 되면 다음 줄로 넘어갑니다.": [
"Used from the top down. Drag to reorder. At {0}% usage it moves on to the next line.",
"上から順に使います。ドラッグで順序を変更できます。使用量が{0}%になると次の行に移ります。",
"从上往下依次使用。拖动可调整顺序。用量达到 {0}% 时切换到下一行。",
"Wird von oben nach unten verwendet. Zum Ändern ziehen. Bei {0} % Nutzung geht es mit der nächsten Zeile weiter."
],
"지금 순서를 이름 붙여 저장": [
"Save this order under a name",
"現在の順序に名前を付けて保存",
"为当前顺序命名并保存",
"Diese Reihenfolge unter einem Namen speichern"
],
"순서 이름 (채팅·API에서 auto:이름 으로 사용)": [
"Order name (use as auto:name in chat and API)",
"順序の名前（チャット・APIで auto:名前 として使用）",
"顺序名称（在聊天和 API 中以 auto:名称 使用）",
"Name der Reihenfolge (in Chat und API als auto:Name)"
],
"저장": [
"Save",
"保存",
"保存",
"Speichern"
],
"모델 자동 선택 (최신·최고)": [
"Choose model automatically (newest, best)",
"モデルを自動選択（最新・最高）",
"自动选择模型（最新·最佳）",
"Modell automatisch wählen (neuestes, bestes)"
],
"모델 목록 새로 받기": [
"Refresh model list",
"モデル一覧を再取得",
"重新获取模型列表",
"Modellliste neu laden"
],
"하루 토큰": [
"Tokens per day",
"1日のトークン",
"每日令牌",
"Tokens pro Tag"
],
"월 토큰": [
"Tokens per month",
"月間トークン",
"每月令牌",
"Tokens pro Monat"
],
"{0} 사용": [
"{0} used",
"{0} 使用",
"已用 {0}",
"{0} verbraucht"
],
"24시간": [
"24 hours",
"24時間",
"24 小时",
"24 Stunden"
],
"7일": [
"7 days",
"7日",
"7 天",
"7 Tage"
],
"30일": [
"30 days",
"30日",
"30 天",
"30 Tage"
],
"90일": [
"90 days",
"90日",
"90 天",
"90 Tage"
],
"요청": [
"Requests",
"リクエスト",
"请求",
"Anfragen"
],
"성공률": [
"Success rate",
"成功率",
"成功率",
"Erfolgsquote"
],
"오늘 토큰": [
"Tokens today",
"今日のトークン",
"今日令牌",
"Tokens heute"
],
"업체별": [
"By provider",
"プロバイダー別",
"按服务商",
"Nach Anbieter"
],
"요청 {0} · 성공 {1} · 평균 {2}ms": [
"{0} requests · {1} ok · avg {2} ms",
"リクエスト {0} · 成功 {1} · 平均 {2}ms",
"请求 {0} · 成功 {1} · 平均 {2}ms",
"{0} Anfragen · {1} ok · Ø {2} ms"
],
"오류": [
"Error",
"エラー",
"错误",
"Fehler"
],
"최근 요청": [
"Recent requests",
"最近のリクエスト",
"最近的请求",
"Letzte Anfragen"
],
"유료·우선": [
"Paid · priority",
"有料・優先",
"付费·优先",
"Bezahlt · bevorzugt"
],
"무료(키)": [
"Free (key)",
"無料（キー）",
"免费（需密钥）",
"Kostenlos (Schlüssel)"
],
"키 없음": [
"No key",
"キー不要",
"无需密钥",
"Ohne Schlüssel"
],
"정상": [
"OK",
"正常",
"正常",
"OK"
],
"응답 없음": [
"No response",
"応答なし",
"无响应",
"Keine Antwort"
],
"{0} {1} 점검": [
"{0} · checked {1}",
"{0} · {1} 点検",
"{0} · {1} 检查",
"{0} · geprüft {1}"
],
"키 발급 사이트 (누를 때 주소 확인, 깨졌으면 새 주소 찾기)": [
"Key sign-up site (checked when you tap; finds a new address if broken)",
"キー発行サイト（押した時にアドレスを確認し、壊れていれば新しいアドレスを探します）",
"密钥申请网站（点击时检查地址，失效则查找新地址）",
"Seite zur Schlüsselvergabe (beim Antippen geprüft; bei defektem Link wird eine neue Adresse gesucht)"
],
"저장됨 · 바꾸려면 새 키 붙여넣기": [
"Saved · paste a new key to replace",
"保存済み · 変更するには新しいキーを貼り付け",
"已保存 · 粘贴新密钥即可更换",
"Gespeichert · zum Ersetzen neuen Schlüssel einfügen"
],
"API 키 붙여넣기": [
"Paste API key",
"APIキーを貼り付け",
"粘贴 API 密钥",
"API-Schlüssel einfügen"
],
"저장·확인": [
"Save & verify",
"保存・確認",
"保存并验证",
"Speichern & prüfen"
],
"키 지우기": [
"Delete key",
"キーを削除",
"删除密钥",
"Schlüssel löschen"
],
"키 없이 자동 연결된 업체입니다.": [
"This provider is connected automatically without a key.",
"キーなしで自動接続されたプロバイダーです。",
"该服务商无需密钥即可自动连接。",
"Dieser Anbieter ist ohne Schlüssel automatisch verbunden."
],
"이 업체 삭제": [
"Delete this provider",
"このプロバイダーを削除",
"删除此服务商",
"Diesen Anbieter löschen"
],
"주소: {0}\n개인정보: {1}": [
"Address: {0}\nPersonal data: {1}",
"アドレス: {0}\n個人情報: {1}",
"地址：{0}\n个人信息：{1}",
"Adresse: {0}\nPersönliche Daten: {1}"
],
"관리자 허용": [
"allowed by admin",
"管理者が許可",
"管理员已允许",
"vom Administrator erlaubt"
],
"보내지 않음 (자동 가림)": [
"not sent (masked automatically)",
"送信しない（自動でマスク）",
"不发送（自动遮蔽）",
"werden nicht gesendet (automatisch maskiert)"
],
"자동 전환": [
"Automatic switching",
"自動切替",
"自动切换",
"Automatischer Wechsel"
],
"전환 방식": [
"Switching mode",
"切替方式",
"切换方式",
"Wechselmodus"
],
"자동 (멈추면 알아서 넘김)": [
"Auto (hands over when it stalls)",
"自動（止まったら自動で引き継ぎ）",
"自动（中断时自动交接）",
"Auto (übergibt bei Stillstand)"
],
"수동 (고른 AI 우선)": [
"Manual (chosen AI first)",
"手動（選んだAIを優先）",
"手动（优先所选 AI）",
"Manuell (gewählte KI zuerst)"
],
"메인 채팅에서 쓸 AI": [
"AI for the main chat",
"メインチャットで使うAI",
"主聊天使用的 AI",
"KI für den Haupt-Chat"
],
"자동 선택": [
"Choose automatically",
"自動選択",
"自动选择",
"Automatisch wählen"
],
"고른 AI가 멈추거나 토큰이 부족하면, 작업이 끊기지 않게 다음으로 잘하는 AI가 이어받습니다. 넘기는 순서는 키·모델 → 순서 탭에서 끌어 바꿉니다.": [
"If the chosen AI stalls or runs low on tokens, the next best AI takes over so work never stops. Change the hand-over order by dragging in Keys & Models → Order.",
"選んだAIが止まったりトークンが不足したりすると、作業が途切れないよう次に優れたAIが引き継ぎます。引き継ぎ順はキー・モデル → 順序タブでドラッグして変更します。",
"所选 AI 中断或额度不足时，会由下一个最合适的 AI 接手，任务不会中断。交接顺序可在 密钥·模型 → 顺序 标签中拖动调整。",
"Wenn die gewählte KI stockt oder die Tokens knapp werden, übernimmt die nächstbeste KI, damit die Arbeit nicht abbricht. Die Reihenfolge lässt sich unter Schlüssel & Modelle → Reihenfolge per Ziehen ändern."
],
"{0}%에서 다음 AI로": [
"next AI at {0}%",
"{0}%で次のAIへ",
"{0}% 时切换到下一个 AI",
"nächste KI bei {0} %"
],
"막힌 업체 쉬는 시간": [
"Rest time for a blocked provider",
"制限されたプロバイダーの休止時間",
"受限服务商的冷却时间",
"Pause für blockierte Anbieter"
],
"{0}분": [
"{0} min",
"{0}分",
"{0} 分钟",
"{0} Min."
],
"한도가 풀리면 원래 우선 AI로 돌아가기": [
"Return to the preferred AI when its limit resets",
"制限が解除されたら元の優先AIに戻る",
"限额恢复后回到原来的优先 AI",
"Zur bevorzugten KI zurückkehren, sobald das Limit zurückgesetzt ist"
],
"업체 순서·모델·하루 토큰 예산은 키·모델 → 순서·모델 탭에서 바꿉니다.": [
"Provider order, models and daily token budgets are changed in Keys & Models → Order & models.",
"プロバイダーの順序・モデル・1日のトークン予算は、キー・モデル → 順序・モデルタブで変更します。",
"服务商顺序、模型和每日令牌预算在 密钥·模型 → 顺序·模型 标签中更改。",
"Anbieterreihenfolge, Modelle und Tagesbudgets werden unter Schlüssel & Modelle → Reihenfolge & Modelle geändert."
],
"AI 고급 (최신 기능)": [
"Advanced AI (latest features)",
"AI詳細（最新機能）",
"AI 高级（最新功能）",
"KI erweitert (neueste Funktionen)"
],
"추론(생각) 강도": [
"Reasoning effort",
"推論（思考）の強さ",
"推理（思考）强度",
"Denkaufwand"
],
"기본": [
"Default",
"標準",
"默认",
"Standard"
],
"낮음": [
"Low",
"低",
"低",
"Niedrig"
],
"보통": [
"Medium",
"中",
"中",
"Mittel"
],
"높음": [
"High",
"高",
"高",
"Hoch"
],
"최대": [
"Max",
"最大",
"最高",
"Maximal"
],
"높일수록 어려운 문제를 더 깊이 생각합니다(추론형 모델). Claude·ChatGPT에 자동 적용.": [
"Higher settings think harder about difficult problems (reasoning models). Applied automatically to Claude and ChatGPT.",
"高くするほど難しい問題を深く考えます（推論型モデル）。Claude・ChatGPTに自動適用。",
"设得越高，对难题思考得越深入（推理型模型）。自动应用于 Claude 和 ChatGPT。",
"Je höher, desto gründlicher wird über schwierige Aufgaben nachgedacht (Reasoning-Modelle). Gilt automatisch für Claude und ChatGPT."
],
"구조화 출력 (JSON) 모드": [
"Structured output (JSON) mode",
"構造化出力（JSON）モード",
"结构化输出（JSON）模式",
"Strukturierte Ausgabe (JSON)"
],
"답을 항상 올바른 JSON으로 받습니다. 다른 프로그램과 연동할 때 편합니다.": [
"Answers always come back as valid JSON. Handy when connecting other programs.",
"回答を常に正しいJSONで受け取ります。他のプログラムと連携する時に便利です。",
"回答始终为有效的 JSON，便于与其他程序对接。",
"Antworten kommen immer als gültiges JSON. Praktisch für die Anbindung anderer Programme."
],
"성능 (CPU·메모리)": [
"Performance (CPU & memory)",
"パフォーマンス（CPU・メモリ）",
"性能（CPU·内存）",
"Leistung (CPU & Speicher)"
],
"{0}개": [
"{0}",
"{0}件",
"{0} 个",
"{0}"
],
"코딩 AI를 낮은 우선순위로 실행해 PC가 느려지지 않게": [
"Runs coding AIs at low priority so the PC stays responsive",
"コーディングAIを低優先度で実行し、PCが遅くならないようにします",
"以低优先级运行编程 AI，避免电脑变慢",
"Führt Coding-KIs mit niedriger Priorität aus, damit der PC flüssig bleibt"
],
"적용했습니다 (새로 시작하는 작업부터)": [
"Applied (from the next job started)",
"適用しました（新しく始める作業から）",
"已应用（从新开始的任务起生效）",
"Übernommen (ab der nächsten gestarteten Aufgabe)"
],
"지금 적용": [
"Apply now",
"今すぐ適用",
"立即应用",
"Jetzt anwenden"
],
"코딩 AI 프로세스에만 상한을 겁니다. 윈도우 보안·시스템 설정은 바꾸지 않습니다.": [
"Limits apply only to coding AI processes. Windows security and system settings are not changed.",
"上限はコーディングAIのプロセスにのみ適用します。Windowsのセキュリティ・システム設定は変更しません。",
"上限仅作用于编程 AI 进程，不会更改 Windows 安全和系统设置。",
"Die Grenzen gelten nur für Coding-KI-Prozesse. Windows-Sicherheit und Systemeinstellungen bleiben unverändert."
],
"비정상 종료 시 자동 다시 시작": [
"Restart automatically after a crash",
"異常終了時に自動で再起動",
"异常退出时自动重启",
"Nach einem Absturz automatisch neu starten"
],
"시작할 때 자가 점검 (설정 복구·디스크·포트)": [
"Self-check at startup (settings repair, disk, port)",
"起動時にセルフチェック（設定の復旧・ディスク・ポート）",
"启动时自检（设置修复·磁盘·端口）",
"Selbsttest beim Start (Einstellungen reparieren, Datenträger, Port)"
],
"개인정보 차단": [
"Block personal data",
"個人情報をブロック",
"屏蔽个人信息",
"Persönliche Daten blockieren"
],
"켬: 로컬·관리자 승인 업체 외에는 전부 가립니다. 메이저3(Claude·ChatGPT·Gemini)로 원문을 보낼 때도 매번 동의를 받습니다.": [
"On: everything is masked except for local AI and admin-approved providers. Sending originals to the big three (Claude, ChatGPT, Gemini) also asks for consent every time.",
"オン: ローカル・管理者承認のプロバイダー以外はすべてマスクします。主要3社（Claude・ChatGPT・Gemini）へ原文を送る時も毎回同意を求めます。",
"开：除本地和管理员批准的服务商外全部遮蔽。向三大厂商（Claude·ChatGPT·Gemini）发送原文时也每次征求同意。",
"Ein: Außer bei lokaler KI und vom Administrator freigegebenen Anbietern wird alles maskiert. Auch beim Senden von Originalen an die großen drei (Claude, ChatGPT, Gemini) wird jedes Mal um Zustimmung gebeten."
],
"끔: 개인정보는 메이저3(Claude·ChatGPT·Gemini)로만 원문이 가고, 그 밖의 외부 업체에는 여전히 가립니다.": [
"Off: personal data goes in original form only to the big three (Claude, ChatGPT, Gemini); it stays masked for all other external providers.",
"オフ: 個人情報の原文は主要3社（Claude・ChatGPT・Gemini）にのみ送られ、その他の外部プロバイダーには引き続きマスクします。",
"关：个人信息原文只发送给三大厂商（Claude·ChatGPT·Gemini），对其他外部服务商仍然遮蔽。",
"Aus: Persönliche Daten gehen im Original nur an die großen drei (Claude, ChatGPT, Gemini); für alle anderen externen Anbieter bleiben sie maskiert."
],
"프로젝트 코드·개발 방식 보호": [
"Protect project code and development methods",
"プロジェクトのコード・開発手法を保護",
"保护项目代码和开发方式",
"Projektcode und Entwicklungsmethoden schützen"
],
"켬: 코드가 들어있는 대화는 로컬 AI·관리자 승인 업체로만 가고, 외부 AI(메이저3 포함)로는 보내지 않습니다.": [
"On: conversations containing code go only to local AI and admin-approved providers, never to external AIs (including the big three).",
"オン: コードを含む会話はローカルAI・管理者承認のプロバイダーにのみ送り、外部AI（主要3社を含む）には送りません。",
"开：包含代码的对话只发送给本地 AI 和管理员批准的服务商，不会发送给外部 AI（包括三大厂商）。",
"Ein: Unterhaltungen mit Code gehen nur an lokale KI und vom Administrator freigegebene Anbieter, nie an externe KIs (auch nicht an die großen drei)."
],
"끔: 코드도 다른 대화와 똑같이 처리됩니다.": [
"Off: code is handled like any other conversation.",
"オフ: コードも他の会話と同じように扱います。",
"关：代码与其他对话同样处理。",
"Aus: Code wird wie jede andere Unterhaltung behandelt."
],
"가리는 항목: 주민·외국인등록번호, 카드·계좌번호, 전화번호, 이메일, 여권번호, API 키, IP 주소.\n원문을 받을 수 있는 곳: 내 PC의 로컬 AI, Claude Code · Gemini CLI · Codex CLI, 관리 서버가 승인한 업체.\nAPI 업체 승인은 관리 서버에서 관리자가 합니다. 앱에서는 풀 수 없습니다.": [
"Masked items: national/resident ID numbers, card and account numbers, phone numbers, email addresses, passport numbers, API keys, IP addresses.\nWho may receive originals: local AI on this PC, Claude Code · Gemini CLI · Codex CLI, and providers approved by the admin server.\nAPI providers are approved by the admin on the admin server. This cannot be unlocked in the app.",
"マスクする項目: 住民・外国人登録番号、カード・口座番号、電話番号、メール、パスポート番号、APIキー、IPアドレス。\n原文を受け取れる先: このPCのローカルAI、Claude Code · Gemini CLI · Codex CLI、管理サーバーが承認したプロバイダー。\nAPIプロバイダーの承認は管理サーバーで管理者が行います。アプリでは解除できません。",
"遮蔽项目：身份证/外国人登记号、银行卡和账号、电话号码、电子邮箱、护照号、API 密钥、IP 地址。\n可以接收原文的对象：本机的本地 AI、Claude Code · Gemini CLI · Codex CLI，以及管理服务器批准的服务商。\nAPI 服务商由管理员在管理服务器上批准，无法在应用内解除。",
"Maskiert werden: Ausweis- und Registriernummern, Karten- und Kontonummern, Telefonnummern, E-Mail-Adressen, Passnummern, API-Schlüssel, IP-Adressen.\nOriginale dürfen erhalten: lokale KI auf diesem PC, Claude Code · Gemini CLI · Codex CLI sowie vom Verwaltungsserver freigegebene Anbieter.\nAPI-Anbieter gibt der Administrator auf dem Verwaltungsserver frei. In der App lässt sich das nicht aufheben."
],
"관리자가 허용한 API: {0}": [
"APIs allowed by the admin: {0}",
"管理者が許可したAPI: {0}",
"管理员允许的 API：{0}",
"Vom Administrator erlaubte APIs: {0}"
],
"없음": [
"none",
"なし",
"无",
"keine"
],
"글로벌 · 해외": [
"Global · international",
"グローバル · 海外",
"全球 · 海外",
"Global · international"
],
"데이터 지역 (레지던시)": [
"Data region (residency)",
"データ地域（レジデンシー）",
"数据区域（驻留）",
"Datenregion (Residency)"
],
"제한 없음": [
"No restriction",
"制限なし",
"不限",
"Keine Einschränkung"
],
"한국": [
"Korea",
"韓国",
"韩国",
"Korea"
],
"유럽": [
"Europe",
"ヨーロッパ",
"欧洲",
"Europa"
],
"미국": [
"USA",
"アメリカ",
"美国",
"USA"
],
"일본": [
"Japan",
"日本",
"日本",
"Japan"
],
"중국": [
"China",
"中国",
"中国",
"China"
],
"한 지역을 고르면 그 지역(과 글로벌) 업체로만 데이터를 보냅니다. 그 밖의 해외 업체는 건너뜁니다. 개인정보 차단 규칙은 이와 별개로 항상 적용됩니다.": [
"Choosing a region sends data only to providers in that region (and global ones); other foreign providers are skipped. Personal-data blocking always applies independently.",
"地域を選ぶと、その地域（とグローバル）のプロバイダーにのみデータを送ります。その他の海外プロバイダーはスキップします。個人情報ブロックの規則はこれとは別に常に適用されます。",
"选择区域后，数据只发送给该区域（及全球）的服务商，其他海外服务商会被跳过。个人信息屏蔽规则始终独立生效。",
"Bei Auswahl einer Region gehen Daten nur an Anbieter dieser Region (und globale); andere ausländische Anbieter werden übersprungen. Die Sperre für persönliche Daten gilt unabhängig davon immer."
],
"시간대 (예산 초기화 기준): UTC{0}": [
"Time zone (budget reset basis): UTC{0}",
"タイムゾーン（予算リセットの基準）: UTC{0}",
"时区（预算重置基准）：UTC{0}",
"Zeitzone (Basis für Budget-Reset): UTC{0}"
],
"하루·한 달 예산이 이 시간대의 자정에 초기화됩니다. 채팅에서 \"시간대 서울\" 또는 \"시간대 +9\"로 바꿀 수 있어요.": [
"Daily and monthly budgets reset at midnight in this time zone. Change it in chat with \"시간대 서울\" or \"시간대 +9\".",
"1日・1か月の予算はこのタイムゾーンの午前0時にリセットされます。チャットで「시간대 서울」または「시간대 +9」と言えば変更できます。",
"每日和每月预算在该时区的午夜重置。可在聊天中用“시간대 서울”或“시간대 +9”更改。",
"Tages- und Monatsbudgets werden um Mitternacht dieser Zeitzone zurückgesetzt. Im Chat mit „시간대 서울“ oder „시간대 +9“ änderbar."
],
"업데이트": [
"Updates",
"アップデート",
"更新",
"Updates"
],
"현재 버전 {0}": [
"Current version {0}",
"現在のバージョン {0}",
"当前版本 {0}",
"Aktuelle Version {0}"
],
" · 새 버전 {0}": [
" · new version {0}",
" · 新バージョン {0}",
" · 新版本 {0}",
" · neue Version {0}"
],
"업데이트 위치 (version.json)": [
"Update location (version.json)",
"更新の場所（version.json）",
"更新位置（version.json）",
"Update-Quelle (version.json)"
],
"새 버전 {0}이 있습니다": [
"Version {0} is available",
"新しいバージョン {0} があります",
"有新版本 {0}",
"Version {0} ist verfügbar"
],
"최신 버전입니다": [
"You are up to date",
"最新バージョンです",
"已是最新版本",
"Die App ist aktuell"
],
"프로젝트 실행: {0} · 앱 업데이트: {1}": [
"Project runs: {0} · app updates: {1}",
"プロジェクト実行: {0} · アプリ更新: {1}",
"项目运行：{0} · 应用更新：{1}",
"Projektausführung: {0} · App-Updates: {1}"
],
"자동 허용": [
"allowed automatically",
"自動許可",
"自动允许",
"automatisch erlaubt"
],
"매번 관리자 승인": [
"admin approval each time",
"毎回管理者の承認",
"每次需管理员批准",
"jedes Mal Freigabe durch den Administrator"
],
"관리자가 시작": [
"started by the admin",
"管理者が開始",
"由管理员启动",
"vom Administrator gestartet"
],
"관리 서버 주소 (예: https://xxxx.trycloudflare.com)": [
"Admin server address (e.g. https://xxxx.trycloudflare.com)",
"管理サーバーのアドレス（例: https://xxxx.trycloudflare.com）",
"管理服务器地址（例如：https://xxxx.trycloudflare.com）",
"Adresse des Verwaltungsservers (z. B. https://xxxx.trycloudflare.com)"
],
"비밀번호": [
"Password",
"パスワード",
"密码",
"Passwort"
],
"로그인 실패: {0}": [
"Sign-in failed: {0}",
"ログイン失敗: {0}",
"登录失败：{0}",
"Anmeldung fehlgeschlagen: {0}"
],
"관리 서버를 찾았습니다: {0}": [
"Found the admin server: {0}",
"管理サーバーが見つかりました: {0}",
"已找到管理服务器：{0}",
"Verwaltungsserver gefunden: {0}"
],
"찾지 못했습니다 (관리 프로그램이 켜져 있는지 확인)": [
"Not found (check that the admin program is running)",
"見つかりませんでした（管理プログラムが起動しているか確認）",
"未找到（请确认管理程序已启动）",
"Nicht gefunden (prüfen, ob das Verwaltungsprogramm läuft)"
],
"관리 서버 다시 찾기": [
"Find the admin server again",
"管理サーバーを再検索",
"重新查找管理服务器",
"Verwaltungsserver erneut suchen"
],
"로그아웃했습니다": [
"Signed out",
"ログアウトしました",
"已退出登录",
"Abgemeldet"
],
"IP가 바뀌어도 같은 와이파이 자동 탐색 → 최근 주소 → 공개 주소 순서로 관리 서버를 다시 찾습니다.": [
"Even if the IP changes, the admin server is found again in this order: same Wi-Fi auto-discovery → last address → public address.",
"IPが変わっても、同じWi-Fiの自動探索 → 最近のアドレス → 公開アドレスの順で管理サーバーを再検索します。",
"即使 IP 变化，也会按 同一 Wi-Fi 自动搜索 → 最近地址 → 公开地址 的顺序重新找到管理服务器。",
"Auch bei geänderter IP wird der Verwaltungsserver wiedergefunden: automatische Suche im selben WLAN → letzte Adresse → öffentliche Adresse."
],
"켜면 윈도우가 방화벽 허용을 한 번 물어봅니다 (개인 네트워크만 허용하세요)": [
"When turned on, Windows asks once to allow it through the firewall (allow private networks only)",
"オンにするとWindowsがファイアウォールの許可を一度尋ねます（プライベートネットワークのみ許可してください）",
"开启后 Windows 会询问一次防火墙许可（请只允许专用网络）",
"Beim Einschalten fragt Windows einmal nach der Firewall-Freigabe (nur private Netzwerke zulassen)"
],
"휴대폰 {0}": [
"Phone {0}",
"スマホ {0}",
"手机 {0}",
"Handy {0}"
],
"휴대폰 앱 → 설정 → 허브 연결에서 코드를 붙여넣거나 이 QR의 내용을 넣으세요.": [
"In the phone app go to Settings → Hub connection and paste the code or enter the contents of this QR.",
"スマホアプリ → 設定 → ハブ接続でコードを貼り付けるか、このQRの内容を入力してください。",
"在手机应用 → 设置 → 连接主机 中粘贴配对码，或输入此二维码的内容。",
"In der Handy-App unter Einstellungen → Hub-Verbindung den Code einfügen oder den Inhalt dieses QR-Codes eingeben."
],
"다른 프로그램에서 쓰기 (OpenAI·Anthropic 호환)": [
"Use from other programs (OpenAI / Anthropic compatible)",
"他のプログラムから使う（OpenAI・Anthropic互換）",
"在其他程序中使用（兼容 OpenAI·Anthropic）",
"In anderen Programmen nutzen (OpenAI-/Anthropic-kompatibel)"
],
"통합 키": [
"Unified key",
"統合キー",
"统一密钥",
"Gesamtschlüssel"
],
"MCP 주소": [
"MCP address",
"MCPアドレス",
"MCP 地址",
"MCP-Adresse"
],
"허브(PC)와 연결되지 않았습니다": [
"Not connected to the hub (PC)",
"ハブ（PC）に接続されていません",
"尚未连接到主机（电脑）",
"Nicht mit dem Hub (PC) verbunden"
],
"허브: {0}": [
"Hub: {0}",
"ハブ: {0}",
"主机：{0}",
"Hub: {0}"
],
"PC의 IP가 바뀌어도 같은 와이파이에서 자동으로 다시 찾습니다.": [
"If the PC's IP changes, it is found again automatically on the same Wi-Fi.",
"PCのIPが変わっても、同じWi-Fi内で自動的に再検索します。",
"即使电脑 IP 变化，也会在同一 Wi-Fi 中自动重新找到。",
"Ändert sich die IP des PCs, wird er im selben WLAN automatisch wiedergefunden."
],
"단색": [
"Solid",
"単色",
"纯色",
"Einfarbig"
],
"은은한 격자": [
"Subtle grid",
"淡いグリッド",
"淡网格",
"Dezentes Raster"
],
"점 무늬": [
"Dots",
"ドット",
"圆点",
"Punkte"
],
"가장자리 강조": [
"Edge glow",
"縁を強調",
"边缘强调",
"Randbetonung"
],
"관리 서버 미연결": [
"Admin server not connected",
"管理サーバー未接続",
"未连接管理服务器",
"Verwaltungsserver nicht verbunden"
],
"관리 서버 다시 찾는 중…": [
"Looking for the admin server again…",
"管理サーバーを再検索中…",
"正在重新查找管理服务器…",
"Verwaltungsserver wird erneut gesucht…"
],
"{0} 계정 연결됨": [
"Account {0} connected",
"{0} アカウント接続済み",
"账号 {0} 已连接",
"Konto {0} verbunden"
],
"관리 서버 인증 실패": [
"Admin server sign-in failed",
"管理サーバーの認証に失敗",
"管理服务器认证失败",
"Anmeldung am Verwaltungsserver fehlgeschlagen"
],
"관리 서버에 연결할 수 없음": [
"Cannot reach the admin server",
"管理サーバーに接続できません",
"无法连接管理服务器",
"Verwaltungsserver nicht erreichbar"
],
"관리 서버 인증 실패 (다시 로그인 필요)": [
"Admin server sign-in failed (please sign in again)",
"管理サーバーの認証に失敗（再ログインが必要）",
"管理服务器认证失败（需要重新登录）",
"Anmeldung am Verwaltungsserver fehlgeschlagen (bitte erneut anmelden)"
],
"관리 서버에 연결할 수 없음 (자동으로 계속 찾는 중)": [
"Cannot reach the admin server (still searching automatically)",
"管理サーバーに接続できません（自動で検索を継続中）",
"无法连接管理服务器（正在自动继续查找）",
"Verwaltungsserver nicht erreichbar (automatische Suche läuft weiter)"
],
"더 나은 무료 업체·조건을 찾는 중… (최대 {0}분)": [
"Looking for better free providers and terms… (up to {0} min)",
"より良い無料プロバイダー・条件を検索中…（最大{0}分）",
"正在查找更好的免费服务商和条件…（最多 {0} 分钟）",
"Suche nach besseren kostenlosen Anbietern und Konditionen… (bis zu {0} Min.)"
],
"새 업체 {0}곳을 찾아 설치했습니다: {1}": [
"Found and installed {0} new provider(s): {1}",
"新しいプロバイダー {0}件を見つけて導入しました: {1}",
"已找到并安装 {0} 个新服务商：{1}",
"{0} neue Anbieter gefunden und eingerichtet: {1}"
],
"지금은 더 나은 새 업체가 없었습니다. 목록은 최신 상태예요.": [
"No better new providers right now. The list is up to date.",
"今はより良い新しいプロバイダーはありませんでした。一覧は最新です。",
"目前没有更好的新服务商。列表已是最新。",
"Derzeit keine besseren neuen Anbieter. Die Liste ist aktuell."
],
"검색을 취소했습니다.": [
"Search cancelled.",
"検索をキャンセルしました。",
"已取消搜索。",
"Suche abgebrochen."
],
"Pollinations 이미지": [
"Pollinations Images",
"Pollinations 画像",
"Pollinations 图像",
"Pollinations Bilder"
],
"AI Horde 이미지": [
"AI Horde Images",
"AI Horde 画像",
"AI Horde 图像",
"AI Horde Bilder"
],
"HuggingFace 이미지(FLUX·SD)": [
"HuggingFace Images (FLUX·SD)",
"HuggingFace 画像（FLUX·SD）",
"HuggingFace 图像（FLUX·SD）",
"HuggingFace Bilder (FLUX·SD)"
],
"HuggingFace 작곡·음악(MusicGen)": [
"HuggingFace Music (MusicGen)",
"HuggingFace 作曲・音楽（MusicGen）",
"HuggingFace 作曲·音乐（MusicGen）",
"HuggingFace Musik (MusicGen)"
],
"HuggingFace 동영상(SVD)": [
"HuggingFace Video (SVD)",
"HuggingFace 動画（SVD）",
"HuggingFace 视频（SVD）",
"HuggingFace Video (SVD)"
],
"HuggingFace 3D 모델링(TripoSR)": [
"HuggingFace 3D modeling (TripoSR)",
"HuggingFace 3Dモデリング（TripoSR）",
"HuggingFace 3D 建模（TripoSR）",
"HuggingFace 3D-Modellierung (TripoSR)"
],
"HuggingFace 애니메이션(AnimateDiff)": [
"HuggingFace Animation (AnimateDiff)",
"HuggingFace アニメーション（AnimateDiff）",
"HuggingFace 动画（AnimateDiff）",
"HuggingFace Animation (AnimateDiff)"
],
"무료 토큰(카드 불요)": [
"Free token (no card needed)",
"無料トークン（カード不要）",
"免费令牌（无需银行卡）",
"Kostenloses Token (keine Karte nötig)"
],
"가입만, 카드 불요": [
"Sign-up only, no card needed",
"登録のみ、カード不要",
"只需注册，无需银行卡",
"Nur Registrierung, keine Karte nötig"
],
"키 없이 바로 이미지 생성": [
"Generates images right away without a key",
"キーなしですぐに画像生成",
"无需密钥即可生成图像",
"Erzeugt sofort Bilder, ohne Schlüssel"
],
"초고속 추론, 카드 불요": [
"Ultra-fast inference, no card needed",
"超高速推論、カード不要",
"超高速推理，无需银行卡",
"Sehr schnelle Inferenz, keine Karte nötig"
],
"정책이 자주 바뀜": [
"Terms change often",
"ポリシーが頻繁に変わります",
"政策经常变动",
"Bedingungen ändern sich häufig"
],
"전화 인증, 카드 불요": [
"Phone verification, no card needed",
"電話認証、カード不要",
"电话验证，无需银行卡",
"Telefonverifizierung, keine Karte nötig"
],
"자원봉사 서버, 느릴 수 있음": [
"Volunteer servers, may be slow",
"ボランティアサーバー、遅い場合があります",
"志愿者服务器，可能较慢",
"Freiwilligen-Server, kann langsam sein"
],
"익명 공용 키, 자원봉사 서버(느릴 수 있음)": [
"Anonymous shared key, volunteer servers (may be slow)",
"匿名の共用キー、ボランティアサーバー（遅い場合があります）",
"匿名公用密钥，志愿者服务器（可能较慢）",
"Anonymer Gemeinschaftsschlüssel, Freiwilligen-Server (kann langsam sein)"
],
"여러 백엔드 라우팅, 카드 불요": [
"Routes across several backends, no card needed",
"複数バックエンドへルーティング、カード不要",
"多后端路由，无需银行卡",
"Routing über mehrere Backends, keine Karte nötig"
],
"사용자 추가": [
"Added by user",
"ユーザーが追加",
"用户添加",
"Vom Benutzer hinzugefügt"
],
"무료 가입, 카드 불요": [
"Free sign-up, no card needed",
"無料登録、カード不要",
"免费注册，无需银行卡",
"Kostenlose Registrierung, keine Karte nötig"
],
"모델마다 IP당 분당 2회": [
"2 requests per minute per IP for each model",
"モデルごとにIPあたり毎分2回",
"每个模型每个 IP 每分钟 2 次",
"Pro Modell 2 Anfragen pro Minute je IP"
],
"IP당 시간당 200회, :free 모델": [
"200 requests per hour per IP, :free models",
"IPあたり毎時200回、:free モデル",
"每个 IP 每小时 200 次，:free 模型",
"200 Anfragen pro Stunde je IP, :free-Modelle"
],
"GitHub 계정 토큰, 카드 불요": [
"GitHub account token, no card needed",
"GitHubアカウントのトークン、カード不要",
"GitHub 账号令牌，无需银行卡",
"GitHub-Konto-Token, keine Karte nötig"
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
  '업데이트 검색 중… 남은 약 {0}분': ['Searching for updates… about {0} min left', '更新を検索中… 残り約{0}分', '正在搜索更新… 大约还需 {0} 分钟', 'Suche nach Updates… noch ca. {0} Min.'],
  '더 나은 무료 업체·조건을 찾아 바로 설치합니다': ['Finds better free providers and terms and installs them right away', 'より良い無料プロバイダー・条件を探してすぐに導入します', '查找更好的免费服务商和条件并立即安装', 'Sucht bessere kostenlose Anbieter und Konditionen und richtet sie sofort ein'],
  '업데이트 검색': ['Search updates', '更新を検索', '搜索更新', 'Updates suchen'],
  '신뢰성': ['Reliability', '信頼性', '可靠性', 'Zuverlässigkeit'],
  '속도': ['Speed', '速度', '速度', 'Tempo'],
  '지능': ['Intelligence', '知能', '智能', 'Intelligenz'],
  '새 API 업체 {0}곳 (관리자 승인)': ['{0} new API provider(s) (admin approved)', '新しいAPIプロバイダー {0}件（管理者承認）', '{0} 个新的 API 服务商（管理员已批准）', '{0} neue API-Anbieter (vom Administrator freigegeben)'],
  '업체 찾기': ['Find provider', 'プロバイダーを検索', '查找服务商', 'Anbieter suchen'],
  '업체 직접 추가': ['Add provider manually', 'プロバイダーを手動で追加', '手动添加服务商', 'Anbieter manuell hinzufügen'],
  '.env 가져오기': ['Import .env', '.env を取り込む', '导入 .env', '.env importieren'],
  '키 내보내기': ['Export keys', 'キーを書き出す', '导出密钥', 'Schlüssel exportieren'],
  '표시할 업체가 없습니다': ['No providers to show', '表示するプロバイダーがありません', '没有可显示的服务商', 'Keine Anbieter vorhanden'],
  '업체 직접 추가 (OpenAI 호환)': ['Add provider manually (OpenAI-compatible)', 'プロバイダーを手動で追加（OpenAI互換）', '手动添加服务商（兼容 OpenAI）', 'Anbieter manuell hinzufügen (OpenAI-kompatibel)'],
  '이름 (예: 내 PC Ollama)': ['Name (e.g. My PC Ollama)', '名前（例: 自分のPCのOllama）', '名称（例如：我的电脑 Ollama）', 'Name (z. B. Mein PC Ollama)'],
  '주소 (예: http://localhost:11434/v1)': ['Address (e.g. http://localhost:11434/v1)', 'アドレス（例: http://localhost:11434/v1）', '地址（例如：http://localhost:11434/v1）', 'Adresse (z. B. http://localhost:11434/v1)'],
  'API 키가 필요함': ['Requires an API key', 'APIキーが必要', '需要 API 密钥', 'API-Schlüssel erforderlich'],
  '추가': ['Add', '追加', '添加', 'Hinzufügen'],
  '{0}을(를) 추가했습니다': ['Added {0}', '{0} を追加しました', '已添加 {0}', '{0} hinzugefügt'],
  '.env 붙여넣기': ['Paste .env', '.env を貼り付け', '粘贴 .env', '.env einfügen'],
  '가져오기': ['Import', '取り込む', '导入', 'Importieren'],
  '알아본 키가 없습니다': ['No keys recognized', '認識できるキーがありません', '没有识别到密钥', 'Keine Schlüssel erkannt'],
  '{0}개 저장: {1}': ['Saved {0}: {1}', '{0}件保存: {1}', '已保存 {0} 个：{1}', '{0} gespeichert: {1}'],
  '저장된 키가 그대로 보입니다. 다른 사람이 보지 않는 곳에서만 복사하세요.': ['Saved keys will be shown in plain text. Copy them only where nobody else can see.', '保存されたキーがそのまま表示されます。他人に見られない場所でのみコピーしてください。', '已保存的密钥会以明文显示。请只在无人旁观时复制。', 'Gespeicherte Schlüssel werden im Klartext angezeigt. Nur kopieren, wenn niemand zusieht.'],
  '.env 형식으로 클립보드에 복사했습니다': ['Copied to the clipboard in .env format', '.env 形式でクリップボードにコピーしました', '已按 .env 格式复制到剪贴板', 'Im .env-Format in die Zwischenablage kopiert'],
  '위에서부터 먼저 씁니다. 끌어서 순서를 바꾸세요. 사용량이 {0}%가 되면 다음 줄로 넘어갑니다.': ['Used from the top down. Drag to reorder. At {0}% usage it moves on to the next line.', '上から順に使います。ドラッグで順序を変更できます。使用量が{0}%になると次の行に移ります。', '从上往下依次使用。拖动可调整顺序。用量达到 {0}% 时切换到下一行。', 'Wird von oben nach unten verwendet. Zum Ändern ziehen. Bei {0} % Nutzung geht es mit der nächsten Zeile weiter.'],
  '지금 순서를 이름 붙여 저장': ['Save this order under a name', '現在の順序に名前を付けて保存', '为当前顺序命名并保存', 'Diese Reihenfolge unter einem Namen speichern'],
  '순서 이름 (채팅·API에서 auto:이름 으로 사용)': ['Order name (use as auto:name in chat and API)', '順序の名前（チャット・APIで auto:名前 として使用）', '顺序名称（在聊天和 API 中以 auto:名称 使用）', 'Name der Reihenfolge (in Chat und API als auto:Name)'],
  '저장': ['Save', '保存', '保存', 'Speichern'],
  '모델 자동 선택 (최신·최고)': ['Choose model automatically (newest, best)', 'モデルを自動選択（最新・最高）', '自动选择模型（最新·最佳）', 'Modell automatisch wählen (neuestes, bestes)'],
  '모델 목록 새로 받기': ['Refresh model list', 'モデル一覧を再取得', '重新获取模型列表', 'Modellliste neu laden'],
  '하루 토큰': ['Tokens per day', '1日のトークン', '每日令牌', 'Tokens pro Tag'],
  '월 토큰': ['Tokens per month', '月間トークン', '每月令牌', 'Tokens pro Monat'],
  '{0} 사용': ['{0} used', '{0} 使用', '已用 {0}', '{0} verbraucht'],
  '24시간': ['24 hours', '24時間', '24 小时', '24 Stunden'],
  '7일': ['7 days', '7日', '7 天', '7 Tage'],
  '30일': ['30 days', '30日', '30 天', '30 Tage'],
  '90일': ['90 days', '90日', '90 天', '90 Tage'],
  '요청': ['Requests', 'リクエスト', '请求', 'Anfragen'],
  '성공률': ['Success rate', '成功率', '成功率', 'Erfolgsquote'],
  '오늘 토큰': ['Tokens today', '今日のトークン', '今日令牌', 'Tokens heute'],
  '업체별': ['By provider', 'プロバイダー別', '按服务商', 'Nach Anbieter'],
  '요청 {0} · 성공 {1} · 평균 {2}ms': ['{0} requests · {1} ok · avg {2} ms', 'リクエスト {0} · 成功 {1} · 平均 {2}ms', '请求 {0} · 成功 {1} · 平均 {2}ms', '{0} Anfragen · {1} ok · Ø {2} ms'],
  '오류': ['Error', 'エラー', '错误', 'Fehler'],
  '최근 요청': ['Recent requests', '最近のリクエスト', '最近的请求', 'Letzte Anfragen'],
  '유료·우선': ['Paid · priority', '有料・優先', '付费·优先', 'Bezahlt · bevorzugt'],
  '무료(키)': ['Free (key)', '無料（キー）', '免费（需密钥）', 'Kostenlos (Schlüssel)'],
  '키 없음': ['No key', 'キー不要', '无需密钥', 'Ohne Schlüssel'],
  '정상': ['OK', '正常', '正常', 'OK'],
  '응답 없음': ['No response', '応答なし', '无响应', 'Keine Antwort'],
  '{0} {1} 점검': ['{0} · checked {1}', '{0} · {1} 点検', '{0} · {1} 检查', '{0} · geprüft {1}'],
  '키 발급 사이트 (누를 때 주소 확인, 깨졌으면 새 주소 찾기)': ['Key sign-up site (checked when you tap; finds a new address if broken)', 'キー発行サイト（押した時にアドレスを確認し、壊れていれば新しいアドレスを探します）', '密钥申请网站（点击时检查地址，失效则查找新地址）', 'Seite zur Schlüsselvergabe (beim Antippen geprüft; bei defektem Link wird eine neue Adresse gesucht)'],
  '저장됨 · 바꾸려면 새 키 붙여넣기': ['Saved · paste a new key to replace', '保存済み · 変更するには新しいキーを貼り付け', '已保存 · 粘贴新密钥即可更换', 'Gespeichert · zum Ersetzen neuen Schlüssel einfügen'],
  'API 키 붙여넣기': ['Paste API key', 'APIキーを貼り付け', '粘贴 API 密钥', 'API-Schlüssel einfügen'],
  '저장·확인': ['Save & verify', '保存・確認', '保存并验证', 'Speichern & prüfen'],
  '키 지우기': ['Delete key', 'キーを削除', '删除密钥', 'Schlüssel löschen'],
  '키 없이 자동 연결된 업체입니다.': ['This provider is connected automatically without a key.', 'キーなしで自動接続されたプロバイダーです。', '该服务商无需密钥即可自动连接。', 'Dieser Anbieter ist ohne Schlüssel automatisch verbunden.'],
  '이 업체 삭제': ['Delete this provider', 'このプロバイダーを削除', '删除此服务商', 'Diesen Anbieter löschen'],
  '주소: {0}\n개인정보: {1}': ['Address: {0}\nPersonal data: {1}', 'アドレス: {0}\n個人情報: {1}', '地址：{0}\n个人信息：{1}', 'Adresse: {0}\nPersönliche Daten: {1}'],
  '관리자 허용': ['allowed by admin', '管理者が許可', '管理员已允许', 'vom Administrator erlaubt'],
  '보내지 않음 (자동 가림)': ['not sent (masked automatically)', '送信しない（自動でマスク）', '不发送（自动遮蔽）', 'werden nicht gesendet (automatisch maskiert)'],
  '자동 전환': ['Automatic switching', '自動切替', '自动切换', 'Automatischer Wechsel'],
  '전환 방식': ['Switching mode', '切替方式', '切换方式', 'Wechselmodus'],
  '자동 (멈추면 알아서 넘김)': ['Auto (hands over when it stalls)', '自動（止まったら自動で引き継ぎ）', '自动（中断时自动交接）', 'Auto (übergibt bei Stillstand)'],
  '수동 (고른 AI 우선)': ['Manual (chosen AI first)', '手動（選んだAIを優先）', '手动（优先所选 AI）', 'Manuell (gewählte KI zuerst)'],
  '메인 채팅에서 쓸 AI': ['AI for the main chat', 'メインチャットで使うAI', '主聊天使用的 AI', 'KI für den Haupt-Chat'],
  '자동 선택': ['Choose automatically', '自動選択', '自动选择', 'Automatisch wählen'],
  '고른 AI가 멈추거나 토큰이 부족하면, 작업이 끊기지 않게 다음으로 잘하는 AI가 이어받습니다. 넘기는 순서는 키·모델 → 순서 탭에서 끌어 바꿉니다.': ['If the chosen AI stalls or runs low on tokens, the next best AI takes over so work never stops. Change the hand-over order by dragging in Keys & Models → Order.', '選んだAIが止まったりトークンが不足したりすると、作業が途切れないよう次に優れたAIが引き継ぎます。引き継ぎ順はキー・モデル → 順序タブでドラッグして変更します。', '所选 AI 中断或额度不足时，会由下一个最合适的 AI 接手，任务不会中断。交接顺序可在 密钥·模型 → 顺序 标签中拖动调整。', 'Wenn die gewählte KI stockt oder die Tokens knapp werden, übernimmt die nächstbeste KI, damit die Arbeit nicht abbricht. Die Reihenfolge lässt sich unter Schlüssel & Modelle → Reihenfolge per Ziehen ändern.'],
  '{0}%에서 다음 AI로': ['next AI at {0}%', '{0}%で次のAIへ', '{0}% 时切换到下一个 AI', 'nächste KI bei {0} %'],
  '막힌 업체 쉬는 시간': ['Rest time for a blocked provider', '制限されたプロバイダーの休止時間', '受限服务商的冷却时间', 'Pause für blockierte Anbieter'],
  '{0}분': ['{0} min', '{0}分', '{0} 分钟', '{0} Min.'],
  '한도가 풀리면 원래 우선 AI로 돌아가기': ['Return to the preferred AI when its limit resets', '制限が解除されたら元の優先AIに戻る', '限额恢复后回到原来的优先 AI', 'Zur bevorzugten KI zurückkehren, sobald das Limit zurückgesetzt ist'],
  '업체 순서·모델·하루 토큰 예산은 키·모델 → 순서·모델 탭에서 바꿉니다.': ['Provider order, models and daily token budgets are changed in Keys & Models → Order & models.', 'プロバイダーの順序・モデル・1日のトークン予算は、キー・モデル → 順序・モデルタブで変更します。', '服务商顺序、模型和每日令牌预算在 密钥·模型 → 顺序·模型 标签中更改。', 'Anbieterreihenfolge, Modelle und Tagesbudgets werden unter Schlüssel & Modelle → Reihenfolge & Modelle geändert.'],
  'AI 고급 (최신 기능)': ['Advanced AI (latest features)', 'AI詳細（最新機能）', 'AI 高级（最新功能）', 'KI erweitert (neueste Funktionen)'],
  '추론(생각) 강도': ['Reasoning effort', '推論（思考）の強さ', '推理（思考）强度', 'Denkaufwand'],
  '기본': ['Default', '標準', '默认', 'Standard'],
  '낮음': ['Low', '低', '低', 'Niedrig'],
  '보통': ['Medium', '中', '中', 'Mittel'],
  '높음': ['High', '高', '高', 'Hoch'],
  '최대': ['Max', '最大', '最高', 'Maximal'],
  '높일수록 어려운 문제를 더 깊이 생각합니다(추론형 모델). Claude·ChatGPT에 자동 적용.': ['Higher settings think harder about difficult problems (reasoning models). Applied automatically to Claude and ChatGPT.', '高くするほど難しい問題を深く考えます（推論型モデル）。Claude・ChatGPTに自動適用。', '设得越高，对难题思考得越深入（推理型模型）。自动应用于 Claude 和 ChatGPT。', 'Je höher, desto gründlicher wird über schwierige Aufgaben nachgedacht (Reasoning-Modelle). Gilt automatisch für Claude und ChatGPT.'],
  '구조화 출력 (JSON) 모드': ['Structured output (JSON) mode', '構造化出力（JSON）モード', '结构化输出（JSON）模式', 'Strukturierte Ausgabe (JSON)'],
  '답을 항상 올바른 JSON으로 받습니다. 다른 프로그램과 연동할 때 편합니다.': ['Answers always come back as valid JSON. Handy when connecting other programs.', '回答を常に正しいJSONで受け取ります。他のプログラムと連携する時に便利です。', '回答始终为有效的 JSON，便于与其他程序对接。', 'Antworten kommen immer als gültiges JSON. Praktisch für die Anbindung anderer Programme.'],
  '성능 (CPU·메모리)': ['Performance (CPU & memory)', 'パフォーマンス（CPU・メモリ）', '性能（CPU·内存）', 'Leistung (CPU & Speicher)'],
  '{0}개': ['{0}', '{0}件', '{0} 个', '{0}'],
  '코딩 AI를 낮은 우선순위로 실행해 PC가 느려지지 않게': ['Runs coding AIs at low priority so the PC stays responsive', 'コーディングAIを低優先度で実行し、PCが遅くならないようにします', '以低优先级运行编程 AI，避免电脑变慢', 'Führt Coding-KIs mit niedriger Priorität aus, damit der PC flüssig bleibt'],
  '적용했습니다 (새로 시작하는 작업부터)': ['Applied (from the next job started)', '適用しました（新しく始める作業から）', '已应用（从新开始的任务起生效）', 'Übernommen (ab der nächsten gestarteten Aufgabe)'],
  '지금 적용': ['Apply now', '今すぐ適用', '立即应用', 'Jetzt anwenden'],
  '코딩 AI 프로세스에만 상한을 겁니다. 윈도우 보안·시스템 설정은 바꾸지 않습니다.': ['Limits apply only to coding AI processes. Windows security and system settings are not changed.', '上限はコーディングAIのプロセスにのみ適用します。Windowsのセキュリティ・システム設定は変更しません。', '上限仅作用于编程 AI 进程，不会更改 Windows 安全和系统设置。', 'Die Grenzen gelten nur für Coding-KI-Prozesse. Windows-Sicherheit und Systemeinstellungen bleiben unverändert.'],
  '비정상 종료 시 자동 다시 시작': ['Restart automatically after a crash', '異常終了時に自動で再起動', '异常退出时自动重启', 'Nach einem Absturz automatisch neu starten'],
  '시작할 때 자가 점검 (설정 복구·디스크·포트)': ['Self-check at startup (settings repair, disk, port)', '起動時にセルフチェック（設定の復旧・ディスク・ポート）', '启动时自检（设置修复·磁盘·端口）', 'Selbsttest beim Start (Einstellungen reparieren, Datenträger, Port)'],
  '개인정보 차단': ['Block personal data', '個人情報をブロック', '屏蔽个人信息', 'Persönliche Daten blockieren'],
  '켬: 로컬·관리자 승인 업체 외에는 전부 가립니다. 메이저3(Claude·ChatGPT·Gemini)로 원문을 보낼 때도 매번 동의를 받습니다.': ['On: everything is masked except for local AI and admin-approved providers. Sending originals to the big three (Claude, ChatGPT, Gemini) also asks for consent every time.', 'オン: ローカル・管理者承認のプロバイダー以外はすべてマスクします。主要3社（Claude・ChatGPT・Gemini）へ原文を送る時も毎回同意を求めます。', '开：除本地和管理员批准的服务商外全部遮蔽。向三大厂商（Claude·ChatGPT·Gemini）发送原文时也每次征求同意。', 'Ein: Außer bei lokaler KI und vom Administrator freigegebenen Anbietern wird alles maskiert. Auch beim Senden von Originalen an die großen drei (Claude, ChatGPT, Gemini) wird jedes Mal um Zustimmung gebeten.'],
  '끔: 개인정보는 메이저3(Claude·ChatGPT·Gemini)로만 원문이 가고, 그 밖의 외부 업체에는 여전히 가립니다.': ['Off: personal data goes in original form only to the big three (Claude, ChatGPT, Gemini); it stays masked for all other external providers.', 'オフ: 個人情報の原文は主要3社（Claude・ChatGPT・Gemini）にのみ送られ、その他の外部プロバイダーには引き続きマスクします。', '关：个人信息原文只发送给三大厂商（Claude·ChatGPT·Gemini），对其他外部服务商仍然遮蔽。', 'Aus: Persönliche Daten gehen im Original nur an die großen drei (Claude, ChatGPT, Gemini); für alle anderen externen Anbieter bleiben sie maskiert.'],
  '프로젝트 코드·개발 방식 보호': ['Protect project code and development methods', 'プロジェクトのコード・開発手法を保護', '保护项目代码和开发方式', 'Projektcode und Entwicklungsmethoden schützen'],
  '켬: 코드가 들어있는 대화는 로컬 AI·관리자 승인 업체로만 가고, 외부 AI(메이저3 포함)로는 보내지 않습니다.': ['On: conversations containing code go only to local AI and admin-approved providers, never to external AIs (including the big three).', 'オン: コードを含む会話はローカルAI・管理者承認のプロバイダーにのみ送り、外部AI（主要3社を含む）には送りません。', '开：包含代码的对话只发送给本地 AI 和管理员批准的服务商，不会发送给外部 AI（包括三大厂商）。', 'Ein: Unterhaltungen mit Code gehen nur an lokale KI und vom Administrator freigegebene Anbieter, nie an externe KIs (auch nicht an die großen drei).'],
  '끔: 코드도 다른 대화와 똑같이 처리됩니다.': ['Off: code is handled like any other conversation.', 'オフ: コードも他の会話と同じように扱います。', '关：代码与其他对话同样处理。', 'Aus: Code wird wie jede andere Unterhaltung behandelt.'],
  '가리는 항목: 주민·외국인등록번호, 카드·계좌번호, 전화번호, 이메일, 여권번호, API 키, IP 주소.\n원문을 받을 수 있는 곳: 내 PC의 로컬 AI, Claude Code · Gemini CLI · Codex CLI, 관리 서버가 승인한 업체.\nAPI 업체 승인은 관리 서버에서 관리자가 합니다. 앱에서는 풀 수 없습니다.': ['Masked items: national/resident ID numbers, card and account numbers, phone numbers, email addresses, passport numbers, API keys, IP addresses.\nWho may receive originals: local AI on this PC, Claude Code · Gemini CLI · Codex CLI, and providers approved by the admin server.\nAPI providers are approved by the admin on the admin server. This cannot be unlocked in the app.', 'マスクする項目: 住民・外国人登録番号、カード・口座番号、電話番号、メール、パスポート番号、APIキー、IPアドレス。\n原文を受け取れる先: このPCのローカルAI、Claude Code · Gemini CLI · Codex CLI、管理サーバーが承認したプロバイダー。\nAPIプロバイダーの承認は管理サーバーで管理者が行います。アプリでは解除できません。', '遮蔽项目：身份证/外国人登记号、银行卡和账号、电话号码、电子邮箱、护照号、API 密钥、IP 地址。\n可以接收原文的对象：本机的本地 AI、Claude Code · Gemini CLI · Codex CLI，以及管理服务器批准的服务商。\nAPI 服务商由管理员在管理服务器上批准，无法在应用内解除。', 'Maskiert werden: Ausweis- und Registriernummern, Karten- und Kontonummern, Telefonnummern, E-Mail-Adressen, Passnummern, API-Schlüssel, IP-Adressen.\nOriginale dürfen erhalten: lokale KI auf diesem PC, Claude Code · Gemini CLI · Codex CLI sowie vom Verwaltungsserver freigegebene Anbieter.\nAPI-Anbieter gibt der Administrator auf dem Verwaltungsserver frei. In der App lässt sich das nicht aufheben.'],
  '관리자가 허용한 API: {0}': ['APIs allowed by the admin: {0}', '管理者が許可したAPI: {0}', '管理员允许的 API：{0}', 'Vom Administrator erlaubte APIs: {0}'],
  '없음': ['none', 'なし', '无', 'keine'],
  '글로벌 · 해외': ['Global · international', 'グローバル · 海外', '全球 · 海外', 'Global · international'],
  '데이터 지역 (레지던시)': ['Data region (residency)', 'データ地域（レジデンシー）', '数据区域（驻留）', 'Datenregion (Residency)'],
  '제한 없음': ['No restriction', '制限なし', '不限', 'Keine Einschränkung'],
  '한국': ['Korea', '韓国', '韩国', 'Korea'],
  '유럽': ['Europe', 'ヨーロッパ', '欧洲', 'Europa'],
  '미국': ['USA', 'アメリカ', '美国', 'USA'],
  '일본': ['Japan', '日本', '日本', 'Japan'],
  '중국': ['China', '中国', '中国', 'China'],
  '한 지역을 고르면 그 지역(과 글로벌) 업체로만 데이터를 보냅니다. 그 밖의 해외 업체는 건너뜁니다. 개인정보 차단 규칙은 이와 별개로 항상 적용됩니다.': ['Choosing a region sends data only to providers in that region (and global ones); other foreign providers are skipped. Personal-data blocking always applies independently.', '地域を選ぶと、その地域（とグローバル）のプロバイダーにのみデータを送ります。その他の海外プロバイダーはスキップします。個人情報ブロックの規則はこれとは別に常に適用されます。', '选择区域后，数据只发送给该区域（及全球）的服务商，其他海外服务商会被跳过。个人信息屏蔽规则始终独立生效。', 'Bei Auswahl einer Region gehen Daten nur an Anbieter dieser Region (und globale); andere ausländische Anbieter werden übersprungen. Die Sperre für persönliche Daten gilt unabhängig davon immer.'],
  '시간대 (예산 초기화 기준): UTC{0}': ['Time zone (budget reset basis): UTC{0}', 'タイムゾーン（予算リセットの基準）: UTC{0}', '时区（预算重置基准）：UTC{0}', 'Zeitzone (Basis für Budget-Reset): UTC{0}'],
  '하루·한 달 예산이 이 시간대의 자정에 초기화됩니다. 채팅에서 "시간대 서울" 또는 "시간대 +9"로 바꿀 수 있어요.': ['Daily and monthly budgets reset at midnight in this time zone. Change it in chat with "시간대 서울" or "시간대 +9".', '1日・1か月の予算はこのタイムゾーンの午前0時にリセットされます。チャットで「시간대 서울」または「시간대 +9」と言えば変更できます。', '每日和每月预算在该时区的午夜重置。可在聊天中用“시간대 서울”或“시간대 +9”更改。', 'Tages- und Monatsbudgets werden um Mitternacht dieser Zeitzone zurückgesetzt. Im Chat mit „시간대 서울“ oder „시간대 +9“ änderbar.'],
  '업데이트': ['Updates', 'アップデート', '更新', 'Updates'],
  '현재 버전 {0}': ['Current version {0}', '現在のバージョン {0}', '当前版本 {0}', 'Aktuelle Version {0}'],
  ' · 새 버전 {0}': [' · new version {0}', ' · 新バージョン {0}', ' · 新版本 {0}', ' · neue Version {0}'],
  '업데이트 위치 (version.json)': ['Update location (version.json)', '更新の場所（version.json）', '更新位置（version.json）', 'Update-Quelle (version.json)'],
  '새 버전 {0}이 있습니다': ['Version {0} is available', '新しいバージョン {0} があります', '有新版本 {0}', 'Version {0} ist verfügbar'],
  '최신 버전입니다': ['You are up to date', '最新バージョンです', '已是最新版本', 'Die App ist aktuell'],
  '프로젝트 실행: {0} · 앱 업데이트: {1}': ['Project runs: {0} · app updates: {1}', 'プロジェクト実行: {0} · アプリ更新: {1}', '项目运行：{0} · 应用更新：{1}', 'Projektausführung: {0} · App-Updates: {1}'],
  '자동 허용': ['allowed automatically', '自動許可', '自动允许', 'automatisch erlaubt'],
  '매번 관리자 승인': ['admin approval each time', '毎回管理者の承認', '每次需管理员批准', 'jedes Mal Freigabe durch den Administrator'],
  '관리자가 시작': ['started by the admin', '管理者が開始', '由管理员启动', 'vom Administrator gestartet'],
  '관리 서버 주소 (예: https://xxxx.trycloudflare.com)': ['Admin server address (e.g. https://xxxx.trycloudflare.com)', '管理サーバーのアドレス（例: https://xxxx.trycloudflare.com）', '管理服务器地址（例如：https://xxxx.trycloudflare.com）', 'Adresse des Verwaltungsservers (z. B. https://xxxx.trycloudflare.com)'],
  '비밀번호': ['Password', 'パスワード', '密码', 'Passwort'],
  '로그인 실패: {0}': ['Sign-in failed: {0}', 'ログイン失敗: {0}', '登录失败：{0}', 'Anmeldung fehlgeschlagen: {0}'],
  '관리 서버를 찾았습니다: {0}': ['Found the admin server: {0}', '管理サーバーが見つかりました: {0}', '已找到管理服务器：{0}', 'Verwaltungsserver gefunden: {0}'],
  '찾지 못했습니다 (관리 프로그램이 켜져 있는지 확인)': ['Not found (check that the admin program is running)', '見つかりませんでした（管理プログラムが起動しているか確認）', '未找到（请确认管理程序已启动）', 'Nicht gefunden (prüfen, ob das Verwaltungsprogramm läuft)'],
  '관리 서버 다시 찾기': ['Find the admin server again', '管理サーバーを再検索', '重新查找管理服务器', 'Verwaltungsserver erneut suchen'],
  '로그아웃했습니다': ['Signed out', 'ログアウトしました', '已退出登录', 'Abgemeldet'],
  'IP가 바뀌어도 같은 와이파이 자동 탐색 → 최근 주소 → 공개 주소 순서로 관리 서버를 다시 찾습니다.': ['Even if the IP changes, the admin server is found again in this order: same Wi-Fi auto-discovery → last address → public address.', 'IPが変わっても、同じWi-Fiの自動探索 → 最近のアドレス → 公開アドレスの順で管理サーバーを再検索します。', '即使 IP 变化，也会按 同一 Wi-Fi 自动搜索 → 最近地址 → 公开地址 的顺序重新找到管理服务器。', 'Auch bei geänderter IP wird der Verwaltungsserver wiedergefunden: automatische Suche im selben WLAN → letzte Adresse → öffentliche Adresse.'],
  '켜면 윈도우가 방화벽 허용을 한 번 물어봅니다 (개인 네트워크만 허용하세요)': ['When turned on, Windows asks once to allow it through the firewall (allow private networks only)', 'オンにするとWindowsがファイアウォールの許可を一度尋ねます（プライベートネットワークのみ許可してください）', '开启后 Windows 会询问一次防火墙许可（请只允许专用网络）', 'Beim Einschalten fragt Windows einmal nach der Firewall-Freigabe (nur private Netzwerke zulassen)'],
  '휴대폰 {0}': ['Phone {0}', 'スマホ {0}', '手机 {0}', 'Handy {0}'],
  '휴대폰 앱 → 설정 → 허브 연결에서 코드를 붙여넣거나 이 QR의 내용을 넣으세요.': ['In the phone app go to Settings → Hub connection and paste the code or enter the contents of this QR.', 'スマホアプリ → 設定 → ハブ接続でコードを貼り付けるか、このQRの内容を入力してください。', '在手机应用 → 设置 → 连接主机 中粘贴配对码，或输入此二维码的内容。', 'In der Handy-App unter Einstellungen → Hub-Verbindung den Code einfügen oder den Inhalt dieses QR-Codes eingeben.'],
  '다른 프로그램에서 쓰기 (OpenAI·Anthropic 호환)': ['Use from other programs (OpenAI / Anthropic compatible)', '他のプログラムから使う（OpenAI・Anthropic互換）', '在其他程序中使用（兼容 OpenAI·Anthropic）', 'In anderen Programmen nutzen (OpenAI-/Anthropic-kompatibel)'],
  '통합 키': ['Unified key', '統合キー', '统一密钥', 'Gesamtschlüssel'],
  'MCP 주소': ['MCP address', 'MCPアドレス', 'MCP 地址', 'MCP-Adresse'],
  '허브(PC)와 연결되지 않았습니다': ['Not connected to the hub (PC)', 'ハブ（PC）に接続されていません', '尚未连接到主机（电脑）', 'Nicht mit dem Hub (PC) verbunden'],
  '허브: {0}': ['Hub: {0}', 'ハブ: {0}', '主机：{0}', 'Hub: {0}'],
  'PC의 IP가 바뀌어도 같은 와이파이에서 자동으로 다시 찾습니다.': ['If the PC\'s IP changes, it is found again automatically on the same Wi-Fi.', 'PCのIPが変わっても、同じWi-Fi内で自動的に再検索します。', '即使电脑 IP 变化，也会在同一 Wi-Fi 中自动重新找到。', 'Ändert sich die IP des PCs, wird er im selben WLAN automatisch wiedergefunden.'],
  '단색': ['Solid', '単色', '纯色', 'Einfarbig'],
  '은은한 격자': ['Subtle grid', '淡いグリッド', '淡网格', 'Dezentes Raster'],
  '점 무늬': ['Dots', 'ドット', '圆点', 'Punkte'],
  '가장자리 강조': ['Edge glow', '縁を強調', '边缘强调', 'Randbetonung'],
  '관리 서버 미연결': ['Admin server not connected', '管理サーバー未接続', '未连接管理服务器', 'Verwaltungsserver nicht verbunden'],
  '관리 서버 다시 찾는 중…': ['Looking for the admin server again…', '管理サーバーを再検索中…', '正在重新查找管理服务器…', 'Verwaltungsserver wird erneut gesucht…'],
  '{0} 계정 연결됨': ['Account {0} connected', '{0} アカウント接続済み', '账号 {0} 已连接', 'Konto {0} verbunden'],
  '관리 서버 인증 실패': ['Admin server sign-in failed', '管理サーバーの認証に失敗', '管理服务器认证失败', 'Anmeldung am Verwaltungsserver fehlgeschlagen'],
  '관리 서버에 연결할 수 없음': ['Cannot reach the admin server', '管理サーバーに接続できません', '无法连接管理服务器', 'Verwaltungsserver nicht erreichbar'],
  '관리 서버 인증 실패 (다시 로그인 필요)': ['Admin server sign-in failed (please sign in again)', '管理サーバーの認証に失敗（再ログインが必要）', '管理服务器认证失败（需要重新登录）', 'Anmeldung am Verwaltungsserver fehlgeschlagen (bitte erneut anmelden)'],
  '관리 서버에 연결할 수 없음 (자동으로 계속 찾는 중)': ['Cannot reach the admin server (still searching automatically)', '管理サーバーに接続できません（自動で検索を継続中）', '无法连接管理服务器（正在自动继续查找）', 'Verwaltungsserver nicht erreichbar (automatische Suche läuft weiter)'],
  '더 나은 무료 업체·조건을 찾는 중… (최대 {0}분)': ['Looking for better free providers and terms… (up to {0} min)', 'より良い無料プロバイダー・条件を検索中…（最大{0}分）', '正在查找更好的免费服务商和条件…（最多 {0} 分钟）', 'Suche nach besseren kostenlosen Anbietern und Konditionen… (bis zu {0} Min.)'],
  '새 업체 {0}곳을 찾아 설치했습니다: {1}': ['Found and installed {0} new provider(s): {1}', '新しいプロバイダー {0}件を見つけて導入しました: {1}', '已找到并安装 {0} 个新服务商：{1}', '{0} neue Anbieter gefunden und eingerichtet: {1}'],
  '지금은 더 나은 새 업체가 없었습니다. 목록은 최신 상태예요.': ['No better new providers right now. The list is up to date.', '今はより良い新しいプロバイダーはありませんでした。一覧は最新です。', '目前没有更好的新服务商。列表已是最新。', 'Derzeit keine besseren neuen Anbieter. Die Liste ist aktuell.'],
  '검색을 취소했습니다.': ['Search cancelled.', '検索をキャンセルしました。', '已取消搜索。', 'Suche abgebrochen.'],
  'Pollinations 이미지': ['Pollinations Images', 'Pollinations 画像', 'Pollinations 图像', 'Pollinations Bilder'],
  'AI Horde 이미지': ['AI Horde Images', 'AI Horde 画像', 'AI Horde 图像', 'AI Horde Bilder'],
  'HuggingFace 이미지(FLUX·SD)': ['HuggingFace Images (FLUX·SD)', 'HuggingFace 画像（FLUX·SD）', 'HuggingFace 图像（FLUX·SD）', 'HuggingFace Bilder (FLUX·SD)'],
  'HuggingFace 작곡·음악(MusicGen)': ['HuggingFace Music (MusicGen)', 'HuggingFace 作曲・音楽（MusicGen）', 'HuggingFace 作曲·音乐（MusicGen）', 'HuggingFace Musik (MusicGen)'],
  'HuggingFace 동영상(SVD)': ['HuggingFace Video (SVD)', 'HuggingFace 動画（SVD）', 'HuggingFace 视频（SVD）', 'HuggingFace Video (SVD)'],
  'HuggingFace 3D 모델링(TripoSR)': ['HuggingFace 3D modeling (TripoSR)', 'HuggingFace 3Dモデリング（TripoSR）', 'HuggingFace 3D 建模（TripoSR）', 'HuggingFace 3D-Modellierung (TripoSR)'],
  'HuggingFace 애니메이션(AnimateDiff)': ['HuggingFace Animation (AnimateDiff)', 'HuggingFace アニメーション（AnimateDiff）', 'HuggingFace 动画（AnimateDiff）', 'HuggingFace Animation (AnimateDiff)'],
  '무료 토큰(카드 불요)': ['Free token (no card needed)', '無料トークン（カード不要）', '免费令牌（无需银行卡）', 'Kostenloses Token (keine Karte nötig)'],
  '가입만, 카드 불요': ['Sign-up only, no card needed', '登録のみ、カード不要', '只需注册，无需银行卡', 'Nur Registrierung, keine Karte nötig'],
  '키 없이 바로 이미지 생성': ['Generates images right away without a key', 'キーなしですぐに画像生成', '无需密钥即可生成图像', 'Erzeugt sofort Bilder, ohne Schlüssel'],
  '초고속 추론, 카드 불요': ['Ultra-fast inference, no card needed', '超高速推論、カード不要', '超高速推理，无需银行卡', 'Sehr schnelle Inferenz, keine Karte nötig'],
  '정책이 자주 바뀜': ['Terms change often', 'ポリシーが頻繁に変わります', '政策经常变动', 'Bedingungen ändern sich häufig'],
  '전화 인증, 카드 불요': ['Phone verification, no card needed', '電話認証、カード不要', '电话验证，无需银行卡', 'Telefonverifizierung, keine Karte nötig'],
  '자원봉사 서버, 느릴 수 있음': ['Volunteer servers, may be slow', 'ボランティアサーバー、遅い場合があります', '志愿者服务器，可能较慢', 'Freiwilligen-Server, kann langsam sein'],
  '익명 공용 키, 자원봉사 서버(느릴 수 있음)': ['Anonymous shared key, volunteer servers (may be slow)', '匿名の共用キー、ボランティアサーバー（遅い場合があります）', '匿名公用密钥，志愿者服务器（可能较慢）', 'Anonymer Gemeinschaftsschlüssel, Freiwilligen-Server (kann langsam sein)'],
  '여러 백엔드 라우팅, 카드 불요': ['Routes across several backends, no card needed', '複数バックエンドへルーティング、カード不要', '多后端路由，无需银行卡', 'Routing über mehrere Backends, keine Karte nötig'],
  '사용자 추가': ['Added by user', 'ユーザーが追加', '用户添加', 'Vom Benutzer hinzugefügt'],
  '무료 가입, 카드 불요': ['Free sign-up, no card needed', '無料登録、カード不要', '免费注册，无需银行卡', 'Kostenlose Registrierung, keine Karte nötig'],
  '모델마다 IP당 분당 2회': ['2 requests per minute per IP for each model', 'モデルごとにIPあたり毎分2回', '每个模型每个 IP 每分钟 2 次', 'Pro Modell 2 Anfragen pro Minute je IP'],
  'IP당 시간당 200회, :free 모델': ['200 requests per hour per IP, :free models', 'IPあたり毎時200回、:free モデル', '每个 IP 每小时 200 次，:free 模型', '200 Anfragen pro Stunde je IP, :free-Modelle'],
  'GitHub 계정 토큰, 카드 불요': ['GitHub account token, no card needed', 'GitHubアカウントのトークン、カード不要', 'GitHub 账号令牌，无需银行卡', 'GitHub-Konto-Token, keine Karte nötig'],
};
