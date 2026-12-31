// 생성 파일: 화면 문구 번역표(한국어 → 영·일·중·독). tools 없이 직접 고쳐도 되지만
// 아래 JSON 주석과 맵을 함께 맞춰야 한다. test/i18n_test.dart가 누락을 잡는다.
/*JSON
{
"이번 달 아낀 토큰(추정) {0} · 로컬·무료가 처리한 비율 {1}%": [
"Tokens saved this month (est.) {0} · handled by local/free {1}%",
"今月節約したトークン（推定）{0} · ローカル・無料が処理した割合 {1}%",
"本月节省的 token（估算）{0} · 本地/免费处理比例 {1}%",
"Diesen Monat gesparte Tokens (geschätzt) {0} · lokal/kostenlos erledigt {1}%"
],
"이번 달 아낀 토큰 (추정)": [
"Tokens saved this month (estimate)",
"今月節約したトークン（推定）",
"本月节省的 token（估算）",
"Diesen Monat gesparte Tokens (Schätzung)"
],
"로컬·무료가 처리한 비율 {0}%": [
"Handled by local/free: {0}%",
"ローカル・無料が処理した割合 {0}%",
"本地/免费处理比例 {0}%",
"Lokal/kostenlos erledigt: {0}%"
],
"로컬 AI가 처리": [
"Handled by local AI",
"ローカルAIが処理",
"本地 AI 处理",
"Von lokaler KI erledigt"
],
"무료 AI가 처리": [
"Handled by free AI",
"無料AIが処理",
"免费 AI 处理",
"Von kostenloser KI erledigt"
],
"요약 덕분에 덜 보낸 이전 대화": [
"Earlier chat not resent thanks to summaries",
"要約のおかげで送らずに済んだ過去の会話",
"因摘要而少发送的历史对话",
"Dank Zusammenfassung nicht erneut gesendeter Verlauf"
],
"유료 AI가 처리": [
"Handled by paid AI",
"有料AIが処理",
"付费 AI 处理",
"Von kostenpflichtiger KI erledigt"
],
"추정치: 로컬·무료가 처리한 토큰을 유료 AI가 했을 때로 세고, 요약으로 덜 보낸 대화 길이를 더합니다.": [
"Estimate: tokens handled by local/free AI are counted as if a paid AI had done them, plus the chat length not resent thanks to summaries.",
"推定値: ローカル・無料が処理したトークンを有料AIが行った場合として数え、要約で送らずに済んだ会話の長さを足します。",
"估算：把本地/免费处理的 token 按付费 AI 处理计算，再加上因摘要少发送的对话长度。",
"Schätzung: Von lokaler/kostenloser KI erledigte Tokens werden so gezählt, als hätte eine kostenpflichtige KI sie bearbeitet, plus die dank Zusammenfassung nicht erneut gesendete Chatlänge."
],
"분류": [
"Classify",
"分類",
"分类",
"Einordnen"
],
"배정": [
"Assign",
"割り当て",
"分配",
"Zuweisen"
],
"처리": [
"Do",
"処理",
"处理",
"Ausführen"
],
"검사": [
"Check",
"検査",
"检查",
"Prüfen"
],
"작업 흐름판": [
"Task flow board",
"作業フローボード",
"任务流程板",
"Aufgaben-Ablauftafel"
],
"난이도 {0}{1}": [
"Difficulty {0}{1}",
"難易度 {0}{1}",
"难度 {0}{1}",
"Schwierigkeit {0}{1}"
],
"프레임 기본": [
"Frame default",
"フレーム既定",
"框架默认",
"Rahmen-Standard"
],
"유료": [
"Paid",
"有料",
"付费",
"Kostenpflichtig"
],
"프로젝트 틀을 만들었습니다: {0}": [
"Created project templates: {0}",
"プロジェクトのひな形を作成しました: {0}",
"已创建项目模板：{0}",
"Projektvorlagen erstellt: {0}"
],
"요약 모델을 {0}(으)로 바꿨습니다. 기존 요약본과 채팅은 그대로 남고, 다음 요약부터 새 모델이 씁니다.": [
"Summary model changed to {0}. Existing summaries and chats stay as they are; the new model is used from the next summary.",
"要約モデルを{0}に変更しました。既存の要約とチャットはそのまま残り、次の要約から新しいモデルを使います。",
"已将摘要模型改为{0}。现有摘要和聊天保持不变，从下一次摘要开始使用新模型。",
"Zusammenfassungsmodell auf {0} geändert. Bestehende Zusammenfassungen und Chats bleiben erhalten; das neue Modell gilt ab der nächsten Zusammenfassung."
],
"자동(설치된 추천 모델)": [
"Auto (installed recommended model)",
"自動（インストール済みの推奨モデル）",
"自动（已安装的推荐模型）",
"Automatisch (installiertes empfohlenes Modell)"
],
"요약 모델: {0} · 저장된 요약본 {1}개(마지막: {2})": [
"Summary model: {0} · {1} saved summaries (last: {2})",
"要約モデル: {0} · 保存済み要約 {1}件（最後: {2}）",
"摘要模型：{0} · 已保存摘要 {1} 份（最近：{2}）",
"Zusammenfassungsmodell: {0} · {1} gespeicherte Zusammenfassungen (zuletzt: {2})"
],
"로컬 AI 메모리 한도를 시스템 {0}% · 그래픽 {1}%로 바꾸고 다시 배분했습니다.": [
"Local AI memory limit set to system {0}% · graphics {1}% and reallocated.",
"ローカルAIのメモリ上限をシステム{0}%・グラフィック{1}%に変更し、再配分しました。",
"已将本地 AI 内存上限改为系统 {0}% · 显存 {1}% 并重新分配。",
"Speichergrenze der lokalen KI auf System {0}% · Grafik {1}% gesetzt und neu verteilt."
],
"로컬 AI 우선순위: {0}": [
"Local AI priority: {0}",
"ローカルAIの優先順位: {0}",
"本地 AI 优先顺序：{0}",
"Priorität der lokalen KI: {0}"
],
"Ollama를 설치하는 중…": [
"Installing Ollama…",
"Ollamaをインストール中…",
"正在安装 Ollama…",
"Ollama wird installiert…"
],
"Ollama 설치에 실패했습니다. 윈도우 앱 설치 관리자(winget)가 있는지 확인해 주세요.": [
"Ollama installation failed. Please check that the Windows app installer (winget) is available.",
"Ollamaのインストールに失敗しました。Windowsのアプリインストーラー（winget）があるか確認してください。",
"Ollama 安装失败。请确认 Windows 应用安装程序（winget）可用。",
"Installation von Ollama fehlgeschlagen. Bitte prüfen Sie, ob der Windows-App-Installer (winget) vorhanden ist."
],
"로컬 AI 준비 완료: {0}. ROYALBOSS를 켜고 끌 때 함께 켜지고 꺼집니다.": [
"Local AI ready: {0}. It starts and stops together with ROYALBOSS.",
"ローカルAIの準備完了: {0}。ROYALBOSSの起動・終了と一緒にオン・オフします。",
"本地 AI 已就绪：{0}。它会随 ROYALBOSS 一起启动和关闭。",
"Lokale KI bereit: {0}. Sie startet und stoppt zusammen mit ROYALBOSS."
],
"{0}이(가) 없어 받는 중… (내 PC에서 공식 저장소로 받습니다)": [
"{0} is missing, downloading… (from the official registry to this PC)",
"{0}がないためダウンロード中…（このPCに公式リポジトリから取得します）",
"缺少 {0}，正在下载…（从官方仓库下载到本机）",
"{0} fehlt, wird heruntergeladen… (aus der offiziellen Quelle auf diesen PC)"
],
"받는 중 {0}%": [
"Downloading {0}%",
"ダウンロード中 {0}%",
"正在下载 {0}%",
"Herunterladen {0}%"
],
"{0} 받기에 실패했습니다. 인터넷 연결과 남은 디스크를 확인해 주세요.": [
"Failed to download {0}. Please check the internet connection and free disk space.",
"{0}のダウンロードに失敗しました。インターネット接続と空きディスクを確認してください。",
"下载 {0} 失败。请检查网络连接和剩余磁盘空间。",
"Herunterladen von {0} fehlgeschlagen. Bitte Internetverbindung und freien Speicherplatz prüfen."
],
"대화를 요약했습니다. 다음부터 AI에게는 요약과 최근 대화만 보냅니다.": [
"Chat summarized. From now on only the summary and recent messages are sent to the AI.",
"会話を要約しました。今後AIには要約と最近の会話だけを送ります。",
"已摘要对话。之后只会把摘要和最近的对话发送给 AI。",
"Chat zusammengefasst. Ab jetzt werden nur die Zusammenfassung und die letzten Nachrichten an die KI gesendet."
],
"요약할 로컬 AI 모델이 없습니다. \"로컬 AI 설치해줘\"라고 말해 주세요.": [
"There is no local AI model for summaries. Say \"install local AI\".",
"要約に使うローカルAIモデルがありません。「ローカルAIをインストールして」と言ってください。",
"没有可用于摘要的本地 AI 模型。请说\"安装本地 AI\"。",
"Es gibt kein lokales KI-Modell für Zusammenfassungen. Sagen Sie \"lokale KI installieren\"."
],
"요약에 실패해 기존 요약본을 그대로 둡니다.": [
"Summarizing failed; the existing summary is kept.",
"要約に失敗したため、既存の要約をそのまま残します。",
"摘要失败，保留现有摘要。",
"Zusammenfassung fehlgeschlagen; die bestehende Zusammenfassung bleibt."
],
"아직 요약할 만큼 대화가 쌓이지 않았습니다.": [
"Not enough conversation to summarize yet.",
"まだ要約するほど会話がたまっていません。",
"对话还不够多，暂不需要摘要。",
"Noch nicht genug Gesprächsverlauf zum Zusammenfassen."
],
"고사양": [
"High-end",
"高スペック",
"高配置",
"Hohe Leistung"
],
"중사양": [
"Mid-range",
"中スペック",
"中配置",
"Mittlere Leistung"
],
"저사양": [
"Low-end",
"低スペック",
"低配置",
"Niedrige Leistung"
],
"내 PC: 시스템 메모리 {0}GB · 그래픽 메모리 {1}GB {2} → {3}": [
"This PC: system memory {0}GB · graphics memory {1}GB {2} → {3}",
"このPC: システムメモリ {0}GB · グラフィックメモリ {1}GB {2} → {3}",
"本机：系统内存 {0}GB · 显存 {1}GB {2} → {3}",
"Dieser PC: Arbeitsspeicher {0}GB · Grafikspeicher {1}GB {2} → {3}"
],
"추천 모델(상업 사용 가능): {0}": [
"Recommended models (commercial use allowed): {0}",
"推奨モデル（商用利用可）: {0}",
"推荐模型（可商用）：{0}",
"Empfohlene Modelle (kommerziell nutzbar): {0}"
],
"설치된 로컬 모델: {0}": [
"Installed local models: {0}",
"インストール済みローカルモデル: {0}",
"已安装的本地模型：{0}",
"Installierte lokale Modelle: {0}"
],
"로컬 AI 서버(Ollama)가 꺼져 있습니다. \"로컬 AI 설치해줘\"라고 하면 설치·실행까지 자동으로 합니다.": [
"The local AI server (Ollama) is off. Say \"install local AI\" and it will be installed and started automatically.",
"ローカルAIサーバー（Ollama）がオフです。「ローカルAIをインストールして」と言えば、インストールから起動まで自動で行います。",
"本地 AI 服务器（Ollama）未运行。说\"安装本地 AI\"即可自动安装并启动。",
"Der lokale KI-Server (Ollama) ist aus. Sagen Sie \"lokale KI installieren\", dann wird er automatisch installiert und gestartet."
],
"메모리 배분(최대 시스템 {0}% · 그래픽 {1}%):": [
"Memory allocation (max system {0}% · graphics {1}%):",
"メモリ配分（最大 システム{0}% · グラフィック{1}%）:",
"内存分配（最多 系统 {0}% · 显存 {1}%）：",
"Speicheraufteilung (max. System {0}% · Grafik {1}%):"
],
"메모리에 들어가지 않아 막음": [
"Blocked: does not fit in memory",
"メモリに収まらないためブロック",
"内存放不下，已阻止",
"Blockiert: passt nicht in den Speicher"
],
"{0}순위 {1}: 그래픽 {2}GB + 시스템 {3}GB · 문맥 {4}": [
"Priority {0} {1}: graphics {2}GB + system {3}GB · context {4}",
"優先{0} {1}: グラフィック {2}GB + システム {3}GB · コンテキスト {4}",
"第 {0} 位 {1}：显存 {2}GB + 系统 {3}GB · 上下文 {4}",
"Priorität {0} {1}: Grafik {2}GB + System {3}GB · Kontext {4}"
],
"쓸 때만 올림": [
"loaded only when used",
"使うときだけ読み込み",
"仅在使用时加载",
"nur bei Bedarf geladen"
],
"이 기능은 PC(허브)에서만 됩니다.": [
"This feature works only on the PC (hub).",
"この機能はPC（ハブ）でのみ使えます。",
"此功能仅在电脑（中枢）上可用。",
"Diese Funktion gibt es nur auf dem PC (Hub)."
],
"로컬 AI 시작 실패: {0}": [
"Local AI failed to start: {0}",
"ローカルAIの起動に失敗: {0}",
"本地 AI 启动失败：{0}",
"Start der lokalen KI fehlgeschlagen: {0}"
],
"대화 보관함 저장 실패: {0}": [
"Failed to save the chat archive: {0}",
"会話アーカイブの保存に失敗: {0}",
"保存对话存档失败：{0}",
"Speichern des Chat-Archivs fehlgeschlagen: {0}"
],
"로컬 AI 서버가 멈춰 다시 켰습니다.": [
"The local AI server stopped, so it was restarted.",
"ローカルAIサーバーが停止したため再起動しました。",
"本地 AI 服务器停止了，已重新启动。",
"Der lokale KI-Server war gestoppt und wurde neu gestartet."
],
"메모리가 계속 부족해 로컬 AI를 내렸습니다. 필요하면 다시 올립니다.": [
"Memory stayed low, so the local AI was unloaded. It will be loaded again when needed.",
"メモリ不足が続いたためローカルAIを解放しました。必要になれば再び読み込みます。",
"内存持续不足，已卸载本地 AI。需要时会重新加载。",
"Der Speicher blieb knapp, daher wurde die lokale KI entladen. Bei Bedarf wird sie wieder geladen."
],
"메모리가 부족해 뒤 순서 로컬 AI({0})를 내렸습니다.": [
"Memory was low, so the lower-priority local AI ({0}) was unloaded.",
"メモリ不足のため、優先順位の低いローカルAI（{0}）を解放しました。",
"内存不足，已卸载优先级较低的本地 AI（{0}）。",
"Speicher knapp, daher wurde die nachrangige lokale KI ({0}) entladen."
],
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
"이름 (예: 내 PC LM Studio)": [
"Name (e.g. My PC LM Studio)",
"名前（例: 自分のPCのLM Studio）",
"名称（例如：我的电脑 LM Studio）",
"Name (z. B. Mein PC LM Studio)"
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
],
"명령으로 알아듣지 못했습니다. 일반 대화는 채팅으로 보내 주세요.": [
"That was not understood as a command. Send ordinary conversation as chat.",
"コマンドとして認識できませんでした。通常の会話はチャットで送ってください。",
"没有识别为指令。普通对话请直接发送聊天。",
"Das wurde nicht als Befehl verstanden. Normale Unterhaltung bitte als Chat senden."
],
"명령으로 처리하다 문제가 있어 일반 대화로 진행합니다.": [
"There was a problem handling this as a command, so it continues as normal chat.",
"コマンド処理で問題があったため、通常の会話として進めます。",
"按指令处理时出现问题，改为普通对话继续。",
"Bei der Befehlsverarbeitung gab es ein Problem; es geht als normaler Chat weiter."
],
"키 모양으로 업체를 알 수 없습니다. \"업체이름 키 연동해줘\"라고 먼저 말한 뒤 붙여넣어 주세요.": [
"The provider cannot be told from the key format. Say \"업체이름 키 연동해줘\" (provider name + key) first, then paste.",
"キーの形式からプロバイダーを判別できません。先に「업체이름 키 연동해줘」（プロバイダー名＋キー連携）と言ってから貼り付けてください。",
"无法从密钥格式判断服务商。请先说“업체이름 키 연동해줘”（服务商名称＋密钥连接），再粘贴。",
"Der Anbieter lässt sich am Schlüsselformat nicht erkennen. Erst „업체이름 키 연동해줘“ (Anbietername + Schlüssel) sagen, dann einfügen."
],
"작업 {0}개를 멈췄습니다.": [
"Stopped {0} job(s).",
"作業 {0}件を停止しました。",
"已停止 {0} 个任务。",
"{0} Aufgabe(n) gestoppt."
],
"이미 업데이트 검색이 진행 중입니다. 남은 시간 약 {0}분.": [
"An update search is already running. About {0} min left.",
"更新の検索はすでに進行中です。残り約{0}分。",
"更新搜索已在进行中，大约还需 {0} 分钟。",
"Eine Update-Suche läuft bereits. Noch ca. {0} Min."
],
"업데이트 검색을 시작합니다. 최대 10분간 더 나은 무료 업체·조건을 찾고, 찾으면 바로 설치할게요. (끝나면 결과를 알려드립니다)": [
"Starting the update search. For up to 10 minutes it looks for better free providers and terms and installs them right away. (You get the result when it finishes.)",
"更新の検索を開始します。最大10分間、より良い無料プロバイダー・条件を探し、見つかればすぐに導入します。（終わったら結果をお知らせします）",
"开始搜索更新。最多 10 分钟内查找更好的免费服务商和条件，找到后立即安装。（完成后会告知结果）",
"Die Update-Suche startet. Bis zu 10 Minuten lang wird nach besseren kostenlosen Anbietern und Konditionen gesucht und sofort eingerichtet. (Das Ergebnis folgt am Ende.)"
],
"지금이 최신 버전입니다.": [
"You are on the latest version.",
"現在が最新バージョンです。",
"当前已是最新版本。",
"Dies ist die neueste Version."
],
"새 버전 {0}이 있습니다. 관리자 승인 후 설치합니다.": [
"Version {0} is available. It installs after admin approval.",
"新しいバージョン {0} があります。管理者の承認後にインストールします。",
"有新版本 {0}，将在管理员批准后安装。",
"Version {0} ist verfügbar. Die Installation erfolgt nach Freigabe durch den Administrator."
],
"프로젝트 연결은 PC(허브)에서 합니다. 설정 → 허브 연결에서 PC와 연결하면 휴대폰에서도 말로 할 수 있습니다.": [
"Projects are connected on the PC (hub). Pair with the PC under Settings → Hub connection and you can do it by chat from the phone too.",
"プロジェクトの接続はPC（ハブ）で行います。設定 → ハブ接続でPCと接続すれば、スマホからも言葉で操作できます。",
"项目连接在电脑（主机）上进行。在 设置 → 连接主机 与电脑配对后，手机上也能用对话操作。",
"Projekte werden am PC (Hub) verbunden. Nach der Kopplung unter Einstellungen → Hub-Verbindung geht das auch per Chat vom Handy."
],
"\"{0}\" 업체를 찾지 못했습니다. 키 화면의 업체 이름으로 말해 주세요.": [
"Provider \"{0}\" was not found. Use the provider name shown on the Keys screen.",
"「{0}」というプロバイダーが見つかりません。キー画面のプロバイダー名で言ってください。",
"未找到服务商“{0}”。请使用密钥页面上的服务商名称。",
"Anbieter „{0}“ nicht gefunden. Bitte den Namen aus dem Schlüssel-Bereich verwenden."
],
"날짜를 읽지 못했습니다. 2027-01-31 형식으로 말해 주세요.": [
"Could not read the date. Use the format 2027-01-31.",
"日付を読み取れませんでした。2027-01-31 の形式で言ってください。",
"无法识别日期。请使用 2027-01-31 这样的格式。",
"Das Datum war nicht lesbar. Bitte im Format 2027-01-31 angeben."
],
"{0} 키 만료일을 지웠습니다.": [
"Removed the key expiry date for {0}.",
"{0} のキー有効期限を削除しました。",
"已删除 {0} 的密钥到期日。",
"Ablaufdatum des Schlüssels für {0} entfernt."
],
"{0} 키 만료일을 {1} 로 등록했습니다. 7일 전부터 경고합니다.": [
"Key expiry for {0} set to {1}. Warnings start 7 days before.",
"{0} のキー有効期限を {1} に登録しました。7日前から警告します。",
"已将 {0} 的密钥到期日设为 {1}，提前 7 天开始提醒。",
"Ablaufdatum des Schlüssels für {0} auf {1} gesetzt. Warnungen beginnen 7 Tage vorher."
],
"Qwen 최신버전을 연결하는 중…": [
"Connecting the latest Qwen…",
"Qwen 最新版を接続中…",
"正在连接最新版 Qwen…",
"Neueste Qwen-Version wird verbunden…"
],
"오프라인·로컬 AI 연결은 PC(윈도우)에서만 됩니다. 휴대폰은 PC(허브)와 연결하면 PC의 로컬 모델을 그대로 쓸 수 있어요.": [
"Offline/local AI can only be connected on the PC (Windows). A phone paired with the PC (hub) can use the PC's local models as they are.",
"オフライン・ローカルAIの接続はPC（Windows）でのみ可能です。スマホはPC（ハブ）と接続すればPCのローカルモデルをそのまま使えます。",
"离线/本地 AI 只能在电脑（Windows）上连接。手机与电脑（主机）配对后即可直接使用电脑上的本地模型。",
"Offline-/lokale KI lässt sich nur am PC (Windows) verbinden. Ein mit dem PC (Hub) gekoppeltes Handy nutzt dessen lokale Modelle direkt mit."
],
"이 PC에서 돌고 있는 로컬 AI를 찾는 중… (LM Studio·llama.cpp·Jan·GPT4All·vLLM 등)": [
"Looking for local AI running on this PC… (LM Studio, llama.cpp, Jan, GPT4All, vLLM, etc.)",
"このPCで動いているローカルAIを検索中…（LM Studio・llama.cpp・Jan・GPT4All・vLLM など）",
"正在查找本机运行的本地 AI…（LM Studio·llama.cpp·Jan·GPT4All·vLLM 等）",
"Suche nach lokaler KI auf diesem PC… (LM Studio, llama.cpp, Jan, GPT4All, vLLM usw.)"
],
"실행 중인 로컬 AI를 찾지 못했습니다. LM Studio(1234)·llama.cpp(8080) 같은 서버를 먼저 켠 뒤 다시 말해 주세요.": [
"No running local AI was found. Start a server such as LM Studio (1234) or llama.cpp (8080) first, then ask again.",
"実行中のローカルAIが見つかりませんでした。LM Studio(1234)・llama.cpp(8080) などのサーバーを起動してから、もう一度言ってください。",
"没有找到正在运行的本地 AI。请先启动 LM Studio(1234)、llama.cpp(8080) 等服务，然后再说一次。",
"Keine laufende lokale KI gefunden. Bitte zuerst einen Server wie LM Studio (1234) oder llama.cpp (8080) starten und es erneut versuchen."
],
"로컬 AI {0}곳을 연결했습니다. 키 없이 바로 쓸 수 있어요.\n{1}": [
"Connected {0} local AI server(s). Ready to use without a key.\n{1}",
"ローカルAI {0}件を接続しました。キーなしですぐに使えます。\n{1}",
"已连接 {0} 个本地 AI，无需密钥即可使用。\n{1}",
"{0} lokale KI-Server verbunden. Ohne Schlüssel sofort nutzbar.\n{1}"
],
"{0}는 PC(허브)에 설치합니다. 휴대폰을 허브와 연결하면 여기서 말해도 PC에서 설치됩니다.": [
"{0} is installed on the PC (hub). Once the phone is paired with the hub, asking here installs it on the PC.",
"{0} はPC（ハブ）にインストールします。スマホをハブと接続すれば、ここで言ってもPCにインストールされます。",
"{0} 安装在电脑（主机）上。手机与主机配对后，在这里说也会在电脑上安装。",
"{0} wird auf dem PC (Hub) installiert. Ist das Handy mit dem Hub gekoppelt, genügt die Anweisung hier."
],
"{0}는 키 없이 이미 연결되어 있습니다.": [
"{0} is already connected without a key.",
"{0} はキーなしですでに接続されています。",
"{0} 已无需密钥连接。",
"{0} ist bereits ohne Schlüssel verbunden."
],
"{0} 키 발급 페이지를 엽니다. 키를 복사해서 여기에 붙여넣기만 하면 자동으로 저장·확인합니다.": [
"Opening the key page for {0}. Copy the key and paste it here; it is saved and verified automatically.",
"{0} のキー発行ページを開きます。キーをコピーしてここに貼り付けるだけで、自動で保存・確認します。",
"正在打开 {0} 的密钥申请页面。复制密钥并粘贴到这里，即可自动保存并验证。",
"Die Schlüsselseite von {0} wird geöffnet. Schlüssel kopieren und hier einfügen – er wird automatisch gespeichert und geprüft."
],
"{0}에 명령을 보냅니다.": [
"Sending the command to {0}.",
"{0} にコマンドを送ります。",
"正在向 {0} 发送指令。",
"Befehl wird an {0} gesendet."
],
"계정·로그인 연결은 이렇게 합니다. 본인 확인(로그인 승인)만 직접 해주시면 나머지는 자동이에요.": [
"Here is how account and sign-in connections work. You only confirm your identity (approve the sign-in); the rest is automatic.",
"アカウント・ログインの連携は次のとおりです。本人確認（ログインの承認）だけご自身で行えば、あとは自動です。",
"账号和登录的连接方式如下。您只需完成本人确认（批准登录），其余自动完成。",
"So funktionieren Konto- und Anmeldeverbindungen. Sie bestätigen nur Ihre Identität (Anmeldung freigeben), der Rest läuft automatisch."
],
"· 클로드·제미나이·코덱스: \"클로드 연동해줘\"라고 하면 로그인 창을 열어 드려요. 창에서 로그인만 하면 끝.": [
"· Claude, Gemini, Codex: say \"클로드 연동해줘\" and a sign-in window opens. Sign in there and you are done.",
"· Claude・Gemini・Codex: 「클로드 연동해줘」と言うとログイン画面を開きます。そこでログインするだけで完了。",
"· Claude·Gemini·Codex：说“클로드 연동해줘”就会打开登录窗口，在窗口中登录即可。",
"· Claude, Gemini, Codex: „클로드 연동해줘“ sagen, dann öffnet sich ein Anmeldefenster. Dort anmelden, fertig."
],
"· 구글·네이버·카카오 로그인이 필요한 서비스: 연결할 때 로그인 창을 열어 드리니, 본인 확인만 하면 됩니다.": [
"· Services that need a Google, Naver or Kakao sign-in: a sign-in window opens when connecting; just confirm your identity.",
"· Google・Naver・Kakao ログインが必要なサービス: 接続時にログイン画面を開くので、本人確認だけ行ってください。",
"· 需要 Google·Naver·Kakao 登录的服务：连接时会打开登录窗口，只需完成本人确认。",
"· Dienste mit Google-, Naver- oder Kakao-Anmeldung: Beim Verbinden öffnet sich ein Anmeldefenster; nur die Identität bestätigen."
],
"· API 키만 있으면 되는 곳: \"업체이름 API 연동해줘\" → 키 발급 페이지를 열고, 받은 키를 여기에 붙여넣으면 자동 저장·확인돼요.": [
"· Providers that only need an API key: \"업체이름 API 연동해줘\" → the key page opens; paste the key here and it is saved and verified automatically.",
"· APIキーだけで使えるところ: 「업체이름 API 연동해줘」→ キー発行ページを開き、受け取ったキーをここに貼り付けると自動で保存・確認されます。",
"· 只需 API 密钥的服务商：“업체이름 API 연동해줘” → 打开密钥申请页面，把拿到的密钥粘贴到这里即可自动保存并验证。",
"· Anbieter, die nur einen API-Schlüssel brauchen: „업체이름 API 연동해줘“ → die Schlüsselseite öffnet sich; Schlüssel hier einfügen, er wird automatisch gespeichert und geprüft."
],
"어떤 걸 연결할지 말씀만 주세요. 중간에 막히면 어디서 막혔는지 알려드리고 바로 다음 단계를 안내할게요.": [
"Just say what to connect. If something gets stuck, you are told where and guided to the next step right away.",
"何を接続するか言うだけで大丈夫です。途中で止まったら、どこで止まったかをお伝えし、すぐ次の手順を案内します。",
"只需告诉我要连接什么。如果中途卡住，会告诉您卡在哪里并立即引导下一步。",
"Sagen Sie einfach, was verbunden werden soll. Wenn es hakt, erfahren Sie wo und bekommen sofort den nächsten Schritt."
],
"무엇을 연결할까요? 말만 하면 설치부터 연결까지 제가 알아서 할게요.": [
"What should be connected? Just say it and everything from installation to connection is handled.",
"何を接続しますか？言うだけで、インストールから接続まで自動で行います。",
"要连接什么？只要说一声，从安装到连接都会自动完成。",
"Was soll verbunden werden? Einfach sagen – von der Installation bis zur Verbindung wird alles erledigt."
],
"· AI 연동: \"클로드 연동해줘\" · \"제미나이 연동해줘\" · \"코덱스 연동해줘\"": [
"· Connect an AI: \"클로드 연동해줘\" (Claude) · \"제미나이 연동해줘\" (Gemini) · \"코덱스 연동해줘\" (Codex)",
"· AI連携: 「클로드 연동해줘」（Claude）·「제미나이 연동해줘」（Gemini）·「코덱스 연동해줘」（Codex）",
"· 连接 AI：“클로드 연동해줘”（Claude）·“제미나이 연동해줘”（Gemini）·“코덱스 연동해줘”（Codex）",
"· KI verbinden: „클로드 연동해줘“ (Claude) · „제미나이 연동해줘“ (Gemini) · „코덱스 연동해줘“ (Codex)"
],
"· API 키 업체: \"{0} API 연동해줘\" → 키 발급 페이지를 열어드려요 (예: {1} …)": [
"· API key providers: \"{0} API 연동해줘\" → opens the key page (e.g. {1} …)",
"· APIキーのプロバイダー: 「{0} API 연동해줘」→ キー発行ページを開きます（例: {1} …）",
"· API 密钥服务商：“{0} API 연동해줘” → 打开密钥申请页面（例如：{1} …）",
"· API-Schlüssel-Anbieter: „{0} API 연동해줘“ → öffnet die Schlüsselseite (z. B. {1} …)"
],
"· API 키 업체: \"업체이름 API 연동해줘\" → 키 발급 페이지를 열어드려요": [
"· API key providers: \"업체이름 API 연동해줘\" → opens the key page",
"· APIキーのプロバイダー: 「업체이름 API 연동해줘」→ キー発行ページを開きます",
"· API 密钥服务商：“업체이름 API 연동해줘” → 打开密钥申请页面",
"· API-Schlüssel-Anbieter: „업체이름 API 연동해줘“ → öffnet die Schlüsselseite"
],
"· 오프라인·로컬 AI: \"오프라인 AI 연결해줘\" → LM Studio·llama.cpp 자동 감지·연결": [
"· Offline/local AI: \"오프라인 AI 연결해줘\" → detects and connects LM Studio, llama.cpp automatically",
"· オフライン・ローカルAI: 「오프라인 AI 연결해줘」→ LM Studio・llama.cpp を自動検出・接続",
"· 离线/本地 AI：“오프라인 AI 연결해줘” → 自动检测并连接 LM Studio·llama.cpp",
"· Offline-/lokale KI: „오프라인 AI 연결해줘“ → erkennt und verbindet LM Studio, llama.cpp automatisch"
],
"· 프로젝트: \"프로젝트 연결해줘\" 또는 \"D:\\PROJECT\\이름 연결해줘\"": [
"· Projects: \"프로젝트 연결해줘\" or \"D:\\PROJECT\\name 연결해줘\"",
"· プロジェクト: 「프로젝트 연결해줘」または「D:\\PROJECT\\名前 연결해줘」",
"· 项目：“프로젝트 연결해줘”或“D:\\PROJECT\\名称 연결해줘”",
"· Projekte: „프로젝트 연결해줘“ oder „D:\\PROJECT\\Name 연결해줘“"
],
"· 오프라인 AI·프로젝트 연결은 PC(허브)에서 돼요. 설정 → 허브 연결로 PC와 이으면 여기서 말해도 PC에서 연결됩니다.": [
"· Offline AI and projects are connected on the PC (hub). Pair with the PC under Settings → Hub connection and asking here connects them on the PC.",
"· オフラインAI・プロジェクトの接続はPC（ハブ）で行います。設定 → ハブ接続でPCとつなげば、ここで言ってもPCで接続されます。",
"· 离线 AI 和项目在电脑（主机）上连接。通过 设置 → 连接主机 与电脑配对后，在这里说也会在电脑上连接。",
"· Offline-KI und Projekte werden am PC (Hub) verbunden. Nach der Kopplung unter Einstellungen → Hub-Verbindung genügt die Anweisung hier."
],
"연결이 자동으로 안 되면 어디서 막혔는지 알려드리고, 쉬운 다음 단계를 바로 안내할게요.": [
"If a connection cannot be made automatically, you are told where it got stuck and given an easy next step right away.",
"自動で接続できない場合は、どこで止まったかをお伝えし、簡単な次の手順をすぐに案内します。",
"如果无法自动连接，会告诉您卡在哪里，并立即给出简单的下一步。",
"Klappt eine Verbindung nicht automatisch, erfahren Sie, wo es hakt, und bekommen sofort einen einfachen nächsten Schritt."
],
"폴더가 없습니다: {0}": [
"Folder not found: {0}",
"フォルダーがありません: {0}",
"文件夹不存在：{0}",
"Ordner nicht gefunden: {0}"
],
"{0} 프로젝트를 연결했습니다. \"@{0} 할 일\"처럼 말하면 바로 명령합니다.": [
"Project {0} connected. Say \"@{0} task\" to command it right away.",
"{0} プロジェクトを接続しました。「@{0} 作業」のように言うとすぐに指示します。",
"已连接项目 {0}。说“@{0} 任务”即可立即下达指令。",
"Projekt {0} verbunden. Mit „@{0} Aufgabe“ lässt es sich sofort steuern."
],
"프로젝트 폴더를 찾는 중…": [
"Looking for project folders…",
"プロジェクトフォルダーを検索中…",
"正在查找项目文件夹…",
"Projektordner werden gesucht…"
],
"프로젝트를 찾지 못했습니다. \"D:\\PROJECT\\이름 연결해줘\"처럼 폴더를 알려 주세요.": [
"No projects were found. Name the folder, e.g. \"D:\\PROJECT\\name 연결해줘\".",
"プロジェクトが見つかりませんでした。「D:\\PROJECT\\名前 연결해줘」のようにフォルダーを教えてください。",
"没有找到项目。请像“D:\\PROJECT\\名称 연결해줘”这样告诉我文件夹。",
"Keine Projekte gefunden. Bitte den Ordner nennen, z. B. „D:\\PROJECT\\Name 연결해줘“."
],
"{0}개 프로젝트를 연결했습니다: {1}\n\"@이름 할 일\"처럼 말하면 바로 명령합니다.": [
"Connected {0} project(s): {1}\nSay \"@name task\" to command one right away.",
"{0}件のプロジェクトを接続しました: {1}\n「@名前 作業」のように言うとすぐに指示します。",
"已连接 {0} 个项目：{1}\n说“@名称 任务”即可立即下达指令。",
"{0} Projekt(e) verbunden: {1}\nMit „@Name Aufgabe“ lässt sich eines sofort steuern."
],
"AI 전환을 자동으로 바꿨습니다. 토큰이 부족하거나 멈추면 가장 잘하는 다음 AI로 자동 인계됩니다.": [
"AI switching is now automatic. When tokens run low or an AI stalls, the next best AI takes over automatically.",
"AIの切替を自動にしました。トークンが不足したり止まったりすると、次に優れたAIへ自動で引き継ぎます。",
"已将 AI 切换改为自动。额度不足或中断时，会自动交给下一个最合适的 AI。",
"Der KI-Wechsel ist jetzt automatisch. Werden Tokens knapp oder stockt eine KI, übernimmt automatisch die nächstbeste."
],
"AI 전환을 수동으로 바꿨습니다. 고른 AI를 먼저 쓰되, 그 AI가 멈추면 작업이 끊기지 않게 다음 AI로 넘어갑니다.": [
"AI switching is now manual. The chosen AI is used first, but if it stalls the next AI takes over so work never stops.",
"AIの切替を手動にしました。選んだAIを優先しますが、止まった場合は作業が途切れないよう次のAIに移ります。",
"已将 AI 切换改为手动。优先使用所选 AI，但它中断时会转到下一个 AI，保证任务不中断。",
"Der KI-Wechsel ist jetzt manuell. Die gewählte KI wird zuerst genutzt; stockt sie, übernimmt die nächste, damit die Arbeit nicht abbricht."
],
"전환 순서를 {0} 로 정했습니다. 이 순서가 자동 능력순위보다 먼저 적용됩니다.": [
"Switch order set to {0}. This order takes precedence over the automatic ranking.",
"切替の順序を {0} に設定しました。この順序が自動の能力順位より優先されます。",
"已将切换顺序设为 {0}。该顺序优先于自动能力排名。",
"Wechselreihenfolge auf {0} festgelegt. Sie hat Vorrang vor der automatischen Rangfolge."
],
"메인 채팅 AI를 {0}로 설정했습니다(수동). 그래도 멈추면 다음 AI로 자동 인계됩니다.": [
"Main chat AI set to {0} (manual). If it stalls, the next AI still takes over automatically.",
"メインチャットAIを {0} に設定しました（手動）。それでも止まった場合は次のAIへ自動で引き継ぎます。",
"已将主聊天 AI 设为 {0}（手动）。如果它中断，仍会自动交给下一个 AI。",
"Haupt-Chat-KI auf {0} gesetzt (manuell). Stockt sie, übernimmt trotzdem automatisch die nächste KI."
],
"테마는 1~{0}번이 있습니다.": [
"Themes are numbered 1 to {0}.",
"テーマは 1〜{0} 番まであります。",
"主题编号为 1~{0}。",
"Es gibt die Designs 1 bis {0}."
],
"테마를 {0}(으)로 바꿨습니다.": [
"Theme changed to {0}.",
"テーマを {0} に変更しました。",
"已将主题改为 {0}。",
"Design auf {0} geändert."
],
"글자 크기 {0}%": [
"Font size {0}%",
"文字サイズ {0}%",
"字体大小 {0}%",
"Schriftgröße {0} %"
],
"개인정보 차단을 켰습니다. 로컬·관리자 승인 업체 외에는 전부 가립니다. 메이저3(Claude·ChatGPT·Gemini)로 원문을 보낼 때도 매번 동의를 받습니다.": [
"Personal-data blocking is on. Everything is masked except for local AI and admin-approved providers. Sending originals to the big three (Claude, ChatGPT, Gemini) also asks for consent every time.",
"個人情報ブロックをオンにしました。ローカル・管理者承認のプロバイダー以外はすべてマスクします。主要3社（Claude・ChatGPT・Gemini）へ原文を送る時も毎回同意を求めます。",
"已开启个人信息屏蔽。除本地和管理员批准的服务商外全部遮蔽。向三大厂商（Claude·ChatGPT·Gemini）发送原文时也每次征求同意。",
"Die Sperre für persönliche Daten ist an. Außer bei lokaler KI und freigegebenen Anbietern wird alles maskiert. Auch beim Senden von Originalen an die großen drei (Claude, ChatGPT, Gemini) wird jedes Mal um Zustimmung gebeten."
],
"개인정보 차단을 껐습니다. 개인정보는 메이저3(Claude·ChatGPT·Gemini)로만 원문이 가고, 그 밖의 무료·외부 업체에는 여전히 가립니다.": [
"Personal-data blocking is off. Personal data goes in original form only to the big three (Claude, ChatGPT, Gemini); it stays masked for all other free and external providers.",
"個人情報ブロックをオフにしました。個人情報の原文は主要3社（Claude・ChatGPT・Gemini）にのみ送られ、その他の無料・外部プロバイダーには引き続きマスクします。",
"已关闭个人信息屏蔽。个人信息原文只发送给三大厂商（Claude·ChatGPT·Gemini），对其他免费和外部服务商仍然遮蔽。",
"Die Sperre für persönliche Daten ist aus. Persönliche Daten gehen im Original nur an die großen drei (Claude, ChatGPT, Gemini); für alle anderen kostenlosen und externen Anbieter bleiben sie maskiert."
],
"프로젝트 코드·개발 방식 보호를 켰습니다. 코드가 들어있는 대화는 로컬 AI·관리자 승인 업체로만 가고, 외부 AI(메이저3 포함)로는 보내지 않습니다.": [
"Project code protection is on. Conversations containing code go only to local AI and admin-approved providers, never to external AIs (including the big three).",
"プロジェクトのコード・開発手法の保護をオンにしました。コードを含む会話はローカルAI・管理者承認のプロバイダーにのみ送り、外部AI（主要3社を含む）には送りません。",
"已开启项目代码和开发方式保护。包含代码的对话只发送给本地 AI 和管理员批准的服务商，不会发送给外部 AI（包括三大厂商）。",
"Der Schutz für Projektcode ist an. Unterhaltungen mit Code gehen nur an lokale KI und freigegebene Anbieter, nie an externe KIs (auch nicht an die großen drei)."
],
"코드 보호를 껐습니다. 코드도 다른 대화와 똑같이 처리됩니다(개인정보 차단 규칙은 그대로).": [
"Code protection is off. Code is handled like any other conversation (personal-data blocking still applies).",
"コード保護をオフにしました。コードも他の会話と同じように扱います（個人情報ブロックの規則はそのまま）。",
"已关闭代码保护。代码与其他对话同样处理（个人信息屏蔽规则不变）。",
"Der Code-Schutz ist aus. Code wird wie jede andere Unterhaltung behandelt (die Sperre für persönliche Daten gilt weiter)."
],
"데이터 지역을 한국/유럽/미국/일본/중국 중에서 정하거나 \"데이터 지역 제한없음\"이라고 말해 주세요.": [
"Choose a data region from Korea/Europe/USA/Japan/China, or say \"데이터 지역 제한없음\" (no restriction).",
"データ地域を韓国/ヨーロッパ/アメリカ/日本/中国から選ぶか、「데이터 지역 제한없음」（制限なし）と言ってください。",
"请在 韩国/欧洲/美国/日本/中国 中选择数据区域，或说“데이터 지역 제한없음”（不限）。",
"Wählen Sie eine Datenregion aus Korea/Europa/USA/Japan/China oder sagen Sie „데이터 지역 제한없음“ (keine Einschränkung)."
],
"데이터 지역 제한을 껐습니다(모든 업체 사용).": [
"Data region restriction is off (all providers are used).",
"データ地域の制限をオフにしました（すべてのプロバイダーを使用）。",
"已关闭数据区域限制（使用所有服务商）。",
"Die Einschränkung der Datenregion ist aus (alle Anbieter werden genutzt)."
],
"데이터를 {0} 지역(과 글로벌) 업체로만 보냅니다. 그 밖의 해외 업체는 건너뜁니다.": [
"Data is sent only to providers in {0} (and global ones). Other foreign providers are skipped.",
"データは {0} 地域（とグローバル）のプロバイダーにのみ送ります。その他の海外プロバイダーはスキップします。",
"数据只发送给 {0} 区域（及全球）的服务商，其他海外服务商会被跳过。",
"Daten gehen nur an Anbieter in {0} (und globale). Andere ausländische Anbieter werden übersprungen."
],
"시간대를 \"시간대 서울\" 또는 \"시간대 +9\"처럼 말해 주세요.": [
"Say the time zone like \"시간대 서울\" or \"시간대 +9\".",
"タイムゾーンは「시간대 서울」または「시간대 +9」のように言ってください。",
"请像“시간대 서울”或“시간대 +9”这样说出时区。",
"Die Zeitzone bitte wie „시간대 서울“ oder „시간대 +9“ angeben."
],
"시간대를 UTC{0}{1}:{2}(으)로 맞췄습니다. 예산은 이 시간대 자정에 초기화됩니다.": [
"Time zone set to UTC{0}{1}:{2}. Budgets reset at midnight in this time zone.",
"タイムゾーンを UTC{0}{1}:{2} に設定しました。予算はこのタイムゾーンの午前0時にリセットされます。",
"已将时区设为 UTC{0}{1}:{2}。预算在该时区的午夜重置。",
"Zeitzone auf UTC{0}{1}:{2} gesetzt. Budgets werden um Mitternacht dieser Zeitzone zurückgesetzt."
],
"허브 PC에 연결하지 못했습니다. PC에서 ROYALBOSS가 켜져 있는지 확인하세요.": [
"Could not reach the hub PC. Check that ROYALBOSS is running on the PC.",
"ハブPCに接続できませんでした。PCでROYALBOSSが起動しているか確認してください。",
"无法连接主机电脑。请确认电脑上的 ROYALBOSS 已启动。",
"Der Hub-PC ist nicht erreichbar. Prüfen Sie, ob ROYALBOSS auf dem PC läuft."
],
" → 다음: {0}": [
" → next: {0}",
" → 次: {0}",
" → 下一个：{0}",
" → danach: {0}"
],
"\n전환 기준: 사용량 {0}%": [
"\nSwitch threshold: {0}% usage",
"\n切替の基準: 使用量 {0}%",
"\n切换阈值：用量 {0}%",
"\nWechselschwelle: {0} % Nutzung"
],
"\nClaude Code 사용량: {0}%": [
"\nClaude Code usage: {0}%",
"\nClaude Code 使用量: {0}%",
"\nClaude Code 用量：{0}%",
"\nClaude-Code-Nutzung: {0} %"
],
"\n설치된 CLI: {0}": [
"\nInstalled CLIs: {0}",
"\nインストール済みCLI: {0}",
"\n已安装的 CLI：{0}",
"\nInstallierte CLIs: {0}"
],
"\n실행 중 작업: {0}개 · 연결된 프로젝트 {1}개": [
"\nRunning jobs: {0} · connected projects: {1}",
"\n実行中の作業: {0}件 · 接続済みプロジェクト {1}件",
"\n运行中的任务：{0} 个 · 已连接项目 {1} 个",
"\nLaufende Aufgaben: {0} · verbundene Projekte: {1}"
],
"\n관리 서버: {0}": [
"\nAdmin server: {0}",
"\n管理サーバー: {0}",
"\n管理服务器：{0}",
"\nVerwaltungsserver: {0}"
],
"이렇게 말하면 됩니다.\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘\n· 그록 API 연동해줘 → 열린 페이지에서 키 복사 → 여기에 붙여넣기\n· 프로젝트 연결해줘 / D:\\PROJECT\\이름 연결해줘\n· @프로젝트이름 할 일  (예: @shop 결제 버그 고쳐줘)\n· 상태 · 멈춰 · 업데이트 · 테마 3 · 글자 크게 · 영어로 바꿔 · 대화 지우기\n· /fusion 질문 → 여러 AI 답을 합쳐서": [
"Say it like this (commands are recognized in Korean; the meaning is in brackets).\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘 (connect Claude / Gemini / Codex)\n· 그록 API 연동해줘 (connect the Grok API) → copy the key on the page that opens → paste it here\n· 프로젝트 연결해줘 (connect projects) / D:\\PROJECT\\name 연결해줘\n· @project task  (e.g. @shop fix the payment bug)\n· status · 멈춰 (stop) · 업데이트 (update) · theme 3 · 글자 크게 (bigger text) · 한국어로 바꿔 (switch to Korean) · /clear\n· /fusion question → combines answers from several AIs",
"次のように言ってください（コマンドは韓国語で認識されます。かっこ内は意味）。\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘（Claude / Gemini / Codex を連携）\n· 그록 API 연동해줘（Grok API を連携）→ 開いたページでキーをコピー → ここに貼り付け\n· 프로젝트 연결해줘（プロジェクトを接続）/ D:\\PROJECT\\名前 연결해줘\n· @プロジェクト名 作業（例: @shop 決済バグを直して）\n· status · 멈춰（停止）· 업데이트（更新）· theme 3 · 글자 크게（文字を大きく）· 한국어로 바꿔（韓国語に切替）· /clear\n· /fusion 質問 → 複数のAIの回答を統合",
"请这样说（指令以韩语识别，括号内为含义）。\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘（连接 Claude / Gemini / Codex）\n· 그록 API 연동해줘（连接 Grok API）→ 在打开的页面复制密钥 → 粘贴到这里\n· 프로젝트 연결해줘（连接项目）/ D:\\PROJECT\\名称 연결해줘\n· @项目名 任务（例如：@shop 修复支付问题）\n· status · 멈춰（停止）· 업데이트（更新）· theme 3 · 글자 크게（放大文字）· 한국어로 바꿔（切换为韩语）· /clear\n· /fusion 问题 → 合并多个 AI 的回答",
"So geht es (Befehle werden auf Koreanisch erkannt; die Bedeutung steht in Klammern).\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘 (Claude / Gemini / Codex verbinden)\n· 그록 API 연동해줘 (Grok-API verbinden) → Schlüssel auf der geöffneten Seite kopieren → hier einfügen\n· 프로젝트 연결해줘 (Projekte verbinden) / D:\\PROJECT\\Name 연결해줘\n· @Projekt Aufgabe  (z. B. @shop Zahlungsfehler beheben)\n· status · 멈춰 (Stopp) · 업데이트 (Update) · theme 3 · 글자 크게 (größere Schrift) · 한국어로 바꿔 (auf Koreanisch umstellen) · /clear\n· /fusion Frage → kombiniert Antworten mehrerer KIs"
],
"지금 대화 AI: {0}": [
"Current chat AI: {0}",
"現在の会話AI: {0}",
"当前对话 AI：{0}",
"Aktuelle Chat-KI: {0}"
],
"· {0}: {1}": [
"· {0}: {1}",
"· {0}: {1}",
"· {0}：{1}",
"· {0}: {1}"
],
"모델 확인 중": [
"checking models",
"モデルを確認中",
"正在确认模型",
"Modelle werden geprüft"
],
"{0}개 모델 ({1})": [
"{0} model(s) ({1})",
"{0}モデル（{1}）",
"{0} 个模型（{1}）",
"{0} Modell(e) ({1})"
],
"[{0} 키를 붙여넣음 · 보안 저장소에만 보관]": [
"[Pasted the {0} key · kept only in secure storage]",
"[{0} のキーを貼り付け · セキュアストレージにのみ保管]",
"[已粘贴 {0} 密钥 · 仅保存在安全存储中]",
"[{0}-Schlüssel eingefügt · nur im sicheren Speicher abgelegt]"
],
"그룹 업데이트 실패: {0}": [
"Group update failed: {0}",
"グループ更新に失敗: {0}",
"群组更新失败：{0}",
"Gruppen-Update fehlgeschlagen: {0}"
],
"게이트웨이 시작 실패: {0}": [
"Gateway failed to start: {0}",
"ゲートウェイの起動に失敗: {0}",
"网关启动失败：{0}",
"Gateway-Start fehlgeschlagen: {0}"
],
"연결 코드 형식이 아닙니다": [
"This is not a pairing code",
"接続コードの形式ではありません",
"这不是配对码的格式",
"Das ist kein Kopplungscode"
],
"허브를 확인하지 못했습니다 (같은 와이파이인지, PC에서 휴대폰 연결 허용이 켜져 있는지 확인)": [
"Could not verify the hub (check that both are on the same Wi-Fi and that phone connections are allowed on the PC)",
"ハブを確認できませんでした（同じWi-Fiか、PCでスマホ接続の許可がオンか確認）",
"无法确认主机（请检查是否在同一 Wi-Fi，以及电脑上是否已允许手机连接）",
"Hub konnte nicht bestätigt werden (gleiches WLAN? Handy-Verbindungen am PC erlaubt?)"
],
"허브에 연결했습니다": [
"Connected to the hub",
"ハブに接続しました",
"已连接到主机",
"Mit dem Hub verbunden"
],
"저장된 대화·프로젝트 복구 실패: {0}": [
"Could not restore saved chats and projects: {0}",
"保存された会話・プロジェクトの復元に失敗: {0}",
"恢复已保存的对话和项目失败：{0}",
"Gespeicherte Chats und Projekte konnten nicht wiederhergestellt werden: {0}"
],
"관리자가 이 앱을 잠갔습니다. 관리자에게 잠금 해제를 요청하세요.": [
"The admin has locked this app. Ask the admin to unlock it.",
"管理者がこのアプリをロックしました。管理者にロック解除を依頼してください。",
"管理员已锁定此应用。请联系管理员解锁。",
"Der Administrator hat diese App gesperrt. Bitte um Entsperrung bitten."
],
"오류: {0}": [
"Error: {0}",
"エラー: {0}",
"错误：{0}",
"Fehler: {0}"
],
"개인정보 {0}건({1})을 가리고 {2}에 보냈습니다.": [
"Masked {0} personal data item(s) ({1}) before sending to {2}.",
"個人情報 {0}件（{1}）をマスクして {2} に送信しました。",
"已遮蔽 {0} 项个人信息（{1}）后发送给 {2}。",
"{0} persönliche Angabe(n) ({1}) maskiert und an {2} gesendet."
],
"{0} · {1} · {2}초": [
"{0} · {1} · {2} s",
"{0} · {1} · {2}秒",
"{0} · {1} · {2} 秒",
"{0} · {1} · {2} s"
],
"음악": [
"music",
"音楽",
"音乐",
"Musik"
],
"3D 모델": [
"3D model",
"3Dモデル",
"3D 模型",
"3D-Modell"
],
"무엇을 {0}(으)로 만들까요? 예: \"고양이 {0} 만들어줘\"": [
"What should be made as {0}? Example: \"고양이 {0} 만들어줘\" (make a cat {0})",
"何を{0}として作りますか？例: 「고양이 {0} 만들어줘」（猫の{0}を作って）",
"要把什么做成{0}？例如：“고양이 {0} 만들어줘”（做一个猫的{0}）",
"Was soll als {0} entstehen? Beispiel: „고양이 {0} 만들어줘“ (Katze als {0})"
],
"프로젝트 코드로 보이는 내용은 외부 생성 AI로 보내지 않습니다(코드 보호). 설정에서 끌 수 있어요.": [
"Content that looks like project code is not sent to external generation AIs (code protection). You can turn this off in Settings.",
"プロジェクトのコードと思われる内容は外部の生成AIに送りません（コード保護）。設定でオフにできます。",
"看起来像项目代码的内容不会发送给外部生成 AI（代码保护）。可在设置中关闭。",
"Inhalte, die wie Projektcode aussehen, gehen nicht an externe Generierungs-KIs (Code-Schutz). In den Einstellungen abschaltbar."
],
"개인정보({0})는 가린 뒤 생성합니다.": [
"Personal data ({0}) is masked before generating.",
"個人情報（{0}）はマスクしてから生成します。",
"个人信息（{0}）会在遮蔽后再生成。",
"Persönliche Daten ({0}) werden vor dem Erzeugen maskiert."
],
"{0} 만드는 중… (\"{1}\")": [
"Making {0}… (\"{1}\")",
"{0}を作成中…（「{1}」）",
"正在生成{0}…（“{1}”）",
"{0} wird erzeugt… („{1}“)"
],
"완성! {0}로 만들었어요:\n{1}": [
"Done! Made with {0}:\n{1}",
"完成！{0} で作りました:\n{1}",
"完成！使用 {0} 生成：\n{1}",
"Fertig! Erstellt mit {0}:\n{1}"
],
"완성! {0}로 만들었어요 (약 {1}KB). 결과 화면에서 저장/다운로드할 수 있어요.": [
"Done! Made with {0} (about {1} KB). Save or download it from the result view.",
"完成！{0} で作りました（約{1}KB）。結果画面で保存・ダウンロードできます。",
"完成！使用 {0} 生成（约 {1}KB）。可在结果页面保存或下载。",
"Fertig! Erstellt mit {0} (ca. {1} KB). In der Ergebnisansicht speichern oder herunterladen."
],
"{0}을 직접 API 키로 연결했습니다.": [
"{0} connected directly with an API key.",
"{0} をAPIキーで直接接続しました。",
"已通过 API 密钥直接连接 {0}。",
"{0} direkt per API-Schlüssel verbunden."
],
"{0}을 이 PC의 Ollama로 연결했습니다. 키 없이 바로 쓸 수 있어요.": [
"{0} connected through Ollama on this PC. Ready to use without a key.",
"{0} をこのPCのOllamaで接続しました。キーなしですぐに使えます。",
"已通过本机的 Ollama 连接 {0}，无需密钥即可使用。",
"{0} über Ollama auf diesem PC verbunden. Ohne Schlüssel sofort nutzbar."
],
"Ollama는 실행 중이지만 Qwen 모델이 없습니다. 터미널에서 `ollama pull {0}` 후 다시 \"Qwen 연동\"을 눌러 주세요.": [
"Ollama is running but has no Qwen model. Run `ollama pull {0}` in a terminal, then press the Qwen connect button again.",
"Ollama は起動していますが Qwen モデルがありません。ターミナルで `ollama pull {0}` を実行してから、もう一度 Qwen 連携ボタンを押してください。",
"Ollama 正在运行，但没有 Qwen 模型。请在终端执行 `ollama pull {0}`，然后再次点击 Qwen 连接按钮。",
"Ollama läuft, hat aber kein Qwen-Modell. Im Terminal `ollama pull {0}` ausführen und danach erneut auf Qwen verbinden tippen."
],
"Ollama가 실행 중이 아닙니다. Ollama를 설치·실행하면 \"Qwen 최신버전\"이 자동 연결됩니다(ollama.com).": [
"Ollama is not running. Install and start Ollama and the latest Qwen connects automatically (ollama.com).",
"Ollama が起動していません。Ollama をインストールして起動すると、Qwen 最新版が自動で接続されます（ollama.com）。",
"Ollama 未运行。安装并启动 Ollama 后，最新版 Qwen 会自动连接（ollama.com）。",
"Ollama läuft nicht. Nach Installation und Start von Ollama wird die neueste Qwen-Version automatisch verbunden (ollama.com)."
],
"휴대폰에서는 로컬 Qwen을 직접 돌릴 수 없어요. PC(허브)와 연결하면 PC의 Qwen을 그대로 쓸 수 있습니다.": [
"A phone cannot run local Qwen itself. Pair with the PC (hub) to use the PC's Qwen as it is.",
"スマホではローカルの Qwen を直接動かせません。PC（ハブ）と接続すれば PC の Qwen をそのまま使えます。",
"手机无法直接运行本地 Qwen。与电脑（主机）配对后即可直接使用电脑上的 Qwen。",
"Ein Handy kann Qwen nicht lokal ausführen. Mit dem PC (Hub) gekoppelt nutzt es dessen Qwen direkt mit."
],
"이미 최신입니다.": [
"Already up to date.",
"すでに最新です。",
"已是最新。",
"Bereits aktuell."
],
"새 버전을 받지 못했습니다. 기존 버전을 그대로 씁니다. (Ollama 실행 여부와 디스크 공간을 확인해 주세요)": [
"The new version could not be downloaded. The current version stays in use. (Check that Ollama is running and that there is disk space.)",
"新しいバージョンを取得できませんでした。既存のバージョンをそのまま使います。（Ollama の起動状態とディスク容量を確認してください）",
"未能获取新版本，继续使用现有版本。（请检查 Ollama 是否运行以及磁盘空间）",
"Die neue Version konnte nicht geladen werden. Die bisherige bleibt in Gebrauch. (Läuft Ollama? Ist genug Speicherplatz frei?)"
],
"{0}을 새 버전으로 바꿨습니다.": [
"{0} switched to the new version.",
"{0} を新しいバージョンに切り替えました。",
"已将 {0} 切换到新版本。",
"{0} auf die neue Version umgestellt."
],
"{0} 키를 지웠습니다": [
"Deleted the {0} key",
"{0} のキーを削除しました",
"已删除 {0} 的密钥",
"{0}-Schlüssel gelöscht"
],
"{0} 연결 성공: {1}": [
"{0} connected: {1}",
"{0} 接続成功: {1}",
"{0} 连接成功：{1}",
"{0} verbunden: {1}"
],
"{0} 키를 저장했지만 확인에 실패했습니다: {1}": [
"The {0} key was saved but verification failed: {1}",
"{0} のキーを保存しましたが、確認に失敗しました: {1}",
"已保存 {0} 的密钥，但验证失败：{1}",
"{0}-Schlüssel gespeichert, aber die Prüfung schlug fehl: {1}"
],
"경로가 필요합니다": [
"A path is required",
"パスが必要です",
"需要路径",
"Ein Pfad ist erforderlich"
],
"프로젝트를 찾을 수 없습니다: {0}": [
"Project not found: {0}",
"プロジェクトが見つかりません: {0}",
"找不到项目：{0}",
"Projekt nicht gefunden: {0}"
],
"실행은 PC(허브)에서 합니다. 허브에 연결하면 여기서 보낸 명령이 PC에서 실행됩니다": [
"Runs happen on the PC (hub). Once connected to the hub, commands sent here run on the PC",
"実行はPC（ハブ）で行います。ハブに接続すると、ここで送ったコマンドがPCで実行されます",
"运行在电脑（主机）上进行。连接主机后，在这里发送的指令会在电脑上执行",
"Ausgeführt wird am PC (Hub). Nach der Verbindung mit dem Hub laufen hier gesendete Befehle auf dem PC"
],
"명령 내용이 필요합니다": [
"A command is required",
"コマンドの内容が必要です",
"需要指令内容",
"Ein Befehl ist erforderlich"
],
"모르는 동작: {0}": [
"Unknown action: {0}",
"不明な操作: {0}",
"未知操作：{0}",
"Unbekannte Aktion: {0}"
],
"내용을 적어 주세요": [
"Please write something",
"内容を入力してください",
"请填写内容",
"Bitte etwas eingeben"
],
"저장했습니다. 관리 서버에 연결되면 자동으로 보냅니다": [
"Saved. It is sent automatically once the admin server is connected",
"保存しました。管理サーバーに接続されると自動で送信します",
"已保存。连接到管理服务器后会自动发送",
"Gespeichert. Wird automatisch gesendet, sobald der Verwaltungsserver verbunden ist"
],
"관리자에게 보냈습니다": [
"Sent to the admin",
"管理者に送信しました",
"已发送给管理员",
"An den Administrator gesendet"
],
"저장했습니다. 연결되면 자동으로 보냅니다": [
"Saved. It is sent automatically once connected",
"保存しました。接続されると自動で送信します",
"已保存。连接后会自动发送",
"Gespeichert. Wird automatisch gesendet, sobald eine Verbindung besteht"
],
"점검 오류: {0}": [
"Check error: {0}",
"点検エラー: {0}",
"检查出错：{0}",
"Prüffehler: {0}"
],
"CPU 균형: {0}({1}%) 우선순위 잠시 낮춤": [
"CPU balance: lowered priority of {0} ({1}%) for a while",
"CPUバランス: {0}（{1}%）の優先度を一時的に下げました",
"CPU 平衡：暂时降低 {0}（{1}%）的优先级",
"CPU-Ausgleich: Priorität von {0} ({1} %) vorübergehend gesenkt"
],
"CPU가 진정되어": [
"CPU calmed down, so ",
"CPUが落ち着いたため、",
"CPU 已恢复平稳，",
"CPU hat sich beruhigt: "
],
"{0}낮췄던 프로그램 {1}개 원래대로": [
"{0}restored {1} lowered program(s)",
"{0}下げていたプログラム {1}件を元に戻しました",
"{0}已恢复 {1} 个被降低优先级的程序",
"{0}{1} gesenkte(s) Programm(e) zurückgesetzt"
],
"윈도우에서만 지원합니다": [
"Supported on Windows only",
"Windowsでのみ対応しています",
"仅支持 Windows",
"Nur unter Windows verfügbar"
],
"{0}메모리 정리: 프로그램 {1} · 약 {2}GB 확보 (사용률 {3}%)": [
"{0}memory cleanup: {1} programs · about {2} GB freed (usage {3}%)",
"{0}メモリ整理: プログラム {1} · 約{2}GB確保（使用率 {3}%）",
"{0}内存清理：程序 {1} 个 · 释放约 {2}GB（使用率 {3}%）",
"{0}Speicherbereinigung: {1} Programme · ca. {2} GB frei (Auslastung {3} %)"
],
"확인": [
"OK",
"OK",
"确定",
"OK"
],
"구글 로그인 설정": [
"Google sign-in settings",
"Googleログイン設定",
"Google 登录设置",
"Google-Anmeldung einrichten"
],
"클라이언트 ID": [
"Client ID",
"クライアントID",
"客户端 ID",
"Client-ID"
],
"클라이언트 보안 비밀": [
"Client secret",
"クライアントシークレット",
"客户端密钥",
"Client-Secret"
],
"비워 두면 기존 값을 유지합니다": [
"Leave empty to keep the current value",
"空欄のままなら現在の値を維持します",
"留空则保留现有值",
"Leer lassen, um den bisherigen Wert zu behalten"
],
"저장했습니다": [
"Saved",
"保存しました",
"已保存",
"Gespeichert"
],
"외부": [
"external",
"外部",
"外部",
"extern"
],
"구글 로그인 없이 운영 중": [
"Running without Google sign-in",
"Googleログインなしで運用中",
"未启用 Google 登录",
"Betrieb ohne Google-Anmeldung"
],
"클라이언트 ID: {0}": [
"Client ID: {0}",
"クライアントID: {0}",
"客户端 ID：{0}",
"Client-ID: {0}"
],
"지금은 클라이언트가 그룹 이름만으로 신청합니다. 신청자를 구글이 확인해 주지 않으므로 기기 이름과 IP를 보고 허용하세요. 구글 로그인은 나중에 여기서 켤 수 있습니다.": [
"Clients currently apply with the group name only. Google does not verify the applicant, so check the device name and IP before allowing. Google sign-in can be turned on here later.",
"現在、クライアントはグループ名だけで申請します。申請者をGoogleが確認しないため、デバイス名とIPを見て許可してください。Googleログインは後からここでオンにできます。",
"目前客户端仅凭群组名称申请。申请人未经 Google 验证，请查看设备名称和 IP 后再允许。之后可在此开启 Google 登录。",
"Clients bewerben sich derzeit nur mit dem Gruppennamen. Google prüft die Person nicht – bitte Gerätename und IP ansehen, bevor Sie freigeben. Die Google-Anmeldung lässt sich später hier einschalten."
],
"설정": [
"Set up",
"設定",
"设置",
"Einrichten"
],
"Qwen 새 버전 알림": [
"Qwen new-version notice",
"Qwen 新バージョン通知",
"Qwen 新版本通知",
"Hinweis auf neue Qwen-Version"
],
"알릴 새 모델 태그가 없습니다. 태그를 넣으면 클라이언트에 \"새 버전\" 알림이 뜹니다(받을지는 각자 선택).": [
"No new model tag to announce. Enter a tag and clients see a \"new version\" notice (each decides whether to update).",
"通知する新しいモデルタグがありません。タグを入力するとクライアントに「新バージョン」通知が表示されます（更新するかは各自が選択）。",
"没有要通知的新模型标签。填入标签后，客户端会显示“新版本”通知（是否更新由各自决定）。",
"Kein neues Modell-Tag zum Ankündigen. Nach Eingabe eines Tags sehen Clients den Hinweis „Neue Version“ (jeder entscheidet selbst)."
],
"알리는 태그: {0}": [
"Announced tag: {0}",
"通知中のタグ: {0}",
"通知的标签：{0}",
"Angekündigtes Tag: {0}"
],
"Qwen 최신 모델 태그 (예: qwen3)": [
"Latest Qwen model tag (e.g. qwen3)",
"Qwen 最新モデルのタグ（例: qwen3）",
"Qwen 最新模型标签（例如：qwen3）",
"Neuestes Qwen-Modell-Tag (z. B. qwen3)"
],
"태그 입력": [
"Enter tag",
"タグを入力",
"输入标签",
"Tag eingeben"
],
"그룹 ({0})": [
"Groups ({0})",
"グループ（{0}）",
"群组（{0}）",
"Gruppen ({0})"
],
"새 그룹 이름": [
"New group name",
"新しいグループ名",
"新群组名称",
"Neuer Gruppenname"
],
"그룹을 만들었습니다": [
"Group created",
"グループを作成しました",
"已创建群组",
"Gruppe erstellt"
],
"그룹 만들기": [
"Create group",
"グループを作成",
"创建群组",
"Gruppe erstellen"
],
"허용 {0}명": [
"{0} allowed",
"許可 {0}人",
"已允许 {0} 人",
"{0} freigegeben"
],
" · 대기 {0}명": [
" · {0} waiting",
" · 待機 {0}人",
" · 等待 {0} 人",
" · {0} wartend"
],
"업데이트 시작": [
"Start update",
"更新開始",
"开始更新",
"Update starten"
],
"\"{0}\" 그룹의 클라이언트에 업데이트를 배포할까요?": [
"Roll the update out to the clients in group \"{0}\"?",
"「{0}」グループのクライアントに更新を配布しますか？",
"要向“{0}”群组的客户端推送更新吗？",
"Update an die Clients der Gruppe „{0}“ verteilen?"
],
"\"{0}\" 그룹 업데이트를 시작했습니다": [
"Update started for group \"{0}\"",
"「{0}」グループの更新を開始しました",
"已开始“{0}”群组的更新",
"Update für Gruppe „{0}“ gestartet"
],
"그룹 삭제": [
"Delete group",
"グループを削除",
"删除群组",
"Gruppe löschen"
],
"\"{0}\" 그룹을 삭제할까요? 소속 계정은 대기 상태로 돌아갑니다.": [
"Delete group \"{0}\"? Its accounts go back to waiting.",
"「{0}」グループを削除しますか？所属アカウントは待機状態に戻ります。",
"要删除“{0}”群组吗？其成员账号将回到等待状态。",
"Gruppe „{0}“ löschen? Ihre Konten gehen zurück in den Wartestatus."
],
"삭제했습니다": [
"Deleted",
"削除しました",
"已删除",
"Gelöscht"
],
"신청 계정 ({0})": [
"Applicants ({0})",
"申請アカウント（{0}）",
"申请账号（{0}）",
"Anträge ({0})"
],
"아직 이용 신청한 계정이 없습니다.": [
"No accounts have applied yet.",
"利用申請したアカウントはまだありません。",
"还没有账号申请使用。",
"Bisher hat sich kein Konto beworben."
],
"허용": [
"Allowed",
"許可",
"已允许",
"Freigegeben"
],
"차단": [
"Blocked",
"ブロック",
"已屏蔽",
"Gesperrt"
],
"대기": [
"Waiting",
"待機",
"等待",
"Wartend"
],
"그룹: {0}{1} · IP {2} · 위치 {3}": [
"Group: {0}{1} · IP {2} · location {3}",
"グループ: {0}{1} · IP {2} · 場所 {3}",
"群组：{0}{1} · IP {2} · 位置 {3}",
"Gruppe: {0}{1} · IP {2} · Standort {3}"
],
"허용 켜기/끄기": [
"Allow on/off",
"許可のオン/オフ",
"允许 开/关",
"Freigabe ein/aus"
],
"허용을 껐습니다": [
"Access turned off",
"許可をオフにしました",
"已关闭允许",
"Freigabe ausgeschaltet"
],
"계정 차단": [
"Block account",
"アカウントをブロック",
"屏蔽账号",
"Konto sperren"
],
"차단했습니다": [
"Blocked",
"ブロックしました",
"已屏蔽",
"Gesperrt"
],
"계정 삭제": [
"Delete account",
"アカウントを削除",
"删除账号",
"Konto löschen"
],
"{0} 계정을 목록에서 삭제할까요?": [
"Remove account {0} from the list?",
"{0} アカウントを一覧から削除しますか？",
"要从列表中删除账号 {0} 吗？",
"Konto {0} aus der Liste entfernen?"
],
"ROYALBOSS Admin 처음 설정": [
"ROYALBOSS Admin first-time setup",
"ROYALBOSS Admin 初期設定",
"ROYALBOSS Admin 初始设置",
"ROYALBOSS Admin – Ersteinrichtung"
],
"관리자 비밀번호 (12자 이상)": [
"Admin password (12+ characters)",
"管理者パスワード（12文字以上）",
"管理员密码（至少 12 位）",
"Administrator-Passwort (mind. 12 Zeichen)"
],
"비밀번호 확인": [
"Confirm password",
"パスワードの確認",
"确认密码",
"Passwort bestätigen"
],
"12자 이상으로 정해 주세요": [
"Use at least 12 characters",
"12文字以上にしてください",
"请设置至少 12 位",
"Bitte mindestens 12 Zeichen verwenden"
],
"두 비밀번호가 다릅니다": [
"The two passwords do not match",
"2つのパスワードが一致しません",
"两次输入的密码不一致",
"Die beiden Passwörter stimmen nicht überein"
],
"다음": [
"Next",
"次へ",
"下一步",
"Weiter"
],
"휴대폰 인증 앱(Google Authenticator 등)으로 아래 QR을 찍고, 나온 6자리를 넣으세요.": [
"Scan the QR below with an authenticator app on your phone (Google Authenticator etc.) and enter the 6 digits shown.",
"スマホの認証アプリ（Google Authenticator など）で下のQRを読み取り、表示された6桁を入力してください。",
"用手机验证器应用（Google Authenticator 等）扫描下方二维码，并输入显示的 6 位数字。",
"Scannen Sie den QR-Code mit einer Authenticator-App (z. B. Google Authenticator) und geben Sie die 6 Ziffern ein."
],
"직접 입력용 키: {0}": [
"Key for manual entry: {0}",
"手入力用キー: {0}",
"手动输入用密钥：{0}",
"Schlüssel zur manuellen Eingabe: {0}"
],
"6자리 코드": [
"6-digit code",
"6桁コード",
"6 位验证码",
"6-stelliger Code"
],
"코드가 맞지 않습니다. 휴대폰 시간이 자동인지 확인하세요": [
"The code is wrong. Check that the phone's time is set automatically",
"コードが一致しません。スマホの時刻が自動設定か確認してください",
"验证码不正确。请确认手机时间为自动设置",
"Der Code stimmt nicht. Prüfen Sie, ob die Handy-Uhrzeit automatisch eingestellt ist"
],
"완료": [
"Done",
"完了",
"完成",
"Fertig"
],
"ROYALBOSS 앱": [
"ROYALBOSS app",
"ROYALBOSS アプリ",
"ROYALBOSS 应用",
"ROYALBOSS-App"
],
"대시보드": [
"Dashboard",
"ダッシュボード",
"仪表盘",
"Übersicht"
],
"개선 요청": [
"Requests",
"改善リクエスト",
"改进建议",
"Wünsche"
],
"시스템": [
"System",
"システム",
"系统",
"System"
],
"그룹": [
"Groups",
"グループ",
"群组",
"Gruppen"
],
"계정": [
"Accounts",
"アカウント",
"账号",
"Konten"
],
"AI 비서": [
"AI assistant",
"AIアシスタント",
"AI 助手",
"KI-Assistent"
],
"접속": [
"Access",
"接続",
"接入",
"Zugang"
],
"로그": [
"Logs",
"ログ",
"日志",
"Protokoll"
],
"기능 개선 요청 ({0})": [
"Feature requests ({0})",
"機能改善リクエスト（{0}）",
"功能改进建议（{0}）",
"Verbesserungswünsche ({0})"
],
"아직 요청이 없습니다": [
"No requests yet",
"リクエストはまだありません",
"还没有建议",
"Noch keine Wünsche"
],
"답변 (요청한 사람 앱에 보입니다)": [
"Reply (shown in the requester's app)",
"回答（依頼者のアプリに表示されます）",
"回复（会显示在提出者的应用中）",
"Antwort (wird in der App der anfragenden Person angezeigt)"
],
"답변": [
"Reply",
"回答",
"回复",
"Antworten"
],
"시스템 안정화는 윈도우에서 동작합니다": [
"System stabilization works on Windows",
"システム安定化はWindowsで動作します",
"系统稳定功能在 Windows 上运行",
"Die Systemstabilisierung funktioniert unter Windows"
],
"낮춘 프로그램 {0}개": [
"{0} program(s) lowered",
"下げたプログラム {0}件",
"已降低 {0} 个程序",
"{0} Programm(e) gesenkt"
],
"메모리": [
"Memory",
"メモリ",
"内存",
"Speicher"
],
"지금 메모리 정리": [
"Clean memory now",
"今すぐメモリ整理",
"立即清理内存",
"Speicher jetzt bereinigen"
],
"낮춘 우선순위 모두 되돌리기": [
"Restore all lowered priorities",
"下げた優先度をすべて元に戻す",
"恢复所有被降低的优先级",
"Alle gesenkten Prioritäten zurücksetzen"
],
"자동 안정화": [
"Automatic stabilization",
"自動安定化",
"自动稳定",
"Automatische Stabilisierung"
],
"CPU 균형 (ProBalance 방식)": [
"CPU balance (ProBalance style)",
"CPUバランス（ProBalance方式）",
"CPU 平衡（ProBalance 方式）",
"CPU-Ausgleich (ProBalance-Prinzip)"
],
"CPU가 30초 이상 높으면, 보고 있지 않은 프로그램 중 많이 쓰는 것의 우선순위를 잠시 낮추고 진정되면 되돌립니다": [
"When CPU stays high for 30+ seconds, the heaviest background programs get a lower priority for a while and are restored once it calms down",
"CPUが30秒以上高い場合、見ていないプログラムのうち負荷の高いものの優先度を一時的に下げ、落ち着いたら元に戻します",
"CPU 持续偏高超过 30 秒时，会暂时降低后台高占用程序的优先级，平稳后恢复",
"Bleibt die CPU länger als 30 Sekunden hoch, wird die Priorität der stärksten Hintergrundprogramme vorübergehend gesenkt und danach wiederhergestellt"
],
"메모리 자동 정리": [
"Automatic memory cleanup",
"メモリ自動整理",
"自动清理内存",
"Automatische Speicherbereinigung"
],
"사용률이 기준을 넘으면 작업 집합을 비웁니다 (최소 {0}분 간격)": [
"Empties working sets when usage exceeds the threshold (at least {0} min apart)",
"使用率が基準を超えるとワーキングセットを解放します（最短{0}分間隔）",
"使用率超过阈值时清空工作集（至少间隔 {0} 分钟）",
"Leert Arbeitssätze, wenn die Auslastung die Schwelle überschreitet (mind. {0} Min. Abstand)"
],
"CPU 높음 기준": [
"CPU high threshold",
"CPU高負荷の基準",
"CPU 偏高阈值",
"CPU-Schwelle (hoch)"
],
"프로그램 CPU 기준": [
"Per-program CPU threshold",
"プログラムCPUの基準",
"单个程序 CPU 阈值",
"CPU-Schwelle je Programm"
],
"메모리 정리 기준": [
"Memory cleanup threshold",
"メモリ整理の基準",
"内存清理阈值",
"Schwelle für Speicherbereinigung"
],
"건드리지 않을 프로그램 (쉼표로, 예: obs64, game)": [
"Programs to leave alone (comma-separated, e.g. obs64, game)",
"触れないプログラム（カンマ区切り、例: obs64, game）",
"不处理的程序（逗号分隔，例如：obs64, game）",
"Auszunehmende Programme (kommagetrennt, z. B. obs64, game)"
],
"윈도우 보호 프로그램(Defender 등)·시스템 프로그램·다른 사용자 프로그램은 건드리지 않습니다. 관리자 권한·레지스트리·서비스 변경 없음, 프로그램 강제 종료 없음.": [
"Windows protection (Defender etc.), system programs and other users' programs are never touched. No admin rights, registry or service changes, and no programs are force-closed.",
"Windowsの保護プログラム（Defender など）・システムプログラム・他のユーザーのプログラムには触れません。管理者権限・レジストリ・サービスの変更なし、プログラムの強制終了なし。",
"不会触碰 Windows 防护程序（Defender 等）、系统程序和其他用户的程序。不使用管理员权限，不修改注册表和服务，不强制结束程序。",
"Windows-Schutzprogramme (Defender usw.), Systemprogramme und Programme anderer Benutzer bleiben unberührt. Keine Adminrechte, keine Registry- oder Dienständerungen, kein erzwungenes Beenden."
],
"많이 쓰는 프로그램": [
"Heaviest programs",
"負荷の高いプログラム",
"高占用程序",
"Programme mit hoher Last"
],
"안정화 기록": [
"Stabilization log",
"安定化の記録",
"稳定记录",
"Stabilisierungsprotokoll"
],
"승인 대기 ({0})": [
"Awaiting approval ({0})",
"承認待ち（{0}）",
"待批准（{0}）",
"Wartet auf Freigabe ({0})"
],
"대기 중인 요청이 없습니다": [
"No pending requests",
"待機中のリクエストはありません",
"没有待处理的请求",
"Keine offenen Anfragen"
],
"승인": [
"Approve",
"承認",
"批准",
"Freigeben"
],
"거절": [
"Decline",
"拒否",
"拒绝",
"Ablehnen"
],
"새 API 업체 (정기 리서치 · 승인해야 앱에 알림)": [
"New API providers (regular research · apps are notified only after approval)",
"新しいAPIプロバイダー（定期リサーチ · 承認するとアプリに通知）",
"新的 API 服务商（定期调研 · 批准后才通知应用）",
"Neue API-Anbieter (regelmäßige Recherche · Apps werden erst nach Freigabe benachrichtigt)"
],
"마지막 리서치: {0}": [
"Last research: {0}",
"最後のリサーチ: {0}",
"上次调研：{0}",
"Letzte Recherche: {0}"
],
"새 업체 {0}곳": [
"{0} new provider(s)",
"新しいプロバイダー {0}件",
"{0} 个新服务商",
"{0} neue Anbieter"
],
"지금 리서치": [
"Research now",
"今すぐリサーチ",
"立即调研",
"Jetzt recherchieren"
],
"{0}\n키 발급: {1}": [
"{0}\nKey page: {1}",
"{0}\nキー発行: {1}",
"{0}\n密钥申请：{1}",
"{0}\nSchlüsselseite: {1}"
],
"기기 ({0})": [
"Devices ({0})",
"デバイス（{0}）",
"设备（{0}）",
"Geräte ({0})"
],
"오프라인": [
"Offline",
"オフライン",
"离线",
"Offline"
],
"지금 AI: {0} · 작업 {1}개 · IP {2}": [
"Current AI: {0} · {1} job(s) · IP {2}",
"現在のAI: {0} · 作業 {1}件 · IP {2}",
"当前 AI：{0} · 任务 {1} 个 · IP {2}",
"Aktuelle KI: {0} · {1} Aufgabe(n) · IP {2}"
],
"보냈습니다 (최대 90초 안에 실행)": [
"Sent (runs within 90 seconds at most)",
"送信しました（最大90秒以内に実行）",
"已发送（最多 90 秒内执行）",
"Gesendet (Ausführung innerhalb von höchstens 90 Sekunden)"
],
"보낼 알림": [
"Notification to send",
"送信する通知",
"要发送的通知",
"Zu sendender Hinweis"
],
"알림 보내기": [
"Send notification",
"通知を送信",
"发送通知",
"Hinweis senden"
],
"새 계정 이름": [
"New account name",
"新しいアカウント名",
"新账号名称",
"Neuer Kontoname"
],
"만들었습니다": [
"Created",
"作成しました",
"已创建",
"Erstellt"
],
"계정 만들기": [
"Create account",
"アカウントを作成",
"创建账号",
"Konto erstellen"
],
"정지": [
"Suspend",
"停止",
"停用",
"Sperren"
],
"{0} 계정을 삭제할까요?": [
"Delete account {0}?",
"{0} アカウントを削除しますか？",
"要删除账号 {0} 吗？",
"Konto {0} löschen?"
],
"프로젝트 실행 자동 허용 (끄면 매번 승인)": [
"Allow project runs automatically (off = approval each time)",
"プロジェクト実行を自動許可（オフなら毎回承認）",
"自动允许项目运行（关闭则每次需批准）",
"Projektausführung automatisch erlauben (aus = jedes Mal Freigabe)"
],
"앱 업데이트 자동 (끄면 관리자가 \"업데이트 시작\")": [
"Automatic app updates (off = the admin presses \"Start update\")",
"アプリ更新を自動（オフなら管理者が「更新開始」）",
"应用自动更新（关闭则由管理员点击“开始更新”）",
"Automatische App-Updates (aus = Administrator drückt „Update starten“)"
],
"개인정보 허용 API: {0}": [
"APIs allowed personal data: {0}",
"個人情報を許可したAPI: {0}",
"允许个人信息的 API：{0}",
"APIs mit erlaubten persönlichen Daten: {0}"
],
"업체 허용": [
"Allow provider",
"プロバイダーを許可",
"允许服务商",
"Anbieter erlauben"
],
"개인정보를 허용할 업체 id (예: claude, chatgpt, gemini)": [
"Provider id to allow personal data for (e.g. claude, chatgpt, gemini)",
"個人情報を許可するプロバイダーID（例: claude, chatgpt, gemini）",
"允许个人信息的服务商 id（例如：claude, chatgpt, gemini）",
"Anbieter-ID, für die persönliche Daten erlaubt werden (z. B. claude, chatgpt, gemini)"
],
"터널: {0}": [
"Tunnel: {0}",
"トンネル: {0}",
"隧道：{0}",
"Tunnel: {0}"
],
"어디서든 접속 (공개 주소)": [
"Access from anywhere (public address)",
"どこからでも接続（公開アドレス）",
"随处访问（公开地址）",
"Zugriff von überall (öffentliche Adresse)"
],
"이 PC에서": [
"From this PC",
"このPCから",
"在本机",
"Von diesem PC"
],
"앱은 IP가 바뀌어도 ① 같은 와이파이 자동 탐색 ② 최근 주소 ③ 아래 랑데부 위치 순서로 이 관리 서버를 다시 찾습니다. 가짜 서버는 서버 ID·서명으로 걸러냅니다.": [
"Even if the IP changes, apps find this admin server again via ① same Wi-Fi auto-discovery ② the last address ③ the rendezvous location below. Fake servers are filtered out by server ID and signature.",
"IPが変わっても、アプリは ① 同じWi-Fiの自動探索 ② 最近のアドレス ③ 下のランデブー場所 の順でこの管理サーバーを再検索します。偽サーバーはサーバーID・署名で除外します。",
"即使 IP 变化，应用也会按 ① 同一 Wi-Fi 自动搜索 ② 最近地址 ③ 下方的会合位置 的顺序重新找到本管理服务器。伪造服务器会通过服务器 ID 和签名被过滤。",
"Auch bei geänderter IP finden Apps diesen Verwaltungsserver wieder: ① automatische Suche im selben WLAN ② letzte Adresse ③ Rendezvous-Ort unten. Gefälschte Server werden über Server-ID und Signatur aussortiert."
],
"고정 주소 (선택 · Cloudflare 이름 있는 터널)": [
"Fixed address (optional · Cloudflare named tunnel)",
"固定アドレス（任意 · Cloudflare 名前付きトンネル）",
"固定地址（可选 · Cloudflare 命名隧道）",
"Feste Adresse (optional · benannter Cloudflare-Tunnel)"
],
"터널 토큰": [
"Tunnel token",
"トンネルトークン",
"隧道令牌",
"Tunnel-Token"
],
"고정 주소 (예: https://admin.mydomain.com)": [
"Fixed address (e.g. https://admin.mydomain.com)",
"固定アドレス（例: https://admin.mydomain.com）",
"固定地址（例如：https://admin.mydomain.com）",
"Feste Adresse (z. B. https://admin.mydomain.com)"
],
"저장 후 터널 다시 시작": [
"Save and restart the tunnel",
"保存してトンネルを再起動",
"保存并重启隧道",
"Speichern und Tunnel neu starten"
],
"랑데부 위치 (선택 · 빠른 터널 주소가 바뀔 때 앱에 알려줌)": [
"Rendezvous location (optional · tells apps when the quick tunnel address changes)",
"ランデブー場所（任意 · クイックトンネルのアドレスが変わった時にアプリへ通知）",
"会合位置（可选 · 快速隧道地址变化时通知应用）",
"Rendezvous-Ort (optional · teilt Apps mit, wenn sich die Schnelltunnel-Adresse ändert)"
],
"Gist 수정 토큰 (gist 권한만)": [
"Gist edit token (gist scope only)",
"Gist 編集トークン（gist 権限のみ）",
"Gist 编辑令牌（仅 gist 权限）",
"Gist-Bearbeitungstoken (nur gist-Berechtigung)"
],
"앱이 읽을 주소 (Gist raw URL)": [
"Address the apps read (Gist raw URL)",
"アプリが読むアドレス（Gist raw URL）",
"应用读取的地址（Gist raw URL）",
"Adresse, die Apps lesen (Gist-Raw-URL)"
],
"AI에 연결하지 못했습니다: {0}": [
"Could not reach the AI: {0}",
"AIに接続できませんでした: {0}",
"无法连接到 AI：{0}",
"KI nicht erreichbar: {0}"
],
"예) 계정 만들어 홍길동 비밀번호 …, 승인 대기 보여줘": [
"e.g. 계정 만들어 홍길동 비밀번호 … (create account), 승인 대기 보여줘 (show pending approvals)",
"例）계정 만들어 홍길동 비밀번호 …（アカウント作成）、승인 대기 보여줘（承認待ちを表示）",
"例如：계정 만들어 홍길동 비밀번호 …（创建账号）、승인 대기 보여줘（显示待批准）",
"z. B. 계정 만들어 홍길동 비밀번호 … (Konto erstellen), 승인 대기 보여줘 (offene Freigaben zeigen)"
],
"{0}메모리 정리: 프로그램 {1}개 · 약 {2}GB 확보 (사용률 {3}%)": [
"{0}memory cleanup: {1} programs · about {2} GB freed (usage {3}%)",
"{0}メモリ整理: プログラム {1}件 · 約{2}GB確保（使用率 {3}%）",
"{0}内存清理：程序 {1} 个 · 释放约 {2}GB（使用率 {3}%）",
"{0}Speicherbereinigung: {1} Programme · ca. {2} GB frei (Auslastung {3} %)"
],
"자동 ": [
"Automatic ",
"自動",
"自动",
"Automatische "
],
" · 업데이트 배포 중": [
" · update rolling out",
" · 更新を配布中",
" · 正在推送更新",
" · Update wird verteilt"
],
" (없는 그룹)": [
" (group does not exist)",
"（存在しないグループ）",
"（群组不存在）",
" (Gruppe existiert nicht)"
],
"실행 중 작업 모두 중지": [
"Stop all running jobs",
"実行中の作業をすべて停止",
"停止所有运行中的任务",
"Alle laufenden Aufgaben stoppen"
],
"앱 다시 시작": [
"Restart app",
"アプリを再起動",
"重启应用",
"App neu starten"
],
"앱 잠금": [
"Lock app",
"アプリをロック",
"锁定应用",
"App sperren"
],
"잠금 해제": [
"Unlock",
"ロック解除",
"解锁",
"Entsperren"
],
"권한 즉시 동기화": [
"Sync permissions now",
"権限を今すぐ同期",
"立即同步权限",
"Berechtigungen jetzt synchronisieren"
],
"설정 원격 적용": [
"Apply settings remotely",
"設定をリモート適用",
"远程应用设置",
"Einstellungen aus der Ferne anwenden"
],
"{0} 명령을 보낼까요?": [
"Send the command \"{0}\"?",
"「{0}」コマンドを送信しますか？",
"要发送“{0}”指令吗？",
"Befehl „{0}“ senden?"
],
"개인정보 허용": [
"Allow personal data",
"個人情報の許可",
"允许个人信息",
"Persönliche Daten erlauben"
],
"프로젝트 실행": [
"Project run",
"プロジェクト実行",
"项目运行",
"Projektausführung"
],
"앱 업데이트": [
"App update",
"アプリ更新",
"应用更新",
"App-Update"
],
"아직 없음": [
"none yet",
"まだありません",
"暂无",
"noch keine"
],
"온라인": [
"Online",
"オンライン",
"在线",
"Online"
],
"다시 켜기": [
"Re-enable",
"再開",
"重新启用",
"Wieder aktivieren"
],
"없음 (Claude Code·Gemini CLI·Codex CLI만)": [
"none (only Claude Code, Gemini CLI, Codex CLI)",
"なし（Claude Code・Gemini CLI・Codex CLI のみ）",
"无（仅 Claude Code·Gemini CLI·Codex CLI）",
"keine (nur Claude Code, Gemini CLI, Codex CLI)"
],
"내부망": [
"local network",
"内部ネットワーク",
"内网",
"lokales Netz"
],
"구글 로그인 사용 중": [
"Google sign-in is on",
"Googleログイン使用中",
"已启用 Google 登录",
"Google-Anmeldung aktiv"
],
"변경": [
"Change",
"変更",
"更改",
"Ändern"
],
"차단 중에는 허용할 수 없습니다": [
"Cannot allow while blocked",
"ブロック中は許可できません",
"屏蔽期间无法允许",
"Während der Sperre keine Freigabe möglich"
],
"신청한 그룹이 없습니다": [
"The requested group does not exist",
"申請したグループが存在しません",
"申请的群组不存在",
"Die beantragte Gruppe existiert nicht"
],
"허용했습니다": [
"Allowed",
"許可しました",
"已允许",
"Freigegeben"
],
"차단 해제": [
"Unblock",
"ブロック解除",
"解除屏蔽",
"Entsperren"
],
"차단을 풀었습니다": [
"Unblocked",
"ブロックを解除しました",
"已解除屏蔽",
"Entsperrt"
],
"PC의 {0} 붙여넣기": [
"Paste {0} from the PC",
"PCの{0}を貼り付け",
"粘贴电脑上的{0}",
"{0} vom PC einfügen"
],
"이 기기에서는 구글 로그인을 아직 지원하지 않습니다": [
"Google sign-in is not supported on this device yet",
"このデバイスではGoogleログインにまだ対応していません",
"此设备暂不支持 Google 登录",
"Die Google-Anmeldung wird auf diesem Gerät noch nicht unterstützt"
],
"구글 로그인이 취소되었거나 실패했습니다": [
"Google sign-in was cancelled or failed",
"Googleログインがキャンセルされたか失敗しました",
"Google 登录已取消或失败",
"Die Google-Anmeldung wurde abgebrochen oder ist fehlgeschlagen"
],
"{0} 계정으로 연결했습니다": [
"Connected as {0}",
"{0} アカウントで接続しました",
"已使用账号 {0} 连接",
"Als {0} verbunden"
],
"관리자 승인을 기다리는 중입니다": [
"Waiting for admin approval",
"管理者の承認を待っています",
"正在等待管理员批准",
"Warten auf Freigabe durch den Administrator"
],
"만료됨 — 재발급 필요": [
"Expired — renew the key",
"期限切れ — 再発行が必要",
"已过期 — 需要重新获取",
"Abgelaufen – bitte erneuern"
],
"오늘 만료": [
"Expires today",
"本日期限切れ",
"今天到期",
"Läuft heute ab"
],
"{0}일 후 만료": [
"Expires in {0} day(s)",
"{0}日後に期限切れ",
"{0} 天后到期",
"Läuft in {0} Tag(en) ab"
],
"불법·부적합 기능은 추가할 수 없습니다": [
"Illegal or inappropriate features cannot be added",
"違法・不適切な機能は追加できません",
"无法添加违法或不当的功能",
"Illegale oder unangemessene Funktionen können nicht hinzugefügt werden"
],
"전체 디자인·핵심 기능 변경은 개선 요청으로 적용되지 않습니다": [
"Changes to the overall design or core features are not applied through requests",
"全体デザイン・主要機能の変更は改善リクエストでは適用されません",
"整体设计和核心功能的更改不通过改进建议实施",
"Änderungen am Gesamtdesign oder an Kernfunktionen werden nicht über Wünsche umgesetzt"
],
"기존 기능 삭제는 개선 요청으로 적용되지 않습니다": [
"Removing existing features is not applied through requests",
"既存機能の削除は改善リクエストでは適用されません",
"删除现有功能不通过改进建议实施",
"Das Entfernen vorhandener Funktionen wird nicht über Wünsche umgesetzt"
],
"편의성 개선안으로 접수되었습니다": [
"Received as a usability improvement",
"使いやすさの改善案として受け付けました",
"已作为易用性改进建议受理",
"Als Verbesserung der Bedienbarkeit aufgenommen"
],
"이 부분을 그리다 문제가 생겼습니다.\n{0}": [
"Something went wrong drawing this part.\n{0}",
"この部分の表示中に問題が発生しました。\n{0}",
"显示这一部分时出现问题。\n{0}",
"Beim Darstellen dieses Bereichs ist ein Problem aufgetreten.\n{0}"
],
"개인정보 전송 동의": [
"Consent to send personal data",
"個人情報送信の同意",
"同意发送个人信息",
"Zustimmung zum Senden persönlicher Daten"
],
"{0}(으)로 개인정보({1})가 든 원문을 보냅니다. 보낼까요?\n동의하지 않으면 가려서 보냅니다.": [
"The original text containing personal data ({1}) will be sent to {0}. Send it?\nIf you do not agree, it is sent masked.",
"個人情報（{1}）を含む原文を {0} に送信します。送信しますか？\n同意しない場合はマスクして送信します。",
"将向 {0} 发送包含个人信息（{1}）的原文。要发送吗？\n如不同意，将遮蔽后发送。",
"Der Originaltext mit persönlichen Daten ({1}) wird an {0} gesendet. Senden?\nOhne Zustimmung wird er maskiert gesendet."
],
"가리고 보내기": [
"Send masked",
"マスクして送信",
"遮蔽后发送",
"Maskiert senden"
],
"원문 전송 동의": [
"Agree to send original",
"原文の送信に同意",
"同意发送原文",
"Original senden"
],
"관리 서버를 먼저 찾아야 합니다": [
"The admin server has to be found first",
"先に管理サーバーを見つける必要があります",
"需要先找到管理服务器",
"Zuerst muss der Verwaltungsserver gefunden werden"
],
"이 서버에 구글 로그인이 아직 설정되지 않았습니다. 관리자에게 문의하세요": [
"Google sign-in is not set up on this server yet. Ask the admin",
"このサーバーにはGoogleログインがまだ設定されていません。管理者にお問い合わせください",
"此服务器尚未设置 Google 登录，请联系管理员",
"Auf diesem Server ist die Google-Anmeldung noch nicht eingerichtet. Bitte den Administrator fragen"
],
"로그인 시간이 지났습니다. 다시 시도해 주세요": [
"The sign-in timed out. Please try again",
"ログインがタイムアウトしました。もう一度お試しください",
"登录超时，请重试",
"Zeitüberschreitung bei der Anmeldung. Bitte erneut versuchen"
],
"구글 로그인 중 문제가 생겼습니다: {0}": [
"There was a problem during Google sign-in: {0}",
"Googleログイン中に問題が発生しました: {0}",
"Google 登录时出现问题：{0}",
"Problem bei der Google-Anmeldung: {0}"
],
"<p>이 창을 닫고 ROYALBOSS로 돌아가세요.</p></body>": [
"<p>Close this window and return to ROYALBOSS.</p></body>",
"<p>このウィンドウを閉じて ROYALBOSS に戻ってください。</p></body>",
"<p>请关闭此窗口并返回 ROYALBOSS。</p></body>",
"<p>Schließen Sie dieses Fenster und kehren Sie zu ROYALBOSS zurück.</p></body>"
],
"구글 로그인을 취소했습니다": [
"Google sign-in was cancelled",
"Googleログインをキャンセルしました",
"已取消 Google 登录",
"Google-Anmeldung abgebrochen"
],
"직접 API 키로 연결": [
"Connect directly with an API key",
"APIキーで直接接続",
"通过 API 密钥直接连接",
"Direkt per API-Schlüssel verbinden"
],
"이 기기는 로컬 모델 미지원 — 서버(허브) 경유 또는 직접 키 필요": [
"This device cannot run local models — use the server (hub) or a direct key",
"このデバイスはローカルモデル非対応 — サーバー（ハブ）経由または直接キーが必要",
"此设备不支持本地模型 — 需通过服务器（主机）或直接使用密钥",
"Dieses Gerät unterstützt keine lokalen Modelle – über den Server (Hub) oder mit direktem Schlüssel nutzen"
],
"Ollama가 실행 중이 아님 — 설치/실행 후 자동 연결": [
"Ollama is not running — connects automatically once installed and started",
"Ollama が起動していません — インストール/起動後に自動接続",
"Ollama 未运行 — 安装/启动后自动连接",
"Ollama läuft nicht – verbindet sich nach Installation/Start automatisch"
],
"Qwen 모델을 받는 중 자동 연결": [
"Connects automatically while the Qwen model downloads",
"Qwen モデルの取得中に自動接続",
"下载 Qwen 模型期间自动连接",
"Verbindet sich automatisch, während das Qwen-Modell geladen wird"
],
"Ollama의 Qwen 모델로 연결": [
"Connect with the Qwen model in Ollama",
"Ollama の Qwen モデルで接続",
"通过 Ollama 中的 Qwen 模型连接",
"Mit dem Qwen-Modell in Ollama verbinden"
],
"이미 최신 버전입니다": [
"Already on the latest version",
"すでに最新バージョンです",
"已是最新版本",
"Bereits auf dem neuesten Stand"
],
"업데이트 서명 확인 실패: 인증된 관리자 PC의 서명이 아니어서 설치를 멈췄습니다": [
"Update signature check failed: it is not signed by a verified admin PC, so the installation was stopped",
"更新の署名確認に失敗: 認証済みの管理者PCの署名ではないため、インストールを中止しました",
"更新签名验证失败：不是经认证的管理员电脑的签名，已停止安装",
"Signaturprüfung des Updates fehlgeschlagen: nicht von einem verifizierten Administrator-PC signiert, Installation gestoppt"
],
"관리자에게 \"업데이트 시작\" 승인을 요청했습니다": [
"Asked the admin to approve \"Start update\"",
"管理者に「更新開始」の承認を依頼しました",
"已请求管理员批准“开始更新”",
"Freigabe „Update starten“ beim Administrator angefragt"
],
"관리자가 업데이트를 승인하지 않았습니다": [
"The admin did not approve the update",
"管理者が更新を承認しませんでした",
"管理员未批准更新",
"Der Administrator hat das Update nicht freigegeben"
],
"설치할 새 버전이 없습니다": [
"There is no new version to install",
"インストールする新しいバージョンがありません",
"没有可安装的新版本",
"Keine neue Version zum Installieren"
],
"APK를 내려받습니다. 설치 화면에서 \"설치\"를 눌러 주세요": [
"Downloading the APK. Tap \"Install\" on the installation screen",
"APKをダウンロードします。インストール画面で「インストール」を押してください",
"正在下载 APK。请在安装界面点击“安装”",
"Die APK wird geladen. Im Installationsdialog auf „Installieren“ tippen"
],
"업데이트 파일이 없습니다: {0}": [
"Update file not found: {0}",
"更新ファイルがありません: {0}",
"找不到更新文件：{0}",
"Update-Datei nicht gefunden: {0}"
],
"파일 확인 중 (SHA-256)…": [
"Verifying the file (SHA-256)…",
"ファイルを確認中（SHA-256）…",
"正在校验文件（SHA-256）…",
"Datei wird geprüft (SHA-256)…"
],
"업데이트 파일이 손상되었거나 바뀌었습니다. 설치를 멈췄습니다": [
"The update file is damaged or was altered. Installation stopped",
"更新ファイルが破損しているか改変されています。インストールを中止しました",
"更新文件已损坏或被篡改，已停止安装",
"Die Update-Datei ist beschädigt oder wurde verändert. Installation gestoppt"
],
"아직 \"{0}\" 종목에 연결된 업체가 없습니다. \"업데이트 검색\"으로 찾거나 키를 등록해 주세요.": [
"No provider is connected for \"{0}\" yet. Find one with \"Search updates\" or register a key.",
"「{0}」の種類に接続されたプロバイダーがまだありません。「更新を検索」で探すか、キーを登録してください。",
"“{0}”类型还没有已连接的服务商。请用“搜索更新”查找或登记密钥。",
"Für „{0}“ ist noch kein Anbieter verbunden. Über „Updates suchen“ finden oder einen Schlüssel hinterlegen."
],
"{0}: {1} → 같은 종목 다음 업체로": [
"{0}: {1} → next provider of the same type",
"{0}: {1} → 同じ種類の次のプロバイダーへ",
"{0}：{1} → 转到同类型的下一个服务商",
"{0}: {1} → nächster Anbieter derselben Art"
],
"{0}로 생성했습니다.": [
"Generated with {0}.",
"{0} で生成しました。",
"已使用 {0} 生成。",
"Mit {0} erzeugt."
],
"{0}: {1} → 다음 업체로": [
"{0}: {1} → next provider",
"{0}: {1} → 次のプロバイダーへ",
"{0}：{1} → 转到下一个服务商",
"{0}: {1} → nächster Anbieter"
],
"{0} 오류: {1} → 다음 업체로": [
"{0} error: {1} → next provider",
"{0} エラー: {1} → 次のプロバイダーへ",
"{0} 出错：{1} → 转到下一个服务商",
"{0} Fehler: {1} → nächster Anbieter"
],
"\"{0}\" 종목 업체가 모두 한도에 걸려 있습니다. 잠시 후 다시 시도하거나 \"업데이트 검색\"으로 업체를 늘려 주세요.": [
"All providers for \"{0}\" have hit their limits. Try again shortly or add providers with \"Search updates\".",
"「{0}」の種類のプロバイダーがすべて上限に達しています。しばらくして再試行するか、「更新を検索」でプロバイダーを増やしてください。",
"“{0}”类型的服务商都已达到限额。请稍后重试，或用“搜索更新”增加服务商。",
"Alle Anbieter für „{0}“ haben ihr Limit erreicht. Später erneut versuchen oder über „Updates suchen“ weitere Anbieter hinzufügen."
],
"시도한 업체({0})가 모두 실패했습니다. 잠시 후 다시 시도해 주세요.": [
"All providers tried ({0}) failed. Please try again shortly.",
"試したプロバイダー（{0}）がすべて失敗しました。しばらくしてからもう一度お試しください。",
"尝试的服务商（{0}）全部失败，请稍后重试。",
"Alle versuchten Anbieter ({0}) sind fehlgeschlagen. Bitte gleich noch einmal versuchen."
],
"키 미등록 — \"{0} API 연동해줘\"로 무료 토큰을 먼저 넣어 주세요": [
"No key — add a free token first with \"{0} API 연동해줘\"",
"キー未登録 — まず「{0} API 연동해줘」で無料トークンを登録してください",
"未登记密钥 — 请先用“{0} API 연동해줘”添加免费令牌",
"Kein Schlüssel – zuerst mit „{0} API 연동해줘“ ein kostenloses Token hinterlegen"
],
"한도/대기({0})": [
"limit/waiting ({0})",
"上限/待機（{0}）",
"限额/等待（{0}）",
"Limit/Wartezeit ({0})"
],
"이 업체 생성은 아직 준비 중": [
"generation with this provider is not ready yet",
"このプロバイダーでの生成はまだ準備中",
"该服务商的生成功能尚在准备中",
"Erzeugung mit diesem Anbieter ist noch in Vorbereitung"
],
"사용자 평가": [
"user rating",
"ユーザー評価",
"用户评价",
"Nutzerbewertung"
],
"일시 차단(연속 실패)": [
"temporarily paused (repeated failures)",
"一時停止（連続失敗）",
"暂时停用（连续失败）",
"vorübergehend pausiert (wiederholte Fehler)"
],
"쿨다운": [
"cooldown",
"クールダウン",
"冷却中",
"Abkühlphase"
],
"데이터 지역 제한({0})": [
"data region restriction ({0})",
"データ地域の制限（{0}）",
"数据区域限制（{0}）",
"Datenregion eingeschränkt ({0})"
],
"하루 예산 {0}% 도달": [
"daily budget at {0}%",
"1日の予算が{0}%に到達",
"每日预算已达 {0}%",
"Tagesbudget bei {0} %"
],
"남은 한도 {0}%": [
"{0}% of the limit left",
"残りの上限 {0}%",
"剩余限额 {0}%",
"{0} % des Limits übrig"
],
"월 예산 {0}% 도달": [
"monthly budget at {0}%",
"月間予算が{0}%に到達",
"每月预算已达 {0}%",
"Monatsbudget bei {0} %"
],
"분당 요청 {0}/{1}": [
"requests per minute {0}/{1}",
"毎分リクエスト {0}/{1}",
"每分钟请求 {0}/{1}",
"Anfragen pro Minute {0}/{1}"
],
"하루 하드 상한 도달(중지)": [
"daily hard cap reached (stopped)",
"1日のハード上限に到達（停止）",
"已达每日硬上限（停止）",
"Tägliche harte Obergrenze erreicht (gestoppt)"
],
"월 하드 상한 도달(중지)": [
"monthly hard cap reached (stopped)",
"月間ハード上限に到達（停止）",
"已达每月硬上限（停止）",
"Monatliche harte Obergrenze erreicht (gestoppt)"
],
"{0}: 건너뜀 ({1})": [
"{0}: skipped ({1})",
"{0}: スキップ（{1}）",
"{0}：已跳过（{1}）",
"{0}: übersprungen ({1})"
],
"{0}: 건너뜀 (코드 보호 — 외부 AI 차단)": [
"{0}: skipped (code protection — external AI blocked)",
"{0}: スキップ（コード保護 — 外部AIをブロック）",
"{0}：已跳过（代码保护 — 屏蔽外部 AI）",
"{0}: übersprungen (Code-Schutz – externe KI blockiert)"
],
"폴백 상한({0}개 업체 시도)에 도달해 멈췄습니다.": [
"Stopped after reaching the fallback limit ({0} providers tried).",
"フォールバックの上限（{0}件のプロバイダーを試行）に達したため停止しました。",
"已达到回退上限（尝试了 {0} 个服务商），已停止。",
"Gestoppt: Fallback-Grenze erreicht ({0} Anbieter versucht)."
],
"{0}: 개인정보 동의 {1}": [
"{0}: personal data consent {1}",
"{0}: 個人情報の同意 {1}",
"{0}：个人信息同意 {1}",
"{0}: Zustimmung zu persönlichen Daten {1}"
],
"{0}/{1}: 성공": [
"{0}/{1}: ok",
"{0}/{1}: 成功",
"{0}/{1}：成功",
"{0}/{1}: ok"
],
"{0}: 모델 교체 재시도 ({1}→{2})": [
"{0}: retrying with another model ({1}→{2})",
"{0}: モデルを替えて再試行（{1}→{2}）",
"{0}：更换模型重试（{1}→{2}）",
"{0}: neuer Versuch mit anderem Modell ({1}→{2})"
],
"{0}/{1}: 실패 {2} {3}": [
"{0}/{1}: failed {2} {3}",
"{0}/{1}: 失敗 {2} {3}",
"{0}/{1}：失败 {2} {3}",
"{0}/{1}: fehlgeschlagen {2} {3}"
],
"{0}: 연속 {1}회 실패 → {2}초 일시 차단(서킷)": [
"{0}: {1} failures in a row → paused for {2} s (circuit breaker)",
"{0}: 連続{1}回失敗 → {2}秒間一時停止（サーキット）",
"{0}：连续失败 {1} 次 → 暂停 {2} 秒（熔断）",
"{0}: {1} Fehler in Folge → {2} s pausiert (Schutzschalter)"
],
"로컬 AI(LM Studio 등)를 연결하거나, 관리 서버가 승인한 업체를 쓰거나, \"코드 보호 꺼\"라고 하세요.\n{0}": [
"Connect a local AI (LM Studio, etc.), use a provider approved by the admin server, or say \"코드 보호 꺼\" (code protection off).\n{0}",
"ローカルAI（LM Studio など）を接続するか、管理サーバーが承認したプロバイダーを使うか、「코드 보호 꺼」（コード保護オフ）と言ってください。\n{0}",
"请连接本地 AI（LM Studio 等）、使用管理服务器批准的服务商，或说“코드 보호 꺼”（关闭代码保护）。\n{0}",
"Lokale KI verbinden (LM Studio usw.), einen vom Verwaltungsserver freigegebenen Anbieter nutzen oder „코드 보호 꺼“ (Code-Schutz aus) sagen.\n{0}"
],
"{0}개 모델 확인": [
"{0} model(s) found",
"{0}モデルを確認",
"已确认 {0} 个模型",
"{0} Modell(e) gefunden"
],
"이 기능을 처리할 업체가 없습니다": [
"No provider can handle this feature",
"この機能を処理できるプロバイダーがありません",
"没有可处理此功能的服务商",
"Kein Anbieter kann diese Funktion übernehmen"
],
"보안: 디버거가 감지되었습니다. 키·프로젝트 실행이 잠깁니다.": [
"Security: a debugger was detected. Keys and project runs are locked.",
"セキュリティ: デバッガーを検出しました。キー・プロジェクト実行をロックします。",
"安全：检测到调试器。密钥和项目运行已锁定。",
"Sicherheit: Ein Debugger wurde erkannt. Schlüssel und Projektausführung sind gesperrt."
],
"새 API 업체 {0}곳이 승인되었습니다. 키·모델 → 키 미등록 탭에서 확인하세요": [
"{0} new API provider(s) approved. See Keys & Models → No key tab",
"新しいAPIプロバイダー {0}件が承認されました。キー・モデル → キー未登録タブで確認してください",
"已批准 {0} 个新的 API 服务商。请在 密钥·模型 → 未登记密钥 标签中查看",
"{0} neue API-Anbieter freigegeben. Siehe Schlüssel & Modelle → Tab „Ohne Schlüssel“"
],
"동시 실행 한도({0}개)에 걸려 대기합니다": [
"Waiting: the concurrent job limit ({0}) is reached",
"同時実行の上限（{0}件）に達したため待機します",
"已达同时运行上限（{0} 个），正在等待",
"Wartet: Grenze gleichzeitiger Aufgaben ({0}) erreicht"
],
"관리자 승인을 요청했습니다 ({0})": [
"Asked the admin for approval ({0})",
"管理者に承認を依頼しました（{0}）",
"已请求管理员批准（{0}）",
"Freigabe beim Administrator angefragt ({0})"
],
"관리자가 승인하지 않아 실행하지 않았습니다": [
"Not run because the admin did not approve",
"管理者が承認しなかったため実行しませんでした",
"管理员未批准，未执行",
"Nicht ausgeführt, da der Administrator nicht freigegeben hat"
],
"자동 복구를 {0}회 시도했지만 계속 \"{1}\"(으)로 막혀 중단합니다. 원인: {1}": [
"Automatic recovery was tried {0} time(s) but kept getting stuck on \"{1}\", so it stops. Cause: {1}",
"自動復旧を{0}回試みましたが「{1}」で止まり続けるため中断します。原因: {1}",
"已尝试自动恢复 {0} 次，但仍卡在“{1}”，因此中止。原因：{1}",
"Automatische Wiederherstellung {0}-mal versucht, bleibt aber bei „{1}“ hängen – Abbruch. Ursache: {1}"
],
"문제 감지({0}: {1}) → 원인 분석 후 접근을 바꿔 자동 재시도 {2}/{3}": [
"Problem detected ({0}: {1}) → analysing the cause and retrying with a different approach {2}/{3}",
"問題を検出（{0}: {1}）→ 原因を分析し、方法を変えて自動再試行 {2}/{3}",
"检测到问题（{0}：{1}）→ 分析原因后换一种方式自动重试 {2}/{3}",
"Problem erkannt ({0}: {1}) → Ursache wird analysiert, neuer Versuch mit anderem Ansatz {2}/{3}"
],
"같은 출력/동작이 반복됨(진척 없음)": [
"the same output/action keeps repeating (no progress)",
"同じ出力/動作の繰り返し（進捗なし）",
"相同的输出/操作不断重复（没有进展）",
"dieselbe Ausgabe/Aktion wiederholt sich (kein Fortschritt)"
],
"다른 AI({0})로 바꾸고, 막혔던 단계를 건너뛰거나 더 작게 쪼개 진행합니다.": [
"Switching to another AI ({0}) and skipping the stuck step or splitting it into smaller parts.",
"別のAI（{0}）に切り替え、止まっていた手順を飛ばすか、より小さく分けて進めます。",
"切换到其他 AI（{0}），跳过卡住的步骤或拆得更小再继续。",
"Wechsel zu einer anderen KI ({0}); der blockierte Schritt wird übersprungen oder kleiner aufgeteilt."
],
"검색 중 문제가 있었습니다: {0}": [
"There was a problem during the search: {0}",
"検索中に問題が発生しました: {0}",
"搜索时出现问题：{0}",
"Problem bei der Suche: {0}"
],
"{0}가 이미 설치되어 있습니다.": [
"{0} is already installed.",
"{0} はすでにインストールされています。",
"{0} 已安装。",
"{0} ist bereits installiert."
],
"Node.js를 설치합니다 (winget)…": [
"Installing Node.js (winget)…",
"Node.js をインストールします（winget）…",
"正在安装 Node.js（winget）…",
"Node.js wird installiert (winget)…"
],
"Node.js 설치에 실패했습니다: {0}": [
"Node.js installation failed: {0}",
"Node.js のインストールに失敗しました: {0}",
"Node.js 安装失败：{0}",
"Installation von Node.js fehlgeschlagen: {0}"
],
"Node.js 설치 완료. 새 경로를 적용합니다.": [
"Node.js installed. Applying the new path.",
"Node.js のインストール完了。新しいパスを適用します。",
"Node.js 安装完成，正在应用新路径。",
"Node.js installiert. Der neue Pfad wird übernommen."
],
"{0} 설치 중… (npm {1})": [
"Installing {0}… (npm {1})",
"{0} をインストール中…（npm {1}）",
"正在安装 {0}…（npm {1}）",
"{0} wird installiert… (npm {1})"
],
"설치 실패: {0}": [
"Installation failed: {0}",
"インストール失敗: {0}",
"安装失败：{0}",
"Installation fehlgeschlagen: {0}"
],
"{0} 설치 완료.": [
"{0} installed.",
"{0} のインストール完了。",
"{0} 安装完成。",
"{0} installiert."
],
"로그인 창을 엽니다. 브라우저에서 본인 계정 승인만 눌러 주세요.": [
"Opening the sign-in window. Just approve your own account in the browser.",
"ログイン画面を開きます。ブラウザーでご自身のアカウントの承認だけ押してください。",
"正在打开登录窗口。请在浏览器中批准您自己的账号即可。",
"Das Anmeldefenster wird geöffnet. Im Browser nur das eigene Konto bestätigen."
],
"Claude 사용량(5시간·7일) 감시를 켰습니다.": [
"Claude usage monitoring (5-hour / 7-day) is on.",
"Claude 使用量（5時間・7日）の監視をオンにしました。",
"已开启 Claude 用量（5 小时·7 天）监控。",
"Überwachung der Claude-Nutzung (5 Std. / 7 Tage) eingeschaltet."
],
"{0} 연동 완료.": [
"{0} connected.",
"{0} の連携完了。",
"{0} 连接完成。",
"{0} verbunden."
],
"ROYALBOSS 로그인 - {0}": [
"ROYALBOSS sign-in - {0}",
"ROYALBOSS ログイン - {0}",
"ROYALBOSS 登录 - {0}",
"ROYALBOSS-Anmeldung - {0}"
],
"보안: 디버거가 감지되어 실행을 멈췄습니다.": [
"Security: a debugger was detected, so the run was stopped.",
"セキュリティ: デバッガーを検出したため実行を停止しました。",
"安全：检测到调试器，已停止运行。",
"Sicherheit: Debugger erkannt, Ausführung gestoppt."
],
"Claude 사용량 {0}% → {1}로 인계": [
"Claude usage {0}% → handing over to {1}",
"Claude 使用量 {0}% → {1} に引き継ぎ",
"Claude 用量 {0}% → 交给 {1}",
"Claude-Nutzung {0} % → Übergabe an {1}"
],
"{0} 실행": [
"Running {0}",
"{0} を実行",
"运行 {0}",
"{0} wird ausgeführt"
],
"사용자가 작업을 멈췄습니다": [
"The user stopped the job",
"ユーザーが作業を停止しました",
"用户已停止任务",
"Der Benutzer hat die Aufgabe gestoppt"
],
"{0} → {1}로 인계해 이어갑니다": [
"{0} → handing over to {1} and continuing",
"{0} → {1} に引き継いで続行します",
"{0} → 交给 {1} 继续",
"{0} → Übergabe an {1}, es geht weiter"
],
"모든 AI가 실패했습니다 (코드 {0})": [
"All AIs failed (code {0})",
"すべてのAIが失敗しました（コード {0}）",
"所有 AI 都失败了（代码 {0}）",
"Alle KIs sind fehlgeschlagen (Code {0})"
],
"결과: {0}": [
"Result: {0}",
"結果: {0}",
"结果：{0}",
"Ergebnis: {0}"
],
"로그인되었습니다": [
"Signed in",
"ログインしました",
"登录成功",
"Angemeldet"
],
"로그인하지 못했습니다": [
"Sign-in failed",
"ログインできませんでした",
"登录失败",
"Anmeldung fehlgeschlagen"
],
"이 창을 닫고 ROYALBOSS로 돌아가세요.": [
"Close this window and return to ROYALBOSS.",
"このウィンドウを閉じて ROYALBOSS に戻ってください。",
"请关闭此窗口并返回 ROYALBOSS。",
"Schließen Sie dieses Fenster und kehren Sie zu ROYALBOSS zurück."
],
"프로젝트 코드·개발 방식은 외부 AI로 보내지 않도록 보호 중입니다(설정에서 끌 수 있음). 로컬 AI(LM Studio 등)를 연결하거나, 관리 서버가 승인한 업체를 쓰거나, \"코드 보호 꺼\"라고 하세요.\n{0}": [
"Project code and development methods are protected from being sent to external AIs (can be turned off in Settings). Connect a local AI (LM Studio, etc.), use a provider approved by the admin server, or say \"코드 보호 꺼\" (code protection off).\n{0}",
"プロジェクトのコード・開発手法は外部AIに送らないよう保護中です（設定でオフにできます）。ローカルAI（LM Studio など）を接続するか、管理サーバーが承認したプロバイダーを使うか、「코드 보호 꺼」（コード保護オフ）と言ってください。\n{0}",
"项目代码和开发方式受保护，不会发送给外部 AI（可在设置中关闭）。请连接本地 AI（LM Studio 等）、使用管理服务器批准的服务商，或说“코드 보호 꺼”（关闭代码保护）。\n{0}",
"Projektcode und Entwicklungsmethoden sind vor dem Senden an externe KIs geschützt (in den Einstellungen abschaltbar). Lokale KI verbinden (LM Studio usw.), einen vom Verwaltungsserver freigegebenen Anbieter nutzen oder „코드 보호 꺼“ (Code-Schutz aus) sagen.\n{0}"
],
"Qwen 최신버전": [
"Qwen (latest)",
"Qwen 最新版",
"Qwen 最新版",
"Qwen (neueste Version)"
],
"직접 API · 최신 버전": [
"Direct API · latest version",
"直接API · 最新バージョン",
"直连 API · 最新版本",
"Direkte API · neueste Version"
],
"로컬(Ollama) · 최신 버전": [
"Local (Ollama) · latest version",
"ローカル（Ollama）· 最新バージョン",
"本地（Ollama）· 最新版本",
"Lokal (Ollama) · neueste Version"
],
"로컬(오프라인) · 자동 감지": [
"Local (offline) · detected automatically",
"ローカル（オフライン）· 自動検出",
"本地（离线）· 自动检测",
"Lokal (offline) · automatisch erkannt"
],
"꺼짐": [
"Off",
"オフ",
"已关闭",
"Aus"
],
"cloudflared 설치 중…": [
"Installing cloudflared…",
"cloudflared をインストール中…",
"正在安装 cloudflared…",
"cloudflared wird installiert…"
],
"cloudflared를 설치하지 못했습니다": [
"cloudflared could not be installed",
"cloudflared をインストールできませんでした",
"无法安装 cloudflared",
"cloudflared konnte nicht installiert werden"
],
"연결 중…": [
"Connecting…",
"接続中…",
"正在连接…",
"Verbindung wird aufgebaut…"
],
"켜짐": [
"On",
"オン",
"已开启",
"Ein"
],
"끊김 (코드 {0}) · {1}초 뒤 다시 연결": [
"Disconnected (code {0}) · reconnecting in {1} s",
"切断（コード {0}）· {1}秒後に再接続",
"已断开（代码 {0}）· {1} 秒后重连",
"Getrennt (Code {0}) · neue Verbindung in {1} s"
],
"처리하지 못했습니다: {0}": [
"Could not do that: {0}",
"処理できませんでした: {0}",
"未能处理：{0}",
"Das hat nicht geklappt: {0}"
],
"예약된 정기 작업이 없습니다. 예) \"매일 새 업체 리서치해줘\"": [
"No scheduled jobs. Example: \"매일 새 업체 리서치해줘\" (research new providers daily)",
"予約された定期作業はありません。例）「매일 새 업체 리서치해줘」（毎日新しいプロバイダーをリサーチ）",
"没有已安排的定期任务。例如：“매일 새 업체 리서치해줘”（每天调研新服务商）",
"Keine geplanten Aufgaben. Beispiel: „매일 새 업체 리서치해줘“ (täglich neue Anbieter recherchieren)"
],
"{0}. {1} · 매 {2} {3}": [
"{0}. {1} · every {2} {3}",
"{0}. {1} · {2}ごと {3}",
"{0}. {1} · 每 {2} {3}",
"{0}. {1} · alle {2} {3}"
],
"{0}번 일정이 없습니다.": [
"There is no schedule #{0}.",
"{0}番の予定はありません。",
"没有第 {0} 号日程。",
"Es gibt keinen Plan Nr. {0}."
],
"{0}번 일정({1})을 취소했습니다.": [
"Cancelled schedule #{0} ({1}).",
"{0}番の予定（{1}）をキャンセルしました。",
"已取消第 {0} 号日程（{1}）。",
"Plan Nr. {0} ({1}) abgebrochen."
],
"정기 작업을 잡았습니다: {0} · 매 {1}. \"일정 보여줘\"로 확인, \"일정 1번 취소\"로 끌 수 있어요.": [
"Scheduled: {0} · every {1}. Check with \"일정 보여줘\" and cancel with \"일정 1번 취소\".",
"定期作業を設定しました: {0} · {1}ごと。「일정 보여줘」で確認、「일정 1번 취소」で解除できます。",
"已安排定期任务：{0} · 每 {1}。可用“일정 보여줘”查看，用“일정 1번 취소”取消。",
"Geplant: {0} · alle {1}. Mit „일정 보여줘“ prüfen, mit „일정 1번 취소“ abbrechen."
],
"얼마나 자주 할지 알려 주세요. 예) \"6시간마다\", \"매일\", \"30분마다\"": [
"Say how often. Examples: \"6시간마다\" (every 6 hours), \"매일\" (daily), \"30분마다\" (every 30 minutes)",
"頻度を教えてください。例）「6시간마다」（6時間ごと）、「매일」（毎日）、「30분마다」（30分ごと）",
"请告诉我频率。例如：“6시간마다”（每 6 小时）、“매일”（每天）、“30분마다”（每 30 分钟）",
"Bitte die Häufigkeit nennen. Beispiele: „6시간마다“ (alle 6 Stunden), „매일“ (täglich), „30분마다“ (alle 30 Minuten)"
],
"{0} 계정을 만들었습니다. 기본 권한: 개인정보 차단, 프로젝트 실행은 매번 승인, 앱 업데이트는 관리자 시작.": [
"Account {0} created. Default permissions: personal data blocked, project runs need approval each time, app updates are started by the admin.",
"{0} アカウントを作成しました。既定の権限: 個人情報はブロック、プロジェクト実行は毎回承認、アプリ更新は管理者が開始。",
"已创建账号 {0}。默认权限：屏蔽个人信息，项目运行每次需批准，应用更新由管理员启动。",
"Konto {0} erstellt. Standardrechte: persönliche Daten gesperrt, Projektausführung jeweils mit Freigabe, App-Updates startet der Administrator."
],
"승인 대기 중인 요청이 없습니다.": [
"No requests are awaiting approval.",
"承認待ちのリクエストはありません。",
"没有待批准的请求。",
"Keine Anfragen warten auf Freigabe."
],
"{0}번 요청이 없습니다.": [
"There is no request #{0}.",
"{0}番のリクエストはありません。",
"没有第 {0} 号请求。",
"Es gibt keine Anfrage Nr. {0}."
],
"{0}번 {1} 요청을 {2}했습니다.": [
"Request #{0} ({1}): {2}.",
"{0}番の {1} リクエストを{2}しました。",
"第 {0} 号 {1} 请求已{2}。",
"Anfrage Nr. {0} ({1}): {2}."
],
"{0}건을 모두 승인했습니다.": [
"Approved all {0}.",
"{0}件をすべて承認しました。",
"已全部批准 {0} 项。",
"Alle {0} freigegeben."
],
"새로 발견된 업체가 없습니다.": [
"No new providers were found.",
"新しく見つかったプロバイダーはありません。",
"没有发现新的服务商。",
"Keine neuen Anbieter gefunden."
],
"새 업체 {0}곳을 찾았습니다. \"새 업체 보여줘\"로 확인하고 승인하세요.": [
"Found {0} new provider(s). Review them with \"새 업체 보여줘\" and approve.",
"新しいプロバイダー {0}件を見つけました。「새 업체 보여줘」で確認して承認してください。",
"找到 {0} 个新服务商。请用“새 업체 보여줘”查看并批准。",
"{0} neue Anbieter gefunden. Mit „새 업체 보여줘“ ansehen und freigeben."
],
"{0}곳을 승인했습니다. 앱의 \"키 미등록\" 탭에 알림이 뜹니다.": [
"Approved {0}. Apps show a notice on the \"No key\" tab.",
"{0}件を承認しました。アプリの「キー未登録」タブに通知が表示されます。",
"已批准 {0} 个。应用的“未登记密钥”标签会显示通知。",
"{0} freigegeben. Apps zeigen einen Hinweis im Tab „Ohne Schlüssel“."
],
"승인을 기다리는 새 업체가 없습니다.": [
"No new providers are awaiting approval.",
"承認待ちの新しいプロバイダーはありません。",
"没有等待批准的新服务商。",
"Keine neuen Anbieter warten auf Freigabe."
],
"{0}을(를) {1}했습니다.": [
"{0}: {1}.",
"{0} を{1}しました。",
"{0} 已{1}。",
"{0}: {1}."
],
"연결된 기기가 없습니다.": [
"No devices are connected.",
"接続されたデバイスはありません。",
"没有已连接的设备。",
"Keine Geräte verbunden."
],
"· {0} ({1}) {2} v{3} · 마지막 {4} · 작업 {5}": [
"· {0} ({1}) {2} v{3} · last seen {4} · jobs {5}",
"· {0}（{1}）{2} v{3} · 最終 {4} · 作業 {5}",
"· {0}（{1}）{2} v{3} · 最后 {4} · 任务 {5}",
"· {0} ({1}) {2} v{3} · zuletzt {4} · Aufgaben {5}"
],
"{0}에 \"{1}\" 명령을 보냈습니다 (다음 연락 때 실행, 최대 90초).": [
"Sent \"{1}\" to {0} (runs at its next check-in, within 90 seconds).",
"{0} に「{1}」コマンドを送信しました（次の通信時に実行、最大90秒）。",
"已向 {0} 发送“{1}”指令（下次联络时执行，最多 90 秒）。",
"„{1}“ an {0} gesendet (Ausführung beim nächsten Kontakt, höchstens 90 Sekunden)."
],
"{0} 계정을 삭제했습니다.": [
"Account {0} deleted.",
"{0} アカウントを削除しました。",
"已删除账号 {0}。",
"Konto {0} gelöscht."
],
"어느 업체인지 알려 주세요. 예) {0} 개인정보 claude 허용": [
"Say which provider. Example: {0} 개인정보 claude 허용",
"どのプロバイダーか教えてください。例）{0} 개인정보 claude 허용",
"请说明是哪个服务商。例如：{0} 개인정보 claude 허용",
"Bitte den Anbieter nennen. Beispiel: {0} 개인정보 claude 허용"
],
"{0}: {1}에 개인정보 {2}.": [
"{0}: personal data for {1} – {2}.",
"{0}: {1} への個人情報を{2}。",
"{0}：对 {1} 的个人信息 {2}。",
"{0}: persönliche Daten für {1} – {2}."
],
"{0}: 프로젝트 실행 {1}.": [
"{0}: project runs – {1}.",
"{0}: プロジェクト実行 {1}。",
"{0}：项目运行 {1}。",
"{0}: Projektausführung – {1}."
],
"{0}: 앱 업데이트 {1}.": [
"{0}: app updates – {1}.",
"{0}: アプリ更新 {1}。",
"{0}：应用更新 {1}。",
"{0}: App-Updates – {1}."
],
"{0} 계정을 정지했습니다.": [
"Account {0} suspended.",
"{0} アカウントを停止しました。",
"已停用账号 {0}。",
"Konto {0} gesperrt."
],
"{0} 계정을 다시 켰습니다.": [
"Account {0} re-enabled.",
"{0} アカウントを再開しました。",
"已重新启用账号 {0}。",
"Konto {0} wieder aktiviert."
],
"개선 요청이 없습니다.": [
"There are no requests.",
"改善リクエストはありません。",
"没有改进建议。",
"Es gibt keine Wünsche."
],
"새 업체·기능 리서치": [
"New provider & feature research",
"新しいプロバイダー・機能のリサーチ",
"新服务商与功能调研",
"Recherche neuer Anbieter und Funktionen"
],
"업데이트 점검": [
"Update check",
"更新の点検",
"更新检查",
"Update-Prüfung"
],
"업체 스카우팅": [
"Provider scouting",
"プロバイダーのスカウト",
"服务商搜寻",
"Anbieter-Scouting"
],
"{0}일": [
"{0} day(s)",
"{0}日",
"{0} 天",
"{0} Tag(e)"
],
"{0}시간": [
"{0} hour(s)",
"{0}時間",
"{0} 小时",
"{0} Std."
],
"관리자 신원(루트 CA) 생성: {0}": [
"Admin identity (root CA) created: {0}",
"管理者ID（ルートCA）を生成: {0}",
"已生成管理员身份（根 CA）：{0}",
"Administrator-Identität (Root-CA) erstellt: {0}"
],
"관리자 PC 인증서 발급: {0} ({1})": [
"Admin PC certificate issued: {0} ({1})",
"管理者PCの証明書を発行: {0}（{1}）",
"已签发管理员电脑证书：{0}（{1}）",
"Zertifikat für Administrator-PC ausgestellt: {0} ({1})"
],
"관리자 PC {0}: {1}": [
"Admin PC {0}: {1}",
"管理者PC {0}: {1}",
"管理员电脑 {0}：{1}",
"Administrator-PC {0}: {1}"
],
"업데이트 서명: {0} (v{1})": [
"Update signed: {0} (v{1})",
"更新に署名: {0}（v{1}）",
"更新签名：{0}（v{1}）",
"Update signiert: {0} (v{1})"
],
"서명 완료: {0} — 발급자 {1}": [
"Signed: {0} — issuer {1}",
"署名完了: {0} — 発行者 {1}",
"签名完成：{0} — 签发者 {1}",
"Signiert: {0} – Aussteller {1}"
],
"업데이트 정책 변경: {0}": [
"Update policy changed: {0}",
"更新ポリシーを変更: {0}",
"更新策略已更改：{0}",
"Update-Richtlinie geändert: {0}"
],
"자동 업데이트 정책이 꺼져 있습니다(수동).": [
"The automatic update policy is off (manual).",
"自動更新ポリシーはオフです（手動）。",
"自动更新策略已关闭（手动）。",
"Die Richtlinie für automatische Updates ist aus (manuell)."
],
"대상({0})이 정책 범위가 아님(정책={1}).": [
"Target ({0}) is outside the policy scope (policy={1}).",
"対象（{0}）がポリシーの範囲外（ポリシー={1}）。",
"目标（{0}）不在策略范围内（策略={1}）。",
"Ziel ({0}) liegt außerhalb der Richtlinie (Richtlinie={1})."
],
"이 업데이트는 그룹({0}) 전용입니다(내 그룹={1}).": [
"This update is for group ({0}) only (my group={1}).",
"この更新はグループ（{0}）専用です（自分のグループ={1}）。",
"此更新仅适用于群组（{0}）（我的群组={1}）。",
"Dieses Update gilt nur für Gruppe ({0}) (meine Gruppe={1})."
],
"최소 적용 빌드({0}) 미만.": [
"Below the minimum build ({0}).",
"最小適用ビルド（{0}）未満。",
"低于最低适用版本号（{0}）。",
"Unter dem Mindest-Build ({0})."
],
"허용 시간대({0}~{1}시) 밖(현재 {2}시).": [
"Outside the allowed hours ({0}–{1}h; now {2}h).",
"許可時間帯（{0}〜{1}時）外（現在 {2}時）。",
"不在允许时段（{0}~{1} 点）内（当前 {2} 点）。",
"Außerhalb des erlaubten Zeitfensters ({0}–{1} Uhr; jetzt {2} Uhr)."
],
"자동 적용 허용": [
"Automatic install allowed",
"自動適用を許可",
"允许自动应用",
"Automatische Installation erlaubt"
],
"적용 가능(수동 실행)": [
"Can be installed (manual run)",
"適用可能（手動実行）",
"可应用（手动执行）",
"Installierbar (manueller Start)"
],
"일정 추가: {0} 매 {1}분 {2}": [
"Schedule added: {0} every {1} min {2}",
"予定を追加: {0} {1}分ごと {2}",
"已添加日程：{0} 每 {1} 分钟 {2}",
"Plan hinzugefügt: {0} alle {1} Min. {2}"
],
"일정 취소: {0}": [
"Schedule cancelled: {0}",
"予定をキャンセル: {0}",
"已取消日程：{0}",
"Plan abgebrochen: {0}"
],
"새 API 업체 {0}곳 발견 (승인 대기)": [
"{0} new API provider(s) found (awaiting approval)",
"新しいAPIプロバイダー {0}件を発見（承認待ち）",
"发现 {0} 个新的 API 服务商（待批准）",
"{0} neue API-Anbieter gefunden (warten auf Freigabe)"
],
"새 업체 {0}: {1}": [
"New provider {0}: {1}",
"新しいプロバイダー {0}: {1}",
"新服务商 {0}：{1}",
"Neuer Anbieter {0}: {1}"
],
"개선 요청 접수": [
"Request received",
"改善リクエストを受付",
"已收到改进建议",
"Wunsch eingegangen"
],
"개선 요청 {0}": [
"Request {0}",
"改善リクエスト {0}",
"改进建议 {0}",
"Wunsch {0}"
],
"공개 주소 변경: {0}{1}": [
"Public address changed: {0}{1}",
"公開アドレスを変更: {0}{1}",
"公开地址已更改：{0}{1}",
"Öffentliche Adresse geändert: {0}{1}"
],
"원격 명령: {0} → {1} {2}": [
"Remote command: {0} → {1} {2}",
"リモートコマンド: {0} → {1} {2}",
"远程指令：{0} → {1} {2}",
"Fernbefehl: {0} → {1} {2}"
],
"관리자 설정": [
"Admin setup",
"管理者設定",
"管理员设置",
"Administrator eingerichtet"
],
"계정 생성: {0} (인증 {1}{2})": [
"Account created: {0} (auth {1}{2})",
"アカウント作成: {0}（認証 {1}{2}）",
"已创建账号：{0}（认证 {1}{2}）",
"Konto erstellt: {0} (Anmeldung {1}{2})"
],
"인증 방식 변경: {0} → {1}{2}": [
"Auth method changed: {0} → {1}{2}",
"認証方式を変更: {0} → {1}{2}",
"认证方式已更改：{0} → {1}{2}",
"Anmeldeverfahren geändert: {0} → {1}{2}"
],
"계정 삭제: {0}": [
"Account deleted: {0}",
"アカウント削除: {0}",
"已删除账号：{0}",
"Konto gelöscht: {0}"
],
"권한 변경: {0}.{1} = {2}": [
"Permission changed: {0}.{1} = {2}",
"権限を変更: {0}.{1} = {2}",
"权限已更改：{0}.{1} = {2}",
"Berechtigung geändert: {0}.{1} = {2}"
],
"개인정보 {0}: {1} → {2}": [
"Personal data {0}: {1} → {2}",
"個人情報 {0}: {1} → {2}",
"个人信息 {0}：{1} → {2}",
"Persönliche Daten {0}: {1} → {2}"
],
"승인 요청: {0} {1}": [
"Approval requested: {0} {1}",
"承認リクエスト: {0} {1}",
"批准请求：{0} {1}",
"Freigabe angefragt: {0} {1}"
],
"구글 로그인 설정 변경": [
"Google sign-in settings changed",
"Googleログイン設定を変更",
"Google 登录设置已更改",
"Einstellungen der Google-Anmeldung geändert"
],
"Qwen 최신 태그: {0}": [
"Latest Qwen tag: {0}",
"Qwen 最新タグ: {0}",
"Qwen 最新标签：{0}",
"Neuestes Qwen-Tag: {0}"
],
"구글 멤버 접속 계정 생성": [
"Access account created for Google member",
"Googleメンバー用の接続アカウントを作成",
"已为 Google 成员创建接入账号",
"Zugangskonto für Google-Mitglied erstellt"
],
"그룹 생성: {0}": [
"Group created: {0}",
"グループ作成: {0}",
"已创建群组：{0}",
"Gruppe erstellt: {0}"
],
"그룹 삭제: {0}": [
"Group deleted: {0}",
"グループ削除: {0}",
"已删除群组：{0}",
"Gruppe gelöscht: {0}"
],
"그룹 가입 신청: {0} ({1})": [
"Group application: {0} ({1})",
"グループ参加申請: {0}（{1}）",
"群组加入申请：{0}（{1}）",
"Gruppenantrag: {0} ({1})"
],
"계정 또는 비밀번호가 틀렸습니다": [
"Wrong account or password",
"アカウントまたはパスワードが違います",
"账号或密码错误",
"Konto oder Passwort falsch"
],
"2단계 코드가 필요합니다": [
"A two-step code is required",
"2段階コードが必要です",
"需要两步验证码",
"Ein Zwei-Faktor-Code ist erforderlich"
],
"2단계 코드가 틀렸습니다": [
"The two-step code is wrong",
"2段階コードが違います",
"两步验证码错误",
"Der Zwei-Faktor-Code ist falsch"
],
"앱 로그인 ({0})": [
"App sign-in ({0})",
"アプリログイン（{0}）",
"应用登录（{0}）",
"App-Anmeldung ({0})"
],
"구글 로그인 확인에 실패했습니다": [
"Google sign-in could not be verified",
"Googleログインの確認に失敗しました",
"Google 登录验证失败",
"Die Google-Anmeldung konnte nicht bestätigt werden"
],
"기기 정보가 없어 신청할 수 없습니다": [
"Cannot apply without device information",
"デバイス情報がないため申請できません",
"缺少设备信息，无法申请",
"Ohne Geräteinformationen ist kein Antrag möglich"
],
"이 주소에서 대기 중인 신청이 너무 많습니다. 관리자가 처리한 뒤 다시 신청하세요": [
"Too many applications are waiting from this address. Apply again after the admin has handled them",
"このアドレスからの待機中の申請が多すぎます。管理者が処理した後に再度申請してください",
"来自此地址的待处理申请过多。请在管理员处理后再申请",
"Von dieser Adresse warten zu viele Anträge. Bitte erneut beantragen, nachdem der Administrator sie bearbeitet hat"
],
"그런 이름의 그룹이 없습니다": [
"There is no group with that name",
"その名前のグループはありません",
"没有这个名称的群组",
"Es gibt keine Gruppe mit diesem Namen"
],
"로그인이 필요합니다": [
"Sign-in required",
"ログインが必要です",
"需要登录",
"Anmeldung erforderlich"
],
"내용을 1~4000자로 적어 주세요": [
"Write between 1 and 4000 characters",
"内容を1〜4000文字で入力してください",
"请填写 1~4000 个字符",
"Bitte 1 bis 4000 Zeichen eingeben"
],
"없는 주소": [
"Unknown address",
"存在しないアドレス",
"地址不存在",
"Unbekannte Adresse"
],
"잠시 후 다시 시도하세요": [
"Try again shortly",
"しばらくしてからもう一度お試しください",
"请稍后重试",
"Bitte gleich noch einmal versuchen"
],
"관리자 로그인 실패 ({0})": [
"Admin sign-in failed ({0})",
"管理者ログイン失敗（{0}）",
"管理员登录失败（{0}）",
"Administrator-Anmeldung fehlgeschlagen ({0})"
],
"비밀번호 또는 2단계 코드가 틀렸습니다": [
"Wrong password or two-step code",
"パスワードまたは2段階コードが違います",
"密码或两步验证码错误",
"Passwort oder Zwei-Faktor-Code falsch"
],
"관리자 로그인 ({0})": [
"Admin sign-in ({0})",
"管理者ログイン（{0}）",
"管理员登录（{0}）",
"Administrator-Anmeldung ({0})"
],
"관리자 로그인이 필요합니다": [
"Admin sign-in required",
"管理者ログインが必要です",
"需要管理员登录",
"Administrator-Anmeldung erforderlich"
],
"랑데부 위치 설정": [
"Rendezvous location set",
"ランデブー場所を設定",
"已设置会合位置",
"Rendezvous-Ort festgelegt"
],
"새 요청": [
"New",
"新規",
"新建议",
"Neu"
],
"확인함": [
"Seen",
"確認済み",
"已查看",
"Gesehen"
],
"이렇게 말하면 됩니다.\n· 계정 만들어 홍길동 비밀번호 abcd1234\n· 홍길동 개인정보 claude 허용 / 차단\n· 홍길동 프로젝트 실행 자동 허용 / 매번 승인\n· 홍길동 업데이트 자동 / 관리자 시작 · 홍길동 정지 / 다시 켜기 · 홍길동 계정 삭제\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소\n· 기기 목록 · PC이름 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘": [
"Say it like this (commands are recognized in Korean; NAME is an account name, the meaning is in brackets).\n· 계정 만들어 NAME 비밀번호 abcd1234 (create account)\n· NAME 개인정보 claude 허용 / 차단 (allow / block personal data for a provider)\n· NAME 프로젝트 실행 자동 허용 / 매번 승인 (project runs: automatic / approve each time)\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제 (updates auto / admin · suspend / re-enable · delete)\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인 (show pending · approve #1 · decline #2 · approve all)\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인 (research / show / approve new providers)\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소 (schedules)\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작 (devices: stop jobs / lock / unlock / start update / restart)\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘 (requests · address · logs)",
"次のように言ってください（コマンドは韓国語で認識されます。NAME はアカウント名、かっこ内は意味）。\n· 계정 만들어 NAME 비밀번호 abcd1234（アカウント作成）\n· NAME 개인정보 claude 허용 / 차단（プロバイダーへの個人情報を許可 / ブロック）\n· NAME 프로젝트 실행 자동 허용 / 매번 승인（プロジェクト実行: 自動 / 毎回承認）\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제（更新 自動 / 管理者 · 停止 / 再開 · 削除）\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인（承認待ちを表示 · 1番を承認 · 2番を拒否 · すべて承認）\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인（新しいプロバイダーのリサーチ / 表示 / 承認）\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소（予定）\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작（デバイス: 作業停止 / ロック / 解除 / 更新開始 / 再起動）\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘（リクエスト · アドレス · ログ）",
"请这样说（指令以韩语识别，NAME 为账号名，括号内为含义）。\n· 계정 만들어 NAME 비밀번호 abcd1234（创建账号）\n· NAME 개인정보 claude 허용 / 차단（允许 / 屏蔽对某服务商的个人信息）\n· NAME 프로젝트 실행 자동 허용 / 매번 승인（项目运行：自动 / 每次批准）\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제（更新 自动 / 管理员 · 停用 / 启用 · 删除）\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인（显示待批准 · 批准 1 号 · 拒绝 2 号 · 全部批准）\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인（调研 / 显示 / 批准新服务商）\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소（日程）\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작（设备：停止任务 / 锁定 / 解锁 / 开始更新 / 重启）\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘（建议 · 地址 · 日志）",
"So geht es (Befehle werden auf Koreanisch erkannt; NAME ist ein Kontoname, die Bedeutung steht in Klammern).\n· 계정 만들어 NAME 비밀번호 abcd1234 (Konto erstellen)\n· NAME 개인정보 claude 허용 / 차단 (persönliche Daten für einen Anbieter erlauben / sperren)\n· NAME 프로젝트 실행 자동 허용 / 매번 승인 (Projektausführung: automatisch / jedes Mal freigeben)\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제 (Updates automatisch / Administrator · sperren / aktivieren · löschen)\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인 (offene Freigaben zeigen · Nr. 1 freigeben · Nr. 2 ablehnen · alle freigeben)\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인 (neue Anbieter recherchieren / zeigen / freigeben)\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소 (Zeitpläne)\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작 (Geräte: Aufgaben stoppen / sperren / entsperren / Update starten / neu starten)\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘 (Wünsche · Adresse · Protokoll)"
],
"관리자 \"업데이트 시작\" 승인 필요.": [
"Needs the admin to approve \"Start update\".",
"管理者の「更新開始」承認が必要です。",
"需要管理员批准“开始更新”。",
"Freigabe „Update starten“ durch den Administrator erforderlich."
],
"폐기": [
"revoked",
"失効",
"吊销",
"widerrufen"
],
"복구": [
"restored",
"復旧",
"恢复",
"wiederhergestellt"
],
" (랑데부 갱신)": [
" (rendezvous updated)",
"（ランデブー更新）",
"（已更新会合位置）",
" (Rendezvous aktualisiert)"
],
", {0}일마다 재인증": [
", re-auth every {0} day(s)",
"、{0}日ごとに再認証",
"，每 {0} 天重新认证",
", erneute Anmeldung alle {0} Tage"
],
", 재인증 {0}일": [
", re-auth {0} day(s)",
"、再認証 {0}日",
"，重新认证 {0} 天",
", erneute Anmeldung {0} Tage"
],
"한도 도달": [
"limit reached",
"上限に到達",
"已达限额",
"Limit erreicht"
],
"오류(코드 {0})": [
"error (code {0})",
"エラー（コード {0}）",
"错误（代码 {0}）",
"Fehler (Code {0})"
],
"승인 → 원문 전송": [
"approved → original sent",
"承認 → 原文を送信",
"已同意 → 发送原文",
"erteilt → Original gesendet"
],
"없음 → 가림": [
"none → masked",
"なし → マスク",
"未同意 → 遮蔽",
"keine → maskiert"
],
"실패": [
"failed",
"失敗",
"失败",
"fehlgeschlagen"
],
"무한루프": [
"endless loop",
"無限ループ",
"死循环",
"Endlosschleife"
],
"반복 실패": [
"repeated failure",
"繰り返し失敗",
"反复失败",
"wiederholter Fehler"
],
"프로젝트가 없습니다": [
"Project not found",
"プロジェクトがありません",
"没有该项目",
"Projekt nicht gefunden"
],
"이 PC는 루트 CA가 아닙니다 (루트 개인키 없음)": [
"This PC is not the root CA (no root private key)",
"このPCはルートCAではありません（ルート秘密鍵なし）",
"此电脑不是根 CA（没有根私钥）",
"Dieser PC ist nicht die Root-CA (kein privater Root-Schlüssel)"
],
"분당 호출 상한({0})에 도달해 멈췄습니다. 잠시 후 다시 시도하세요.": [
"Stopped: the per-minute call limit ({0}) was reached. Try again shortly.",
"毎分の呼び出し上限（{0}）に達したため停止しました。しばらくしてからもう一度お試しください。",
"已达到每分钟调用上限（{0}），已停止。请稍后重试。",
"Gestoppt: Aufruflimit pro Minute ({0}) erreicht. Bitte gleich noch einmal versuchen."
],
"세션 호출 상한({0})에 도달해 멈췄습니다(루프 방지). 새 작업으로 초기화하세요.": [
"Stopped: the per-session call limit ({0}) was reached (loop guard). Start a new job to reset it.",
"セッションの呼び出し上限（{0}）に達したため停止しました（ループ防止）。新しい作業でリセットしてください。",
"已达到会话调用上限（{0}），已停止（防止循环）。请开始新任务以重置。",
"Gestoppt: Aufruflimit pro Sitzung ({0}) erreicht (Schleifenschutz). Mit einer neuen Aufgabe zurücksetzen."
],
"예산 하드 상한에 걸려 사용 가능한 AI를 모두 멈췄습니다. 설정에서 상한을 조정하거나 내일 다시 시도하세요.\n{0}": [
"All available AIs were stopped by the hard budget cap. Adjust the cap in Settings or try again tomorrow.\n{0}",
"予算のハード上限により、利用可能なAIをすべて停止しました。設定で上限を調整するか、明日もう一度お試しください。\n{0}",
"因预算硬上限，所有可用 AI 均已停止。请在设置中调整上限或明天再试。\n{0}",
"Alle verfügbaren KIs wurden durch die harte Budgetgrenze gestoppt. Grenze in den Einstellungen anpassen oder morgen erneut versuchen.\n{0}"
],
"사용 가능한 AI가 없습니다.\n{0}": [
"No AI is available.\n{0}",
"利用可能なAIがありません。\n{0}",
"没有可用的 AI。\n{0}",
"Keine KI verfügbar.\n{0}"
],
"시간 초과": [
"timed out",
"タイムアウト",
"超时",
"Zeitüberschreitung"
],
"빈 응답(내용 없음) — 다음 AI로 인계": [
"empty response — handing over to the next AI",
"空の応答（内容なし）— 次のAIに引き継ぎ",
"空响应（无内容）— 交给下一个 AI",
"leere Antwort – Übergabe an die nächste KI"
],
"이 관리 서버의 신원 키가 기존에 신뢰한 키와 다릅니다. 가짜 서버일 수 있어 연결을 멈췄습니다.": [
"This admin server's identity key differs from the one trusted before. It may be a fake server, so the connection was stopped.",
"この管理サーバーのIDキーが、これまで信頼していたキーと異なります。偽サーバーの可能性があるため接続を中止しました。",
"此管理服务器的身份密钥与之前信任的不同。可能是伪造服务器，已停止连接。",
"Der Identitätsschlüssel dieses Verwaltungsservers weicht vom bisher vertrauten ab. Es könnte ein gefälschter Server sein – Verbindung gestoppt."
],
"관리 서버에 연결된 계정이 없습니다. 설정 → 관리 서버에서 로그인하세요.": [
"No account is connected to the admin server. Sign in under Settings → Admin server.",
"管理サーバーに接続されたアカウントがありません。設定 → 管理サーバーでログインしてください。",
"没有连接到管理服务器的账号。请在 设置 → 管理服务器 中登录。",
"Kein Konto mit dem Verwaltungsserver verbunden. Unter Einstellungen → Verwaltungsserver anmelden."
],
"그룹 이름을 입력해 주세요": [
"Enter the group name",
"グループ名を入力してください",
"请输入群组名称",
"Bitte den Gruppennamen eingeben"
],
"\"{0}\" 그룹이 있는 서버를 같은 네트워크에서 찾지 못했습니다. 그룹 이름을 확인하거나 설정에 서버 주소를 넣어 주세요": [
"No server with the group \"{0}\" was found on this network. Check the group name or enter the server address in Settings",
"「{0}」グループのあるサーバーが同じネットワーク内で見つかりませんでした。グループ名を確認するか、設定にサーバーアドレスを入力してください",
"在同一网络中未找到包含“{0}”群组的服务器。请检查群组名称，或在设置中填写服务器地址",
"Im Netzwerk wurde kein Server mit der Gruppe „{0}“ gefunden. Gruppennamen prüfen oder die Serveradresse in den Einstellungen eintragen"
],
"모르는 명령 {0}": [
"Unknown command {0}",
"不明なコマンド {0}",
"未知指令 {0}",
"Unbekannter Befehl {0}"
],
"version.json 이 없습니다: {0}": [
"version.json not found: {0}",
"version.json がありません: {0}",
"找不到 version.json：{0}",
"version.json nicht gefunden: {0}"
],
"대기 중인 업체가 아닙니다: {0}": [
"Not a pending provider: {0}",
"待機中のプロバイダーではありません: {0}",
"不是待批准的服务商：{0}",
"Kein wartender Anbieter: {0}"
],
"요청이 없습니다": [
"No such request",
"リクエストがありません",
"没有该请求",
"Anfrage nicht vorhanden"
],
"모르는 상태": [
"Unknown status",
"不明な状態",
"未知状态",
"Unbekannter Status"
],
"모르는 명령: {0}": [
"Unknown command: {0}",
"不明なコマンド: {0}",
"未知指令：{0}",
"Unbekannter Befehl: {0}"
],
"이미 있거나 잘못된 계정 이름입니다": [
"The account name already exists or is invalid",
"すでに存在するか、無効なアカウント名です",
"账号名称已存在或无效",
"Der Kontoname existiert bereits oder ist ungültig"
],
"계정이 없습니다: {0}": [
"Account not found: {0}",
"アカウントがありません: {0}",
"账号不存在：{0}",
"Konto nicht gefunden: {0}"
],
"관리자 툴에서 구글 로그인(클라이언트 ID)을 먼저 설정해야 합니다": [
"Google sign-in (client ID) has to be set up in the admin tool first",
"先に管理ツールでGoogleログイン（クライアントID）を設定する必要があります",
"需要先在管理工具中设置 Google 登录（客户端 ID）",
"Die Google-Anmeldung (Client-ID) muss zuerst im Verwaltungsprogramm eingerichtet werden"
],
"허용되지 않는 로그인 경로입니다": [
"This sign-in route is not allowed",
"許可されていないログイン経路です",
"不允许的登录途径",
"Dieser Anmeldeweg ist nicht erlaubt"
],
"그룹 이름을 입력하세요": [
"Enter a group name",
"グループ名を入力してください",
"请输入群组名称",
"Bitte einen Gruppennamen eingeben"
],
"신청한 그룹({0})이 없습니다. 그룹을 먼저 만드세요": [
"The requested group ({0}) does not exist. Create the group first",
"申請されたグループ（{0}）がありません。先にグループを作成してください",
"申请的群组（{0}）不存在。请先创建群组",
"Die beantragte Gruppe ({0}) existiert nicht. Bitte zuerst die Gruppe anlegen"
],
"클라이언트 로그": [
"Client logs",
"クライアントログ",
"客户端日志",
"Client-Protokolle"
],
"기록이 없습니다": [
"No such record",
"記録がありません",
"没有该记录",
"Kein Eintrag vorhanden"
],
"클라이언트 로그 {0}: {1}": [
"Client log {0}: {1}",
"クライアントログ {0}: {1}",
"客户端日志 {0}：{1}",
"Client-Protokoll {0}: {1}"
],
"Ollama 공유 {0}": [
"Ollama sharing {0}",
"Ollama共有 {0}",
"Ollama 共享 {0}",
"Ollama-Freigabe {0}"
],
"켬": [
"on",
"オン",
"开",
"an"
],
"끔": [
"off",
"オフ",
"关",
"aus"
],
"공유 중인 Ollama가 없습니다": [
"No shared Ollama available",
"共有中のOllamaがありません",
"没有共享的 Ollama",
"Kein freigegebenes Ollama vorhanden"
],
"Ollama가 응답하지 않습니다": [
"Ollama is not responding",
"Ollamaが応答しません",
"Ollama 没有响应",
"Ollama antwortet nicht"
],
"패치 후 재발 없음": [
"No recurrence after patch",
"パッチ後の再発なし",
"补丁后未再出现",
"Nach Patch nicht mehr aufgetreten"
],
"재발": [
"Recurred",
"再発",
"再次出现",
"Erneut aufgetreten"
],
"클라이언트 로그 ({0})": [
"Client logs ({0})",
"クライアントログ ({0})",
"客户端日志（{0}）",
"Client-Protokolle ({0})"
],
"클라이언트의 정지·멈춤·오류가 자동으로 모입니다. 다음 패치 대기열 {0}건 · 접속한 최신 클라이언트 빌드 {1}": [
"Client crashes, freezes and errors are collected automatically. Next patch queue: {0} · newest connected client build: {1}",
"クライアントの停止・フリーズ・エラーが自動で集まります。次のパッチ待ち {0}件 · 接続中の最新クライアントビルド {1}",
"客户端的崩溃、卡死和错误会自动汇总。下次补丁队列 {0} 项 · 已连接的最新客户端版本号 {1}",
"Abstürze, Hänger und Fehler der Clients werden automatisch gesammelt. Nächste Patch-Warteschlange: {0} · neuester verbundener Client-Build: {1}"
],
"아직 보고된 문제가 없습니다": [
"No problems reported yet",
"まだ報告された問題はありません",
"尚无上报的问题",
"Noch keine Probleme gemeldet"
],
"{0}회 · 기기 {1}대 · 빌드 {2}~{3}": [
"{0} times · {1} devices · builds {2}–{3}",
"{0}回 · 端末{1}台 · ビルド {2}〜{3}",
"{0} 次 · {1} 台设备 · 版本号 {2}~{3}",
"{0}-mal · {1} Geräte · Builds {2}–{3}"
],
"버전 {0} · 마지막 {1}": [
"Version {0} · last {1}",
"バージョン {0} · 最後 {1}",
"版本 {0} · 最近 {1}",
"Version {0} · zuletzt {1}"
],
"Free AI · Ollama 공유": [
"Free AI · Ollama sharing",
"Free AI · Ollama共有",
"Free AI · Ollama 共享",
"Free AI · Ollama-Freigabe"
],
"이 서버 PC의 Ollama를 멤버에게 내주기": [
"Share this server PC's Ollama with members",
"このサーバーPCのOllamaをメンバーに提供する",
"把本服务器电脑的 Ollama 提供给成员",
"Ollama dieses Server-PCs für Mitglieder freigeben"
],
"Ollama를 설치하지 않은 PC에서 FreeLLMapi 토큰이 바닥나면, 이 서버의 오프라인 모델로 이어서 작업합니다.": [
"When FreeLLMapi tokens run out on a PC without Ollama, work continues on this server's offline models.",
"Ollamaを入れていないPCでFreeLLMapiのトークンが尽きたら、このサーバーのオフラインモデルで作業を続けます。",
"未安装 Ollama 的电脑上 FreeLLMapi 令牌用完时，会接着使用本服务器的离线模型继续工作。",
"Wenn auf einem PC ohne Ollama die FreeLLMapi-Tokens ausgehen, läuft die Arbeit mit den Offline-Modellen dieses Servers weiter."
],
"이 PC에서 실행 중인 Ollama를 찾지 못했습니다": [
"No running Ollama found on this PC",
"このPCで実行中のOllamaが見つかりません",
"未在本机找到正在运行的 Ollama",
"Auf diesem PC wurde kein laufendes Ollama gefunden"
],
"공유 꺼짐": [
"Sharing off",
"共有オフ",
"共享已关闭",
"Freigabe aus"
],
"공유 중인 모델 {0}개: {1}": [
"Sharing {0} models: {1}",
"共有中のモデル {0}個: {1}",
"正在共享 {0} 个模型：{1}",
"{0} Modelle freigegeben: {1}"
],
"{0} 연결하기 — 누르면 설치부터 연결까지 자동으로 진행합니다": [
"Connect {0} — one click installs and connects automatically",
"{0}を接続 — 押すとインストールから接続まで自動で進みます",
"连接 {0} — 点击后自动完成安装到连接",
"{0} verbinden – ein Klick installiert und verbindet automatisch"
],
"메인": [
"Main",
"メイン",
"主力",
"Haupt"
],
"함께": [
"With",
"併用",
"搭配",
"Dazu"
],
"지금: {0}": [
"Now: {0}",
"現在: {0}",
"当前：{0}",
"Jetzt: {0}"
],
"AI 프레임을 선택하세요": [
"Choose an AI frame",
"AIフレームを選んでください",
"请选择 AI 框架",
"KI-Frame wählen"
],
"비활성": [
"Disabled",
"無効",
"已停用",
"Deaktiviert"
],
"연결됨": [
"Connected",
"接続済み",
"已连接",
"Verbunden"
],
"통합 키 필요": [
"Unified key needed",
"統合キーが必要",
"需要统一密钥",
"Sammelschlüssel nötig"
],
"관리자 서버 사용": [
"Using admin server",
"管理サーバーを使用",
"使用管理服务器",
"Über Admin-Server"
],
"연결 안 됨": [
"Not connected",
"未接続",
"未连接",
"Nicht verbunden"
],
"모델 {0}개: {1}": [
"{0} models: {1}",
"モデル {0}個: {1}",
"{0} 个模型：{1}",
"{0} Modelle: {1}"
],
"연결하기": [
"Connect",
"接続する",
"连接",
"Verbinden"
],
"{0}를 찾지 못했습니다. 연결하기를 눌러 설치하세요.": [
"{0} was not found. Press Connect to install it.",
"{0}が見つかりません。「接続する」を押してインストールしてください。",
"未找到 {0}。请点击“连接”进行安装。",
"{0} wurde nicht gefunden. Zum Installieren „Verbinden“ drücken."
],
"상태 새로고침": [
"Refresh status",
"状態を更新",
"刷新状态",
"Status aktualisieren"
],
"Free AI 연결": [
"Free AI connections",
"Free AI 接続",
"Free AI 连接",
"Free-AI-Verbindungen"
],
"여러 무료 AI를 하나로 묶어 주는 프로그램입니다. 이 PC에서 따로 실행되고, ROYALBOSS가 통합 키 하나로 붙습니다.": [
"A program that bundles many free AIs into one. It runs separately on this PC and ROYALBOSS connects with a single unified key.",
"複数の無料AIを一つにまとめるプログラムです。このPCで別に動き、ROYALBOSSは統合キー一つで接続します。",
"把多个免费 AI 汇成一个的程序。它在本机单独运行，ROYALBOSS 用一个统一密钥连接。",
"Ein Programm, das viele kostenlose KIs bündelt. Es läuft separat auf diesem PC, ROYALBOSS verbindet sich mit einem einzigen Sammelschlüssel."
],
"이 PC 안에서 도는 오프라인 AI입니다. 인터넷 없이도 쓰고, 내용이 밖으로 나가지 않습니다.": [
"Offline AI that runs inside this PC. Works without internet and nothing leaves the machine.",
"このPCの中で動くオフラインAIです。ネットなしで使え、内容が外に出ません。",
"在本机内部运行的离线 AI。无需联网即可使用，内容不会外传。",
"Offline-KI, die auf diesem PC läuft. Funktioniert ohne Internet, nichts verlässt den Rechner."
],
"관리자 서버 Ollama: 공유된 모델 없음": [
"Admin server Ollama: no shared models",
"管理サーバーOllama: 共有モデルなし",
"管理服务器 Ollama：没有共享模型",
"Admin-Server-Ollama: keine freigegebenen Modelle"
],
"관리자 서버 Ollama: 모델 {0}개 공유 중 — 이 PC에 Ollama가 없어도 FreeLLMapi가 바닥나면 여기로 이어집니다.": [
"Admin server Ollama: sharing {0} models — even without Ollama on this PC, work continues here when FreeLLMapi runs out.",
"管理サーバーOllama: モデル{0}個を共有中 — このPCにOllamaがなくても、FreeLLMapiが尽きたらこちらに切り替わります。",
"管理服务器 Ollama：正在共享 {0} 个模型 — 即使本机没有 Ollama，FreeLLMapi 用完后也会接到这里。",
"Admin-Server-Ollama: {0} Modelle freigegeben – auch ohne Ollama auf diesem PC geht es hier weiter, wenn FreeLLMapi erschöpft ist."
],
"무료 업체 키를 직접 넣어 메이저 AI와 바로 붙여 씁니다. 켜면 왼쪽에 키·모델 메뉴가 나타납니다.": [
"Enter free provider keys yourself and use them directly alongside the major AI. Turning this on shows the Keys & Models menu on the left.",
"無料プロバイダーのキーを自分で入れて、メジャーAIと直接組み合わせて使います。オンにすると左にキー・モデルメニューが出ます。",
"自行填入免费服务商密钥，直接与主力 AI 搭配使用。开启后左侧会出现“密钥·模型”菜单。",
"Eigene Schlüssel kostenloser Anbieter eintragen und direkt mit der großen KI nutzen. Beim Einschalten erscheint links das Menü „Schlüssel & Modelle“."
],
"FreeLLMapi나 Ollama 중 하나를 비활성화하면 켤 수 있습니다.": [
"Available once you disable either FreeLLMapi or Ollama.",
"FreeLLMapiかOllamaのどちらかを無効にするとオンにできます。",
"停用 FreeLLMapi 或 Ollama 之一后即可开启。",
"Verfügbar, sobald FreeLLMapi oder Ollama deaktiviert ist."
],
"키·모델 열기": [
"Open Keys & Models",
"キー・モデルを開く",
"打开密钥·模型",
"Schlüssel & Modelle öffnen"
],
"지금 프레임이 일하는 방식": [
"How the current frame works",
"現在のフレームの動き方",
"当前框架的工作方式",
"So arbeitet der aktuelle Frame"
],
"아직 프레임을 고르지 않았습니다. 상단에서 메인 AI를 고르면 그 구성으로 일합니다. 고르기 전에는 예전처럼 자동으로 연결된 AI를 씁니다.": [
"No frame chosen yet. Pick a main AI at the top and work runs with that setup. Until then, automatically connected AIs are used as before.",
"まだフレームを選んでいません。上部でメインAIを選ぶとその構成で動きます。選ぶまでは従来どおり自動接続のAIを使います。",
"尚未选择框架。在顶部选择主力 AI 后将按该配置工作。选择之前仍像以前一样使用自动连接的 AI。",
"Noch kein Frame gewählt. Oben eine Haupt-KI wählen, dann wird mit dieser Zusammenstellung gearbeitet. Bis dahin werden wie bisher automatisch verbundene KIs genutzt."
],
"Free AI 프레임: FreeLLMapi와 Ollama를 함께 씁니다. FreeLLMapi가 바닥나면 이 PC의 Ollama, 그것도 없으면 관리자 서버의 Ollama로 이어집니다.": [
"Free AI frame: FreeLLMapi and Ollama are used together. When FreeLLMapi runs out, this PC's Ollama takes over, and if there is none, the admin server's Ollama.",
"Free AIフレーム: FreeLLMapiとOllamaを併用します。FreeLLMapiが尽きたらこのPCのOllama、それもなければ管理サーバーのOllamaに切り替わります。",
"Free AI 框架：同时使用 FreeLLMapi 和 Ollama。FreeLLMapi 用完后接本机 Ollama，若没有则接管理服务器的 Ollama。",
"Free-AI-Frame: FreeLLMapi und Ollama werden gemeinsam genutzt. Ist FreeLLMapi erschöpft, übernimmt Ollama auf diesem PC, sonst das Ollama des Admin-Servers."
],
"{0}만 씁니다. 상단 \"함께\"에서 Free AI를 고르면 가벼운 일은 Free AI가 맡습니다.": [
"Only {0} is used. Pick a Free AI under \"With\" at the top and light work goes to the Free AI.",
"{0}だけを使います。上部の「併用」でFree AIを選ぶと、軽い作業はFree AIが担当します。",
"仅使用 {0}。在顶部“搭配”中选择 Free AI 后，轻量工作交给 Free AI。",
"Es wird nur {0} genutzt. Oben unter „Dazu“ eine Free AI wählen, dann übernimmt sie die leichten Aufgaben."
],
"개발·코딩처럼 무거운 일은 {0}, 리서치·회의·토론·아이디어·간단한 질문은 {1}가 맡습니다. 한쪽이 막히면 다른 쪽이 이어받습니다.": [
"Heavy work such as development and coding goes to {0}; research, meetings, discussion, ideas and simple questions go to {1}. If one is blocked, the other takes over.",
"開発・コーディングのような重い作業は{0}、リサーチ・会議・討論・アイデア・簡単な質問は{1}が担当します。片方が詰まるともう片方が引き継ぎます。",
"开发、编码等重活由 {0} 负责，调研、会议、讨论、点子和简单问题由 {1} 负责。一方受阻时另一方接手。",
"Schwere Arbeit wie Entwicklung und Programmierung übernimmt {0}; Recherche, Besprechungen, Diskussionen, Ideen und einfache Fragen übernimmt {1}. Ist eine Seite blockiert, springt die andere ein."
],
"5시간 한도": [
"5-hour limit",
"5時間の上限",
"5 小时额度",
"5-Stunden-Limit"
],
"7일 한도": [
"7-day limit",
"7日間の上限",
"7 天额度",
"7-Tage-Limit"
],
"사용 한도": [
"Usage limit",
"利用上限",
"使用额度",
"Nutzungslimit"
],
"{0}일 한도": [
"{0}-day limit",
"{0}日間の上限",
"{0} 天额度",
"{0}-Tage-Limit"
],
"{0}시간 한도": [
"{0}-hour limit",
"{0}時間の上限",
"{0} 小时额度",
"{0}-Stunden-Limit"
],
"{0}분 한도": [
"{0}-minute limit",
"{0}分の上限",
"{0} 分钟额度",
"{0}-Minuten-Limit"
],
"1분 미만": [
"under 1 min",
"1分未満",
"不到 1 分钟",
"unter 1 Min."
],
"{0}시간 {1}분": [
"{0} h {1} min",
"{0}時間{1}分",
"{0} 小时 {1} 分钟",
"{0} Std. {1} Min."
],
"{0}일 {1}시간": [
"{0} d {1} h",
"{0}日{1}時間",
"{0} 天 {1} 小时",
"{0} T. {1} Std."
],
"상단에서 메이저 AI(Claude Code · Gemini · OpenAI)를 고르면 그 AI의 남은 토큰과 예상 사용 가능 시간을 여기서 보여 줍니다.": [
"Pick a major AI (Claude Code · Gemini · OpenAI) at the top to see its remaining tokens and estimated time left here.",
"上部でメジャーAI（Claude Code · Gemini · OpenAI）を選ぶと、そのAIの残りトークンと利用可能な予想時間をここに表示します。",
"在顶部选择主力 AI（Claude Code · Gemini · OpenAI）后，这里会显示它的剩余令牌和预计可用时间。",
"Oben eine große KI (Claude Code · Gemini · OpenAI) wählen, dann erscheinen hier deren verbleibende Tokens und die geschätzte Restzeit."
],
"{0} 토큰": [
"{0} tokens",
"{0} トークン",
"{0} 令牌",
"{0}-Tokens"
],
"공식 사용량 페이지": [
"Official usage page",
"公式の利用状況ページ",
"官方用量页面",
"Offizielle Nutzungsseite"
],
"Gemini는 남은 한도를 기기에 알려주지 않습니다. 아래는 ROYALBOSS가 센 사용량이고, 정확한 남은 양은 공식 사용량 페이지에서 볼 수 있습니다.": [
"Gemini does not report its remaining limit to the device. Below is the usage counted by ROYALBOSS; see the official usage page for the exact remainder.",
"Geminiは残りの上限を端末に知らせません。下はROYALBOSSが数えた利用量で、正確な残量は公式の利用状況ページで確認できます。",
"Gemini 不会把剩余额度告知设备。下面是 ROYALBOSS 统计的用量，准确剩余量请查看官方用量页面。",
"Gemini meldet das verbleibende Limit nicht an das Gerät. Unten steht die von ROYALBOSS gezählte Nutzung; den genauen Rest zeigt die offizielle Nutzungsseite."
],
"{0}가 아직 한도 정보를 남기지 않았습니다. {0}로 한 번 작업하면 여기에 남은 양이 나타납니다.": [
"{0} has not reported limit information yet. Run one task with {0} and the remainder appears here.",
"{0}はまだ上限情報を残していません。{0}で一度作業すると、ここに残量が表示されます。",
"{0} 尚未留下额度信息。用 {0} 执行一次任务后，这里会显示剩余量。",
"{0} hat noch keine Limit-Informationen hinterlassen. Nach einer Aufgabe mit {0} erscheint hier der Rest."
],
"남음 {0}%": [
"{0}% left",
"残り {0}%",
"剩余 {0}%",
"{0} % übrig"
],
"사용 {0}%": [
"{0}% used",
"使用 {0}%",
"已用 {0}%",
"{0} % genutzt"
],
"리셋: {0} ({1} 뒤)": [
"Resets: {0} (in {1})",
"リセット: {0}（{1}後）",
"重置：{0}（{1}后）",
"Zurücksetzung: {0} (in {1})"
],
"한도를 다 썼습니다. 리셋을 기다리거나 다른 프레임으로 바꾸세요.": [
"The limit is used up. Wait for the reset or switch to another frame.",
"上限を使い切りました。リセットを待つか、別のフレームに切り替えてください。",
"额度已用完。请等待重置或切换到其他框架。",
"Das Limit ist aufgebraucht. Auf die Zurücksetzung warten oder einen anderen Frame wählen."
],
"예상 사용 가능 시간: 지금 속도면 리셋 때까지 충분합니다.": [
"Estimated time left: at the current pace it lasts until the reset.",
"利用可能な予想時間: 今のペースならリセットまで足ります。",
"预计可用时间：按当前速度足够用到重置。",
"Geschätzte Restzeit: Beim aktuellen Tempo reicht es bis zur Zurücksetzung."
],
"예상 사용 가능 시간: 지금 속도면 약 {0} 뒤 바닥납니다.": [
"Estimated time left: at the current pace it runs out in about {0}.",
"利用可能な予想時間: 今のペースだと約{0}後に尽きます。",
"预计可用时间：按当前速度约 {0} 后用完。",
"Geschätzte Restzeit: Beim aktuellen Tempo ist in etwa {0} Schluss."
],
"ROYALBOSS가 센 사용량": [
"Usage counted by ROYALBOSS",
"ROYALBOSSが数えた利用量",
"ROYALBOSS 统计的用量",
"Von ROYALBOSS gezählte Nutzung"
],
"오늘 {0} 대화 요청: {1}회": [
"{0} chat requests today: {1}",
"今日の{0}会話リクエスト: {1}回",
"今天 {0} 对话请求：{1} 次",
"Heutige {0}-Chat-Anfragen: {1}"
],
"API 키 사용: 오늘 {0} tok · 이번 달 {1} tok": [
"API key usage: {0} tok today · {1} tok this month",
"APIキー利用: 今日 {0} tok · 今月 {1} tok",
"API 密钥用量：今天 {0} tok · 本月 {1} tok",
"API-Schlüssel-Nutzung: heute {0} Tok · diesen Monat {1} Tok"
],
"오늘 예산으로 남은 토큰: {0} tok": [
"Tokens left in today's budget: {0} tok",
"今日の予算の残りトークン: {0} tok",
"今日预算剩余令牌：{0} tok",
"Im heutigen Budget übrig: {0} Tok"
],
"실행 중인 프로젝트 작업: {0}개": [
"Running project jobs: {0}",
"実行中のプロジェクト作業: {0}件",
"正在运行的项目任务：{0} 个",
"Laufende Projektaufgaben: {0}"
],
"한도 숫자는 각 브랜드가 알려줄 때만 표시합니다.": [
"Limit figures are shown only when the brand reports them.",
"上限の数値は各ブランドが知らせたときだけ表示します。",
"额度数字仅在各品牌提供时显示。",
"Limit-Werte werden nur angezeigt, wenn die jeweilige Marke sie meldet."
],
"한도 숫자는 {0}가 알려준 값 그대로입니다. 예상 시간만 지금까지의 사용 속도로 계산한 값입니다.": [
"Limit figures are exactly as reported by {0}. Only the time estimate is calculated from your usage pace so far.",
"上限の数値は{0}が知らせた値そのままです。予想時間だけがこれまでの利用ペースから計算した値です。",
"额度数字为 {0} 提供的原值。只有预计时间是根据目前的使用速度计算的。",
"Die Limit-Werte stammen unverändert von {0}. Nur die Zeitschätzung wird aus dem bisherigen Nutzungstempo berechnet."
],
"{0} 연결은 PC(허브)에서 합니다. 휴대폰은 허브와 연결하면 PC의 구성을 그대로 씁니다.": [
"{0} is connected on the PC (hub). A phone linked to the hub uses the PC's setup as is.",
"{0}の接続はPC（ハブ）で行います。スマホはハブとつなぐとPCの構成をそのまま使います。",
"{0} 在电脑（主机）上连接。手机连接主机后直接使用电脑的配置。",
"{0} wird am PC (Hub) verbunden. Ein mit dem Hub gekoppeltes Handy nutzt die Einrichtung des PCs."
],
"이미 돼 있음": [
"Already done",
"すでに完了",
"已就绪",
"Bereits erledigt"
],
"진행 중…": [
"In progress…",
"進行中…",
"进行中…",
"Läuft…"
],
"직접 해 주세요": [
"Your turn",
"ご自身で操作",
"需要您操作",
"Bitte selbst erledigen"
],
"{0} 연결": [
"Connect {0}",
"{0} 接続",
"连接 {0}",
"{0} verbinden"
],
"설치와 실행은 자동으로 진행합니다. 계정 로그인처럼 직접 해야 하는 단계에서만 멈춰서 안내합니다.": [
"Installation and launch run automatically. It only pauses with guidance at steps you must do yourself, such as signing in.",
"インストールと起動は自動で進みます。アカウントのログインなどご自身で行う手順でだけ止まって案内します。",
"安装和启动自动进行。只有账号登录等必须亲自操作的步骤才会暂停并给出指引。",
"Installation und Start laufen automatisch. Nur bei Schritten, die Sie selbst erledigen müssen (z. B. Anmeldung), wird angehalten und angeleitet."
],
"로그인 완료": [
"I've signed in",
"ログイン完了",
"已完成登录",
"Anmeldung erledigt"
],
"다시 시도": [
"Try again",
"再試行",
"重试",
"Erneut versuchen"
],
"{0} 연결이 끝났습니다. 이제 상단에서 골라 바로 쓸 수 있어요.": [
"{0} is connected. You can now pick it at the top and use it right away.",
"{0}の接続が完了しました。上部で選んですぐ使えます。",
"{0} 已连接。现在可以在顶部选择并立即使用。",
"{0} ist verbunden. Jetzt oben auswählen und sofort nutzen."
],
"토큰": [
"Tokens",
"トークン",
"令牌",
"Tokens"
],
"새 세션": [
"New session",
"新しいセッション",
"新会话",
"Neue Sitzung"
],
"만들기": [
"Create",
"作成",
"创建",
"Erstellen"
],
"프로젝트 연결": [
"Connect project",
"プロジェクト接続",
"连接项目",
"Projekt verbinden"
],
"AI 연동": [
"Connect AI",
"AI連携",
"连接 AI",
"KI verbinden"
],
"고정됨": [
"Pinned",
"ピン留め",
"已固定",
"Angeheftet"
],
"고정된 프로젝트가 없습니다": [
"No pinned projects",
"ピン留めしたプロジェクトはありません",
"没有已固定的项目",
"Keine angehefteten Projekte"
],
"폴더": [
"Folders",
"フォルダー",
"文件夹",
"Ordner"
],
"최근 항목": [
"Recent",
"最近の項目",
"最近项目",
"Zuletzt verwendet"
],
"추론 강도·JSON 모드 같은 AI 고급 설정은 왼쪽 Free AI 메뉴 맨 위에 있습니다.": [
"Advanced AI settings such as reasoning effort and JSON mode are at the top of the Free AI menu on the left.",
"推論の強さ・JSONモードなどのAI詳細設定は、左のFree AIメニューの一番上にあります。",
"推理强度、JSON 模式等 AI 高级设置位于左侧 Free AI 菜单的最上方。",
"Erweiterte KI-Einstellungen wie Denkaufwand und JSON-Modus stehen ganz oben im Menü „Free AI“ links."
],
"AI 프레임을 해제했습니다. 예전처럼 자동으로 연결된 AI를 씁니다.": [
"AI frame cleared. Automatically connected AIs are used as before.",
"AIフレームを解除しました。従来どおり自動接続のAIを使います。",
"已取消 AI 框架。仍像以前一样使用自动连接的 AI。",
"KI-Frame aufgehoben. Es werden wie bisher automatisch verbundene KIs genutzt."
],
"지금 AI 프레임: {0}": [
"Current AI frame: {0}",
"現在のAIフレーム: {0}",
"当前 AI 框架：{0}",
"Aktueller KI-Frame: {0}"
],
"아직 AI 프레임을 고르지 않았습니다. 예: \"클로드 프레임\", \"제미나이 + FreeLLMapi 프레임\", \"Free AI 프레임\"": [
"No AI frame chosen yet. e.g. \"claude frame\", \"gemini + ollama frame\", \"Free AI frame\"",
"まだAIフレームを選んでいません。例: 「claude frame」「gemini + freellmapi frame」「Free AI frame」",
"尚未选择 AI 框架。例如：“claude frame”“gemini + freellmapi frame”“Free AI frame”",
"Noch kein KI-Frame gewählt. z. B. „claude frame“, „gemini + freellmapi frame“, „Free AI frame“"
],
"AI 프레임을 바꿨습니다: {0}": [
"AI frame changed: {0}",
"AIフレームを変更しました: {0}",
"已切换 AI 框架：{0}",
"KI-Frame geändert: {0}"
],
"프레임 상태 확인 실패: {0}": [
"Frame status check failed: {0}",
"フレーム状態の確認に失敗: {0}",
"框架状态检查失败：{0}",
"Frame-Statusprüfung fehlgeschlagen: {0}"
],
"연결 중 문제가 생겼습니다: {0}": [
"A problem occurred while connecting: {0}",
"接続中に問題が起きました: {0}",
"连接时出现问题：{0}",
"Beim Verbinden ist ein Problem aufgetreten: {0}"
],
"{0}를 실행합니다…": [
"Starting {0}…",
"{0}を起動します…",
"正在启动 {0}…",
"{0} wird gestartet…"
],
"{0}가 설치돼 있지 않아 설치합니다. 몇 분 걸릴 수 있어요…": [
"{0} is not installed, installing it now. This may take a few minutes…",
"{0}が入っていないのでインストールします。数分かかる場合があります…",
"未安装 {0}，正在安装。可能需要几分钟…",
"{0} ist nicht installiert und wird jetzt installiert. Das kann einige Minuten dauern…"
],
"이 기기에서는 자동 설치를 지원하지 않습니다": [
"Automatic installation is not supported on this device",
"この端末では自動インストールに対応していません",
"此设备不支持自动安装",
"Automatische Installation wird auf diesem Gerät nicht unterstützt"
],
"{0} 설치에 실패했습니다: {1}": [
"Failed to install {0}: {1}",
"{0}のインストールに失敗しました: {1}",
"{0} 安装失败：{1}",
"Installation von {0} fehlgeschlagen: {1}"
],
"{0} 설치 완료. 실행합니다…": [
"{0} installed. Starting it…",
"{0}のインストール完了。起動します…",
"{0} 安装完成，正在启动…",
"{0} installiert. Wird gestartet…"
],
"{0}가 아직 응답하지 않습니다. 잠시 뒤 연결 아이콘을 다시 눌러 주세요.": [
"{0} is not responding yet. Press the connect icon again in a moment.",
"{0}がまだ応答しません。少ししてから接続アイコンをもう一度押してください。",
"{0} 尚未响应。请稍后再次点击连接图标。",
"{0} antwortet noch nicht. Bitte gleich noch einmal auf das Verbinden-Symbol drücken."
],
"FreeLLMapi가 켜져 있습니다. 트레이 아이콘 창에 있는 통합 키(freellmapi-…)를 복사해 여기에 붙여넣으면 연결이 끝납니다.": [
"FreeLLMapi is running. Copy the unified key (freellmapi-…) from its tray window and paste it here to finish connecting.",
"FreeLLMapiは起動しています。トレイアイコンの画面にある統合キー（freellmapi-…）をコピーしてここに貼り付けると接続完了です。",
"FreeLLMapi 已启动。复制托盘图标窗口中的统一密钥（freellmapi-…）并粘贴到这里即可完成连接。",
"FreeLLMapi läuft. Den Sammelschlüssel (freellmapi-…) aus dem Tray-Fenster kopieren und hier einfügen, dann ist die Verbindung fertig."
],
"Ollama 연결 완료. 모델 {0}개를 쓸 수 있습니다.": [
"Ollama connected. {0} models are available.",
"Ollama接続完了。モデル{0}個が使えます。",
"Ollama 已连接。可使用 {0} 个模型。",
"Ollama verbunden. {0} Modelle stehen bereit."
],
"FreeLLMapi 연결 완료.": [
"FreeLLMapi connected.",
"FreeLLMapi接続完了。",
"FreeLLMapi 已连接。",
"FreeLLMapi verbunden."
],
"지난 실행이 시작 직후 비정상 종료됨": [
"The previous run ended abnormally right after start",
"前回の起動直後に異常終了",
"上次运行在启动后立即异常退出",
"Der letzte Start wurde direkt nach dem Start unerwartet beendet"
],
"이 키로는 FreeLLMapi가 응답하지 않습니다. 키를 다시 복사해 주세요.": [
"FreeLLMapi does not respond with this key. Please copy the key again.",
"このキーではFreeLLMapiが応答しません。キーをもう一度コピーしてください。",
"FreeLLMapi 不接受此密钥。请重新复制密钥。",
"Mit diesem Schlüssel antwortet FreeLLMapi nicht. Bitte den Schlüssel erneut kopieren."
],
"FreeLLMapi 설치": [
"Install FreeLLMapi",
"FreeLLMapiをインストール",
"安装 FreeLLMapi",
"FreeLLMapi installieren"
],
"FreeLLMapi 실행": [
"Start FreeLLMapi",
"FreeLLMapiを起動",
"启动 FreeLLMapi",
"FreeLLMapi starten"
],
"통합 키 붙여넣기": [
"Paste the unified key",
"統合キーを貼り付け",
"粘贴统一密钥",
"Sammelschlüssel einfügen"
],
"작업 표시줄 오른쪽 아래의 FreeLLMapi 아이콘을 누르면 작은 창이 뜹니다. 거기 있는 통합 키(freellmapi-로 시작)를 복사해 아래 칸에 붙여넣고 확인을 누르세요.": [
"Click the FreeLLMapi icon at the bottom right of the taskbar and a small window opens. Copy the unified key there (starts with freellmapi-), paste it in the box below and press Confirm.",
"タスクバー右下のFreeLLMapiアイコンを押すと小さな画面が開きます。そこの統合キー（freellmapi-で始まる）をコピーして下の欄に貼り付け、確認を押してください。",
"点击任务栏右下角的 FreeLLMapi 图标会弹出一个小窗口。复制其中的统一密钥（以 freellmapi- 开头），粘贴到下方输入框并点击确认。",
"Unten rechts in der Taskleiste auf das FreeLLMapi-Symbol klicken, dann öffnet sich ein kleines Fenster. Den Sammelschlüssel dort (beginnt mit freellmapi-) kopieren, unten einfügen und bestätigen."
],
"FreeLLMapi 창 열기": [
"Open FreeLLMapi window",
"FreeLLMapiの画面を開く",
"打开 FreeLLMapi 窗口",
"FreeLLMapi-Fenster öffnen"
],
"무료 업체 키 넣기 (선택)": [
"Add free provider keys (optional)",
"無料プロバイダーのキーを入れる（任意）",
"填入免费服务商密钥（可选）",
"Schlüssel kostenloser Anbieter eintragen (optional)"
],
"FreeLLMapi 창의 Keys 화면에서 쓰고 싶은 무료 업체의 키를 넣으면 쓸 수 있는 양이 늘어납니다. 나중에 해도 됩니다. 다 했거나 건너뛰려면 다음을 누르세요.": [
"On the Keys page of the FreeLLMapi window, add keys for the free providers you want and your available capacity grows. You can do this later. Press Next when done or to skip.",
"FreeLLMapi画面のKeysページで使いたい無料プロバイダーのキーを入れると使える量が増えます。後でもかまいません。終わったら、または飛ばすなら「次へ」を押してください。",
"在 FreeLLMapi 窗口的 Keys 页面填入想用的免费服务商密钥，可用额度会增加。也可以以后再做。完成或想跳过时请点击“下一步”。",
"Auf der Seite „Keys“ im FreeLLMapi-Fenster Schlüssel der gewünschten kostenlosen Anbieter eintragen, dann steigt das verfügbare Kontingent. Das geht auch später. Zum Abschließen oder Überspringen „Weiter“ drücken."
],
"연결 확인": [
"Verify connection",
"接続を確認",
"验证连接",
"Verbindung prüfen"
],
"Ollama 설치": [
"Install Ollama",
"Ollamaをインストール",
"安装 Ollama",
"Ollama installieren"
],
"Ollama 실행": [
"Start Ollama",
"Ollamaを起動",
"启动 Ollama",
"Ollama starten"
],
"기본 모델 받기": [
"Download a default model",
"標準モデルを取得",
"下载默认模型",
"Standardmodell laden"
],
"Node.js 준비": [
"Prepare Node.js",
"Node.jsを準備",
"准备 Node.js",
"Node.js vorbereiten"
],
"{0} 설치": [
"Install {0}",
"{0}をインストール",
"安装 {0}",
"{0} installieren"
],
"계정 로그인": [
"Sign in to your account",
"アカウントにログイン",
"登录账号",
"Am Konto anmelden"
],
"로그인 창을 열었습니다. 브라우저에서 {0} 계정으로 로그인하고 승인을 누르세요. 계정이 없으면 먼저 가입한 뒤 로그인하면 됩니다. 끝나면 아래 로그인 완료를 누르세요.": [
"A sign-in window is open. In the browser, sign in with your {0} account and approve. If you have no account, sign up first and then sign in. When done, press \"I've signed in\" below.",
"ログイン画面を開きました。ブラウザで{0}のアカウントにログインして承認を押してください。アカウントがなければ先に登録してからログインします。終わったら下の「ログイン完了」を押してください。",
"已打开登录窗口。请在浏览器中用 {0} 账号登录并点击批准。没有账号请先注册再登录。完成后点击下方的“已完成登录”。",
"Ein Anmeldefenster ist geöffnet. Im Browser mit dem {0}-Konto anmelden und bestätigen. Ohne Konto zuerst registrieren, dann anmelden. Danach unten „Anmeldung erledigt“ drücken."
],
"로그인 창 다시 열기": [
"Open sign-in window again",
"ログイン画面をもう一度開く",
"重新打开登录窗口",
"Anmeldefenster erneut öffnen"
],
"계정 가입 페이지": [
"Sign-up page",
"アカウント登録ページ",
"账号注册页面",
"Registrierungsseite"
],
"사용량 표시 켜기": [
"Turn on usage display",
"利用量表示をオン",
"开启用量显示",
"Nutzungsanzeige einschalten"
],
"아직 로그인이 확인되지 않습니다. 브라우저에서 승인까지 마친 뒤 다시 로그인 완료를 눌러 주세요.": [
"Sign-in is not confirmed yet. Finish the approval in the browser, then press \"I've signed in\" again.",
"まだログインを確認できません。ブラウザで承認まで終えてから、もう一度「ログイン完了」を押してください。",
"尚未确认登录。请在浏览器中完成批准后，再次点击“已完成登录”。",
"Die Anmeldung ist noch nicht bestätigt. Erst im Browser bestätigen, dann erneut „Anmeldung erledigt“ drücken."
],
"연결 확인에 실패했습니다: {0}": [
"Connection check failed: {0}",
"接続確認に失敗しました: {0}",
"连接验证失败：{0}",
"Verbindungsprüfung fehlgeschlagen: {0}"
],
"{0}가 아직 응답하지 않습니다. 잠시 뒤 다시 시도를 눌러 주세요.": [
"{0} is not responding yet. Press Try again in a moment.",
"{0}がまだ応答しません。少ししてから「再試行」を押してください。",
"{0} 尚未响应。请稍后点击“重试”。",
"{0} antwortet noch nicht. Bitte gleich „Erneut versuchen“ drücken."
],
"통합 키를 붙여넣어 주세요. (freellmapi-로 시작)": [
"Please paste the unified key. (starts with freellmapi-)",
"統合キーを貼り付けてください。（freellmapi-で始まる）",
"请粘贴统一密钥。（以 freellmapi- 开头）",
"Bitte den Sammelschlüssel einfügen. (beginnt mit freellmapi-)"
],
"FreeLLMapi 연결을 확인하지 못했습니다. 다시 시도를 눌러 주세요.": [
"Could not verify the FreeLLMapi connection. Press Try again.",
"FreeLLMapiの接続を確認できませんでした。「再試行」を押してください。",
"无法验证 FreeLLMapi 连接。请点击“重试”。",
"Die FreeLLMapi-Verbindung konnte nicht geprüft werden. Bitte „Erneut versuchen“ drücken."
],
"Ollama 연결을 확인하지 못했습니다. 다시 시도를 눌러 주세요.": [
"Could not verify the Ollama connection. Press Try again.",
"Ollamaの接続を確認できませんでした。「再試行」を押してください。",
"无法验证 Ollama 连接。请点击“重试”。",
"Die Ollama-Verbindung konnte nicht geprüft werden. Bitte „Erneut versuchen“ drücken."
],
"이 프레임에서 프로젝트를 돌릴 AI가 연결돼 있지 않습니다. 상단 프레임 바에서 연결해 주세요.": [
"No AI is connected to run projects in this frame. Connect one from the frame bar at the top.",
"このフレームでプロジェクトを動かすAIが接続されていません。上部のフレームバーから接続してください。",
"此框架下没有可运行项目的已连接 AI。请在顶部框架栏中连接。",
"In diesem Frame ist keine KI für Projekte verbunden. Bitte oben in der Frame-Leiste verbinden."
],
"선택한 AI 프레임({0})에 지금 쓸 수 있는 AI가 없습니다. 상단 프레임 바에서 반짝이는 연결 아이콘을 눌러 연결하거나 다른 프레임을 고르세요.\n{1}": [
"No AI is usable right now in the selected AI frame ({0}). Press the blinking connect icon in the frame bar at the top, or choose another frame.\n{1}",
"選択したAIフレーム（{0}）で今使えるAIがありません。上部フレームバーの点滅する接続アイコンを押して接続するか、別のフレームを選んでください。\n{1}",
"所选 AI 框架（{0}）当前没有可用的 AI。请点击顶部框架栏中闪烁的连接图标进行连接，或选择其他框架。\n{1}",
"Im gewählten KI-Frame ({0}) ist gerade keine KI nutzbar. Oben in der Frame-Leiste auf das blinkende Verbinden-Symbol drücken oder einen anderen Frame wählen.\n{1}"
],
"구독": [
"subscription",
"サブスク",
"订阅",
"Abo"
],
"이 기기에서는 CLI를 실행할 수 없습니다": [
"The CLI cannot run on this device",
"この端末ではCLIを実行できません",
"此设备无法运行 CLI",
"Die CLI kann auf diesem Gerät nicht ausgeführt werden"
],
"새 문제": [
"New problem",
"新しい問題",
"新问题",
"Neues Problem"
],
"패치 대기": [
"Queued for patch",
"パッチ待ち",
"等待补丁",
"Für Patch vorgemerkt"
],
"패치 완료": [
"Patched",
"パッチ済み",
"已修补",
"Gepatcht"
],
"무시": [
"Ignore",
"無視",
"忽略",
"Ignorieren"
],
"비정상 종료": [
"Crash",
"異常終了",
"异常退出",
"Absturz"
],
"화면 멈춤": [
"Freeze",
"画面フリーズ",
"界面卡死",
"Hänger"
],
"작업 멈춤": [
"Stalled task",
"作業の停止",
"任务停滞",
"Aufgabe hängt"
],
"잘못된 동작": [
"Wrong behavior",
"誤動作",
"行为异常",
"Fehlverhalten"
],
"관리자 서버 Ollama": [
"Admin server Ollama",
"管理サーバーOllama",
"管理服务器 Ollama",
"Admin-Server-Ollama"
],
"이 프레임에 연결된 AI가 없습니다. 상단에서 반짝이는 연결 아이콘을 누르세요.": [
"No AI is connected in this frame. Press the blinking connect icon at the top.",
"このフレームに接続済みのAIがありません。上部の点滅する接続アイコンを押してください。",
"此框架下没有已连接的 AI。请点击顶部闪烁的连接图标。",
"In diesem Frame ist keine KI verbunden. Oben auf das blinkende Verbinden-Symbol drücken."
],
"작업 표시줄 오른쪽 아래의 FreeLLMapi 아이콘을 누르면 작은 창이 뜹니다. 거기서 Copy Key를 누르면 여기서 자동으로 알아채고 다음으로 넘어갑니다. 넘어가지 않으면 아래 칸에 붙여넣고 확인을 누르세요.": [
"Click the FreeLLMapi icon at the bottom right of the taskbar and a small window opens. Press Copy Key there and this wizard notices it and moves on automatically. If it does not, paste the key in the box below and press Confirm.",
"タスクバー右下のFreeLLMapiアイコンを押すと小さな画面が開きます。そこでCopy Keyを押すと、こちらで自動的に検知して次へ進みます。進まない場合は下の欄に貼り付けて確認を押してください。",
"点击任务栏右下角的 FreeLLMapi 图标会弹出一个小窗口。在那里点击 Copy Key，这里会自动识别并进入下一步。若没有前进，请粘贴到下方输入框并点击确认。",
"Unten rechts in der Taskleiste auf das FreeLLMapi-Symbol klicken, dann öffnet sich ein kleines Fenster. Dort „Copy Key“ drücken – der Assistent erkennt das automatisch und geht weiter. Falls nicht, den Schlüssel unten einfügen und bestätigen."
],
"Microsoft Store에서 받기": [
"Get it from Microsoft Store",
"Microsoft Storeで入手",
"从 Microsoft Store 获取",
"Aus dem Microsoft Store laden"
],
"설치 파일 받기": [
"Download the installer",
"インストーラーをダウンロード",
"下载安装程序",
"Installationsdatei laden"
],
"{0} 내려받기": [
"Download {0}",
"{0}をダウンロード",
"下载 {0}",
"{0} herunterladen"
],
"자동 설치가 되지 않았습니다. 아래에서 직접 설치한 뒤 다시 시도를 누르면 이어서 진행합니다.": [
"Automatic installation did not work. Install it yourself from below, then press Try again to continue from here.",
"自動インストールができませんでした。下からご自身でインストールした後、「再試行」を押すと続きから進みます。",
"自动安装未成功。请从下方自行安装，然后点击“重试”继续。",
"Die automatische Installation hat nicht geklappt. Unten selbst installieren und dann „Erneut versuchen“ drücken, um fortzufahren."
],
"로컬 AI 모델은 추후 추가될 예정입니다.": [
"Local AI models will be added later.",
"ローカルAIモデルは今後追加予定です。",
"本地 AI 模型将在以后添加。",
"Lokale KI-Modelle werden später hinzugefügt."
],
"FreeLLMapi를 비활성화하면 켤 수 있습니다.": [
"Available once you disable FreeLLMapi.",
"FreeLLMapiを無効にするとオンにできます。",
"停用 FreeLLMapi 后即可开启。",
"Verfügbar, sobald FreeLLMapi deaktiviert ist."
],
"Free AI 프레임: FreeLLMapi로 일합니다. FreeLLMapi를 끄고 Free API를 켜면 직접 넣은 무료 키로 일합니다.": [
"Free AI frame: works through FreeLLMapi. If you turn FreeLLMapi off and Free API on, it works with the free keys you entered yourself.",
"Free AIフレーム: FreeLLMapiで動きます。FreeLLMapiをオフにしてFree APIをオンにすると、自分で入れた無料キーで動きます。",
"Free AI 框架：通过 FreeLLMapi 工作。关闭 FreeLLMapi 并开启 Free API 后，将使用你自己填入的免费密钥工作。",
"Free-AI-Frame: arbeitet über FreeLLMapi. Wird FreeLLMapi aus- und Free API eingeschaltet, arbeitet es mit den selbst eingetragenen kostenlosen Schlüsseln."
],
"로컬 AI 모델 연결은 추후 추가될 예정입니다. 지금은 상단에서 Free AI(FreeLLMapi)를 골라 쓰면 됩니다.": [
"Connecting local AI models will be added later. For now, choose Free AI (FreeLLMapi) in the top bar.",
"ローカルAIモデルの接続は今後追加予定です。今は上部でFree AI（FreeLLMapi）を選んでお使いください。",
"本地 AI 模型连接将在以后添加。现在请在顶部选择 Free AI（FreeLLMapi）使用。",
"Die Anbindung lokaler KI-Modelle wird später hinzugefügt. Bitte vorerst oben Free AI (FreeLLMapi) wählen."
],
"{0}은 지금 API 키로 연결합니다. 키·모델에서 Qwen 키를 넣은 뒤 다시 눌러 주세요. (로컬 AI 모델은 추후 추가 예정)": [
"{0} currently connects with an API key. Enter a Qwen key under Keys & Models, then press again. (Local AI models will be added later)",
"{0} は現在APIキーで接続します。「キー・モデル」でQwenのキーを入れてからもう一度押してください。（ローカルAIモデルは今後追加予定）",
"{0} 目前通过 API 密钥连接。请在“密钥·模型”中填入 Qwen 密钥后再点一次。（本地 AI 模型将在以后添加）",
"{0} wird derzeit per API-Schlüssel verbunden. Bitte unter „Schlüssel & Modelle“ einen Qwen-Schlüssel eintragen und erneut drücken. (Lokale KI-Modelle folgen später)"
],
"새 버전으로 바꾸는 중…": [
"Switching to the new version…",
"新しいバージョンに切り替え中…",
"正在切换到新版本…",
"Wechsel zur neuen Version…"
],
"개인정보({0})가 들어 있어 Free AI로는 보내지 않았습니다.": [
"Personal data ({0}) was found, so this was not sent to Free AI.",
"個人情報（{0}）が含まれているため、Free AI には送信しませんでした。",
"内容包含个人信息（{0}），因此未发送给 Free AI。",
"Persönliche Daten ({0}) gefunden – nicht an Free AI gesendet."
],
"개인정보는 무료·외부 AI에 허용할 수 없습니다. 허용할 수 있는 곳: {0}": [
"Personal data can never be allowed for free or external AI. Allowed only for: {0}",
"個人情報を無料・外部のAIに許可することはできません。許可できるのは: {0}",
"不能向免费或外部 AI 开放个人信息。仅可允许: {0}",
"Persönliche Daten können für kostenlose oder externe KI nie erlaubt werden. Erlaubt nur für: {0}"
],
"프레임 미선택": [
"No frame selected",
"フレーム未選択",
"未选择框架",
"Kein Frame gewählt"
],
"프레임별 메뉴 열기": [
"Menus by frame",
"フレーム別メニュー",
"按框架开放菜单",
"Menüs je Frame"
],
"모든 프레임에서 전부 열림": [
"All menus open in every frame",
"すべてのフレームで全メニュー表示",
"所有框架下全部开放",
"In allen Frames alles offen"
],
"제한한 프레임 {0}개 (채팅·설정은 항상 열림)": [
"{0} frame(s) restricted (Chat and Settings always open)",
"制限中のフレーム {0} 個（チャット・設定は常に表示）",
"已限制 {0} 个框架（聊天和设置始终开放）",
"{0} Frame(s) eingeschränkt (Chat und Einstellungen immer offen)"
],
"모르는 프레임입니다: {0}": [
"Unknown frame: {0}",
"不明なフレームです: {0}",
"未知的框架: {0}",
"Unbekannter Frame: {0}"
],
"모르는 메뉴입니다: {0}": [
"Unknown menu: {0}",
"不明なメニューです: {0}",
"未知的菜单: {0}",
"Unbekanntes Menü: {0}"
],
"메뉴 열기 변경: {0} · {1} = {2}": [
"Menu access changed: {0} · {1} = {2}",
"メニュー表示を変更: {0} · {1} = {2}",
"菜单开放已更改: {0} · {1} = {2}",
"Menüfreigabe geändert: {0} · {1} = {2}"
],
"전부": [
"all",
"すべて",
"全部",
"alle"
],
"PC 이름 {0} · 하드웨어 코드 {1}": [
"PC name {0} · Hardware code {1}",
"PC名 {0} · ハードウェアコード {1}",
"电脑名 {0} · 硬件码 {1}",
"PC-Name {0} · Hardware-Code {1}"
],
"비워 두면 기본 그룹으로 신청합니다": [
"Leave empty to apply to the default group",
"空欄なら基本グループに申請します",
"留空则申请加入默认组",
"Leer lassen für die Standardgruppe"
],
"구글 계정 확인이 필요합니다": [
"Google account verification required",
"Googleアカウントの確認が必要です",
"需要验证 Google 账号",
"Google-Konto-Bestätigung erforderlich"
],
"그룹 이름 (비워 두면 기본 그룹)": [
"Group name (empty = default group)",
"グループ名（空欄なら基本グループ）",
"组名（留空为默认组）",
"Gruppenname (leer = Standardgruppe)"
],
"끝낼 시각을 알아볼 수 없습니다. 예) 18:30 · 오후 6시 · 2시간 · 30분": [
"Could not read the end time. Examples: 18:30 · 2h · 30m",
"終了時刻を読み取れません。例）18:30 · 2h · 30m",
"无法识别结束时间。例如：18:30 · 2h · 30m",
"Endzeit nicht erkannt. Beispiele: 18:30 · 2h · 30m"
],
"테스트 중에도 종목을 추가할 수 있습니다": [
"You can add items while the test is running",
"テスト中でも項目を追加できます",
"测试进行中也可以添加项目",
"Auch während des Tests können Punkte ergänzt werden"
],
"테스트할 종목을 적고 Enter. 예) 전투 밸런스, 맵 이동, 저장·불러오기": [
"Type what to test and press Enter. E.g. combat balance, map travel, save/load",
"テストする項目を入力して Enter。例）戦闘バランス、マップ移動、セーブ・ロード",
"输入要测试的项目并按 Enter。例如：战斗平衡、地图移动、存档/读档",
"Testpunkt eingeben und Enter. Z. B. Kampfbalance, Kartenwechsel, Speichern/Laden"
],
"프로젝트": [
"Project",
"プロジェクト",
"项目",
"Projekt"
],
"언리얼 엔진 테스트는 언리얼 엔진이 설치된 윈도우 PC의 앱에서 실행합니다.": [
"Unreal Engine tests run from the app on a Windows PC that has Unreal Engine installed.",
"Unreal Engine のテストは、Unreal Engine が入った Windows PC のアプリで実行します。",
"虚幻引擎测试需在安装了虚幻引擎的 Windows 电脑上的应用中运行。",
"Unreal-Engine-Tests laufen in der App auf einem Windows-PC mit installierter Unreal Engine."
],
"언리얼 프로젝트를 찾지 못했습니다. 언리얼 에디터에서 프로젝트를 연 뒤 \"프로젝트 찾기\"를 눌러 주세요.": [
"No Unreal project found. Open your project in the Unreal Editor, then press \"Find projects\".",
"Unreal プロジェクトが見つかりません。Unreal Editor でプロジェクトを開いてから「プロジェクトを探す」を押してください。",
"未找到虚幻项目。请在虚幻编辑器中打开项目后点击“查找项目”。",
"Kein Unreal-Projekt gefunden. Projekt im Unreal Editor öffnen und dann „Projekte suchen“ drücken."
],
"에디터에 열려 있음": [
"open in the editor",
"エディターで開いています",
"已在编辑器中打开",
"im Editor geöffnet"
],
"엔진 실행 파일을 찾지 못함": [
"engine executable not found",
"エンジンの実行ファイルが見つかりません",
"未找到引擎可执行文件",
"Engine-Programm nicht gefunden"
],
"프로젝트 찾기": [
"Find projects",
"プロジェクトを探す",
"查找项目",
"Projekte suchen"
],
"1. 테스트할 종목": [
"1. What to test",
"1. テストする項目",
"1. 测试项目",
"1. Testpunkte"
],
"2. 테스트 진행 시간": [
"2. Test time",
"2. テスト時間",
"2. 测试时间",
"2. Testdauer"
],
"끝나는 날짜 (비우면 오늘)": [
"End date (empty = today)",
"終了日（空欄なら今日）",
"结束日期（留空为今天）",
"Enddatum (leer = heute)"
],
"끝나는 시각 또는 길이": [
"End time or length",
"終了時刻または長さ",
"结束时间或时长",
"Endzeit oder Dauer"
],
"18:30 · 2시간 · 30분": [
"18:30 · 2h · 30m",
"18:30 · 2h · 30m",
"18:30 · 2h · 30m",
"18:30 · 2h · 30m"
],
"크로스 체크 의견을 받을 AI 추가": [
"Add AIs for cross-check opinions",
"クロスチェック用の AI を追加",
"添加用于交叉检查的 AI",
"KIs für Gegenprüfung hinzufügen"
],
"다른 AI들이 시장 조사와 관련 자료 리서치를 함께 합니다(무료 AI, 개인정보는 가려서 보냄).": [
"Other AIs also research the market and related material (free AI; personal data is masked).",
"他の AI が市場調査と関連資料のリサーチも行います（無料 AI、個人情報は伏せて送信）。",
"其他 AI 会同时进行市场调查和相关资料研究（免费 AI，个人信息会被遮盖）。",
"Weitere KIs recherchieren Markt und Material mit (kostenlose KI, persönliche Daten werden geschwärzt)."
],
"보안 위험 체크": [
"Security risk check",
"セキュリティリスクのチェック",
"安全风险检查",
"Sicherheitsrisiken prüfen"
],
"클라이언트 보안 위협을 Fable(Claude)로 검토해 리포트에 넣습니다.": [
"Client security threats are reviewed with Fable (Claude) and added to the report.",
"クライアントのセキュリティ脅威を Fable（Claude）で検討し、レポートに含めます。",
"使用 Fable（Claude）审查客户端安全威胁并写入报告。",
"Client-Sicherheitsbedrohungen werden mit Fable (Claude) geprüft und in den Bericht aufgenommen."
],
"테스트 시작": [
"Start test",
"テスト開始",
"开始测试",
"Test starten"
],
"마무리 중": [
"Finishing",
"仕上げ中",
"收尾中",
"Abschluss läuft"
],
"남은 시간 {0}시간 {1}분": [
"{0} h {1} min left",
"残り {0} 時間 {1} 分",
"剩余 {0} 小时 {1} 分钟",
"Noch {0} Std. {1} Min."
],
"테스트 중": [
"Testing",
"テスト中",
"测试中",
"Test läuft"
],
"+{0}분": [
"+{0} min",
"+{0} 分",
"+{0} 分钟",
"+{0} Min."
],
"지금 끝내고 결과 보기": [
"Finish now and show results",
"今すぐ終了して結果を見る",
"立即结束并查看结果",
"Jetzt beenden und Ergebnis zeigen"
],
"추가 테스트 사항": [
"Additional test items",
"追加のテスト項目",
"追加测试项目",
"Zusätzliche Testpunkte"
],
"진행 기록": [
"Progress log",
"進行記録",
"进度记录",
"Verlauf"
],
"테스트 결과": [
"Test results",
"テスト結果",
"测试结果",
"Testergebnis"
],
"오류 항목 · 검토할 부분": [
"Errors · areas to review",
"エラー項目 · 検討が必要な箇所",
"错误项 · 需要检查的部分",
"Fehler · zu prüfende Stellen"
],
"크로스 체크 · 시장 조사와 관련 자료": [
"Cross-check · market research and references",
"クロスチェック · 市場調査と関連資料",
"交叉检查 · 市场调查与相关资料",
"Gegenprüfung · Marktrecherche und Material"
],
"보안 위험 검토": [
"Security risk review",
"セキュリティリスクの検討",
"安全风险审查",
"Prüfung der Sicherheitsrisiken"
],
"새 테스트": [
"New test",
"新しいテスト",
"新测试",
"Neuer Test"
],
"어떻게 프로젝트를 찾고 테스트하나요": [
"How projects are found and tested",
"プロジェクトの探し方とテスト方法",
"如何查找项目并测试",
"So werden Projekte gefunden und getestet"
],
"① 언리얼 에디터가 켜져 있으면 그 실행 정보에서 열려 있는 프로젝트(.uproject)와 엔진 위치를 읽습니다. 꺼져 있으면 최근에 연 프로젝트와 \"문서/Unreal Projects\" 폴더에서 찾습니다.": [
"① If the Unreal Editor is running, the open project (.uproject) and engine location are read from its process info. Otherwise recent projects and the \"Documents/Unreal Projects\" folder are searched.",
"① Unreal Editor が起動中なら、その実行情報から開いているプロジェクト（.uproject）とエンジンの場所を読み取ります。起動していなければ、最近開いたプロジェクトと「Documents/Unreal Projects」フォルダーから探します。",
"① 如果虚幻编辑器正在运行，会从其进程信息读取已打开的项目（.uproject）和引擎位置。否则在最近打开的项目和“Documents/Unreal Projects”文件夹中查找。",
"① Läuft der Unreal Editor, werden geöffnetes Projekt (.uproject) und Engine-Ort aus den Prozessdaten gelesen. Sonst wird in den zuletzt geöffneten Projekten und in „Dokumente/Unreal Projects“ gesucht."
],
"② 테스트는 열려 있는 에디터를 건드리지 않고, 같은 엔진을 창 없이 따로 띄워 언리얼의 자동화 테스트(Automation Test)를 돌립니다.": [
"② Tests do not touch the open editor: the same engine is started separately without a window to run Unreal's Automation Tests.",
"② テストは開いているエディターに触れず、同じエンジンをウィンドウなしで別に起動して Unreal の自動化テスト（Automation Test）を実行します。",
"② 测试不会影响已打开的编辑器：会另外以无窗口方式启动同一引擎来运行虚幻的自动化测试（Automation Test）。",
"② Der offene Editor bleibt unberührt: Dieselbe Engine wird separat ohne Fenster gestartet und führt Unreals Automation Tests aus."
],
"③ 적어 주신 종목과 이름이 맞는 테스트를 고르고, 못 찾으면 AI가 목록에서 고릅니다. 맞는 테스트가 없으면 프로젝트를 띄웠다 닫으며 오류만 봅니다.": [
"③ Tests whose names match your items are chosen; if none match, the AI picks from the list. If there is still nothing, the project is started and closed and only errors are checked.",
"③ 入力した項目と名前が合うテストを選び、見つからなければ AI が一覧から選びます。合うテストがなければ、プロジェクトを起動して閉じ、エラーだけを確認します。",
"③ 选择名称与您的项目匹配的测试；找不到时由 AI 从列表中挑选。仍然没有时，只启动并关闭项目来检查错误。",
"③ Es werden Tests gewählt, deren Namen zu Ihren Punkten passen; sonst wählt die KI aus der Liste. Gibt es keine, wird das Projekt nur gestartet und beendet und auf Fehler geprüft."
],
"④ 끝나는 시각까지 반복하면서 통과·실패·불안정한 테스트와 로그의 오류를 모아 리포트를 만듭니다.": [
"④ Tests repeat until the end time; passes, failures, unstable tests and log errors are collected into the report.",
"④ 終了時刻まで繰り返し、合格・失敗・不安定なテストとログのエラーを集めてレポートを作ります。",
"④ 一直重复到结束时间，汇总通过、失败、不稳定的测试和日志错误并生成报告。",
"④ Bis zur Endzeit wird wiederholt; bestandene, fehlgeschlagene und instabile Tests sowie Logfehler fließen in den Bericht."
],
"※ 종목을 제대로 검증하려면 프로젝트에 그 종목의 자동화 테스트(Functional Test 등)가 있어야 합니다.": [
"※ To verify an item properly, the project needs automation tests (e.g. Functional Tests) for it.",
"※ 項目をきちんと検証するには、プロジェクトにその項目の自動化テスト（Functional Test など）が必要です。",
"※ 要正确验证某个项目，工程中需要有对应的自动化测试（如 Functional Test）。",
"※ Für eine echte Prüfung braucht das Projekt passende Automation Tests (z. B. Functional Tests)."
],
"개선 의견 넣기": [
"Send an improvement idea",
"改善意見を送る",
"提交改进意见",
"Verbesserungsidee senden"
],
"이 테스트 기능에 바라는 점을 적어 주세요": [
"Tell us what you want from this test feature",
"このテスト機能への要望を書いてください",
"请写下您对此测试功能的期望",
"Was wünschen Sie sich von dieser Testfunktion?"
],
"언리얼 엔진 게임 테스트": [
"Unreal Engine game test",
"Unreal Engine ゲームテスト",
"虚幻引擎游戏测试",
"Unreal-Engine-Spieltest"
],
"오늘의 무료 AI 리서치 (개선 후보)": [
"Today's free-AI research (improvement candidates)",
"今日の無料 AI リサーチ（改善候補）",
"今日免费 AI 调研（改进候选）",
"Heutige Recherche der kostenlosen KI (Verbesserungskandidaten)"
],
"종목 추가: {0}": [
"Item added: {0}",
"項目を追加: {0}",
"已添加项目: {0}",
"Punkt hinzugefügt: {0}"
],
"시간 연장: {0}분": [
"Extended by {0} min",
"{0} 分延長",
"延长 {0} 分钟",
"Um {0} Min. verlängert"
],
"멈추는 중… 지금 돌고 있는 테스트가 끝나면 결과를 정리합니다": [
"Stopping… results will be prepared when the current test ends",
"停止中… 実行中のテストが終わったら結果をまとめます",
"正在停止… 当前测试结束后整理结果",
"Wird beendet … Ergebnis folgt nach dem laufenden Test"
],
"테스트할 언리얼 프로젝트를 골라 주세요": [
"Choose the Unreal project to test",
"テストする Unreal プロジェクトを選んでください",
"请选择要测试的虚幻项目",
"Bitte das zu testende Unreal-Projekt wählen"
],
"이 프로젝트를 돌릴 언리얼 엔진 실행 파일을 찾지 못했습니다. 에디터를 켠 뒤 \"프로젝트 찾기\"를 다시 눌러 주세요": [
"The Unreal Engine executable for this project was not found. Start the editor and press \"Find projects\" again",
"このプロジェクトを実行する Unreal Engine の実行ファイルが見つかりません。エディターを起動してから「プロジェクトを探す」をもう一度押してください",
"未找到运行此项目的虚幻引擎可执行文件。请启动编辑器后再次点击“查找项目”",
"Das Unreal-Engine-Programm für dieses Projekt wurde nicht gefunden. Editor starten und „Projekte suchen“ erneut drücken"
],
"테스트할 종목을 하나 이상 적어 주세요": [
"Enter at least one item to test",
"テストする項目を 1 つ以上入力してください",
"请至少输入一个测试项目",
"Bitte mindestens einen Testpunkt eingeben"
],
"테스트를 끝낼 시각을 적어 주세요": [
"Enter when the test should end",
"テストを終える時刻を入力してください",
"请输入测试结束时间",
"Bitte die Endzeit des Tests eingeben"
],
"AI 응답 실패: {0}": [
"AI did not answer: {0}",
"AI の応答に失敗: {0}",
"AI 响应失败: {0}",
"KI-Antwort fehlgeschlagen: {0}"
],
"실행이 제한 시간 안에 끝나지 않았습니다(멈춤 의심)": [
"The run did not finish within the time limit (possible hang)",
"実行が制限時間内に終わりませんでした（フリーズの疑い）",
"运行未在限定时间内结束（疑似卡死）",
"Lauf endete nicht im Zeitlimit (möglicher Hänger)"
],
"테스트 시작: {0} · 끝나는 시각 {1}": [
"Test started: {0} · ends {1}",
"テスト開始: {0} · 終了 {1}",
"测试开始: {0} · 结束时间 {1}",
"Test gestartet: {0} · Ende {1}"
],
"테스트 목록 읽는 중": [
"Reading the test list",
"テスト一覧を読み込み中",
"正在读取测试列表",
"Testliste wird gelesen"
],
"테스트 목록을 읽지 못했습니다: {0}": [
"Could not read the test list: {0}",
"テスト一覧を読み込めませんでした: {0}",
"无法读取测试列表: {0}",
"Testliste konnte nicht gelesen werden: {0}"
],
"자동화 테스트 {0}개를 찾았습니다": [
"Found {0} automation tests",
"自動化テストを {0} 件見つけました",
"找到 {0} 个自动化测试",
"{0} Automation Tests gefunden"
],
"AI가 고른 테스트 {0}개": [
"{0} tests picked by AI",
"AI が選んだテスト {0} 件",
"AI 挑选了 {0} 个测试",
"{0} von der KI gewählte Tests"
],
"{0}바퀴 · {1}": [
"Round {0} · {1}",
"{0} 周目 · {1}",
"第 {0} 轮 · {1}",
"Runde {0} · {1}"
],
"{0}: 맞는 자동화 테스트가 없어 기본 점검만 했습니다 (오류 {1}줄)": [
"{0}: no matching automation test, basic check only ({1} error lines)",
"{0}: 合う自動化テストがないため基本点検のみ（エラー {1} 行）",
"{0}: 没有匹配的自动化测试，仅做基本检查（错误 {1} 行）",
"{0}: kein passender Automation Test, nur Basisprüfung ({1} Fehlerzeilen)"
],
"결과 파일을 읽지 못했습니다(종료 코드 {0})": [
"Could not read the result file (exit code {0})",
"結果ファイルを読み込めませんでした（終了コード {0}）",
"无法读取结果文件（退出码 {0}）",
"Ergebnisdatei nicht lesbar (Exit-Code {0})"
],
"{0}: 통과 {1} · 실패 {2}": [
"{0}: passed {1} · failed {2}",
"{0}: 合格 {1} · 失敗 {2}",
"{0}: 通过 {1} · 失败 {2}",
"{0}: bestanden {1} · fehlgeschlagen {2}"
],
"결과 정리 중": [
"Preparing results",
"結果をまとめています",
"正在整理结果",
"Ergebnis wird aufbereitet"
],
"테스트 도중 기록된 오류가 없습니다.": [
"No errors were recorded during the test.",
"テスト中に記録されたエラーはありません。",
"测试期间未记录到错误。",
"Während des Tests wurden keine Fehler aufgezeichnet."
],
"테스트 종료": [
"Test finished",
"テスト終了",
"测试结束",
"Test beendet"
],
"진행": [
"Run",
"進行",
"进行",
"Ablauf"
],
"{0}바퀴": [
"{0} rounds",
"{0} 周",
"{0} 轮",
"{0} Runden"
],
"시간이 끝나 실행하지 못했습니다": [
"Not run: time ran out",
"時間切れで実行できませんでした",
"时间已到，未能运行",
"Nicht ausgeführt: Zeit abgelaufen"
],
"실행 {0}회 · 테스트 {1}개 · 통과 {2} · 실패 {3}": [
"{0} runs · {1} tests · passed {2} · failed {3}",
"実行 {0} 回 · テスト {1} 件 · 合格 {2} · 失敗 {3}",
"运行 {0} 次 · 测试 {1} 个 · 通过 {2} · 失败 {3}",
"{0} Läufe · {1} Tests · bestanden {2} · fehlgeschlagen {3}"
],
"맞는 자동화 테스트가 없어 기본 점검(실행·종료)만 했습니다": [
"No matching automation test: basic check (start and quit) only",
"合う自動化テストがないため、基本点検（起動・終了）のみ行いました",
"没有匹配的自动化测试，仅做了基本检查（启动和退出）",
"Kein passender Automation Test: nur Basisprüfung (Start und Beenden)"
],
"실패 {0}회": [
"failed {0}×",
"失敗 {0} 回",
"失败 {0} 次",
"{0}× fehlgeschlagen"
],
"불안정(통과와 실패를 오감)": [
"Unstable (passes and fails)",
"不安定（合格と失敗を行き来）",
"不稳定（时过时不过）",
"Instabil (mal bestanden, mal nicht)"
],
"오류 줄": [
"Error lines",
"エラー行",
"错误行",
"Fehlerzeilen"
],
"경고": [
"Warnings",
"警告",
"警告",
"Warnungen"
],
"충돌 발생": [
"crash detected",
"クラッシュ発生",
"发生崩溃",
"Absturz erkannt"
],
"AI 작업": [
"AI work",
"AI 作業",
"AI 工作",
"KI-Arbeit"
],
"메일 주소 형식이 아닙니다": [
"That is not a valid email address",
"メールアドレスの形式ではありません",
"邮箱地址格式不正确",
"Das ist keine gültige E-Mail-Adresse"
],
"복구 메일 설정 변경": [
"Recovery email settings changed",
"復旧メール設定を変更",
"恢复邮箱设置已更改",
"Wiederherstellungs-E-Mail geändert"
],
"복구 메일과 메일 서버를 먼저 저장하세요": [
"Save the recovery email and mail server first",
"先に復旧メールとメールサーバーを保存してください",
"请先保存恢复邮箱和邮件服务器",
"Speichern Sie zuerst Wiederherstellungs-E-Mail und Mailserver"
],
"ROYALBOSS 복구 메일 확인": [
"ROYALBOSS recovery email check",
"ROYALBOSS 復旧メールの確認",
"ROYALBOSS 恢复邮箱确认",
"ROYALBOSS: Test der Wiederherstellungs-E-Mail"
],
"이 메일이 보이면 복구 메일 설정이 맞습니다.": [
"If you can read this, your recovery email is set up correctly.",
"このメールが届いていれば、復旧メールの設定は正しいです。",
"如果您看到这封邮件，说明恢复邮箱设置正确。",
"Wenn Sie diese E-Mail sehen, ist die Wiederherstellungs-E-Mail richtig eingerichtet."
],
"복구 메일 확인 발송": [
"Recovery email test sent",
"復旧メールの確認を送信",
"已发送恢复邮箱确认邮件",
"Test-E-Mail gesendet"
],
"아직 처음 설정을 하지 않았습니다": [
"First-time setup has not been done yet",
"まだ初期設定が済んでいません",
"尚未完成初始设置",
"Die Ersteinrichtung wurde noch nicht durchgeführt"
],
"복구 메일이 등록되어 있지 않습니다. 관리자 PC의 관리자 툴에서 비밀번호를 다시 정하세요": [
"No recovery email is registered. Reset the password in the admin tool on the admin PC",
"復旧メールが登録されていません。管理者PCの管理ツールでパスワードを再設定してください",
"尚未登记恢复邮箱。请在管理员电脑的管理工具中重设密码",
"Keine Wiederherstellungs-E-Mail hinterlegt. Setzen Sie das Passwort im Admin-Tool auf dem Admin-PC neu"
],
"방금 보냈습니다. 1분 뒤에 다시 시도하세요": [
"Just sent. Try again in 1 minute",
"送信したばかりです。1分後にもう一度お試しください",
"刚刚已发送。请1分钟后再试",
"Gerade gesendet. Versuchen Sie es in 1 Minute erneut"
],
"너무 많이 요청했습니다. 한 시간 뒤에 다시 시도하세요": [
"Too many requests. Try again in an hour",
"リクエストが多すぎます。1時間後にもう一度お試しください",
"请求过多。请一小时后再试",
"Zu viele Anfragen. Versuchen Sie es in einer Stunde erneut"
],
"ROYALBOSS 관리자 복구 코드": [
"ROYALBOSS admin recovery code",
"ROYALBOSS 管理者復旧コード",
"ROYALBOSS 管理员恢复码",
"ROYALBOSS Admin-Wiederherstellungscode"
],
"관리자 로그인 복구 코드": [
"Admin sign-in recovery code",
"管理者ログイン復旧コード",
"管理员登录恢复码",
"Wiederherstellungscode für die Admin-Anmeldung"
],
"10분 안에 한 번만 쓸 수 있습니다. 요청한 적이 없다면 이 메일을 무시하세요.": [
"It works once, within 10 minutes. If you did not request it, ignore this email.",
"10分以内に1回だけ使えます。心当たりがなければこのメールを無視してください。",
"10分钟内仅可使用一次。如非本人请求，请忽略此邮件。",
"Er gilt einmalig für 10 Minuten. Wenn Sie ihn nicht angefordert haben, ignorieren Sie diese E-Mail."
],
"요청한 곳": [
"Requested from",
"リクエスト元",
"请求来源",
"Angefordert von"
],
"관리자 복구 코드 발송 ({0})": [
"Admin recovery code sent ({0})",
"管理者復旧コードを送信 ({0})",
"已发送管理员恢复码 ({0})",
"Admin-Wiederherstellungscode gesendet ({0})"
],
"관리자 복구 코드 틀림 ({0})": [
"Wrong admin recovery code ({0})",
"管理者復旧コードが違います ({0})",
"管理员恢复码错误 ({0})",
"Falscher Admin-Wiederherstellungscode ({0})"
],
"관리자 복구 코드로 로그인 ({0})": [
"Admin signed in with recovery code ({0})",
"復旧コードで管理者ログイン ({0})",
"使用恢复码登录管理员 ({0})",
"Admin-Anmeldung per Wiederherstellungscode ({0})"
],
"관리자 비밀번호·2단계 다시 정함": [
"Admin password and 2-step reset",
"管理者パスワード・2段階を再設定",
"已重设管理员密码和两步验证",
"Admin-Passwort und 2-Stufen-Code neu gesetzt"
],
"복구 메일 발송 실패: {0}": [
"Recovery email failed: {0}",
"復旧メールの送信に失敗: {0}",
"恢复邮件发送失败：{0}",
"Wiederherstellungs-E-Mail fehlgeschlagen: {0}"
],
"복구 메일을 보내지 못했습니다. 관리자 PC에서 메일 서버 설정을 확인하세요": [
"Could not send the recovery email. Check the mail server settings on the admin PC",
"復旧メールを送信できませんでした。管理者PCでメールサーバー設定を確認してください",
"无法发送恢复邮件。请在管理员电脑上检查邮件服务器设置",
"Die Wiederherstellungs-E-Mail konnte nicht gesendet werden. Prüfen Sie den Mailserver auf dem Admin-PC"
],
"복구 코드가 틀렸거나 시간이 지났습니다": [
"The recovery code is wrong or has expired",
"復旧コードが違うか、期限切れです",
"恢复码错误或已过期",
"Der Wiederherstellungscode ist falsch oder abgelaufen"
],
"확인 메일을 보내는 중…": [
"Sending a test email…",
"確認メールを送信中…",
"正在发送确认邮件…",
"Test-E-Mail wird gesendet…"
],
"확인 메일을 보냈습니다. {0} 메일함을 확인하세요": [
"Test email sent. Check the inbox of {0}",
"確認メールを送信しました。{0} の受信箱を確認してください",
"已发送确认邮件。请查看 {0} 的收件箱",
"Test-E-Mail gesendet. Prüfen Sie das Postfach von {0}"
],
"보내지 못했습니다: {0}": [
"Could not send: {0}",
"送信できませんでした: {0}",
"发送失败：{0}",
"Senden fehlgeschlagen: {0}"
],
"관리자 비밀번호 다시 정하기": [
"Reset admin password",
"管理者パスワードを再設定",
"重设管理员密码",
"Admin-Passwort neu festlegen"
],
"비밀번호와 인증 앱 등록을 새로 합니다. 예전 것은 더 쓸 수 없습니다.": [
"This sets a new password and a new authenticator registration. The old ones stop working.",
"パスワードと認証アプリの登録を新しくします。以前のものは使えなくなります。",
"将重新设置密码并重新登记验证器应用。旧的将无法再使用。",
"Passwort und Authenticator werden neu eingerichtet. Die alten funktionieren dann nicht mehr."
],
"다시 정하기": [
"Reset",
"再設定",
"重设",
"Neu festlegen"
],
"관리자 로그인 복구": [
"Admin sign-in recovery",
"管理者ログインの復旧",
"管理员登录恢复",
"Wiederherstellung der Admin-Anmeldung"
],
"비밀번호나 인증 앱을 잃어버리면 로그인 화면의 \"잃어버렸어요\"를 누르세요. 복구 메일로 8자리 숫자가 갑니다.": [
"If you lose the password or authenticator, press \"I lost it\" on the sign-in screen. An 8-digit number is sent to the recovery email.",
"パスワードや認証アプリをなくしたら、ログイン画面の「なくしました」を押してください。復旧メールに8桁の数字が届きます。",
"如果丢失密码或验证器，请在登录页面点击\"我丢失了\"。8位数字会发送到恢复邮箱。",
"Wenn Sie Passwort oder Authenticator verlieren, klicken Sie im Anmeldebildschirm auf \"Verloren\". Eine 8-stellige Zahl geht an die Wiederherstellungs-E-Mail."
],
"복구 메일을 미리 등록해 두세요. 등록하지 않으면 비밀번호를 잃어버렸을 때 이 PC에서만 다시 정할 수 있습니다.": [
"Register a recovery email in advance. Without it, a lost password can only be reset on this PC.",
"復旧メールを事前に登録してください。登録しないと、パスワードをなくしたときこのPCでしか再設定できません。",
"请提前登记恢复邮箱。否则丢失密码时只能在这台电脑上重设。",
"Hinterlegen Sie vorab eine Wiederherstellungs-E-Mail. Ohne sie lässt sich ein verlorenes Passwort nur an diesem PC neu festlegen."
],
"복구 메일 주소": [
"Recovery email address",
"復旧メールアドレス",
"恢复邮箱地址",
"Wiederherstellungs-E-Mail"
],
"코드를 보낼 메일 서버(보내는 메일 계정)": [
"Mail server that sends the code (sending account)",
"コードを送るメールサーバー（送信用アカウント）",
"发送验证码的邮件服务器（发件账户）",
"Mailserver für den Versand des Codes (Absenderkonto)"
],
"메일 서버 주소 (SMTP)": [
"Mail server address (SMTP)",
"メールサーバーアドレス (SMTP)",
"邮件服务器地址 (SMTP)",
"Mailserver-Adresse (SMTP)"
],
"포트": [
"Port",
"ポート",
"端口",
"Port"
],
"보내는 메일 계정": [
"Sending mail account",
"送信用メールアカウント",
"发件邮箱账户",
"Absender-Mailkonto"
],
"메일 계정의 앱 비밀번호": [
"App password of the mail account",
"メールアカウントのアプリパスワード",
"邮箱账户的应用专用密码",
"App-Passwort des Mailkontos"
],
"저장된 값이 있습니다. 바꿀 때만 입력하세요": [
"A value is saved. Type only to change it",
"保存済みの値があります。変更するときだけ入力してください",
"已有保存的值。仅在更改时输入",
"Ein Wert ist gespeichert. Nur zum Ändern eingeben"
],
"Gmail·네이버는 평소 비밀번호가 아니라 \"앱 비밀번호\"를 만들어 넣어야 합니다(2단계 인증을 켠 뒤 계정 보안 메뉴에서 발급).": [
"Gmail and Naver need an \"app password\", not your usual password (turn on 2-step verification, then create one in the account security menu).",
"Gmail・Naverは通常のパスワードではなく「アプリパスワード」が必要です（2段階認証を有効にし、アカウントのセキュリティメニューで発行）。",
"Gmail 和 Naver 需要\"应用专用密码\"，而不是平时的密码（开启两步验证后在账户安全菜单中生成）。",
"Gmail und Naver brauchen ein \"App-Passwort\", nicht Ihr normales Passwort (2-Stufen-Bestätigung einschalten, dann im Sicherheitsmenü des Kontos erstellen)."
],
"저장하고 확인 메일 보내기": [
"Save and send a test email",
"保存して確認メールを送信",
"保存并发送确认邮件",
"Speichern und Test-E-Mail senden"
],
"비밀번호를 잃어버렸을 때 8자리 코드를 받을 메일입니다": [
"The email that receives the 8-digit code if you lose the password",
"パスワードをなくしたとき8桁コードを受け取るメールです",
"丢失密码时接收8位验证码的邮箱",
"E-Mail, die den 8-stelligen Code erhält, wenn Sie das Passwort verlieren"
],
"복구 메일 주소를 넣어 주세요": [
"Please enter a recovery email address",
"復旧メールアドレスを入力してください",
"请输入恢复邮箱地址",
"Bitte geben Sie eine Wiederherstellungs-E-Mail ein"
],
"구글 클라이언트 ID를 먼저 넣어 주세요": [
"Enter the Google client ID first",
"先に Google クライアント ID を入力してください",
"请先输入 Google 客户端 ID",
"Bitte zuerst die Google-Client-ID eingeben"
],
"브라우저에서 구글 계정을 고르세요…": [
"Choose your Google account in the browser…",
"ブラウザで Google アカウントを選んでください…",
"请在浏览器中选择 Google 账号…",
"Wählen Sie im Browser Ihr Google-Konto…"
],
"구글 계정으로 로그인하면 그 계정이 이 관리자 서버의 관리자가 됩니다. 관리자 구글 계정에는 2단계 인증을 꼭 켜 두세요.": [
"The Google account you sign in with becomes the admin of this server. Be sure to turn on 2-Step Verification for that Google account.",
"ログインした Google アカウントがこの管理サーバーの管理者になります。管理者の Google アカウントでは必ず 2 段階認証を有効にしてください。",
"用 Google 账号登录后，该账号即成为此管理服务器的管理员。请务必为管理员 Google 账号开启两步验证。",
"Das Google-Konto, mit dem Sie sich anmelden, wird Administrator dieses Servers. Aktivieren Sie für dieses Konto unbedingt die Bestätigung in zwei Schritten."
],
"관리자 계정을 잃어버렸을 때 8자리 코드를 받을 메일입니다": [
"Email that receives an 8-digit code if you lose the admin account",
"管理者アカウントを失ったときに 8 桁のコードを受け取るメールです",
"丢失管理员账号时接收 8 位验证码的邮箱",
"E-Mail, die bei Verlust des Admin-Kontos einen 8-stelligen Code erhält"
],
"이 설치 파일에는 구글 로그인 정보가 들어 있지 않습니다. 구글 클라우드 콘솔에서 만든 \"데스크톱 앱\" 클라이언트를 넣어 주세요.": [
"This installer has no Google sign-in client built in. Enter a \"Desktop app\" client created in Google Cloud Console.",
"このインストーラーには Google ログイン情報が入っていません。Google Cloud Console で作成した「デスクトップ アプリ」クライアントを入力してください。",
"此安装文件未内置 Google 登录信息。请填写在 Google Cloud 控制台创建的“桌面应用”客户端。",
"Dieses Installationsprogramm enthält keinen Google-Anmeldeclient. Geben Sie einen in der Google Cloud Console erstellten Client vom Typ \"Desktop-App\" ein."
],
"구글 계정으로 시작": [
"Start with Google account",
"Google アカウントで開始",
"使用 Google 账号开始",
"Mit Google-Konto starten"
],
"구글 로그인 준비 전: 비밀번호로 임시 시작": [
"Before Google sign-in is ready: start with a temporary password",
"Google ログインの準備前: パスワードで仮に開始",
"Google 登录准备好之前：先用密码临时开始",
"Vor der Google-Anmeldung: vorübergehend mit Passwort starten"
],
"비밀번호로 시작": [
"Start with password",
"パスワードで開始",
"使用密码开始",
"Mit Passwort starten"
],
"나중에 관리자 툴의 그룹 화면에서 구글 로그인을 켜면 구글 계정으로 바꿀 수 있습니다.": [
"You can switch to a Google account later by turning on Google sign-in in the admin tool's Groups screen.",
"後で管理ツールのグループ画面で Google ログインを有効にすると Google アカウントに切り替えられます。",
"之后在管理工具的群组页面开启 Google 登录，即可改用 Google 账号。",
"Später können Sie im Gruppen-Bildschirm des Admin-Tools die Google-Anmeldung aktivieren und zum Google-Konto wechseln."
],
"규칙": [
"Rules",
"ルール",
"规则",
"Regeln"
],
"소스 공개로 바꿀까요?": [
"Switch to open source?",
"ソース公開に切り替えますか?",
"要切换为公开源代码吗？",
"Auf Quellcode-Veröffentlichung umstellen?"
],
"공개판에는 GPL 계열 구성 요소가 들어갈 수 있어, 이 배포판의 소스를 공개해야 할 수 있습니다. 사용자 PC도 공개판 업데이트를 받게 됩니다.": [
"The public build may include GPL-family components, so you may have to publish this release's source code. User PCs will also receive public-build updates.",
"公開版には GPL 系のコンポーネントが入る可能性があり、この配布版のソースを公開する必要が生じることがあります。ユーザー PC も公開版の更新を受け取ります。",
"公开版可能包含 GPL 类组件，可能需要公开该发行版的源代码。用户电脑也会接收公开版更新。",
"Die öffentliche Version kann GPL-Komponenten enthalten, daher müssen Sie den Quellcode dieser Version eventuell veröffentlichen. Benutzer-PCs erhalten dann auch Updates der öffentlichen Version."
],
"공개로 바꾸기": [
"Switch to public",
"公開に切り替える",
"切换为公开",
"Auf öffentlich umstellen"
],
"배포판 소스 공개 설정": [
"Release source code setting",
"配布版のソース公開設定",
"发行版源代码公开设置",
"Quellcode-Einstellung der Version"
],
"비공개(기본): GPL 계열 구성 요소가 들어오면 빌드를 막고, 사용자 PC는 비공개판만 받습니다. GitHub 저장소의 공개 여부를 바꾸는 기능은 아닙니다.": [
"Private (default): the build stops if a GPL-family component is added, and user PCs receive private builds only. This does not change whether the GitHub repository is public.",
"非公開(既定): GPL 系コンポーネントが入るとビルドを止め、ユーザー PC は非公開版だけを受け取ります。GitHub リポジトリの公開設定を変える機能ではありません。",
"不公开（默认）：一旦加入 GPL 类组件就阻止构建，用户电脑只接收不公开版。此功能不会更改 GitHub 仓库的公开状态。",
"Privat (Standard): Der Build wird gestoppt, wenn eine GPL-Komponente hinzukommt, und Benutzer-PCs erhalten nur private Versionen. Die Sichtbarkeit des GitHub-Repositorys wird dadurch nicht geändert."
],
"비공개": [
"Private",
"非公開",
"不公开",
"Privat"
],
"공개": [
"Public",
"公開",
"公开",
"Öffentlich"
],
"이 관리자 툴은 {0}판입니다.": [
"This admin tool is a {0} build.",
"この管理ツールは{0}版です。",
"此管理工具是{0}版。",
"Dieses Admin-Tool ist eine {0}-Version."
],
"계정당 기본 설치 PC 대수: {0}대": [
"Default PCs per account: {0}",
"アカウントごとの既定のインストール PC 台数: {0} 台",
"每个账号默认可安装电脑数：{0} 台",
"Standardanzahl PCs pro Konto: {0}"
],
"구글 계정 하나로 쓸 수 있는 PC 수입니다. 사람마다 다르게 하려면 아래 계정에서 바꾸세요.": [
"Number of PCs one Google account can use. To set it per person, change it on the account below.",
"1 つの Google アカウントで使える PC の台数です。人ごとに変えるには下のアカウントで変更してください。",
"一个 Google 账号可使用的电脑数量。如需按人设置，请在下方账号中修改。",
"Anzahl der PCs pro Google-Konto. Um sie pro Person festzulegen, ändern Sie sie unten beim Konto."
],
"설치 PC {0}/{1}대": [
"Installed PCs {0}/{1}",
"インストール PC {0}/{1} 台",
"已安装电脑 {0}/{1} 台",
"Installierte PCs {0}/{1}"
],
"대수 줄이기": [
"Fewer PCs",
"台数を減らす",
"减少台数",
"Weniger PCs"
],
"대수 늘리기": [
"More PCs",
"台数を増やす",
"增加台数",
"Mehr PCs"
],
"마지막 사용 {0}": [
"Last used {0}",
"最終使用 {0}",
"最近使用 {0}",
"Zuletzt verwendet {0}"
],
"이 PC를 해제했습니다": [
"This PC was released",
"この PC を解除しました",
"已解除此电脑",
"Dieser PC wurde freigegeben"
],
"정리 완료: 지금 {0}줄": [
"Tidied: {0} rules now",
"整理完了: 現在 {0} 行",
"整理完成：现在 {0} 条",
"Aufgeräumt: jetzt {0} Regeln"
],
" · 중복으로 지운 줄 {0}": [
" · {0} duplicates removed",
" · 重複で削除した行 {0}",
" · 删除重复 {0} 条",
" · {0} Duplikate entfernt"
],
" · 부딪히는 규칙 {0}건(아래에서 고르세요)": [
" · {0} conflicting rules (choose below)",
" · 矛盾するルール {0} 件(下で選んでください)",
" · 冲突规则 {0} 条（请在下方选择）",
" · {0} widersprüchliche Regeln (unten wählen)"
],
" · 정리하면 숫자나 금지어가 빠져서 원문을 그대로 두었습니다": [
" · Tidying would drop numbers or prohibitions, so the original was kept",
" · 整理すると数字や禁止語が抜けるため原文のままにしました",
" · 整理会丢失数字或禁止词，因此保留原文",
" · Beim Aufräumen gingen Zahlen oder Verbote verloren, daher bleibt der Originaltext"
],
"상위 규칙 (ROYALBOSS 전체)": [
"Upper rules (all of ROYALBOSS)",
"上位ルール (ROYALBOSS 全体)",
"上级规则（ROYALBOSS 全局）",
"Obere Regeln (ganz ROYALBOSS)"
],
"하위 규칙 (유료 3사 전용)": [
"Lower rules (paid AI only)",
"下位ルール (有料 3 社専用)",
"下级规则（仅付费三家 AI）",
"Untere Regeln (nur kostenpflichtige KI)"
],
"모든 사용자 PC의 ROYALBOSS가 지키는 규칙입니다. 하위 규칙과 부딪히면 상위 규칙이 우선합니다.": [
"Rules ROYALBOSS follows on every user PC. If they conflict with lower rules, upper rules win.",
"すべてのユーザー PC の ROYALBOSS が守るルールです。下位ルールと矛盾する場合は上位ルールが優先します。",
"所有用户电脑上的 ROYALBOSS 都遵守的规则。与下级规则冲突时以上级规则为准。",
"Regeln, die ROYALBOSS auf jedem Benutzer-PC einhält. Bei Widerspruch zu unteren Regeln haben obere Regeln Vorrang."
],
"ROYALBOSS가 유료 Claude·ChatGPT·Gemini를 부를 때만 앞에 붙는 규칙입니다.": [
"Rules added in front only when ROYALBOSS calls paid Claude, ChatGPT or Gemini.",
"ROYALBOSS が有料の Claude・ChatGPT・Gemini を呼ぶときだけ先頭に付くルールです。",
"仅在 ROYALBOSS 调用付费 Claude·ChatGPT·Gemini 时附加在前面的规则。",
"Regeln, die nur vorangestellt werden, wenn ROYALBOSS kostenpflichtiges Claude, ChatGPT oder Gemini aufruft."
],
"추가할 규칙 (한 줄에 하나, 여러 줄 가능)": [
"Rules to add (one per line, several lines OK)",
"追加するルール (1 行に 1 つ、複数行可)",
"要添加的规则（每行一条，可多行）",
"Hinzuzufügende Regeln (eine pro Zeile, mehrere möglich)"
],
"추가하고 자동 정리": [
"Add and tidy automatically",
"追加して自動整理",
"添加并自动整理",
"Hinzufügen und automatisch aufräumen"
],
"지금 규칙 ({0}줄)": [
"Current rules ({0})",
"現在のルール ({0} 行)",
"当前规则（{0} 条）",
"Aktuelle Regeln ({0})"
],
"아직 규칙이 없습니다.": [
"No rules yet.",
"まだルールがありません。",
"还没有规则。",
"Noch keine Regeln."
],
"이 줄 빼기": [
"Remove this rule",
"この行を外す",
"移除此条",
"Diese Regel entfernen"
],
"부딪히는 규칙 ({0}건) — 자동으로 지우지 않습니다": [
"Conflicting rules ({0}) — not removed automatically",
"矛盾するルール ({0} 件) — 自動では削除しません",
"冲突规则（{0} 条）— 不会自动删除",
"Widersprüchliche Regeln ({0}) — werden nicht automatisch entfernt"
],
"상위 규칙과 부딪힘 → 상위 우선": [
"Conflicts with an upper rule → upper rule wins",
"上位ルールと矛盾 → 上位が優先",
"与上级规则冲突 → 以上级为准",
"Widerspricht einer oberen Regel → obere Regel hat Vorrang"
],
"뜻이 부딪힐 수 있음": [
"May conflict in meaning",
"意味が矛盾する可能性",
"含义可能冲突",
"Möglicher inhaltlicher Widerspruch"
],
"하위 규칙 빼기": [
"Remove lower rule",
"下位ルールを外す",
"移除下级规则",
"Untere Regel entfernen"
],
"A 남기기": [
"Keep A",
"A を残す",
"保留 A",
"A behalten"
],
"B 남기기": [
"Keep B",
"B を残す",
"保留 B",
"B behalten"
],
"이번 정리에서 바뀐 줄": [
"Lines changed in this tidy-up",
"今回の整理で変わった行",
"本次整理中变化的条目",
"Bei diesem Aufräumen geänderte Zeilen"
],
"정리 기록 ({0}개 버전)": [
"Tidy history ({0} versions)",
"整理履歴 ({0} 個のバージョン)",
"整理记录（{0} 个版本）",
"Verlauf ({0} Versionen)"
],
"{0}번 · {1} · {2}줄": [
"#{0} · {1} · {2} rules",
"{0} 番 · {1} · {2} 行",
"第 {0} 版 · {1} · {2} 条",
"Nr. {0} · {1} · {2} Regeln"
],
"지금 버전": [
"Current version",
"現在のバージョン",
"当前版本",
"Aktuelle Version"
],
"{0}번 버전으로 되돌렸습니다": [
"Reverted to version {0}",
"{0} 番のバージョンに戻しました",
"已恢复到第 {0} 版",
"Auf Version {0} zurückgesetzt"
],
"되돌리기": [
"Revert",
"元に戻す",
"恢复",
"Zurücksetzen"
],
"원문 보관 ({0}줄)": [
"Originals kept ({0})",
"原文の保管 ({0} 行)",
"原文存档（{0} 条）",
"Gespeicherte Originale ({0})"
],
"배포판 소스: {0}": [
"Release source: {0}",
"配布版ソース: {0}",
"发行版源代码：{0}",
"Quellcode der Version: {0}"
],
"구글 계정을 확인하지 못했습니다": [
"Could not verify the Google account",
"Google アカウントを確認できませんでした",
"无法确认 Google 账号",
"Google-Konto konnte nicht bestätigt werden"
],
"이 관리자 서버는 다른 구글 계정({0})으로 설치되었습니다": [
"This admin server was installed with a different Google account ({0})",
"この管理サーバーは別の Google アカウント ({0}) でインストールされています",
"此管理服务器是用另一个 Google 账号（{0}）安装的",
"Dieser Admin-Server wurde mit einem anderen Google-Konto ({0}) eingerichtet"
],
"관리자 구글 계정 지정: {0}": [
"Admin Google account set: {0}",
"管理者 Google アカウント指定: {0}",
"已指定管理员 Google 账号：{0}",
"Admin-Google-Konto festgelegt: {0}"
],
"관리자 비밀번호 다시 정함": [
"Admin password reset",
"管理者パスワードを再設定",
"已重设管理员密码",
"Admin-Passwort neu festgelegt"
],
"회사 저장 위치 설정: {0} ({1})": [
"Company storage set: {0} ({1})",
"会社の保存先設定: {0} ({1})",
"公司存储位置设置：{0}（{1}）",
"Firmenspeicher festgelegt: {0} ({1})"
],
"회사 구글 드라이브 연결: {0}": [
"Company Google Drive connected: {0}",
"会社の Google ドライブを接続: {0}",
"已连接公司 Google 云端硬盘：{0}",
"Firmen-Google-Drive verbunden: {0}"
],
"NAS 공유 폴더 경로를 넣어 주세요": [
"Enter the NAS shared folder path",
"NAS 共有フォルダーのパスを入力してください",
"请输入 NAS 共享文件夹路径",
"Bitte den Pfad des NAS-Freigabeordners eingeben"
],
"폴더를 찾지 못했습니다: {0}": [
"Folder not found: {0}",
"フォルダーが見つかりません: {0}",
"找不到文件夹：{0}",
"Ordner nicht gefunden: {0}"
],
"이 폴더에 쓸 수 없습니다: {0}": [
"Cannot write to this folder: {0}",
"このフォルダーに書き込めません: {0}",
"无法写入此文件夹：{0}",
"In diesen Ordner kann nicht geschrieben werden: {0}"
],
"NAS 공유 폴더 쓰기 확인: {0}": [
"NAS shared folder write check passed: {0}",
"NAS 共有フォルダーの書き込み確認: {0}",
"NAS 共享文件夹写入确认：{0}",
"Schreibtest NAS-Freigabeordner bestanden: {0}"
],
"규칙 종류가 맞지 않습니다": [
"Unknown rule type",
"ルールの種類が正しくありません",
"规则类型不正确",
"Unbekannter Regeltyp"
],
"규칙 정리({0}): {1}줄, 지운 줄 {2}": [
"Rules tidied ({0}): {1} rules, {2} removed",
"ルール整理({0}): {1} 行、削除 {2} 行",
"规则整理（{0}）：{1} 条，删除 {2} 条",
"Regeln aufgeräumt ({0}): {1} Regeln, {2} entfernt"
],
"상위": [
"upper",
"上位",
"上级",
"obere"
],
"하위": [
"lower",
"下位",
"下级",
"untere"
],
"추가할 규칙을 입력하세요": [
"Enter rules to add",
"追加するルールを入力してください",
"请输入要添加的规则",
"Bitte Regeln zum Hinzufügen eingeben"
],
"빼기": [
"Remove",
"外す",
"移除",
"Entfernen"
],
"없는 버전입니다": [
"No such version",
"存在しないバージョンです",
"没有该版本",
"Diese Version gibt es nicht"
],
"규칙 되돌리기({0}): {1}번 버전": [
"Rules reverted ({0}): version {1}",
"ルールを戻す({0}): {1} 番のバージョン",
"规则恢复（{0}）：第 {1} 版",
"Regeln zurückgesetzt ({0}): Version {1}"
],
"계정당 기본 설치 PC 대수: {0}": [
"Default PCs per account: {0}",
"アカウントごとの既定のインストール PC 台数: {0}",
"每个账号默认可安装电脑数：{0}",
"Standardanzahl PCs pro Konto: {0}"
],
"설치 PC 대수 {0}대: {1}": [
"Installed PC limit {0}: {1}",
"インストール PC 台数 {0} 台: {1}",
"可安装电脑数 {0} 台：{1}",
"PC-Limit {0}: {1}"
],
"설치 PC 해제: {0} ({1})": [
"Installed PC released: {0} ({1})",
"インストール PC 解除: {0} ({1})",
"已解除安装电脑：{0}（{1}）",
"Installierter PC freigegeben: {0} ({1})"
],
"이 PC로 옮기기: {0} 해제": [
"Move to this PC: {0} released",
"この PC へ移す: {0} を解除",
"迁移到此电脑：已解除 {0}",
"Auf diesen PC umziehen: {0} freigegeben"
],
"구글 로그인(클라이언트 ID)을 먼저 설정하세요": [
"Set up Google sign-in (client ID) first",
"先に Google ログイン(クライアント ID)を設定してください",
"请先设置 Google 登录（客户端 ID）",
"Bitte zuerst die Google-Anmeldung (Client-ID) einrichten"
],
"회사 저장 위치": [
"Company storage",
"会社の保存先",
"公司存储位置",
"Firmenspeicher"
],
"지정한 그룹 사용자의 공유 자료는 개인 드라이브가 아니라 회사 저장소에 모입니다. 회사 계정·NAS 접속 정보는 이 관리자 서버에만 있고 사용자 PC에는 가지 않습니다.": [
"Shared data of users in the chosen groups goes to company storage instead of personal drives. Company account and NAS credentials stay on this admin server and are never sent to user PCs.",
"指定したグループのユーザーの共有資料は、個人ドライブではなく会社の保存先に集まります。会社アカウント・NAS の接続情報はこの管理サーバーだけにあり、ユーザー PC には送られません。",
"所选群组用户的共享资料会存到公司存储，而不是个人云端硬盘。公司账号和 NAS 连接信息只保存在此管理服务器上，不会发送到用户电脑。",
"Gemeinsame Daten der Benutzer in den gewählten Gruppen landen im Firmenspeicher statt im persönlichen Drive. Firmenkonto- und NAS-Zugangsdaten bleiben auf diesem Admin-Server und gehen nie an Benutzer-PCs."
],
"회사 이름": [
"Company name",
"会社名",
"公司名称",
"Firmenname"
],
"사용 안 함": [
"Off",
"使用しない",
"不使用",
"Aus"
],
"회사 구글 드라이브": [
"Company Google Drive",
"会社の Google ドライブ",
"公司 Google 云端硬盘",
"Firmen-Google-Drive"
],
"NAS 공유 폴더": [
"NAS shared folder",
"NAS 共有フォルダー",
"NAS 共享文件夹",
"NAS-Freigabeordner"
],
"회사 구글 계정이 아직 연결되지 않았습니다": [
"No company Google account connected yet",
"会社の Google アカウントはまだ接続されていません",
"尚未连接公司 Google 账号",
"Noch kein Firmen-Google-Konto verbunden"
],
"연결된 회사 계정: {0}": [
"Connected company account: {0}",
"接続された会社アカウント: {0}",
"已连接的公司账号：{0}",
"Verbundenes Firmenkonto: {0}"
],
"회사 구글 드라이브를 연결했습니다": [
"Company Google Drive connected",
"会社の Google ドライブを接続しました",
"已连接公司 Google 云端硬盘",
"Firmen-Google-Drive verbunden"
],
"회사 구글 계정 연결": [
"Connect company Google account",
"会社の Google アカウントを接続",
"连接公司 Google 账号",
"Firmen-Google-Konto verbinden"
],
"다른 계정으로 바꾸기": [
"Switch to another account",
"別のアカウントに変更",
"换成其他账号",
"Anderes Konto verwenden"
],
"NAS 공유 폴더 경로 (예: {0})": [
"NAS shared folder path (e.g. {0})",
"NAS 共有フォルダーのパス (例: {0})",
"NAS 共享文件夹路径（例：{0}）",
"Pfad des NAS-Freigabeordners (z. B. {0})"
],
"이 폴더에 쓸 수 있습니다": [
"This folder is writable",
"このフォルダーに書き込めます",
"可以写入此文件夹",
"In diesen Ordner kann geschrieben werden"
],
"저장하고 쓰기 확인": [
"Save and test writing",
"保存して書き込み確認",
"保存并检查写入",
"Speichern und Schreiben testen"
],
"쓰기 확인됨": [
"Write check passed",
"書き込み確認済み",
"已确认可写入",
"Schreibtest bestanden"
],
"아직 쓰기 확인 전": [
"Write not checked yet",
"まだ書き込み未確認",
"尚未检查写入",
"Schreiben noch nicht getestet"
],
"회사 저장소를 쓸 그룹": [
"Groups that use company storage",
"会社の保存先を使うグループ",
"使用公司存储的群组",
"Gruppen mit Firmenspeicher"
],
"그룹을 먼저 만드세요": [
"Create a group first",
"先にグループを作成してください",
"请先创建群组",
"Bitte zuerst eine Gruppe erstellen"
],
"비밀번호를 새로 정합니다. 예전 비밀번호는 더 쓸 수 없습니다.": [
"Set a new password. The old password will no longer work.",
"パスワードを新しく設定します。以前のパスワードは使えなくなります。",
"将设置新密码。旧密码将无法再使用。",
"Neues Passwort festlegen. Das alte Passwort funktioniert dann nicht mehr."
],
"새 비밀번호를 저장했습니다.": [
"New password saved.",
"新しいパスワードを保存しました。",
"已保存新密码。",
"Neues Passwort gespeichert."
],
"관리자 구글 계정이나 비밀번호를 잃어버리면 웹 콘솔에서 \"메일로 코드 받기\"를 누르세요. 복구 메일로 8자리 숫자가 갑니다.": [
"If you lose the admin Google account or password, press \"Get code by email\" in the web console. An 8-digit code is sent to the recovery email.",
"管理者の Google アカウントやパスワードを失ったら、Web コンソールで「メールでコードを受け取る」を押してください。復旧メールに 8 桁の数字が届きます。",
"如果丢失管理员 Google 账号或密码，请在网页控制台点击“通过邮件获取验证码”。8 位数字会发送到恢复邮箱。",
"Wenn Sie das Admin-Google-Konto oder Passwort verlieren, klicken Sie in der Web-Konsole auf \"Code per E-Mail\". Ein 8-stelliger Code geht an die Wiederherstellungs-E-Mail."
],
"총괄: ROYALBOSS가 나누고 배정": [
"Lead: ROYALBOSS splits and assigns work",
"統括: ROYALBOSS が分けて割り当て",
"总控：由 ROYALBOSS 拆分和分配",
"Leitung: ROYALBOSS teilt auf und verteilt"
],
"로컬 AI: 분류·요약·1차 오류 분석 (토큰 0)": [
"Local AI: sorting, summaries, first error analysis (0 tokens)",
"ローカル AI: 分類・要約・一次エラー分析 (トークン 0)",
"本地 AI：分类·摘要·初步错误分析（0 令牌）",
"Lokale KI: Einordnen, Zusammenfassen, erste Fehleranalyse (0 Token)"
],
"무료 실무: 리서치·문서·간단한 일": [
"Free worker: research, documents, simple tasks",
"無料実務: リサーチ・文書・簡単な作業",
"免费实务：调研·文档·简单任务",
"Kostenlose Arbeit: Recherche, Dokumente, einfache Aufgaben"
],
"코딩 AI: 코드 수정과 위험한 일 (처음부터)": [
"Coding AI: code changes and risky work (from the start)",
"コーディング AI: コード修正と危険な作業 (最初から)",
"编码 AI：代码修改与高风险任务（从一开始）",
"Coding-KI: Codeänderungen und riskante Aufgaben (von Anfang an)"
],
"검수: 다른 계열 AI가 결과 확인": [
"Review: an AI from a different family checks the result",
"検収: 別系統の AI が結果を確認",
"验收：由不同系列的 AI 检查结果",
"Prüfung: eine KI anderer Herkunft prüft das Ergebnis"
],
"이번 일: {0} · 난이도 {1}{2}": [
"This task: {0} · difficulty {1}{2}",
"今回の作業: {0} · 難易度 {1}{2}",
"本次任务：{0} · 难度 {1}{2}",
"Diese Aufgabe: {0} · Schwierigkeit {1}{2}"
],
" · 위험": [
" · risky",
" · 危険",
" · 高风险",
" · riskant"
],
"지금: {0} · {1}": [
"Now: {0} · {1}",
"現在: {0} · {1}",
"当前：{0} · {1}",
"Jetzt: {0} · {1}"
],
"이 PC로 옮기기": [
"Move to this PC",
"この PC へ移す",
"迁移到此电脑",
"Auf diesen PC umziehen"
],
"회사 NAS 공유 폴더": [
"the company NAS shared folder",
"会社の NAS 共有フォルダー",
"公司 NAS 共享文件夹",
"den NAS-Freigabeordner der Firma"
],
"이 계정은 {0} 소속입니다. 공유 자료(리서치·만든 툴 목록 등)는 개인 드라이브가 아니라 {1}에 저장됩니다. 비밀 값과 개인정보는 올리지 않습니다.": [
"This account belongs to {0}. Shared data (research, list of tools you made, etc.) is saved to {1}, not your personal drive. Secrets and personal data are never uploaded.",
"このアカウントは {0} 所属です。共有資料(リサーチ・作成したツール一覧など)は個人ドライブではなく {1} に保存されます。秘密の値や個人情報はアップロードしません。",
"此账号属于 {0}。共享资料（调研、自建工具列表等）将保存到 {1}，而不是个人云端硬盘。机密信息和个人信息不会上传。",
"Dieses Konto gehört zu {0}. Gemeinsame Daten (Recherche, Liste eigener Tools usw.) werden in {1} statt im persönlichen Drive gespeichert. Geheimnisse und personenbezogene Daten werden nie hochgeladen."
],
"확인했습니다": [
"Got it",
"確認しました",
"我已了解",
"Verstanden"
],
"검수": [
"Review",
"検収",
"验收",
"Prüfung"
],
"자동 업데이트 실패: {0}": [
"Automatic update failed: {0}",
"自動更新に失敗: {0}",
"自动更新失败：{0}",
"Automatisches Update fehlgeschlagen: {0}"
],
"따로 떼어 둔 작업 폴더에서 진행합니다(합격하면 원래 폴더에 합침)": [
"Working in a separate work folder (merged into the original folder if it passes)",
"別に分けた作業フォルダーで進めます(合格すると元のフォルダーに統合)",
"在单独的工作文件夹中进行（通过后合并回原文件夹）",
"Arbeit in einem separaten Arbeitsordner (wird bei Erfolg in den Originalordner übernommen)"
],
"무료 AI로 {0}번 막혀 유료 코딩 AI로 넘깁니다(짧은 지시서만 보냄)": [
"Free AI got stuck {0} times, handing over to the paid coding AI (sending a short brief only)",
"無料 AI で {0} 回止まったので有料コーディング AI に渡します(短い指示書のみ送信)",
"免费 AI 卡住了 {0} 次，转交给付费编码 AI（只发送简短说明）",
"Kostenlose KI ist {0}-mal gescheitert, Übergabe an die kostenpflichtige Coding-KI (nur kurze Anweisung)"
],
"검사를 통과해 원래 폴더에 합쳤습니다": [
"Checks passed and changes were merged into the original folder",
"検査に合格し元のフォルダーに統合しました",
"检查通过，已合并到原文件夹",
"Prüfungen bestanden, Änderungen in den Originalordner übernommen"
],
"원래 폴더와 겹치는 변경이 있어 합치지 못했습니다. 결과는 {0} 에 남겨 두었습니다": [
"Could not merge because of overlapping changes in the original folder. The result was left in {0}",
"元のフォルダーと重なる変更があり統合できませんでした。結果は {0} に残しました",
"与原文件夹有重叠修改，无法合并。结果已保留在 {0}",
"Zusammenführen wegen überlappender Änderungen im Originalordner nicht möglich. Ergebnis liegt in {0}"
],
"작업이 통과하지 못해 바뀐 내용을 버렸습니다. 원래 폴더는 그대로입니다": [
"The task did not pass, so the changes were discarded. The original folder is unchanged",
"作業が合格しなかったため変更を破棄しました。元のフォルダーはそのままです",
"任务未通过，已丢弃修改。原文件夹保持不变",
"Die Aufgabe hat nicht bestanden, Änderungen verworfen. Der Originalordner ist unverändert"
],
"검사 통과: {0}": [
"Check passed: {0}",
"検査合格: {0}",
"检查通过：{0}",
"Prüfung bestanden: {0}"
],
"검사 실패({0}): {1}": [
"Check failed ({0}): {1}",
"検査失敗({0}): {1}",
"检查失败（{0}）：{1}",
"Prüfung fehlgeschlagen ({0}): {1}"
],
"오늘 유료 승격 상한({0}번)에 닿아 관리자 승인을 요청했습니다": [
"Today's paid escalation limit ({0}) was reached, so admin approval was requested",
"本日の有料昇格上限({0} 回)に達したため管理者の承認を求めました",
"已达到今日付费升级上限（{0} 次），已请求管理员批准",
"Tageslimit für kostenpflichtige Eskalation ({0}) erreicht, Admin-Freigabe angefragt"
],
"유료 승격이 승인되지 않아 멈췄습니다": [
"Stopped because paid escalation was not approved",
"有料昇格が承認されなかったため停止しました",
"付费升级未获批准，已停止",
"Angehalten, da die kostenpflichtige Eskalation nicht genehmigt wurde"
],
"로컬 AI": [
"Local AI",
"ローカル AI",
"本地 AI",
"Lokale KI"
],
"무료 실무": [
"Free worker",
"無料実務",
"免费实务",
"Kostenlose Arbeit"
],
"코딩 AI": [
"Coding AI",
"コーディング AI",
"编码 AI",
"Coding-KI"
],
"새 버전 {0}을(를) 자동으로 설치합니다": [
"Installing new version {0} automatically",
"新しいバージョン {0} を自動でインストールします",
"正在自动安装新版本 {0}",
"Neue Version {0} wird automatisch installiert"
],
"이 계정은 설치 PC {0}대를 모두 쓰고 있습니다. \"이 PC로 옮기기\"를 누르면 가장 오래 안 쓴 PC를 해제하고 이 PC에서 씁니다. 대수를 늘리려면 관리자에게 문의하세요.": [
"This account is already using all {0} of its PCs. Press \"Move to this PC\" to release the PC unused the longest and use this one. Ask your admin to allow more PCs.",
"このアカウントはインストール PC {0} 台をすべて使っています。「この PC へ移す」を押すと、最も長く使っていない PC を解除してこの PC で使えます。台数を増やすには管理者に問い合わせてください。",
"此账号已用满 {0} 台安装电脑。点击“迁移到此电脑”将解除最久未用的电脑并在此电脑使用。如需增加台数，请联系管理员。",
"Dieses Konto nutzt bereits alle {0} PCs. Mit \"Auf diesen PC umziehen\" wird der am längsten ungenutzte PC freigegeben und dieser verwendet. Für mehr PCs wenden Sie sich an den Administrator."
],
"동작 중": [
"Running",
"稼働中",
"运行中",
"Läuft"
],
"최상위": [
"Top",
"最上位",
"最上层",
"Oberste Ebene"
],
"그 아래 유료·무료 AI에게 나눠 줌": [
"hands work down to paid/free AI",
"下の有料・無料AIに振り分け",
"分配给下层付费/免费 AI",
"verteilt an bezahlte/kostenlose KI darunter"
],
"이 세션 아낀 토큰 {0}": [
"Saved this session {0}",
"このセッションの節約 {0}",
"本会话节省 {0}",
"In dieser Sitzung gespart {0}"
],
"지휘판": [
"Command board",
"指揮盤",
"指挥板",
"Leitstand"
],
"위로 접기 (위로 밀어도 접혀요)": [
"Fold up (or swipe up)",
"上に折りたたむ（上にスワイプでも可）",
"向上折叠（也可上滑）",
"Nach oben einklappen (oder nach oben wischen)"
],
"첫 설정이 끝나면 접을 수 있어요": [
"You can fold it after first setup",
"初期設定が終わると折りたためます",
"完成首次设置后即可折叠",
"Nach der Ersteinrichtung einklappbar"
],
"상위 규칙 {0}개는 모든 AI에, 하위 규칙 {1}개는 유료 3사에만 붙어요": [
"{0} upper rules apply to every AI, {1} lower rules only to the 3 paid AIs",
"上位ルール {0} 件はすべてのAIに、下位ルール {1} 件は有料3社だけに適用されます",
"{0} 条上层规则适用于所有 AI，{1} 条下层规则仅适用于 3 家付费 AI",
"{0} obere Regeln gelten für alle KIs, {1} untere nur für die 3 bezahlten"
],
"규칙 상위 {0} · 하위 {1}": [
"Rules upper {0} · lower {1}",
"ルール 上位 {0} · 下位 {1}",
"规则 上层 {0} · 下层 {1}",
"Regeln oben {0} · unten {1}"
],
"로컬 AI 총괄 {0} · {1}": [
"Local AI in charge {0} · {1}",
"ローカルAI統括 {0} · {1}",
"本地 AI 总控 {0} · {1}",
"Lokale KI leitet {0} · {1}"
],
"아낀 토큰(추정) 이번 달 {0} · 이 세션 {1}": [
"Tokens saved (est.) this month {0} · this session {1}",
"節約トークン（推定）今月 {0} · このセッション {1}",
"节省 token（估算）本月 {0} · 本会话 {1}",
"Gesparte Tokens (geschätzt) Monat {0} · Sitzung {1}"
],
"토큰 절약 표시와 AI 배정": [
"Token savings and AI assignment",
"トークン節約表示とAI割り当て",
"token 节省显示与 AI 分配",
"Token-Ersparnis und KI-Zuweisung"
],
"토큰 절약 표시": [
"Show token savings",
"トークン節約を表示",
"显示 token 节省",
"Token-Ersparnis anzeigen"
],
"이 세션 AI 배정": [
"AI assignment for this session",
"このセッションのAI割り当て",
"本会话的 AI 分配",
"KI-Zuweisung dieser Sitzung"
],
"지휘판 열기": [
"Open command board",
"指揮盤を開く",
"打开指挥板",
"Leitstand öffnen"
],
"펼치기": [
"Expand",
"展開",
"展开",
"Ausklappen"
],
"최상위 · 총괄": [
"Top · in charge",
"最上位 · 統括",
"最上层 · 总控",
"Oberste Ebene · Leitung"
],
"유료 AI · 상위+하위 규칙": [
"Paid AI · upper + lower rules",
"有料AI · 上位＋下位ルール",
"付费 AI · 上层+下层规则",
"Bezahlte KI · obere + untere Regeln"
],
"무료 AI · 상위 규칙": [
"Free AI · upper rules",
"無料AI · 上位ルール",
"免费 AI · 上层规则",
"Kostenlose KI · obere Regeln"
],
"{0} · 규칙 {1}개": [
"{0} · {1} rules",
"{0} · ルール {1} 件",
"{0} · 规则 {1} 条",
"{0} · {1} Regeln"
],
"맡은 일: {0}": [
"Role: {0}",
"担当: {0}",
"负责: {0}",
"Aufgabe: {0}"
],
"상태: {0}": [
"Status: {0}",
"状態: {0}",
"状态: {0}",
"Status: {0}"
],
"적용 규칙: {0}개": [
"Rules applied: {0}",
"適用ルール: {0} 件",
"适用规则: {0} 条",
"Angewandte Regeln: {0}"
],
"방금 일을 맡았어요": [
"Just handled a task",
"直前の作業を担当しました",
"刚刚处理了任务",
"Hat gerade eine Aufgabe übernommen"
],
"로컬 AI 설치": [
"Install local AI",
"ローカルAIをインストール",
"安装本地 AI",
"Lokale KI installieren"
],
"사양·메모리 보기": [
"View specs and memory",
"スペック・メモリを見る",
"查看配置与内存",
"Ausstattung und Speicher ansehen"
],
"이 AI를 유료 메인으로": [
"Make this the main paid AI",
"このAIを有料メインに",
"设为付费主力 AI",
"Als bezahlte Haupt-KI festlegen"
],
"규칙 보기": [
"View rules",
"ルールを見る",
"查看规则",
"Regeln ansehen"
],
"지금 적용 중인 규칙": [
"Rules in effect now",
"現在適用中のルール",
"当前生效的规则",
"Aktuell geltende Regeln"
],
"상위 규칙 (모든 AI)": [
"Upper rules (all AIs)",
"上位ルール（すべてのAI）",
"上层规则（所有 AI）",
"Obere Regeln (alle KIs)"
],
"하위 규칙 (유료 3사에만)": [
"Lower rules (paid 3 only)",
"下位ルール（有料3社のみ）",
"下层规则（仅 3 家付费）",
"Untere Regeln (nur die 3 bezahlten)"
],
"규칙은 관리자 툴의 \"규칙\" 메뉴에서 추가하고, 중복은 자동으로 정리돼요.": [
"Add rules in the admin tool's \"Rules\" menu; duplicates are tidied automatically.",
"ルールは管理ツールの「ルール」メニューで追加し、重複は自動で整理されます。",
"在管理工具的“规则”菜单中添加规则，重复项会自动整理。",
"Regeln im Menü \"Regeln\" des Admin-Tools hinzufügen; Duplikate werden automatisch bereinigt."
],
"자동으로 나누기": [
"Split automatically",
"自動で振り分け",
"自动分配",
"Automatisch aufteilen"
],
"채팅·요약·리서치·문구·이미지·이름은 무료 AI, 간단한 코딩은 로컬 AI, 어려운 일은 유료 AI": [
"Chat, summaries, research, copy, images and names go to free AI; simple coding to local AI; hard work to paid AI",
"チャット・要約・リサーチ・文言・画像・名前は無料AI、簡単なコーディングはローカルAI、難しい作業は有料AI",
"聊天、摘要、调研、文案、图片、命名交给免费 AI，简单编码交给本地 AI，难活交给付费 AI",
"Chat, Zusammenfassung, Recherche, Texte, Bilder, Namen → kostenlose KI; einfache Programmierung → lokale KI; Schweres → bezahlte KI"
],
"자동이어도 기획·중요한 일은 아래에서 고른 AI가 해요": [
"Even on auto, planning and important work go to the AI chosen below",
"自動でも企画・重要な作業は下で選んだAIが行います",
"即使自动，策划和重要工作也由下方所选 AI 负责",
"Auch automatisch übernimmt Planung und Wichtiges die unten gewählte KI"
],
"종류마다 맡길 AI를 고르세요": [
"Choose an AI for each kind of work",
"種類ごとに任せるAIを選んでください",
"为每类工作选择 AI",
"Wählen Sie für jede Art eine KI"
],
"지우기·배포·결제처럼 위험한 일은 어떤 설정에서도 유료 코딩 AI가 해요.": [
"Risky work such as deleting, deploying or payments always goes to the paid coding AI.",
"削除・デプロイ・決済など危険な作業は、どの設定でも有料コーディングAIが行います。",
"删除、部署、支付等高风险工作在任何设置下都由付费编码 AI 处理。",
"Riskantes wie Löschen, Deployment oder Zahlungen übernimmt immer die bezahlte Programmier-KI."
],
"로그인되어 있어요": [
"Already signed in",
"ログイン済みです",
"已登录",
"Bereits angemeldet"
],
"아래 버튼으로 구글 계정에 한 번 로그인해 주세요": [
"Sign in once with your Google account using the button below",
"下のボタンでGoogleアカウントに一度ログインしてください",
"请用下方按钮登录一次 Google 账号",
"Melden Sie sich einmal mit dem Button unten bei Google an"
],
"관리자 서버가 구글 로그인을 켜면 여기서 한 번만 로그인해요": [
"When the admin server turns on Google sign-in, you sign in here once",
"管理サーバーがGoogleログインを有効にすると、ここで一度だけログインします",
"管理服务器开启 Google 登录后，在此登录一次即可",
"Sobald der Admin-Server Google-Anmeldung aktiviert, melden Sie sich hier einmal an"
],
"브라우저에서 로그인하는 중…": [
"Signing in in the browser…",
"ブラウザでログイン中…",
"正在浏览器中登录…",
"Anmeldung im Browser…"
],
"로그인했어요": [
"Signed in",
"ログインしました",
"已登录",
"Angemeldet"
],
"관리자 승인을 기다리는 중이에요. 설정은 계속 진행해요": [
"Waiting for admin approval. Setup continues",
"管理者の承認待ちです。設定は続けます",
"正在等待管理员批准，设置继续进行",
"Warte auf Admin-Freigabe. Die Einrichtung läuft weiter"
],
"로그인하지 못했어요: {0}": [
"Could not sign in: {0}",
"ログインできませんでした: {0}",
"登录失败: {0}",
"Anmeldung fehlgeschlagen: {0}"
],
"이 기기에서는 로컬 AI를 쓰지 않아요": [
"Local AI is not used on this device",
"この端末ではローカルAIを使いません",
"此设备不使用本地 AI",
"Auf diesem Gerät wird keine lokale KI genutzt"
],
"PC 사양을 재는 중…": [
"Measuring PC specs…",
"PCスペックを測定中…",
"正在检测电脑配置…",
"PC-Ausstattung wird ermittelt…"
],
"{0} · 로컬 AI 런타임(Ollama) 설치 중…": [
"{0} · installing local AI runtime (Ollama)…",
"{0} · ローカルAIランタイム（Ollama）をインストール中…",
"{0} · 正在安装本地 AI 运行时（Ollama）…",
"{0} · Lokale KI-Laufzeit (Ollama) wird installiert…"
],
"Ollama 설치 실패": [
"Ollama install failed",
"Ollamaのインストールに失敗",
"Ollama 安装失败",
"Ollama-Installation fehlgeschlagen"
],
"{0} · 추천 {1} 받는 중 {2}%": [
"{0} · downloading recommended {1} {2}%",
"{0} · 推奨 {1} をダウンロード中 {2}%",
"{0} · 正在下载推荐的 {1} {2}%",
"{0} · Empfohlenes {1} wird geladen {2}%"
],
"{0} 받기 실패": [
"Failed to download {0}",
"{0} のダウンロードに失敗",
"{0} 下载失败",
"Download von {0} fehlgeschlagen"
],
"{0} · 총괄 로컬 AI: {1}": [
"{0} · local AI in charge: {1}",
"{0} · 統括ローカルAI: {1}",
"{0} · 总控本地 AI: {1}",
"{0} · leitende lokale KI: {1}"
],
"로컬 AI 설치를 마치지 못했어요: {0}. 나중에 채팅에 \"로컬 AI 설치해줘\"라고 하면 이어서 해요": [
"Local AI setup did not finish: {0}. Later, type \"로컬 AI 설치해줘\" in chat to continue",
"ローカルAIの設定が完了しませんでした: {0}。後でチャットに「로컬 AI 설치해줘」と入力すると続きを行います",
"本地 AI 安装未完成: {0}。之后在聊天中输入“로컬 AI 설치해줘”即可继续",
"Lokale KI wurde nicht fertig eingerichtet: {0}. Später im Chat \"로컬 AI 설치해줘\" eingeben, um fortzufahren"
],
"둘째 로컬 AI {0} 받는 중 {1}%": [
"Downloading second local AI {0} {1}%",
"2つ目のローカルAI {0} をダウンロード中 {1}%",
"正在下载第二个本地 AI {0} {1}%",
"Zweite lokale KI {0} wird geladen {1}%"
],
"쓰던 프로젝트·세션을 찾는 중…": [
"Finding your projects and sessions…",
"使っていたプロジェクト・セッションを探しています…",
"正在查找以前的项目和会话…",
"Bisherige Projekte und Sitzungen werden gesucht…"
],
"둘째 로컬 AI: {0}": [
"Second local AI: {0}",
"2つ目のローカルAI: {0}",
"第二个本地 AI: {0}",
"Zweite lokale KI: {0}"
],
"이 PC에서 쓰던 기록이 없어요": [
"No history found on this PC",
"このPCに使用履歴がありません",
"此电脑上没有使用记录",
"Auf diesem PC wurde kein Verlauf gefunden"
],
"가져옴(프로젝트/세션): {0}": [
"Imported (projects/sessions): {0}",
"取り込み（プロジェクト/セッション）: {0}",
"已导入（项目/会话）: {0}",
"Importiert (Projekte/Sitzungen): {0}"
],
"가져오기를 마치지 못했어요: {0}": [
"Import did not finish: {0}",
"取り込みが完了しませんでした: {0}",
"导入未完成: {0}",
"Import nicht abgeschlossen: {0}"
],
"무료 AI를 찾는 중…": [
"Looking for free AI…",
"無料AIを探しています…",
"正在查找免费 AI…",
"Kostenlose KI wird gesucht…"
],
"FreeLLMapi 연결됨": [
"FreeLLMapi connected",
"FreeLLMapi 接続済み",
"FreeLLMapi 已连接",
"FreeLLMapi verbunden"
],
"FreeLLMapi가 아직 없어요. 아래 \"무료 AI 연결\"을 누르면 설치·키 안내까지 이어서 해요": [
"FreeLLMapi is not set up yet. Press \"Connect free AI\" below to install it and get key guidance",
"FreeLLMapiはまだありません。下の「無料AIを接続」を押すとインストールとキー案内まで続けます",
"尚未安装 FreeLLMapi。点击下方“连接免费 AI”即可安装并获取密钥指引",
"FreeLLMapi fehlt noch. Unten \"Kostenlose KI verbinden\" drücken, um sie zu installieren und Schlüsselhinweise zu erhalten"
],
"구글 로그인 한 번": [
"One Google sign-in",
"Googleログイン1回",
"一次 Google 登录",
"Einmal Google-Anmeldung"
],
"PC 사양 조사 → 로컬 AI 몸체 설치 (총괄)": [
"Check PC specs → install main local AI (in charge)",
"PCスペック確認 → ローカルAI本体をインストール（統括）",
"检测电脑配置 → 安装本地 AI 主体（总控）",
"PC prüfen → lokale Haupt-KI installieren (Leitung)"
],
"둘째 로컬 AI → 쓰던 프로젝트·세션 가져오기": [
"Second local AI → import your projects and sessions",
"2つ目のローカルAI → 使っていたプロジェクト・セッションを取り込み",
"第二个本地 AI → 导入以前的项目和会话",
"Zweite lokale KI → bisherige Projekte und Sitzungen importieren"
],
"무료 API 연결 (반자동)": [
"Connect free APIs (semi-automatic)",
"無料API接続（半自動）",
"连接免费 API（半自动）",
"Kostenlose APIs verbinden (halbautomatisch)"
],
"ROYALBOSS 첫 설정": [
"ROYALBOSS first setup",
"ROYALBOSS 初期設定",
"ROYALBOSS 首次设置",
"ROYALBOSS Ersteinrichtung"
],
"구글 로그인 한 번이면 끝이에요. 나머지는 자동으로 진행돼요.": [
"One Google sign-in is all you do. The rest runs automatically.",
"Googleログイン1回で終わりです。残りは自動で進みます。",
"只需登录一次 Google，其余自动完成。",
"Nur einmal bei Google anmelden – der Rest läuft automatisch."
],
"구글 계정으로 로그인": [
"Sign in with Google",
"Googleアカウントでログイン",
"使用 Google 账号登录",
"Mit Google anmelden"
],
"무료 AI 연결": [
"Connect free AI",
"無料AIを接続",
"连接免费 AI",
"Kostenlose KI verbinden"
],
"시작하기": [
"Get started",
"始める",
"开始使用",
"Loslegen"
],
"나중에 마저 하기 (설치는 뒤에서 계속돼요)": [
"Finish later (installs continue in the background)",
"後で続ける（インストールは裏で続きます）",
"稍后完成（安装在后台继续）",
"Später abschließen (Installation läuft im Hintergrund weiter)"
],
"쓰던 프로젝트·세션": [
"Your projects and sessions",
"使っていたプロジェクト・セッション",
"以前的项目和会话",
"Bisherige Projekte und Sitzungen"
],
"이 PC에서 찾은 Claude Code·Codex·Gemini 기록이 아직 없어요": [
"No Claude Code, Codex or Gemini history found on this PC yet",
"このPCでClaude Code・Codex・Geminiの履歴はまだ見つかっていません",
"此电脑上尚未找到 Claude Code、Codex、Gemini 的记录",
"Auf diesem PC noch kein Verlauf von Claude Code, Codex oder Gemini gefunden"
],
"세션 {0}개 더 있어요": [
"{0} more sessions",
"あと {0} 件のセッションがあります",
"还有 {0} 个会话",
"{0} weitere Sitzungen"
],
"웹 대화 내보내기 파일 넣기": [
"Add a web chat export file",
"Web会話のエクスポートファイルを追加",
"添加网页对话导出文件",
"Web-Chat-Exportdatei hinzufügen"
],
"claude.ai·ChatGPT의 conversations.json": [
"conversations.json from claude.ai or ChatGPT",
"claude.ai・ChatGPTの conversations.json",
"claude.ai、ChatGPT 的 conversations.json",
"conversations.json von claude.ai oder ChatGPT"
],
"이 파일에서 대화 목록을 찾지 못했어요. 내보내기 안의 conversations.json을 골라 주세요.": [
"No chat list found in this file. Pick conversations.json from the export.",
"このファイルに会話一覧が見つかりません。エクスポート内の conversations.json を選んでください。",
"此文件中找不到对话列表。请选择导出中的 conversations.json。",
"In dieser Datei wurde keine Chatliste gefunden. Wählen Sie conversations.json aus dem Export."
],
"웹 대화 {0}개를 왼쪽 메뉴에 넣었어요": [
"Added {0} web chats to the left menu",
"Web会話 {0} 件を左メニューに追加しました",
"已将 {0} 个网页对话加入左侧菜单",
"{0} Web-Chats zum linken Menü hinzugefügt"
],
"이 세션 아낀 토큰(추정) {0}": [
"Saved this session (est.) {0}",
"このセッションの節約（推定）{0}",
"本会话节省（估算）{0}",
"In dieser Sitzung gespart (geschätzt) {0}"
],
"AI 배정: 자동 · 기획 {0}": [
"AI assignment: auto · planning {0}",
"AI割り当て: 自動 · 企画 {0}",
"AI 分配: 自动 · 策划 {0}",
"KI-Zuweisung: automatisch · Planung {0}"
],
"AI 배정: 수동": [
"AI assignment: manual",
"AI割り当て: 手動",
"AI 分配: 手动",
"KI-Zuweisung: manuell"
],
"로컬 AI 설치 전": [
"Local AI not installed",
"ローカルAI未インストール",
"尚未安装本地 AI",
"Lokale KI nicht installiert"
],
"총괄 · 일 나누기 · 대화 요약": [
"In charge · splits work · summarizes chats",
"統括 · 作業の振り分け · 会話要約",
"总控 · 分配任务 · 对话摘要",
"Leitung · verteilt Arbeit · fasst Chats zusammen"
],
"둘째 로컬 AI · 요약·가져오기": [
"Second local AI · summaries and imports",
"2つ目のローカルAI · 要約・取り込み",
"第二个本地 AI · 摘要与导入",
"Zweite lokale KI · Zusammenfassungen und Importe"
],
"코드 수정 · 어려운 일": [
"Code changes · hard work",
"コード修正 · 難しい作業",
"修改代码 · 难活",
"Codeänderungen · schwere Aufgaben"
],
"검수 · 어려운 일": [
"Review · hard work",
"検収 · 難しい作業",
"审查 · 难活",
"Prüfung · schwere Aufgaben"
],
"리서치 · 문구 · 이미지 · 간단한 일": [
"Research · copy · images · simple work",
"リサーチ · 文言 · 画像 · 簡単な作業",
"调研 · 文案 · 图片 · 简单工作",
"Recherche · Texte · Bilder · einfache Aufgaben"
],
"키 연결 업체 {0}곳": [
"{0} providers with keys",
"キー接続の事業者 {0} 社",
"已接入密钥的服务商 {0} 家",
"{0} Anbieter mit Schlüssel"
],
"지금: {0} · 규칙 {1}개 · 연결 {2}/{3}": [
"Now: {0} · {1} rules · connected {2}/{3}",
"現在: {0} · ルール {1} 件 · 接続 {2}/{3}",
"当前: {0} · 规则 {1} 条 · 已连接 {2}/{3}",
"Jetzt: {0} · {1} Regeln · verbunden {2}/{3}"
],
"기획·중요한 일": [
"Planning and important work",
"企画・重要な作業",
"策划与重要工作",
"Planung und Wichtiges"
],
"쉬운 코딩": [
"Easy coding",
"簡単なコーディング",
"简单编码",
"Einfache Programmierung"
],
"어려운 코딩": [
"Hard coding",
"難しいコーディング",
"复杂编码",
"Schwierige Programmierung"
],
"리서치·문구": [
"Research and copy",
"リサーチ・文言",
"调研与文案",
"Recherche und Texte"
],
"무료 AI": [
"Free AI",
"無料AI",
"免费 AI",
"Kostenlose KI"
],
"유료 AI": [
"Paid AI",
"有料AI",
"付费 AI",
"Bezahlte KI"
],
"세션 가져오기 실패: {0}": [
"Session import failed: {0}",
"セッションの取り込みに失敗: {0}",
"会话导入失败: {0}",
"Sitzungsimport fehlgeschlagen: {0}"
],
"ROYALBOSS 대화": [
"ROYALBOSS chat",
"ROYALBOSS の会話",
"ROYALBOSS 对话",
"ROYALBOSS-Chat"
],
"추정치예요. 같은 일을 모두 유료 AI로 했을 때와 비교한 값이에요.": [
"Estimate: compared with doing the same work entirely on paid AI.",
"推定値です。同じ作業をすべて有料AIで行った場合との比較です。",
"估算值：与全部用付费AI完成同样工作相比。",
"Schätzung: verglichen damit, dieselbe Arbeit komplett mit bezahlter KI zu erledigen."
],
"끌어서 다른 칸에 놓으면 이 세션에서 그 AI가 맡아요": [
"Drag it to another column and that AI takes it in this session",
"別の列にドラッグすると、このセッションではそのAIが担当します",
"拖到另一栏，本会话中就由那个AI负责",
"In eine andere Spalte ziehen – dann übernimmt diese KI in dieser Sitzung"
],
"이 세션 일 나누기 — 끌어서 바꿔 보세요": [
"Split this session's work — drag to try it",
"このセッションの作業分担 — ドラッグで試してみましょう",
"本会话的分工 — 拖动试试看",
"Arbeit dieser Sitzung aufteilen – zum Ausprobieren ziehen"
],
"추정치예요. 보통 개발 세션의 일 비중으로 셌고, 같은 일을 모두 유료 AI로 했을 때와 비교해요. 위험한 일은 언제나 유료 AI가 해요.": [
"Estimate based on a typical development session's mix of work, compared with doing it all on paid AI. Risky tasks always go to paid AI.",
"一般的な開発セッションの作業比率による推定で、すべて有料AIで行った場合と比較します。危険な作業は常に有料AIが行います。",
"按一般开发会话的工作比例估算，与全部用付费AI相比。危险操作始终由付费AI执行。",
"Schätzung anhand der üblichen Arbeitsverteilung einer Entwicklungssitzung, verglichen mit ausschließlich bezahlter KI. Riskante Aufgaben übernimmt immer bezahlte KI."
],
"유료 AI 몫": [
"Paid AI share",
"有料AIの割合",
"付费AI占比",
"Anteil bezahlte KI"
],
"유료 {0}% · 아끼는 비율 {1}% (추정)": [
"Paid {0}% · saving {1}% (est.)",
"有料 {0}% · 節約 {1}%(推定)",
"付费 {0}% · 节省 {1}%(估算)",
"Bezahlt {0}% · Ersparnis {1}% (geschätzt)"
],
"아껴 쓰기": [
"Save",
"節約",
"节省",
"Sparen"
],
"품질 우선": [
"Quality first",
"品質優先",
"质量优先",
"Qualität zuerst"
],
"균형(기본)": [
"Balanced (default)",
"バランス(既定)",
"均衡(默认)",
"Ausgewogen (Standard)"
],
"이 PC에 이미 {0}이(가) 있어 새로 설치하지 않았어요. 그 프로그램 연결은 다음 버전에서 해요": [
"{0} is already on this PC, so nothing new was installed. Connecting to it comes in the next version.",
"このPCにはすでに{0}があるため、新たにインストールしませんでした。接続は次のバージョンで対応します。",
"此电脑已有{0}，因此未新安装。连接该程序将在下个版本支持。",
"{0} ist auf diesem PC bereits vorhanden, daher wurde nichts neu installiert. Die Anbindung folgt in der nächsten Version."
],
"{0}이(가) 이미 실행 중이라 로컬 AI를 하나 더 켜지 않았어요. 그 프로그램을 끄면 ROYALBOSS가 켭니다": [
"{0} is already running, so no second local AI was started. Close it and ROYALBOSS will start its own.",
"{0}がすでに実行中のため、ローカルAIをもう1つ起動しませんでした。そのプログラムを閉じるとROYALBOSSが起動します。",
"{0}已在运行，因此没有再启动一个本地AI。关闭该程序后ROYALBOSS会启动。",
"{0} läuft bereits, daher wurde keine weitere lokale KI gestartet. Schließen Sie das Programm, dann startet ROYALBOSS."
],
"이 PC에는 로컬 AI 모델을 {0}개까지만 둬요(지금 {1}: {2}). 여러 개를 함께 돌리면 메모리·그래픽카드에 무리가 가서 막았어요. 쓰지 않는 모델을 지우면 받을 수 있어요": [
"This PC keeps at most {0} local AI models (now {1}: {2}). Running many strains memory and the graphics card, so this was blocked. Delete an unused model to download another.",
"このPCに置けるローカルAIモデルは{0}個までです(現在{1}: {2})。複数を動かすとメモリ・グラフィックカードに負担がかかるため止めました。使わないモデルを削除すると取得できます。",
"此电脑最多保留{0}个本地AI模型(当前{1}: {2})。同时运行多个会加重内存和显卡负担，因此已阻止。删除不用的模型后即可下载。",
"Auf diesem PC sind höchstens {0} lokale KI-Modelle erlaubt (jetzt {1}: {2}). Mehrere gleichzeitig belasten Speicher und Grafikkarte, daher blockiert. Löschen Sie ein ungenutztes Modell, um ein anderes zu laden."
],
"내 구성": [
"My setup",
"マイ構成",
"我的配置",
"Meine Einstellung"
],
"지금 구성을 \"내 구성\"으로 저장": [
"Save the current setup as \"My setup\"",
"現在の構成を「マイ構成」として保存",
"将当前配置保存为\"我的配置\"",
"Aktuelle Einstellung als „Meine Einstellung“ speichern"
],
"방금 {0}%p": [
"just now {0}%p",
"今 {0}%p",
"刚才 {0}%p",
"eben {0} %-Pkt."
],
"이 PC에서 쓰던 프로젝트 ({0})": [
"Projects used on this PC ({0})",
"このPCで使っていたプロジェクト({0})",
"此电脑上用过的项目({0})",
"Auf diesem PC genutzte Projekte ({0})"
],
"Claude Code·Codex·Gemini 기록에서 찾았어요. \"연결\"을 누르면 위 목록에 들어가 여기서 일을 시킬 수 있어요.": [
"Found in Claude Code, Codex and Gemini history. Press \"Connect\" to add it above and give it work here.",
"Claude Code・Codex・Geminiの履歴から見つけました。「接続」を押すと上の一覧に入り、ここから作業を指示できます。",
"从Claude Code、Codex、Gemini记录中找到。点\"连接\"即可加入上方列表并在此派活。",
"Aus dem Verlauf von Claude Code, Codex und Gemini gefunden. „Verbinden“ fügt es oben hinzu, dann können Sie hier Aufgaben geben."
],
"세션 {0}개": [
"{0} sessions",
"セッション{0}件",
"{0}个会话",
"{0} Sitzungen"
],
"FreeLLMapi를 찾았어요. 키만 넣으면 돼요. 아래 \"무료 AI 연결\"을 누르면 키 넣기까지 안내해요": [
"FreeLLMapi was found; only the key is missing. Press \"Connect free AI\" below and it guides you through adding the key.",
"FreeLLMapiを見つけました。キーを入れるだけです。下の「無料AI接続」を押すとキーの入力まで案内します。",
"已找到FreeLLMapi，只差密钥。点下方\"连接免费AI\"会引导填入密钥。",
"FreeLLMapi gefunden, nur der Schlüssel fehlt. Unten „Kostenlose KI verbinden“ drücken – die Schlüsseleingabe wird erklärt."
],
"PC ROYALBOSS 리모트": [
"PC ROYALBOSS remote",
"PC ROYALBOSS リモート",
"PC ROYALBOSS 遥控",
"PC-ROYALBOSS-Fernbedienung"
],
"PC ROYALBOSS → 설정 → 휴대폰 연결 허용을 켜고, 나오는 연결 코드를 여기에 붙여 넣으세요. 연결하면 PC 화면이 그대로 보이고 똑같이 조작할 수 있습니다.": [
"On the PC, open ROYALBOSS → Settings → turn on Allow phone connection, then paste the pairing code here. Once connected you see the PC screen as is and can operate it the same way.",
"PCのROYALBOSS → 設定 → スマホ接続を許可をオンにし、表示される接続コードをここに貼り付けてください。接続するとPC画面がそのまま表示され、同じように操作できます。",
"在 PC 的 ROYALBOSS → 设置 → 打开允许手机连接，把显示的连接码粘贴到这里。连接后会原样显示 PC 画面，并可同样操作。",
"Am PC in ROYALBOSS → Einstellungen → Handy-Verbindung erlauben einschalten und den angezeigten Verbindungscode hier einfügen. Danach siehst du den PC-Bildschirm unverändert und bedienst ihn genauso."
],
"PC {0} 조작 중": [
"Controlling PC {0}",
"PC {0} を操作中",
"正在操作 PC {0}",
"PC {0} wird bedient"
],
"PC에 연결하는 중…": [
"Connecting to the PC…",
"PCに接続中…",
"正在连接 PC…",
"Verbinde mit dem PC…"
],
"PC와 연결이 끊겼습니다. 다시 연결합니다…": [
"Lost connection to the PC. Reconnecting…",
"PCとの接続が切れました。再接続します…",
"与 PC 的连接已断开，正在重新连接…",
"Verbindung zum PC getrennt. Verbinde neu…"
],
"글자 입력": [
"Type text",
"文字入力",
"输入文字",
"Text eingeben"
],
"화면 맞춤": [
"Fit screen",
"画面に合わせる",
"适应屏幕",
"Bildschirm einpassen"
],
"뒤로": [
"Back",
"戻る",
"返回",
"Zurück"
],
"다시 연결": [
"Reconnect",
"再接続",
"重新连接",
"Neu verbinden"
],
"다른 PC에 연결": [
"Connect to another PC",
"別のPCに接続",
"连接其他 PC",
"Mit anderem PC verbinden"
],
"PC 화면을 받는 중…": [
"Receiving the PC screen…",
"PC画面を受信中…",
"正在接收 PC 画面…",
"PC-Bildschirm wird empfangen…"
],
"PC ROYALBOSS가 켜져 있고 같은 와이파이인지 확인하세요": [
"Check that ROYALBOSS is running on the PC and you are on the same Wi-Fi",
"PCでROYALBOSSが起動していて同じWi-Fiか確認してください",
"请确认 PC 上的 ROYALBOSS 已打开且在同一 Wi-Fi",
"Prüfe, ob ROYALBOSS am PC läuft und du im selben WLAN bist"
],
"PC 화면의 글자칸에 그대로 입력됩니다": [
"Typed straight into the text field on the PC screen",
"PC画面の入力欄にそのまま入力されます",
"将直接输入到 PC 画面的文本框",
"Wird direkt in das Textfeld auf dem PC-Bildschirm getippt"
],
"지우기": [
"Delete",
"削除",
"删除",
"Löschen"
],
"휴대폰에서 조작 중": [
"Phone is controlling",
"スマホから操作中",
"手机正在操作",
"Handy steuert"
],
"휴대폰 ROYALBOSS 앱 첫 화면에 이 코드를 붙여 넣으면 이 PC 화면을 휴대폰에서 그대로 보고 똑같이 조작할 수 있습니다.": [
"Paste this code on the first screen of the ROYALBOSS phone app to see and operate this PC screen from your phone exactly as here.",
"スマホのROYALBOSSアプリの最初の画面にこのコードを貼り付けると、このPC画面をスマホでそのまま見て同じように操作できます。",
"在手机 ROYALBOSS 应用首屏粘贴此代码，即可在手机上原样查看并同样操作此 PC 画面。",
"Füge diesen Code auf dem ersten Bildschirm der ROYALBOSS-Handy-App ein, um diesen PC-Bildschirm vom Handy aus genauso zu sehen und zu bedienen."
],
"프로젝트 틀 파일을 만들까요?": [
"Create the project template files?",
"プロジェクトのテンプレートファイルを作りますか?",
"要创建项目模板文件吗?",
"Projektvorlagen-Dateien anlegen?"
],
"{0} 폴더에 아래 파일이 없어요. 만들면 AI가 할 일·결정·버그를 이 파일에 적어 가며 일해요.\n\n{1}": [
"These files are missing in {0}. If created, the AI keeps tasks, decisions and bugs in them as it works.\n\n{1}",
"{0} フォルダに次のファイルがありません。作成すると、AIが作業・決定・バグをこれらに記録しながら作業します。\n\n{1}",
"{0} 文件夹中没有以下文件。创建后AI会在其中记录任务、决定和缺陷。\n\n{1}",
"In {0} fehlen diese Dateien. Wenn angelegt, notiert die KI darin Aufgaben, Entscheidungen und Fehler.\n\n{1}"
],
"만들지 않고 연결": [
"Connect without creating",
"作成せずに接続",
"不创建直接连接",
"Ohne Anlegen verbinden"
],
"만들고 연결": [
"Create and connect",
"作成して接続",
"创建并连接",
"Anlegen und verbinden"
],
"휴대폰 ROYALBOSS 앱 첫 화면에 이 코드를 붙여 넣으면 이 PC의 기능을 휴대폰에서 같은 메뉴로 쓸 수 있습니다. 실행은 이 PC가 합니다.": [
"Paste this code on the first screen of the ROYALBOSS phone app to use this PC's features from your phone with the same menus. This PC does the work.",
"スマホのROYALBOSSアプリの最初の画面にこのコードを貼り付けると、このPCの機能をスマホから同じメニューで使えます。実行はこのPCが行います。",
"在手机 ROYALBOSS 应用首屏粘贴此代码，即可在手机上用相同菜单使用此 PC 的功能。实际执行由此 PC 完成。",
"Füge diesen Code auf dem ersten Bildschirm der ROYALBOSS-Handy-App ein, um die Funktionen dieses PCs mit denselben Menüs vom Handy aus zu nutzen. Die Arbeit erledigt dieser PC."
],
"PC ROYALBOSS → 설정 → 휴대폰 연결 허용을 켜고, 나오는 연결 코드를 여기에 붙여 넣으세요. 연결하면 PC의 기능을 휴대폰에서 그대로 쓸 수 있고, 실행은 PC가 합니다.": [
"On the PC, open ROYALBOSS → Settings → turn on Allow phone connection, then paste the pairing code here. Once connected you can use the PC's features from your phone; the PC does the work.",
"PCのROYALBOSS → 設定 → スマホ接続を許可をオンにし、表示される接続コードをここに貼り付けてください。接続するとPCの機能をスマホからそのまま使え、実行はPCが行います。",
"在 PC 的 ROYALBOSS → 设置 → 打开允许手机连接，把显示的连接码粘贴到这里。连接后可在手机上直接使用 PC 的功能，实际执行由 PC 完成。",
"Am PC in ROYALBOSS → Einstellungen → Handy-Verbindung erlauben einschalten und den angezeigten Verbindungscode hier einfügen. Danach nutzt du die Funktionen des PCs vom Handy aus; die Arbeit erledigt der PC."
],
"PC에 말하기 (명령·질문 모두 PC가 처리)": [
"Talk to the PC (commands and questions are handled by the PC)",
"PCに話す（命令も質問もPCが処理）",
"对 PC 说（命令和问题都由 PC 处理）",
"Mit dem PC sprechen (Befehle und Fragen erledigt der PC)"
],
"PC에 등록된 프로젝트가 없습니다": [
"No projects registered on the PC",
"PCに登録されたプロジェクトはありません",
"PC 上没有已登记的项目",
"Auf dem PC sind keine Projekte eingetragen"
],
"다시 읽기": [
"Reload",
"再読み込み",
"重新读取",
"Neu laden"
],
"메인 AI": [
"Main AI",
"メインAI",
"主 AI",
"Haupt-KI"
],
"PC에서 {0} 연결하기": [
"Connect {0} on the PC",
"PCで{0}を接続",
"在 PC 上连接 {0}",
"{0} am PC verbinden"
],
"이 세션의 AI 배정: 자동": [
"AI assignment for this session: automatic",
"このセッションのAI割り当て: 自動",
"此会话的 AI 分配：自动",
"KI-Zuweisung für diese Sitzung: automatisch"
],
"규칙 위 {0}개 · 아래 {1}개": [
"Rules: {0} upper · {1} lower",
"ルール 上位 {0}件 · 下位 {1}件",
"规则 上层 {0} 条 · 下层 {1} 条",
"Regeln: {0} oben · {1} unten"
],
"PC가 앞의 일을 처리하는 중입니다": [
"The PC is still working on the previous request",
"PCが前の作業を処理中です",
"PC 正在处理上一个请求",
"Der PC arbeitet noch an der vorigen Anfrage"
],
"연결 코드를 가진 휴대폰은 이 PC의 채팅·프로젝트·세션 제목을 보고 조작할 수 있어요. 믿을 수 있는 와이파이에서만 켜고, 코드를 다른 사람에게 주지 마세요.": [
"A phone with the pairing code can see and operate this PC's chat, projects and session titles. Turn this on only on a Wi-Fi you trust and don't share the code.",
"接続コードを持つスマホは、このPCのチャット・プロジェクト・セッション名を見て操作できます。信頼できるWi-Fiでのみオンにし、コードを他人に渡さないでください。",
"持有连接码的手机可以查看并操作此 PC 的聊天、项目和会话标题。请只在可信的 Wi-Fi 上开启，不要把代码交给他人。",
"Ein Handy mit dem Verbindungscode kann Chat, Projekte und Sitzungstitel dieses PCs sehen und bedienen. Nur in einem vertrauenswürdigen WLAN einschalten und den Code nicht weitergeben."
],
"PC에 닿지 않습니다. PC가 켜져 있고 절전 상태가 아닌지, 같은 와이파이인지, 윈도우 방화벽에서 ROYALBOSS가 허용됐는지 확인하세요.": [
"Can't reach the PC. Check that it is on and not asleep, on the same Wi-Fi, and that Windows Firewall allows ROYALBOSS.",
"PCに接続できません。PCが起動中でスリープしていないか、同じWi-Fiか、WindowsファイアウォールでROYALBOSSが許可されているか確認してください。",
"无法连接 PC。请确认 PC 已开机且未休眠、在同一 Wi-Fi，并且 Windows 防火墙已允许 ROYALBOSS。",
"PC nicht erreichbar. Prüfe, ob er an ist und nicht schläft, im selben WLAN ist und die Windows-Firewall ROYALBOSS erlaubt."
],
"PC는 v{0}, 휴대폰은 v{1}입니다. 설정에서 업데이트해 버전을 맞추세요.": [
"PC is v{0}, phone is v{1}. Update in Settings so the versions match.",
"PCはv{0}、スマホはv{1}です。設定から更新してバージョンを合わせてください。",
"PC 为 v{0}，手机为 v{1}。请在设置中更新以统一版本。",
"PC hat v{0}, Handy hat v{1}. Aktualisiere in den Einstellungen, damit die Versionen gleich sind."
],
"최상위 지휘 OpenClaw · {0}": [
"Top command: OpenClaw · {0}",
"最上位の指揮 OpenClaw · {0}",
"最高指挥 OpenClaw · {0}",
"Oberste Leitung: OpenClaw · {0}"
],
"창구 켜기": [
"Turn on endpoint",
"窓口をオン",
"开启接口",
"Endpunkt einschalten"
],
"로컬 AI 총괄로 되돌리기": [
"Return command to local AI",
"ローカルAIの統括に戻す",
"交还给本地 AI 统筹",
"Leitung an lokale KI zurückgeben"
],
"최상위 지휘로 쓰기": [
"Use as top command",
"最上位の指揮に使う",
"设为最高指挥",
"Als oberste Leitung nutzen"
],
"최상위 지휘: {0}": [
"Top command: {0}",
"最上位の指揮: {0}",
"最高指挥：{0}",
"Oberste Leitung: {0}"
],
"최상위 지휘를 로컬 AI로 되돌렸습니다. OpenClaw는 켜진 채로 두고 일만 맡기지 않아요.": [
"Top command is back with the local AI. OpenClaw stays running but gets no work.",
"最上位の指揮をローカルAIに戻しました。OpenClawは起動したままで、仕事は任せません。",
"最高指挥已交还本地 AI。OpenClaw 保持运行，但不再分配任务。",
"Die oberste Leitung liegt wieder bei der lokalen KI. OpenClaw läuft weiter, bekommt aber keine Aufgaben."
],
"OpenClaw를 최상위 지휘로 바꿨습니다. 애매한 일 나누기와 로컬 칸 일은 OpenClaw가 먼저 맡아요.": [
"OpenClaw is now the top command. It decides unclear task splits first and takes local-slot work.",
"OpenClawを最上位の指揮にしました。曖昧な仕事の振り分けとローカル枠の仕事はOpenClawが先に担当します。",
"已将 OpenClaw 设为最高指挥。模糊任务的分配和本地栏的工作由 OpenClaw 先处理。",
"OpenClaw ist jetzt die oberste Leitung. Unklare Aufgabenverteilung und Arbeit im lokalen Feld übernimmt zuerst OpenClaw."
],
"두뇌 모델: {0}": [
"Brain model: {0}",
"頭脳モデル: {0}",
"大脑模型：{0}",
"Gehirn-Modell: {0}"
],
"두뇌가 PC 밖(클라우드) 모델이라 개인정보·프로젝트 코드는 OpenClaw에 넘기지 않아요. OpenClaw 두뇌를 ollama/… 로컬 모델로 바꾸면 풀려요.": [
"Its brain is a cloud model outside this PC, so personal data and project code are not passed to OpenClaw. Switch OpenClaw's brain to a local ollama/… model to lift this.",
"頭脳がPC外（クラウド）のモデルなので、個人情報とプロジェクトコードはOpenClawに渡しません。OpenClawの頭脳をollama/…のローカルモデルにすると解除されます。",
"其大脑是 PC 之外（云端）的模型，因此不会把个人信息和项目代码交给 OpenClaw。把 OpenClaw 的大脑换成 ollama/… 本地模型即可解除。",
"Das Gehirn ist ein Cloud-Modell außerhalb dieses PCs, daher gehen persönliche Daten und Projektcode nicht an OpenClaw. Mit einem lokalen ollama/…-Modell als Gehirn wird das aufgehoben."
],
"위험한 일(지우기·배포·결제)은 그대로 유료 코딩 AI가, 개인정보 차단·호출 상한은 OpenClaw보다 위에서 계속 지켜요.": [
"Risky work (deleting, deploying, payments) still goes to the paid coding AI, and the personal-data block and call limits stay above OpenClaw.",
"危険な作業（削除・デプロイ・決済）は引き続き有料コーディングAIが担当し、個人情報ブロックと呼び出し上限はOpenClawより上で守り続けます。",
"危险操作（删除、部署、支付）仍由付费编程 AI 处理，个人信息拦截和调用上限继续位于 OpenClaw 之上。",
"Riskante Arbeit (Löschen, Deployen, Zahlungen) bleibt bei der bezahlten Coding-KI; Datenschutzsperre und Aufruflimits stehen weiter über OpenClaw."
],
"OpenClaw가 이 PC에서 실행 중이 아니에요. OpenClaw(무료, MIT)를 설치·실행한 뒤 다시 눌러 주세요.\n윈도우: OpenClaw Windows Hub 설치 또는 PowerShell에서 `iwr -useb https://openclaw.ai/install.ps1 | iex`\n두뇌 모델은 이미 있는 로컬 모델(ollama/…)로 고르면 토큰 0이고 개인정보도 PC 밖으로 안 나가요.": [
"OpenClaw isn't running on this PC. Install and start OpenClaw (free, MIT), then press again.\nWindows: install OpenClaw Windows Hub, or in PowerShell run `iwr -useb https://openclaw.ai/install.ps1 | iex`\nPick a local model you already have (ollama/…) as its brain: zero tokens, and personal data stays on the PC.",
"このPCでOpenClawが動いていません。OpenClaw（無料・MIT）をインストールして起動してから、もう一度押してください。\nWindows: OpenClaw Windows Hubをインストール、またはPowerShellで `iwr -useb https://openclaw.ai/install.ps1 | iex`\n頭脳モデルに既存のローカルモデル（ollama/…）を選べばトークン0で、個人情報もPCの外に出ません。",
"此 PC 上没有运行 OpenClaw。请安装并启动 OpenClaw（免费，MIT）后再点一次。\nWindows：安装 OpenClaw Windows Hub，或在 PowerShell 运行 `iwr -useb https://openclaw.ai/install.ps1 | iex`\n大脑模型选已有的本地模型（ollama/…）即可零 token，个人信息也不会离开 PC。",
"OpenClaw läuft auf diesem PC nicht. Installiere und starte OpenClaw (kostenlos, MIT) und drücke dann erneut.\nWindows: OpenClaw Windows Hub installieren oder in PowerShell `iwr -useb https://openclaw.ai/install.ps1 | iex` ausführen\nWähle als Gehirn ein vorhandenes lokales Modell (ollama/…): null Tokens, und persönliche Daten bleiben auf dem PC."
],
"OpenClaw는 실행 중이지만 ROYALBOSS가 일을 맡길 창구(OpenAI 호환)가 꺼져 있어요. 채팅에 \"OpenClaw 창구 켜줘\"라고 하면 OpenClaw 명령으로 켜요.\n직접 하려면: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`": [
"OpenClaw is running, but the endpoint ROYALBOSS uses to hand it work (OpenAI-compatible) is off. Say \"OpenClaw 창구 켜줘\" in chat and it will be turned on with an OpenClaw command.\nTo do it yourself: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`",
"OpenClawは起動中ですが、ROYALBOSSが仕事を渡す窓口（OpenAI互換）がオフです。チャットで「OpenClaw 창구 켜줘」と言えばOpenClawのコマンドでオンにします。\n自分で行う場合: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`",
"OpenClaw 正在运行，但 ROYALBOSS 用来派活的接口（OpenAI 兼容）是关闭的。在聊天里说“OpenClaw 창구 켜줘”即可用 OpenClaw 命令开启。\n手动开启：`openclaw config set gateway.http.endpoints.chatCompletions.enabled true`",
"OpenClaw läuft, aber der Endpunkt, über den ROYALBOSS Aufgaben übergibt (OpenAI-kompatibel), ist aus. Sag im Chat „OpenClaw 창구 켜줘“, dann wird er per OpenClaw-Befehl eingeschaltet.\nSelbst machen: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`"
],
"OpenClaw 게이트웨이 키를 읽지 못했어요. OpenClaw 설정(~/.openclaw/openclaw.json)의 gateway.auth.token을 확인하거나 OPENCLAW_GATEWAY_TOKEN 환경 변수를 넣어 주세요.": [
"Couldn't read the OpenClaw gateway key. Check gateway.auth.token in the OpenClaw config (~/.openclaw/openclaw.json) or set the OPENCLAW_GATEWAY_TOKEN environment variable.",
"OpenClawゲートウェイのキーを読み取れませんでした。OpenClaw設定（~/.openclaw/openclaw.json）のgateway.auth.tokenを確認するか、環境変数OPENCLAW_GATEWAY_TOKENを設定してください。",
"无法读取 OpenClaw 网关密钥。请检查 OpenClaw 配置（~/.openclaw/openclaw.json）中的 gateway.auth.token，或设置环境变量 OPENCLAW_GATEWAY_TOKEN。",
"Der OpenClaw-Gateway-Schlüssel konnte nicht gelesen werden. Prüfe gateway.auth.token in der OpenClaw-Konfiguration (~/.openclaw/openclaw.json) oder setze die Umgebungsvariable OPENCLAW_GATEWAY_TOKEN."
],
"OpenClaw 연결됨": [
"OpenClaw connected",
"OpenClaw 接続済み",
"OpenClaw 已连接",
"OpenClaw verbunden"
],
"PC에서만 할 수 있어요.": [
"This can only be done on the PC.",
"PCでのみ行えます。",
"只能在 PC 上操作。",
"Das geht nur am PC."
],
"OpenClaw 명령이 실패했어요: {0}": [
"The OpenClaw command failed: {0}",
"OpenClawのコマンドが失敗しました: {0}",
"OpenClaw 命令失败：{0}",
"Der OpenClaw-Befehl ist fehlgeschlagen: {0}"
],
"OpenClaw 명령을 찾지 못했어요({0}). OpenClaw가 설치됐는지 확인해 주세요.": [
"Couldn't find the OpenClaw command ({0}). Check that OpenClaw is installed.",
"OpenClawのコマンドが見つかりません（{0}）。OpenClawがインストールされているか確認してください。",
"找不到 OpenClaw 命令（{0}）。请确认已安装 OpenClaw。",
"OpenClaw-Befehl nicht gefunden ({0}). Prüfe, ob OpenClaw installiert ist."
],
"OpenClaw 창구를 켰어요. 이제 \"OpenClaw 지휘\"라고 하면 최상위 지휘로 바뀌어요.": [
"The OpenClaw endpoint is on. Now say \"OpenClaw 지휘\" to make it the top command.",
"OpenClawの窓口をオンにしました。「OpenClaw 지휘」と言えば最上位の指揮に切り替わります。",
"已开启 OpenClaw 接口。现在说“OpenClaw 지휘”即可设为最高指挥。",
"Der OpenClaw-Endpunkt ist an. Sag jetzt „OpenClaw 지휘“, um es zur obersten Leitung zu machen."
],
"최상위 지휘 · 일 나누기 (두뇌: {0})": [
"Top command · splits work (brain: {0})",
"最上位の指揮 · 仕事の振り分け（頭脳: {0}）",
"最高指挥 · 分配任务（大脑：{0}）",
"Oberste Leitung · verteilt Arbeit (Gehirn: {0})"
],
"누르면 최상위 지휘로 쓸 수 있어요": [
"Tap to use as top command",
"押すと最上位の指揮にできます",
"点击可设为最高指挥",
"Antippen, um es als oberste Leitung zu nutzen"
],
"OpenClaw 아래 · 대화 요약 · 쉬운 일": [
"Under OpenClaw · chat summaries · easy work",
"OpenClawの下 · 会話要約 · 簡単な作業",
"OpenClaw 之下 · 对话摘要 · 简单任务",
"Unter OpenClaw · Chat-Zusammenfassungen · einfache Arbeit"
],
"OpenClaw 게이트웨이가 이 PC 밖으로도 열려 있어(bind: {0}) 최상위 지휘로 쓰지 않았어요. `openclaw config set gateway.bind loopback` 후 다시 해 주세요.": [
"The OpenClaw gateway is open beyond this PC (bind: {0}), so it was not made the top command. Run `openclaw config set gateway.bind loopback` and try again.",
"OpenClawゲートウェイがこのPCの外にも開いているため（bind: {0}）、最上位の指揮にしませんでした。`openclaw config set gateway.bind loopback` の後にもう一度お試しください。",
"OpenClaw 网关对本机以外也开放（bind：{0}），因此未设为最高指挥。请执行 `openclaw config set gateway.bind loopback` 后重试。",
"Das OpenClaw-Gateway ist auch außerhalb dieses PCs offen (bind: {0}), daher wurde es nicht zur obersten Leitung. Führe `openclaw config set gateway.bind loopback` aus und versuche es erneut."
],
"OpenClaw 버전({0})을 확인하지 못했거나 {1}보다 낮아요. 다른 세션 대화가 보이는 보안 문제(CVE-2026-27004)가 있어 업데이트 후 다시 해 주세요.": [
"Couldn't confirm the OpenClaw version ({0}), or it is older than {1}. That version has a security issue where other sessions' chats are visible (CVE-2026-27004); update and try again.",
"OpenClawのバージョン（{0}）を確認できないか、{1}より古いです。他のセッションの会話が見えるセキュリティ問題（CVE-2026-27004）があるため、更新してからもう一度お試しください。",
"无法确认 OpenClaw 版本（{0}），或低于 {1}。该版本存在可看到其他会话对话的安全问题（CVE-2026-27004），请更新后重试。",
"Die OpenClaw-Version ({0}) ließ sich nicht prüfen oder ist älter als {1}. Dort gibt es eine Sicherheitslücke, durch die Chats anderer Sitzungen sichtbar sind (CVE-2026-27004); bitte aktualisieren und erneut versuchen."
],
"OpenClaw가 멈추거나 꺼지면 바로 로컬 AI 총괄이 이어받아요.": [
"If OpenClaw stops or is turned off, the local AI takes over command right away.",
"OpenClawが止まったりオフになったりすると、すぐにローカルAIの統括が引き継ぎます。",
"若 OpenClaw 停止或关闭，本地 AI 统筹会立即接手。",
"Wenn OpenClaw stoppt oder aus ist, übernimmt sofort wieder die lokale KI die Leitung."
],
"권장: OpenClaw 세션 보기 범위가 넓어요({0}). `openclaw config set tools.sessions.visibility self`로 좁혀 주세요.": [
"Recommended: OpenClaw's session visibility is wide ({0}). Narrow it with `openclaw config set tools.sessions.visibility self`.",
"推奨: OpenClawのセッション表示範囲が広いです（{0}）。`openclaw config set tools.sessions.visibility self` で狭めてください。",
"建议：OpenClaw 会话可见范围过宽（{0}）。请用 `openclaw config set tools.sessions.visibility self` 收窄。",
"Empfohlen: Die Sitzungssichtbarkeit von OpenClaw ist weit ({0}). Mit `openclaw config set tools.sessions.visibility self` einschränken."
],
"{0}: 건너뜀 (개인정보 — 두뇌가 PC 밖 모델)": [
"{0}: skipped (personal data — its brain is a model outside this PC)",
"{0}: スキップ（個人情報 — 頭脳がPC外のモデル）",
"{0}：已跳过（个人信息 — 大脑是 PC 外的模型）",
"{0}: übersprungen (persönliche Daten – Gehirn ist ein Modell außerhalb dieses PCs)"
]
}
JSON*/
const Map<String, List<String>> kStrings = {
  '이번 달 아낀 토큰(추정) {0} · 로컬·무료가 처리한 비율 {1}%': ['Tokens saved this month (est.) {0} · handled by local/free {1}%', '今月節約したトークン（推定）{0} · ローカル・無料が処理した割合 {1}%', '本月节省的 token（估算）{0} · 本地/免费处理比例 {1}%', 'Diesen Monat gesparte Tokens (geschätzt) {0} · lokal/kostenlos erledigt {1}%'],
  '이번 달 아낀 토큰 (추정)': ['Tokens saved this month (estimate)', '今月節約したトークン（推定）', '本月节省的 token（估算）', 'Diesen Monat gesparte Tokens (Schätzung)'],
  '로컬·무료가 처리한 비율 {0}%': ['Handled by local/free: {0}%', 'ローカル・無料が処理した割合 {0}%', '本地/免费处理比例 {0}%', 'Lokal/kostenlos erledigt: {0}%'],
  '로컬 AI가 처리': ['Handled by local AI', 'ローカルAIが処理', '本地 AI 处理', 'Von lokaler KI erledigt'],
  '무료 AI가 처리': ['Handled by free AI', '無料AIが処理', '免费 AI 处理', 'Von kostenloser KI erledigt'],
  '요약 덕분에 덜 보낸 이전 대화': ['Earlier chat not resent thanks to summaries', '要約のおかげで送らずに済んだ過去の会話', '因摘要而少发送的历史对话', 'Dank Zusammenfassung nicht erneut gesendeter Verlauf'],
  '유료 AI가 처리': ['Handled by paid AI', '有料AIが処理', '付费 AI 处理', 'Von kostenpflichtiger KI erledigt'],
  '추정치: 로컬·무료가 처리한 토큰을 유료 AI가 했을 때로 세고, 요약으로 덜 보낸 대화 길이를 더합니다.': ['Estimate: tokens handled by local/free AI are counted as if a paid AI had done them, plus the chat length not resent thanks to summaries.', '推定値: ローカル・無料が処理したトークンを有料AIが行った場合として数え、要約で送らずに済んだ会話の長さを足します。', '估算：把本地/免费处理的 token 按付费 AI 处理计算，再加上因摘要少发送的对话长度。', 'Schätzung: Von lokaler/kostenloser KI erledigte Tokens werden so gezählt, als hätte eine kostenpflichtige KI sie bearbeitet, plus die dank Zusammenfassung nicht erneut gesendete Chatlänge.'],
  '분류': ['Classify', '分類', '分类', 'Einordnen'],
  '배정': ['Assign', '割り当て', '分配', 'Zuweisen'],
  '처리': ['Do', '処理', '处理', 'Ausführen'],
  '검사': ['Check', '検査', '检查', 'Prüfen'],
  '작업 흐름판': ['Task flow board', '作業フローボード', '任务流程板', 'Aufgaben-Ablauftafel'],
  '난이도 {0}{1}': ['Difficulty {0}{1}', '難易度 {0}{1}', '难度 {0}{1}', 'Schwierigkeit {0}{1}'],
  '프레임 기본': ['Frame default', 'フレーム既定', '框架默认', 'Rahmen-Standard'],
  '유료': ['Paid', '有料', '付费', 'Kostenpflichtig'],
  '프로젝트 틀을 만들었습니다: {0}': ['Created project templates: {0}', 'プロジェクトのひな形を作成しました: {0}', '已创建项目模板：{0}', 'Projektvorlagen erstellt: {0}'],
  '요약 모델을 {0}(으)로 바꿨습니다. 기존 요약본과 채팅은 그대로 남고, 다음 요약부터 새 모델이 씁니다.': ['Summary model changed to {0}. Existing summaries and chats stay as they are; the new model is used from the next summary.', '要約モデルを{0}に変更しました。既存の要約とチャットはそのまま残り、次の要約から新しいモデルを使います。', '已将摘要模型改为{0}。现有摘要和聊天保持不变，从下一次摘要开始使用新模型。', 'Zusammenfassungsmodell auf {0} geändert. Bestehende Zusammenfassungen und Chats bleiben erhalten; das neue Modell gilt ab der nächsten Zusammenfassung.'],
  '자동(설치된 추천 모델)': ['Auto (installed recommended model)', '自動（インストール済みの推奨モデル）', '自动（已安装的推荐模型）', 'Automatisch (installiertes empfohlenes Modell)'],
  '요약 모델: {0} · 저장된 요약본 {1}개(마지막: {2})': ['Summary model: {0} · {1} saved summaries (last: {2})', '要約モデル: {0} · 保存済み要約 {1}件（最後: {2}）', '摘要模型：{0} · 已保存摘要 {1} 份（最近：{2}）', 'Zusammenfassungsmodell: {0} · {1} gespeicherte Zusammenfassungen (zuletzt: {2})'],
  '로컬 AI 메모리 한도를 시스템 {0}% · 그래픽 {1}%로 바꾸고 다시 배분했습니다.': ['Local AI memory limit set to system {0}% · graphics {1}% and reallocated.', 'ローカルAIのメモリ上限をシステム{0}%・グラフィック{1}%に変更し、再配分しました。', '已将本地 AI 内存上限改为系统 {0}% · 显存 {1}% 并重新分配。', 'Speichergrenze der lokalen KI auf System {0}% · Grafik {1}% gesetzt und neu verteilt.'],
  '로컬 AI 우선순위: {0}': ['Local AI priority: {0}', 'ローカルAIの優先順位: {0}', '本地 AI 优先顺序：{0}', 'Priorität der lokalen KI: {0}'],
  'Ollama를 설치하는 중…': ['Installing Ollama…', 'Ollamaをインストール中…', '正在安装 Ollama…', 'Ollama wird installiert…'],
  'Ollama 설치에 실패했습니다. 윈도우 앱 설치 관리자(winget)가 있는지 확인해 주세요.': ['Ollama installation failed. Please check that the Windows app installer (winget) is available.', 'Ollamaのインストールに失敗しました。Windowsのアプリインストーラー（winget）があるか確認してください。', 'Ollama 安装失败。请确认 Windows 应用安装程序（winget）可用。', 'Installation von Ollama fehlgeschlagen. Bitte prüfen Sie, ob der Windows-App-Installer (winget) vorhanden ist.'],
  '로컬 AI 준비 완료: {0}. ROYALBOSS를 켜고 끌 때 함께 켜지고 꺼집니다.': ['Local AI ready: {0}. It starts and stops together with ROYALBOSS.', 'ローカルAIの準備完了: {0}。ROYALBOSSの起動・終了と一緒にオン・オフします。', '本地 AI 已就绪：{0}。它会随 ROYALBOSS 一起启动和关闭。', 'Lokale KI bereit: {0}. Sie startet und stoppt zusammen mit ROYALBOSS.'],
  '{0}이(가) 없어 받는 중… (내 PC에서 공식 저장소로 받습니다)': ['{0} is missing, downloading… (from the official registry to this PC)', '{0}がないためダウンロード中…（このPCに公式リポジトリから取得します）', '缺少 {0}，正在下载…（从官方仓库下载到本机）', '{0} fehlt, wird heruntergeladen… (aus der offiziellen Quelle auf diesen PC)'],
  '받는 중 {0}%': ['Downloading {0}%', 'ダウンロード中 {0}%', '正在下载 {0}%', 'Herunterladen {0}%'],
  '{0} 받기에 실패했습니다. 인터넷 연결과 남은 디스크를 확인해 주세요.': ['Failed to download {0}. Please check the internet connection and free disk space.', '{0}のダウンロードに失敗しました。インターネット接続と空きディスクを確認してください。', '下载 {0} 失败。请检查网络连接和剩余磁盘空间。', 'Herunterladen von {0} fehlgeschlagen. Bitte Internetverbindung und freien Speicherplatz prüfen.'],
  '대화를 요약했습니다. 다음부터 AI에게는 요약과 최근 대화만 보냅니다.': ['Chat summarized. From now on only the summary and recent messages are sent to the AI.', '会話を要約しました。今後AIには要約と最近の会話だけを送ります。', '已摘要对话。之后只会把摘要和最近的对话发送给 AI。', 'Chat zusammengefasst. Ab jetzt werden nur die Zusammenfassung und die letzten Nachrichten an die KI gesendet.'],
  '요약할 로컬 AI 모델이 없습니다. "로컬 AI 설치해줘"라고 말해 주세요.': ['There is no local AI model for summaries. Say "install local AI".', '要約に使うローカルAIモデルがありません。「ローカルAIをインストールして」と言ってください。', '没有可用于摘要的本地 AI 模型。请说"安装本地 AI"。', 'Es gibt kein lokales KI-Modell für Zusammenfassungen. Sagen Sie "lokale KI installieren".'],
  '요약에 실패해 기존 요약본을 그대로 둡니다.': ['Summarizing failed; the existing summary is kept.', '要約に失敗したため、既存の要約をそのまま残します。', '摘要失败，保留现有摘要。', 'Zusammenfassung fehlgeschlagen; die bestehende Zusammenfassung bleibt.'],
  '아직 요약할 만큼 대화가 쌓이지 않았습니다.': ['Not enough conversation to summarize yet.', 'まだ要約するほど会話がたまっていません。', '对话还不够多，暂不需要摘要。', 'Noch nicht genug Gesprächsverlauf zum Zusammenfassen.'],
  '고사양': ['High-end', '高スペック', '高配置', 'Hohe Leistung'],
  '중사양': ['Mid-range', '中スペック', '中配置', 'Mittlere Leistung'],
  '저사양': ['Low-end', '低スペック', '低配置', 'Niedrige Leistung'],
  '내 PC: 시스템 메모리 {0}GB · 그래픽 메모리 {1}GB {2} → {3}': ['This PC: system memory {0}GB · graphics memory {1}GB {2} → {3}', 'このPC: システムメモリ {0}GB · グラフィックメモリ {1}GB {2} → {3}', '本机：系统内存 {0}GB · 显存 {1}GB {2} → {3}', 'Dieser PC: Arbeitsspeicher {0}GB · Grafikspeicher {1}GB {2} → {3}'],
  '추천 모델(상업 사용 가능): {0}': ['Recommended models (commercial use allowed): {0}', '推奨モデル（商用利用可）: {0}', '推荐模型（可商用）：{0}', 'Empfohlene Modelle (kommerziell nutzbar): {0}'],
  '설치된 로컬 모델: {0}': ['Installed local models: {0}', 'インストール済みローカルモデル: {0}', '已安装的本地模型：{0}', 'Installierte lokale Modelle: {0}'],
  '로컬 AI 서버(Ollama)가 꺼져 있습니다. "로컬 AI 설치해줘"라고 하면 설치·실행까지 자동으로 합니다.': ['The local AI server (Ollama) is off. Say "install local AI" and it will be installed and started automatically.', 'ローカルAIサーバー（Ollama）がオフです。「ローカルAIをインストールして」と言えば、インストールから起動まで自動で行います。', '本地 AI 服务器（Ollama）未运行。说"安装本地 AI"即可自动安装并启动。', 'Der lokale KI-Server (Ollama) ist aus. Sagen Sie "lokale KI installieren", dann wird er automatisch installiert und gestartet.'],
  '메모리 배분(최대 시스템 {0}% · 그래픽 {1}%):': ['Memory allocation (max system {0}% · graphics {1}%):', 'メモリ配分（最大 システム{0}% · グラフィック{1}%）:', '内存分配（最多 系统 {0}% · 显存 {1}%）：', 'Speicheraufteilung (max. System {0}% · Grafik {1}%):'],
  '메모리에 들어가지 않아 막음': ['Blocked: does not fit in memory', 'メモリに収まらないためブロック', '内存放不下，已阻止', 'Blockiert: passt nicht in den Speicher'],
  '{0}순위 {1}: 그래픽 {2}GB + 시스템 {3}GB · 문맥 {4}': ['Priority {0} {1}: graphics {2}GB + system {3}GB · context {4}', '優先{0} {1}: グラフィック {2}GB + システム {3}GB · コンテキスト {4}', '第 {0} 位 {1}：显存 {2}GB + 系统 {3}GB · 上下文 {4}', 'Priorität {0} {1}: Grafik {2}GB + System {3}GB · Kontext {4}'],
  '쓸 때만 올림': ['loaded only when used', '使うときだけ読み込み', '仅在使用时加载', 'nur bei Bedarf geladen'],
  '이 기능은 PC(허브)에서만 됩니다.': ['This feature works only on the PC (hub).', 'この機能はPC（ハブ）でのみ使えます。', '此功能仅在电脑（中枢）上可用。', 'Diese Funktion gibt es nur auf dem PC (Hub).'],
  '로컬 AI 시작 실패: {0}': ['Local AI failed to start: {0}', 'ローカルAIの起動に失敗: {0}', '本地 AI 启动失败：{0}', 'Start der lokalen KI fehlgeschlagen: {0}'],
  '대화 보관함 저장 실패: {0}': ['Failed to save the chat archive: {0}', '会話アーカイブの保存に失敗: {0}', '保存对话存档失败：{0}', 'Speichern des Chat-Archivs fehlgeschlagen: {0}'],
  '로컬 AI 서버가 멈춰 다시 켰습니다.': ['The local AI server stopped, so it was restarted.', 'ローカルAIサーバーが停止したため再起動しました。', '本地 AI 服务器停止了，已重新启动。', 'Der lokale KI-Server war gestoppt und wurde neu gestartet.'],
  '메모리가 계속 부족해 로컬 AI를 내렸습니다. 필요하면 다시 올립니다.': ['Memory stayed low, so the local AI was unloaded. It will be loaded again when needed.', 'メモリ不足が続いたためローカルAIを解放しました。必要になれば再び読み込みます。', '内存持续不足，已卸载本地 AI。需要时会重新加载。', 'Der Speicher blieb knapp, daher wurde die lokale KI entladen. Bei Bedarf wird sie wieder geladen.'],
  '메모리가 부족해 뒤 순서 로컬 AI({0})를 내렸습니다.': ['Memory was low, so the lower-priority local AI ({0}) was unloaded.', 'メモリ不足のため、優先順位の低いローカルAI（{0}）を解放しました。', '内存不足，已卸载优先级较低的本地 AI（{0}）。', 'Speicher knapp, daher wurde die nachrangige lokale KI ({0}) entladen.'],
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
  '이름 (예: 내 PC LM Studio)': ['Name (e.g. My PC LM Studio)', '名前（例: 自分のPCのLM Studio）', '名称（例如：我的电脑 LM Studio）', 'Name (z. B. Mein PC LM Studio)'],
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
  '명령으로 알아듣지 못했습니다. 일반 대화는 채팅으로 보내 주세요.': ['That was not understood as a command. Send ordinary conversation as chat.', 'コマンドとして認識できませんでした。通常の会話はチャットで送ってください。', '没有识别为指令。普通对话请直接发送聊天。', 'Das wurde nicht als Befehl verstanden. Normale Unterhaltung bitte als Chat senden.'],
  '명령으로 처리하다 문제가 있어 일반 대화로 진행합니다.': ['There was a problem handling this as a command, so it continues as normal chat.', 'コマンド処理で問題があったため、通常の会話として進めます。', '按指令处理时出现问题，改为普通对话继续。', 'Bei der Befehlsverarbeitung gab es ein Problem; es geht als normaler Chat weiter.'],
  '키 모양으로 업체를 알 수 없습니다. "업체이름 키 연동해줘"라고 먼저 말한 뒤 붙여넣어 주세요.': ['The provider cannot be told from the key format. Say "업체이름 키 연동해줘" (provider name + key) first, then paste.', 'キーの形式からプロバイダーを判別できません。先に「업체이름 키 연동해줘」（プロバイダー名＋キー連携）と言ってから貼り付けてください。', '无法从密钥格式判断服务商。请先说“업체이름 키 연동해줘”（服务商名称＋密钥连接），再粘贴。', 'Der Anbieter lässt sich am Schlüsselformat nicht erkennen. Erst „업체이름 키 연동해줘“ (Anbietername + Schlüssel) sagen, dann einfügen.'],
  '작업 {0}개를 멈췄습니다.': ['Stopped {0} job(s).', '作業 {0}件を停止しました。', '已停止 {0} 个任务。', '{0} Aufgabe(n) gestoppt.'],
  '이미 업데이트 검색이 진행 중입니다. 남은 시간 약 {0}분.': ['An update search is already running. About {0} min left.', '更新の検索はすでに進行中です。残り約{0}分。', '更新搜索已在进行中，大约还需 {0} 分钟。', 'Eine Update-Suche läuft bereits. Noch ca. {0} Min.'],
  '업데이트 검색을 시작합니다. 최대 10분간 더 나은 무료 업체·조건을 찾고, 찾으면 바로 설치할게요. (끝나면 결과를 알려드립니다)': ['Starting the update search. For up to 10 minutes it looks for better free providers and terms and installs them right away. (You get the result when it finishes.)', '更新の検索を開始します。最大10分間、より良い無料プロバイダー・条件を探し、見つかればすぐに導入します。（終わったら結果をお知らせします）', '开始搜索更新。最多 10 分钟内查找更好的免费服务商和条件，找到后立即安装。（完成后会告知结果）', 'Die Update-Suche startet. Bis zu 10 Minuten lang wird nach besseren kostenlosen Anbietern und Konditionen gesucht und sofort eingerichtet. (Das Ergebnis folgt am Ende.)'],
  '지금이 최신 버전입니다.': ['You are on the latest version.', '現在が最新バージョンです。', '当前已是最新版本。', 'Dies ist die neueste Version.'],
  '새 버전 {0}이 있습니다. 관리자 승인 후 설치합니다.': ['Version {0} is available. It installs after admin approval.', '新しいバージョン {0} があります。管理者の承認後にインストールします。', '有新版本 {0}，将在管理员批准后安装。', 'Version {0} ist verfügbar. Die Installation erfolgt nach Freigabe durch den Administrator.'],
  '프로젝트 연결은 PC(허브)에서 합니다. 설정 → 허브 연결에서 PC와 연결하면 휴대폰에서도 말로 할 수 있습니다.': ['Projects are connected on the PC (hub). Pair with the PC under Settings → Hub connection and you can do it by chat from the phone too.', 'プロジェクトの接続はPC（ハブ）で行います。設定 → ハブ接続でPCと接続すれば、スマホからも言葉で操作できます。', '项目连接在电脑（主机）上进行。在 设置 → 连接主机 与电脑配对后，手机上也能用对话操作。', 'Projekte werden am PC (Hub) verbunden. Nach der Kopplung unter Einstellungen → Hub-Verbindung geht das auch per Chat vom Handy.'],
  '"{0}" 업체를 찾지 못했습니다. 키 화면의 업체 이름으로 말해 주세요.': ['Provider "{0}" was not found. Use the provider name shown on the Keys screen.', '「{0}」というプロバイダーが見つかりません。キー画面のプロバイダー名で言ってください。', '未找到服务商“{0}”。请使用密钥页面上的服务商名称。', 'Anbieter „{0}“ nicht gefunden. Bitte den Namen aus dem Schlüssel-Bereich verwenden.'],
  '날짜를 읽지 못했습니다. 2027-01-31 형식으로 말해 주세요.': ['Could not read the date. Use the format 2027-01-31.', '日付を読み取れませんでした。2027-01-31 の形式で言ってください。', '无法识别日期。请使用 2027-01-31 这样的格式。', 'Das Datum war nicht lesbar. Bitte im Format 2027-01-31 angeben.'],
  '{0} 키 만료일을 지웠습니다.': ['Removed the key expiry date for {0}.', '{0} のキー有効期限を削除しました。', '已删除 {0} 的密钥到期日。', 'Ablaufdatum des Schlüssels für {0} entfernt.'],
  '{0} 키 만료일을 {1} 로 등록했습니다. 7일 전부터 경고합니다.': ['Key expiry for {0} set to {1}. Warnings start 7 days before.', '{0} のキー有効期限を {1} に登録しました。7日前から警告します。', '已将 {0} 的密钥到期日设为 {1}，提前 7 天开始提醒。', 'Ablaufdatum des Schlüssels für {0} auf {1} gesetzt. Warnungen beginnen 7 Tage vorher.'],
  'Qwen 최신버전을 연결하는 중…': ['Connecting the latest Qwen…', 'Qwen 最新版を接続中…', '正在连接最新版 Qwen…', 'Neueste Qwen-Version wird verbunden…'],
  '오프라인·로컬 AI 연결은 PC(윈도우)에서만 됩니다. 휴대폰은 PC(허브)와 연결하면 PC의 로컬 모델을 그대로 쓸 수 있어요.': ['Offline/local AI can only be connected on the PC (Windows). A phone paired with the PC (hub) can use the PC\'s local models as they are.', 'オフライン・ローカルAIの接続はPC（Windows）でのみ可能です。スマホはPC（ハブ）と接続すればPCのローカルモデルをそのまま使えます。', '离线/本地 AI 只能在电脑（Windows）上连接。手机与电脑（主机）配对后即可直接使用电脑上的本地模型。', 'Offline-/lokale KI lässt sich nur am PC (Windows) verbinden. Ein mit dem PC (Hub) gekoppeltes Handy nutzt dessen lokale Modelle direkt mit.'],
  '이 PC에서 돌고 있는 로컬 AI를 찾는 중… (LM Studio·llama.cpp·Jan·GPT4All·vLLM 등)': ['Looking for local AI running on this PC… (LM Studio, llama.cpp, Jan, GPT4All, vLLM, etc.)', 'このPCで動いているローカルAIを検索中…（LM Studio・llama.cpp・Jan・GPT4All・vLLM など）', '正在查找本机运行的本地 AI…（LM Studio·llama.cpp·Jan·GPT4All·vLLM 等）', 'Suche nach lokaler KI auf diesem PC… (LM Studio, llama.cpp, Jan, GPT4All, vLLM usw.)'],
  '실행 중인 로컬 AI를 찾지 못했습니다. LM Studio(1234)·llama.cpp(8080) 같은 서버를 먼저 켠 뒤 다시 말해 주세요.': ['No running local AI was found. Start a server such as LM Studio (1234) or llama.cpp (8080) first, then ask again.', '実行中のローカルAIが見つかりませんでした。LM Studio(1234)・llama.cpp(8080) などのサーバーを起動してから、もう一度言ってください。', '没有找到正在运行的本地 AI。请先启动 LM Studio(1234)、llama.cpp(8080) 等服务，然后再说一次。', 'Keine laufende lokale KI gefunden. Bitte zuerst einen Server wie LM Studio (1234) oder llama.cpp (8080) starten und es erneut versuchen.'],
  '로컬 AI {0}곳을 연결했습니다. 키 없이 바로 쓸 수 있어요.\n{1}': ['Connected {0} local AI server(s). Ready to use without a key.\n{1}', 'ローカルAI {0}件を接続しました。キーなしですぐに使えます。\n{1}', '已连接 {0} 个本地 AI，无需密钥即可使用。\n{1}', '{0} lokale KI-Server verbunden. Ohne Schlüssel sofort nutzbar.\n{1}'],
  '{0}는 PC(허브)에 설치합니다. 휴대폰을 허브와 연결하면 여기서 말해도 PC에서 설치됩니다.': ['{0} is installed on the PC (hub). Once the phone is paired with the hub, asking here installs it on the PC.', '{0} はPC（ハブ）にインストールします。スマホをハブと接続すれば、ここで言ってもPCにインストールされます。', '{0} 安装在电脑（主机）上。手机与主机配对后，在这里说也会在电脑上安装。', '{0} wird auf dem PC (Hub) installiert. Ist das Handy mit dem Hub gekoppelt, genügt die Anweisung hier.'],
  '{0}는 키 없이 이미 연결되어 있습니다.': ['{0} is already connected without a key.', '{0} はキーなしですでに接続されています。', '{0} 已无需密钥连接。', '{0} ist bereits ohne Schlüssel verbunden.'],
  '{0} 키 발급 페이지를 엽니다. 키를 복사해서 여기에 붙여넣기만 하면 자동으로 저장·확인합니다.': ['Opening the key page for {0}. Copy the key and paste it here; it is saved and verified automatically.', '{0} のキー発行ページを開きます。キーをコピーしてここに貼り付けるだけで、自動で保存・確認します。', '正在打开 {0} 的密钥申请页面。复制密钥并粘贴到这里，即可自动保存并验证。', 'Die Schlüsselseite von {0} wird geöffnet. Schlüssel kopieren und hier einfügen – er wird automatisch gespeichert und geprüft.'],
  '{0}에 명령을 보냅니다.': ['Sending the command to {0}.', '{0} にコマンドを送ります。', '正在向 {0} 发送指令。', 'Befehl wird an {0} gesendet.'],
  '계정·로그인 연결은 이렇게 합니다. 본인 확인(로그인 승인)만 직접 해주시면 나머지는 자동이에요.': ['Here is how account and sign-in connections work. You only confirm your identity (approve the sign-in); the rest is automatic.', 'アカウント・ログインの連携は次のとおりです。本人確認（ログインの承認）だけご自身で行えば、あとは自動です。', '账号和登录的连接方式如下。您只需完成本人确认（批准登录），其余自动完成。', 'So funktionieren Konto- und Anmeldeverbindungen. Sie bestätigen nur Ihre Identität (Anmeldung freigeben), der Rest läuft automatisch.'],
  '· 클로드·제미나이·코덱스: "클로드 연동해줘"라고 하면 로그인 창을 열어 드려요. 창에서 로그인만 하면 끝.': ['· Claude, Gemini, Codex: say "클로드 연동해줘" and a sign-in window opens. Sign in there and you are done.', '· Claude・Gemini・Codex: 「클로드 연동해줘」と言うとログイン画面を開きます。そこでログインするだけで完了。', '· Claude·Gemini·Codex：说“클로드 연동해줘”就会打开登录窗口，在窗口中登录即可。', '· Claude, Gemini, Codex: „클로드 연동해줘“ sagen, dann öffnet sich ein Anmeldefenster. Dort anmelden, fertig.'],
  '· 구글·네이버·카카오 로그인이 필요한 서비스: 연결할 때 로그인 창을 열어 드리니, 본인 확인만 하면 됩니다.': ['· Services that need a Google, Naver or Kakao sign-in: a sign-in window opens when connecting; just confirm your identity.', '· Google・Naver・Kakao ログインが必要なサービス: 接続時にログイン画面を開くので、本人確認だけ行ってください。', '· 需要 Google·Naver·Kakao 登录的服务：连接时会打开登录窗口，只需完成本人确认。', '· Dienste mit Google-, Naver- oder Kakao-Anmeldung: Beim Verbinden öffnet sich ein Anmeldefenster; nur die Identität bestätigen.'],
  '· API 키만 있으면 되는 곳: "업체이름 API 연동해줘" → 키 발급 페이지를 열고, 받은 키를 여기에 붙여넣으면 자동 저장·확인돼요.': ['· Providers that only need an API key: "업체이름 API 연동해줘" → the key page opens; paste the key here and it is saved and verified automatically.', '· APIキーだけで使えるところ: 「업체이름 API 연동해줘」→ キー発行ページを開き、受け取ったキーをここに貼り付けると自動で保存・確認されます。', '· 只需 API 密钥的服务商：“업체이름 API 연동해줘” → 打开密钥申请页面，把拿到的密钥粘贴到这里即可自动保存并验证。', '· Anbieter, die nur einen API-Schlüssel brauchen: „업체이름 API 연동해줘“ → die Schlüsselseite öffnet sich; Schlüssel hier einfügen, er wird automatisch gespeichert und geprüft.'],
  '어떤 걸 연결할지 말씀만 주세요. 중간에 막히면 어디서 막혔는지 알려드리고 바로 다음 단계를 안내할게요.': ['Just say what to connect. If something gets stuck, you are told where and guided to the next step right away.', '何を接続するか言うだけで大丈夫です。途中で止まったら、どこで止まったかをお伝えし、すぐ次の手順を案内します。', '只需告诉我要连接什么。如果中途卡住，会告诉您卡在哪里并立即引导下一步。', 'Sagen Sie einfach, was verbunden werden soll. Wenn es hakt, erfahren Sie wo und bekommen sofort den nächsten Schritt.'],
  '무엇을 연결할까요? 말만 하면 설치부터 연결까지 제가 알아서 할게요.': ['What should be connected? Just say it and everything from installation to connection is handled.', '何を接続しますか？言うだけで、インストールから接続まで自動で行います。', '要连接什么？只要说一声，从安装到连接都会自动完成。', 'Was soll verbunden werden? Einfach sagen – von der Installation bis zur Verbindung wird alles erledigt.'],
  '· AI 연동: "클로드 연동해줘" · "제미나이 연동해줘" · "코덱스 연동해줘"': ['· Connect an AI: "클로드 연동해줘" (Claude) · "제미나이 연동해줘" (Gemini) · "코덱스 연동해줘" (Codex)', '· AI連携: 「클로드 연동해줘」（Claude）·「제미나이 연동해줘」（Gemini）·「코덱스 연동해줘」（Codex）', '· 连接 AI：“클로드 연동해줘”（Claude）·“제미나이 연동해줘”（Gemini）·“코덱스 연동해줘”（Codex）', '· KI verbinden: „클로드 연동해줘“ (Claude) · „제미나이 연동해줘“ (Gemini) · „코덱스 연동해줘“ (Codex)'],
  '· API 키 업체: "{0} API 연동해줘" → 키 발급 페이지를 열어드려요 (예: {1} …)': ['· API key providers: "{0} API 연동해줘" → opens the key page (e.g. {1} …)', '· APIキーのプロバイダー: 「{0} API 연동해줘」→ キー発行ページを開きます（例: {1} …）', '· API 密钥服务商：“{0} API 연동해줘” → 打开密钥申请页面（例如：{1} …）', '· API-Schlüssel-Anbieter: „{0} API 연동해줘“ → öffnet die Schlüsselseite (z. B. {1} …)'],
  '· API 키 업체: "업체이름 API 연동해줘" → 키 발급 페이지를 열어드려요': ['· API key providers: "업체이름 API 연동해줘" → opens the key page', '· APIキーのプロバイダー: 「업체이름 API 연동해줘」→ キー発行ページを開きます', '· API 密钥服务商：“업체이름 API 연동해줘” → 打开密钥申请页面', '· API-Schlüssel-Anbieter: „업체이름 API 연동해줘“ → öffnet die Schlüsselseite'],
  '· 오프라인·로컬 AI: "오프라인 AI 연결해줘" → LM Studio·llama.cpp 자동 감지·연결': ['· Offline/local AI: "오프라인 AI 연결해줘" → detects and connects LM Studio, llama.cpp automatically', '· オフライン・ローカルAI: 「오프라인 AI 연결해줘」→ LM Studio・llama.cpp を自動検出・接続', '· 离线/本地 AI：“오프라인 AI 연결해줘” → 自动检测并连接 LM Studio·llama.cpp', '· Offline-/lokale KI: „오프라인 AI 연결해줘“ → erkennt und verbindet LM Studio, llama.cpp automatisch'],
  '· 프로젝트: "프로젝트 연결해줘" 또는 "D:\\PROJECT\\이름 연결해줘"': ['· Projects: "프로젝트 연결해줘" or "D:\\PROJECT\\name 연결해줘"', '· プロジェクト: 「프로젝트 연결해줘」または「D:\\PROJECT\\名前 연결해줘」', '· 项目：“프로젝트 연결해줘”或“D:\\PROJECT\\名称 연결해줘”', '· Projekte: „프로젝트 연결해줘“ oder „D:\\PROJECT\\Name 연결해줘“'],
  '· 오프라인 AI·프로젝트 연결은 PC(허브)에서 돼요. 설정 → 허브 연결로 PC와 이으면 여기서 말해도 PC에서 연결됩니다.': ['· Offline AI and projects are connected on the PC (hub). Pair with the PC under Settings → Hub connection and asking here connects them on the PC.', '· オフラインAI・プロジェクトの接続はPC（ハブ）で行います。設定 → ハブ接続でPCとつなげば、ここで言ってもPCで接続されます。', '· 离线 AI 和项目在电脑（主机）上连接。通过 设置 → 连接主机 与电脑配对后，在这里说也会在电脑上连接。', '· Offline-KI und Projekte werden am PC (Hub) verbunden. Nach der Kopplung unter Einstellungen → Hub-Verbindung genügt die Anweisung hier.'],
  '연결이 자동으로 안 되면 어디서 막혔는지 알려드리고, 쉬운 다음 단계를 바로 안내할게요.': ['If a connection cannot be made automatically, you are told where it got stuck and given an easy next step right away.', '自動で接続できない場合は、どこで止まったかをお伝えし、簡単な次の手順をすぐに案内します。', '如果无法自动连接，会告诉您卡在哪里，并立即给出简单的下一步。', 'Klappt eine Verbindung nicht automatisch, erfahren Sie, wo es hakt, und bekommen sofort einen einfachen nächsten Schritt.'],
  '폴더가 없습니다: {0}': ['Folder not found: {0}', 'フォルダーがありません: {0}', '文件夹不存在：{0}', 'Ordner nicht gefunden: {0}'],
  '{0} 프로젝트를 연결했습니다. "@{0} 할 일"처럼 말하면 바로 명령합니다.': ['Project {0} connected. Say "@{0} task" to command it right away.', '{0} プロジェクトを接続しました。「@{0} 作業」のように言うとすぐに指示します。', '已连接项目 {0}。说“@{0} 任务”即可立即下达指令。', 'Projekt {0} verbunden. Mit „@{0} Aufgabe“ lässt es sich sofort steuern.'],
  '프로젝트 폴더를 찾는 중…': ['Looking for project folders…', 'プロジェクトフォルダーを検索中…', '正在查找项目文件夹…', 'Projektordner werden gesucht…'],
  '프로젝트를 찾지 못했습니다. "D:\\PROJECT\\이름 연결해줘"처럼 폴더를 알려 주세요.': ['No projects were found. Name the folder, e.g. "D:\\PROJECT\\name 연결해줘".', 'プロジェクトが見つかりませんでした。「D:\\PROJECT\\名前 연결해줘」のようにフォルダーを教えてください。', '没有找到项目。请像“D:\\PROJECT\\名称 연결해줘”这样告诉我文件夹。', 'Keine Projekte gefunden. Bitte den Ordner nennen, z. B. „D:\\PROJECT\\Name 연결해줘“.'],
  '{0}개 프로젝트를 연결했습니다: {1}\n"@이름 할 일"처럼 말하면 바로 명령합니다.': ['Connected {0} project(s): {1}\nSay "@name task" to command one right away.', '{0}件のプロジェクトを接続しました: {1}\n「@名前 作業」のように言うとすぐに指示します。', '已连接 {0} 个项目：{1}\n说“@名称 任务”即可立即下达指令。', '{0} Projekt(e) verbunden: {1}\nMit „@Name Aufgabe“ lässt sich eines sofort steuern.'],
  'AI 전환을 자동으로 바꿨습니다. 토큰이 부족하거나 멈추면 가장 잘하는 다음 AI로 자동 인계됩니다.': ['AI switching is now automatic. When tokens run low or an AI stalls, the next best AI takes over automatically.', 'AIの切替を自動にしました。トークンが不足したり止まったりすると、次に優れたAIへ自動で引き継ぎます。', '已将 AI 切换改为自动。额度不足或中断时，会自动交给下一个最合适的 AI。', 'Der KI-Wechsel ist jetzt automatisch. Werden Tokens knapp oder stockt eine KI, übernimmt automatisch die nächstbeste.'],
  'AI 전환을 수동으로 바꿨습니다. 고른 AI를 먼저 쓰되, 그 AI가 멈추면 작업이 끊기지 않게 다음 AI로 넘어갑니다.': ['AI switching is now manual. The chosen AI is used first, but if it stalls the next AI takes over so work never stops.', 'AIの切替を手動にしました。選んだAIを優先しますが、止まった場合は作業が途切れないよう次のAIに移ります。', '已将 AI 切换改为手动。优先使用所选 AI，但它中断时会转到下一个 AI，保证任务不中断。', 'Der KI-Wechsel ist jetzt manuell. Die gewählte KI wird zuerst genutzt; stockt sie, übernimmt die nächste, damit die Arbeit nicht abbricht.'],
  '전환 순서를 {0} 로 정했습니다. 이 순서가 자동 능력순위보다 먼저 적용됩니다.': ['Switch order set to {0}. This order takes precedence over the automatic ranking.', '切替の順序を {0} に設定しました。この順序が自動の能力順位より優先されます。', '已将切换顺序设为 {0}。该顺序优先于自动能力排名。', 'Wechselreihenfolge auf {0} festgelegt. Sie hat Vorrang vor der automatischen Rangfolge.'],
  '메인 채팅 AI를 {0}로 설정했습니다(수동). 그래도 멈추면 다음 AI로 자동 인계됩니다.': ['Main chat AI set to {0} (manual). If it stalls, the next AI still takes over automatically.', 'メインチャットAIを {0} に設定しました（手動）。それでも止まった場合は次のAIへ自動で引き継ぎます。', '已将主聊天 AI 设为 {0}（手动）。如果它中断，仍会自动交给下一个 AI。', 'Haupt-Chat-KI auf {0} gesetzt (manuell). Stockt sie, übernimmt trotzdem automatisch die nächste KI.'],
  '테마는 1~{0}번이 있습니다.': ['Themes are numbered 1 to {0}.', 'テーマは 1〜{0} 番まであります。', '主题编号为 1~{0}。', 'Es gibt die Designs 1 bis {0}.'],
  '테마를 {0}(으)로 바꿨습니다.': ['Theme changed to {0}.', 'テーマを {0} に変更しました。', '已将主题改为 {0}。', 'Design auf {0} geändert.'],
  '글자 크기 {0}%': ['Font size {0}%', '文字サイズ {0}%', '字体大小 {0}%', 'Schriftgröße {0} %'],
  '개인정보 차단을 켰습니다. 로컬·관리자 승인 업체 외에는 전부 가립니다. 메이저3(Claude·ChatGPT·Gemini)로 원문을 보낼 때도 매번 동의를 받습니다.': ['Personal-data blocking is on. Everything is masked except for local AI and admin-approved providers. Sending originals to the big three (Claude, ChatGPT, Gemini) also asks for consent every time.', '個人情報ブロックをオンにしました。ローカル・管理者承認のプロバイダー以外はすべてマスクします。主要3社（Claude・ChatGPT・Gemini）へ原文を送る時も毎回同意を求めます。', '已开启个人信息屏蔽。除本地和管理员批准的服务商外全部遮蔽。向三大厂商（Claude·ChatGPT·Gemini）发送原文时也每次征求同意。', 'Die Sperre für persönliche Daten ist an. Außer bei lokaler KI und freigegebenen Anbietern wird alles maskiert. Auch beim Senden von Originalen an die großen drei (Claude, ChatGPT, Gemini) wird jedes Mal um Zustimmung gebeten.'],
  '개인정보 차단을 껐습니다. 개인정보는 메이저3(Claude·ChatGPT·Gemini)로만 원문이 가고, 그 밖의 무료·외부 업체에는 여전히 가립니다.': ['Personal-data blocking is off. Personal data goes in original form only to the big three (Claude, ChatGPT, Gemini); it stays masked for all other free and external providers.', '個人情報ブロックをオフにしました。個人情報の原文は主要3社（Claude・ChatGPT・Gemini）にのみ送られ、その他の無料・外部プロバイダーには引き続きマスクします。', '已关闭个人信息屏蔽。个人信息原文只发送给三大厂商（Claude·ChatGPT·Gemini），对其他免费和外部服务商仍然遮蔽。', 'Die Sperre für persönliche Daten ist aus. Persönliche Daten gehen im Original nur an die großen drei (Claude, ChatGPT, Gemini); für alle anderen kostenlosen und externen Anbieter bleiben sie maskiert.'],
  '프로젝트 코드·개발 방식 보호를 켰습니다. 코드가 들어있는 대화는 로컬 AI·관리자 승인 업체로만 가고, 외부 AI(메이저3 포함)로는 보내지 않습니다.': ['Project code protection is on. Conversations containing code go only to local AI and admin-approved providers, never to external AIs (including the big three).', 'プロジェクトのコード・開発手法の保護をオンにしました。コードを含む会話はローカルAI・管理者承認のプロバイダーにのみ送り、外部AI（主要3社を含む）には送りません。', '已开启项目代码和开发方式保护。包含代码的对话只发送给本地 AI 和管理员批准的服务商，不会发送给外部 AI（包括三大厂商）。', 'Der Schutz für Projektcode ist an. Unterhaltungen mit Code gehen nur an lokale KI und freigegebene Anbieter, nie an externe KIs (auch nicht an die großen drei).'],
  '코드 보호를 껐습니다. 코드도 다른 대화와 똑같이 처리됩니다(개인정보 차단 규칙은 그대로).': ['Code protection is off. Code is handled like any other conversation (personal-data blocking still applies).', 'コード保護をオフにしました。コードも他の会話と同じように扱います（個人情報ブロックの規則はそのまま）。', '已关闭代码保护。代码与其他对话同样处理（个人信息屏蔽规则不变）。', 'Der Code-Schutz ist aus. Code wird wie jede andere Unterhaltung behandelt (die Sperre für persönliche Daten gilt weiter).'],
  '데이터 지역을 한국/유럽/미국/일본/중국 중에서 정하거나 "데이터 지역 제한없음"이라고 말해 주세요.': ['Choose a data region from Korea/Europe/USA/Japan/China, or say "데이터 지역 제한없음" (no restriction).', 'データ地域を韓国/ヨーロッパ/アメリカ/日本/中国から選ぶか、「데이터 지역 제한없음」（制限なし）と言ってください。', '请在 韩国/欧洲/美国/日本/中国 中选择数据区域，或说“데이터 지역 제한없음”（不限）。', 'Wählen Sie eine Datenregion aus Korea/Europa/USA/Japan/China oder sagen Sie „데이터 지역 제한없음“ (keine Einschränkung).'],
  '데이터 지역 제한을 껐습니다(모든 업체 사용).': ['Data region restriction is off (all providers are used).', 'データ地域の制限をオフにしました（すべてのプロバイダーを使用）。', '已关闭数据区域限制（使用所有服务商）。', 'Die Einschränkung der Datenregion ist aus (alle Anbieter werden genutzt).'],
  '데이터를 {0} 지역(과 글로벌) 업체로만 보냅니다. 그 밖의 해외 업체는 건너뜁니다.': ['Data is sent only to providers in {0} (and global ones). Other foreign providers are skipped.', 'データは {0} 地域（とグローバル）のプロバイダーにのみ送ります。その他の海外プロバイダーはスキップします。', '数据只发送给 {0} 区域（及全球）的服务商，其他海外服务商会被跳过。', 'Daten gehen nur an Anbieter in {0} (und globale). Andere ausländische Anbieter werden übersprungen.'],
  '시간대를 "시간대 서울" 또는 "시간대 +9"처럼 말해 주세요.': ['Say the time zone like "시간대 서울" or "시간대 +9".', 'タイムゾーンは「시간대 서울」または「시간대 +9」のように言ってください。', '请像“시간대 서울”或“시간대 +9”这样说出时区。', 'Die Zeitzone bitte wie „시간대 서울“ oder „시간대 +9“ angeben.'],
  '시간대를 UTC{0}{1}:{2}(으)로 맞췄습니다. 예산은 이 시간대 자정에 초기화됩니다.': ['Time zone set to UTC{0}{1}:{2}. Budgets reset at midnight in this time zone.', 'タイムゾーンを UTC{0}{1}:{2} に設定しました。予算はこのタイムゾーンの午前0時にリセットされます。', '已将时区设为 UTC{0}{1}:{2}。预算在该时区的午夜重置。', 'Zeitzone auf UTC{0}{1}:{2} gesetzt. Budgets werden um Mitternacht dieser Zeitzone zurückgesetzt.'],
  '허브 PC에 연결하지 못했습니다. PC에서 ROYALBOSS가 켜져 있는지 확인하세요.': ['Could not reach the hub PC. Check that ROYALBOSS is running on the PC.', 'ハブPCに接続できませんでした。PCでROYALBOSSが起動しているか確認してください。', '无法连接主机电脑。请确认电脑上的 ROYALBOSS 已启动。', 'Der Hub-PC ist nicht erreichbar. Prüfen Sie, ob ROYALBOSS auf dem PC läuft.'],
  ' → 다음: {0}': [' → next: {0}', ' → 次: {0}', ' → 下一个：{0}', ' → danach: {0}'],
  '\n전환 기준: 사용량 {0}%': ['\nSwitch threshold: {0}% usage', '\n切替の基準: 使用量 {0}%', '\n切换阈值：用量 {0}%', '\nWechselschwelle: {0} % Nutzung'],
  '\nClaude Code 사용량: {0}%': ['\nClaude Code usage: {0}%', '\nClaude Code 使用量: {0}%', '\nClaude Code 用量：{0}%', '\nClaude-Code-Nutzung: {0} %'],
  '\n설치된 CLI: {0}': ['\nInstalled CLIs: {0}', '\nインストール済みCLI: {0}', '\n已安装的 CLI：{0}', '\nInstallierte CLIs: {0}'],
  '\n실행 중 작업: {0}개 · 연결된 프로젝트 {1}개': ['\nRunning jobs: {0} · connected projects: {1}', '\n実行中の作業: {0}件 · 接続済みプロジェクト {1}件', '\n运行中的任务：{0} 个 · 已连接项目 {1} 个', '\nLaufende Aufgaben: {0} · verbundene Projekte: {1}'],
  '\n관리 서버: {0}': ['\nAdmin server: {0}', '\n管理サーバー: {0}', '\n管理服务器：{0}', '\nVerwaltungsserver: {0}'],
  '이렇게 말하면 됩니다.\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘\n· 그록 API 연동해줘 → 열린 페이지에서 키 복사 → 여기에 붙여넣기\n· 프로젝트 연결해줘 / D:\\PROJECT\\이름 연결해줘\n· @프로젝트이름 할 일  (예: @shop 결제 버그 고쳐줘)\n· 상태 · 멈춰 · 업데이트 · 테마 3 · 글자 크게 · 영어로 바꿔 · 대화 지우기\n· /fusion 질문 → 여러 AI 답을 합쳐서': ['Say it like this (commands are recognized in Korean; the meaning is in brackets).\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘 (connect Claude / Gemini / Codex)\n· 그록 API 연동해줘 (connect the Grok API) → copy the key on the page that opens → paste it here\n· 프로젝트 연결해줘 (connect projects) / D:\\PROJECT\\name 연결해줘\n· @project task  (e.g. @shop fix the payment bug)\n· status · 멈춰 (stop) · 업데이트 (update) · theme 3 · 글자 크게 (bigger text) · 한국어로 바꿔 (switch to Korean) · /clear\n· /fusion question → combines answers from several AIs', '次のように言ってください（コマンドは韓国語で認識されます。かっこ内は意味）。\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘（Claude / Gemini / Codex を連携）\n· 그록 API 연동해줘（Grok API を連携）→ 開いたページでキーをコピー → ここに貼り付け\n· 프로젝트 연결해줘（プロジェクトを接続）/ D:\\PROJECT\\名前 연결해줘\n· @プロジェクト名 作業（例: @shop 決済バグを直して）\n· status · 멈춰（停止）· 업데이트（更新）· theme 3 · 글자 크게（文字を大きく）· 한국어로 바꿔（韓国語に切替）· /clear\n· /fusion 質問 → 複数のAIの回答を統合', '请这样说（指令以韩语识别，括号内为含义）。\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘（连接 Claude / Gemini / Codex）\n· 그록 API 연동해줘（连接 Grok API）→ 在打开的页面复制密钥 → 粘贴到这里\n· 프로젝트 연결해줘（连接项目）/ D:\\PROJECT\\名称 연결해줘\n· @项目名 任务（例如：@shop 修复支付问题）\n· status · 멈춰（停止）· 업데이트（更新）· theme 3 · 글자 크게（放大文字）· 한국어로 바꿔（切换为韩语）· /clear\n· /fusion 问题 → 合并多个 AI 的回答', 'So geht es (Befehle werden auf Koreanisch erkannt; die Bedeutung steht in Klammern).\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘 (Claude / Gemini / Codex verbinden)\n· 그록 API 연동해줘 (Grok-API verbinden) → Schlüssel auf der geöffneten Seite kopieren → hier einfügen\n· 프로젝트 연결해줘 (Projekte verbinden) / D:\\PROJECT\\Name 연결해줘\n· @Projekt Aufgabe  (z. B. @shop Zahlungsfehler beheben)\n· status · 멈춰 (Stopp) · 업데이트 (Update) · theme 3 · 글자 크게 (größere Schrift) · 한국어로 바꿔 (auf Koreanisch umstellen) · /clear\n· /fusion Frage → kombiniert Antworten mehrerer KIs'],
  '지금 대화 AI: {0}': ['Current chat AI: {0}', '現在の会話AI: {0}', '当前对话 AI：{0}', 'Aktuelle Chat-KI: {0}'],
  '· {0}: {1}': ['· {0}: {1}', '· {0}: {1}', '· {0}：{1}', '· {0}: {1}'],
  '모델 확인 중': ['checking models', 'モデルを確認中', '正在确认模型', 'Modelle werden geprüft'],
  '{0}개 모델 ({1})': ['{0} model(s) ({1})', '{0}モデル（{1}）', '{0} 个模型（{1}）', '{0} Modell(e) ({1})'],
  '[{0} 키를 붙여넣음 · 보안 저장소에만 보관]': ['[Pasted the {0} key · kept only in secure storage]', '[{0} のキーを貼り付け · セキュアストレージにのみ保管]', '[已粘贴 {0} 密钥 · 仅保存在安全存储中]', '[{0}-Schlüssel eingefügt · nur im sicheren Speicher abgelegt]'],
  '그룹 업데이트 실패: {0}': ['Group update failed: {0}', 'グループ更新に失敗: {0}', '群组更新失败：{0}', 'Gruppen-Update fehlgeschlagen: {0}'],
  '게이트웨이 시작 실패: {0}': ['Gateway failed to start: {0}', 'ゲートウェイの起動に失敗: {0}', '网关启动失败：{0}', 'Gateway-Start fehlgeschlagen: {0}'],
  '연결 코드 형식이 아닙니다': ['This is not a pairing code', '接続コードの形式ではありません', '这不是配对码的格式', 'Das ist kein Kopplungscode'],
  '허브를 확인하지 못했습니다 (같은 와이파이인지, PC에서 휴대폰 연결 허용이 켜져 있는지 확인)': ['Could not verify the hub (check that both are on the same Wi-Fi and that phone connections are allowed on the PC)', 'ハブを確認できませんでした（同じWi-Fiか、PCでスマホ接続の許可がオンか確認）', '无法确认主机（请检查是否在同一 Wi-Fi，以及电脑上是否已允许手机连接）', 'Hub konnte nicht bestätigt werden (gleiches WLAN? Handy-Verbindungen am PC erlaubt?)'],
  '허브에 연결했습니다': ['Connected to the hub', 'ハブに接続しました', '已连接到主机', 'Mit dem Hub verbunden'],
  '저장된 대화·프로젝트 복구 실패: {0}': ['Could not restore saved chats and projects: {0}', '保存された会話・プロジェクトの復元に失敗: {0}', '恢复已保存的对话和项目失败：{0}', 'Gespeicherte Chats und Projekte konnten nicht wiederhergestellt werden: {0}'],
  '관리자가 이 앱을 잠갔습니다. 관리자에게 잠금 해제를 요청하세요.': ['The admin has locked this app. Ask the admin to unlock it.', '管理者がこのアプリをロックしました。管理者にロック解除を依頼してください。', '管理员已锁定此应用。请联系管理员解锁。', 'Der Administrator hat diese App gesperrt. Bitte um Entsperrung bitten.'],
  '오류: {0}': ['Error: {0}', 'エラー: {0}', '错误：{0}', 'Fehler: {0}'],
  '개인정보 {0}건({1})을 가리고 {2}에 보냈습니다.': ['Masked {0} personal data item(s) ({1}) before sending to {2}.', '個人情報 {0}件（{1}）をマスクして {2} に送信しました。', '已遮蔽 {0} 项个人信息（{1}）后发送给 {2}。', '{0} persönliche Angabe(n) ({1}) maskiert und an {2} gesendet.'],
  '{0} · {1} · {2}초': ['{0} · {1} · {2} s', '{0} · {1} · {2}秒', '{0} · {1} · {2} 秒', '{0} · {1} · {2} s'],
  '음악': ['music', '音楽', '音乐', 'Musik'],
  '3D 모델': ['3D model', '3Dモデル', '3D 模型', '3D-Modell'],
  '무엇을 {0}(으)로 만들까요? 예: "고양이 {0} 만들어줘"': ['What should be made as {0}? Example: "고양이 {0} 만들어줘" (make a cat {0})', '何を{0}として作りますか？例: 「고양이 {0} 만들어줘」（猫の{0}を作って）', '要把什么做成{0}？例如：“고양이 {0} 만들어줘”（做一个猫的{0}）', 'Was soll als {0} entstehen? Beispiel: „고양이 {0} 만들어줘“ (Katze als {0})'],
  '프로젝트 코드로 보이는 내용은 외부 생성 AI로 보내지 않습니다(코드 보호). 설정에서 끌 수 있어요.': ['Content that looks like project code is not sent to external generation AIs (code protection). You can turn this off in Settings.', 'プロジェクトのコードと思われる内容は外部の生成AIに送りません（コード保護）。設定でオフにできます。', '看起来像项目代码的内容不会发送给外部生成 AI（代码保护）。可在设置中关闭。', 'Inhalte, die wie Projektcode aussehen, gehen nicht an externe Generierungs-KIs (Code-Schutz). In den Einstellungen abschaltbar.'],
  '개인정보({0})는 가린 뒤 생성합니다.': ['Personal data ({0}) is masked before generating.', '個人情報（{0}）はマスクしてから生成します。', '个人信息（{0}）会在遮蔽后再生成。', 'Persönliche Daten ({0}) werden vor dem Erzeugen maskiert.'],
  '{0} 만드는 중… ("{1}")': ['Making {0}… ("{1}")', '{0}を作成中…（「{1}」）', '正在生成{0}…（“{1}”）', '{0} wird erzeugt… („{1}“)'],
  '완성! {0}로 만들었어요:\n{1}': ['Done! Made with {0}:\n{1}', '完成！{0} で作りました:\n{1}', '完成！使用 {0} 生成：\n{1}', 'Fertig! Erstellt mit {0}:\n{1}'],
  '완성! {0}로 만들었어요 (약 {1}KB). 결과 화면에서 저장/다운로드할 수 있어요.': ['Done! Made with {0} (about {1} KB). Save or download it from the result view.', '完成！{0} で作りました（約{1}KB）。結果画面で保存・ダウンロードできます。', '完成！使用 {0} 生成（约 {1}KB）。可在结果页面保存或下载。', 'Fertig! Erstellt mit {0} (ca. {1} KB). In der Ergebnisansicht speichern oder herunterladen.'],
  '{0}을 직접 API 키로 연결했습니다.': ['{0} connected directly with an API key.', '{0} をAPIキーで直接接続しました。', '已通过 API 密钥直接连接 {0}。', '{0} direkt per API-Schlüssel verbunden.'],
  '{0}을 이 PC의 Ollama로 연결했습니다. 키 없이 바로 쓸 수 있어요.': ['{0} connected through Ollama on this PC. Ready to use without a key.', '{0} をこのPCのOllamaで接続しました。キーなしですぐに使えます。', '已通过本机的 Ollama 连接 {0}，无需密钥即可使用。', '{0} über Ollama auf diesem PC verbunden. Ohne Schlüssel sofort nutzbar.'],
  'Ollama는 실행 중이지만 Qwen 모델이 없습니다. 터미널에서 `ollama pull {0}` 후 다시 "Qwen 연동"을 눌러 주세요.': ['Ollama is running but has no Qwen model. Run `ollama pull {0}` in a terminal, then press the Qwen connect button again.', 'Ollama は起動していますが Qwen モデルがありません。ターミナルで `ollama pull {0}` を実行してから、もう一度 Qwen 連携ボタンを押してください。', 'Ollama 正在运行，但没有 Qwen 模型。请在终端执行 `ollama pull {0}`，然后再次点击 Qwen 连接按钮。', 'Ollama läuft, hat aber kein Qwen-Modell. Im Terminal `ollama pull {0}` ausführen und danach erneut auf Qwen verbinden tippen.'],
  'Ollama가 실행 중이 아닙니다. Ollama를 설치·실행하면 "Qwen 최신버전"이 자동 연결됩니다(ollama.com).': ['Ollama is not running. Install and start Ollama and the latest Qwen connects automatically (ollama.com).', 'Ollama が起動していません。Ollama をインストールして起動すると、Qwen 最新版が自動で接続されます（ollama.com）。', 'Ollama 未运行。安装并启动 Ollama 后，最新版 Qwen 会自动连接（ollama.com）。', 'Ollama läuft nicht. Nach Installation und Start von Ollama wird die neueste Qwen-Version automatisch verbunden (ollama.com).'],
  '휴대폰에서는 로컬 Qwen을 직접 돌릴 수 없어요. PC(허브)와 연결하면 PC의 Qwen을 그대로 쓸 수 있습니다.': ['A phone cannot run local Qwen itself. Pair with the PC (hub) to use the PC\'s Qwen as it is.', 'スマホではローカルの Qwen を直接動かせません。PC（ハブ）と接続すれば PC の Qwen をそのまま使えます。', '手机无法直接运行本地 Qwen。与电脑（主机）配对后即可直接使用电脑上的 Qwen。', 'Ein Handy kann Qwen nicht lokal ausführen. Mit dem PC (Hub) gekoppelt nutzt es dessen Qwen direkt mit.'],
  '이미 최신입니다.': ['Already up to date.', 'すでに最新です。', '已是最新。', 'Bereits aktuell.'],
  '새 버전을 받지 못했습니다. 기존 버전을 그대로 씁니다. (Ollama 실행 여부와 디스크 공간을 확인해 주세요)': ['The new version could not be downloaded. The current version stays in use. (Check that Ollama is running and that there is disk space.)', '新しいバージョンを取得できませんでした。既存のバージョンをそのまま使います。（Ollama の起動状態とディスク容量を確認してください）', '未能获取新版本，继续使用现有版本。（请检查 Ollama 是否运行以及磁盘空间）', 'Die neue Version konnte nicht geladen werden. Die bisherige bleibt in Gebrauch. (Läuft Ollama? Ist genug Speicherplatz frei?)'],
  '{0}을 새 버전으로 바꿨습니다.': ['{0} switched to the new version.', '{0} を新しいバージョンに切り替えました。', '已将 {0} 切换到新版本。', '{0} auf die neue Version umgestellt.'],
  '{0} 키를 지웠습니다': ['Deleted the {0} key', '{0} のキーを削除しました', '已删除 {0} 的密钥', '{0}-Schlüssel gelöscht'],
  '{0} 연결 성공: {1}': ['{0} connected: {1}', '{0} 接続成功: {1}', '{0} 连接成功：{1}', '{0} verbunden: {1}'],
  '{0} 키를 저장했지만 확인에 실패했습니다: {1}': ['The {0} key was saved but verification failed: {1}', '{0} のキーを保存しましたが、確認に失敗しました: {1}', '已保存 {0} 的密钥，但验证失败：{1}', '{0}-Schlüssel gespeichert, aber die Prüfung schlug fehl: {1}'],
  '경로가 필요합니다': ['A path is required', 'パスが必要です', '需要路径', 'Ein Pfad ist erforderlich'],
  '프로젝트를 찾을 수 없습니다: {0}': ['Project not found: {0}', 'プロジェクトが見つかりません: {0}', '找不到项目：{0}', 'Projekt nicht gefunden: {0}'],
  '실행은 PC(허브)에서 합니다. 허브에 연결하면 여기서 보낸 명령이 PC에서 실행됩니다': ['Runs happen on the PC (hub). Once connected to the hub, commands sent here run on the PC', '実行はPC（ハブ）で行います。ハブに接続すると、ここで送ったコマンドがPCで実行されます', '运行在电脑（主机）上进行。连接主机后，在这里发送的指令会在电脑上执行', 'Ausgeführt wird am PC (Hub). Nach der Verbindung mit dem Hub laufen hier gesendete Befehle auf dem PC'],
  '명령 내용이 필요합니다': ['A command is required', 'コマンドの内容が必要です', '需要指令内容', 'Ein Befehl ist erforderlich'],
  '모르는 동작: {0}': ['Unknown action: {0}', '不明な操作: {0}', '未知操作：{0}', 'Unbekannte Aktion: {0}'],
  '내용을 적어 주세요': ['Please write something', '内容を入力してください', '请填写内容', 'Bitte etwas eingeben'],
  '저장했습니다. 관리 서버에 연결되면 자동으로 보냅니다': ['Saved. It is sent automatically once the admin server is connected', '保存しました。管理サーバーに接続されると自動で送信します', '已保存。连接到管理服务器后会自动发送', 'Gespeichert. Wird automatisch gesendet, sobald der Verwaltungsserver verbunden ist'],
  '관리자에게 보냈습니다': ['Sent to the admin', '管理者に送信しました', '已发送给管理员', 'An den Administrator gesendet'],
  '저장했습니다. 연결되면 자동으로 보냅니다': ['Saved. It is sent automatically once connected', '保存しました。接続されると自動で送信します', '已保存。连接后会自动发送', 'Gespeichert. Wird automatisch gesendet, sobald eine Verbindung besteht'],
  '점검 오류: {0}': ['Check error: {0}', '点検エラー: {0}', '检查出错：{0}', 'Prüffehler: {0}'],
  'CPU 균형: {0}({1}%) 우선순위 잠시 낮춤': ['CPU balance: lowered priority of {0} ({1}%) for a while', 'CPUバランス: {0}（{1}%）の優先度を一時的に下げました', 'CPU 平衡：暂时降低 {0}（{1}%）的优先级', 'CPU-Ausgleich: Priorität von {0} ({1} %) vorübergehend gesenkt'],
  'CPU가 진정되어': ['CPU calmed down, so ', 'CPUが落ち着いたため、', 'CPU 已恢复平稳，', 'CPU hat sich beruhigt: '],
  '{0}낮췄던 프로그램 {1}개 원래대로': ['{0}restored {1} lowered program(s)', '{0}下げていたプログラム {1}件を元に戻しました', '{0}已恢复 {1} 个被降低优先级的程序', '{0}{1} gesenkte(s) Programm(e) zurückgesetzt'],
  '윈도우에서만 지원합니다': ['Supported on Windows only', 'Windowsでのみ対応しています', '仅支持 Windows', 'Nur unter Windows verfügbar'],
  '{0}메모리 정리: 프로그램 {1} · 약 {2}GB 확보 (사용률 {3}%)': ['{0}memory cleanup: {1} programs · about {2} GB freed (usage {3}%)', '{0}メモリ整理: プログラム {1} · 約{2}GB確保（使用率 {3}%）', '{0}内存清理：程序 {1} 个 · 释放约 {2}GB（使用率 {3}%）', '{0}Speicherbereinigung: {1} Programme · ca. {2} GB frei (Auslastung {3} %)'],
  '확인': ['OK', 'OK', '确定', 'OK'],
  '구글 로그인 설정': ['Google sign-in settings', 'Googleログイン設定', 'Google 登录设置', 'Google-Anmeldung einrichten'],
  '클라이언트 ID': ['Client ID', 'クライアントID', '客户端 ID', 'Client-ID'],
  '클라이언트 보안 비밀': ['Client secret', 'クライアントシークレット', '客户端密钥', 'Client-Secret'],
  '비워 두면 기존 값을 유지합니다': ['Leave empty to keep the current value', '空欄のままなら現在の値を維持します', '留空则保留现有值', 'Leer lassen, um den bisherigen Wert zu behalten'],
  '저장했습니다': ['Saved', '保存しました', '已保存', 'Gespeichert'],
  '외부': ['external', '外部', '外部', 'extern'],
  '구글 로그인 없이 운영 중': ['Running without Google sign-in', 'Googleログインなしで運用中', '未启用 Google 登录', 'Betrieb ohne Google-Anmeldung'],
  '클라이언트 ID: {0}': ['Client ID: {0}', 'クライアントID: {0}', '客户端 ID：{0}', 'Client-ID: {0}'],
  '지금은 클라이언트가 그룹 이름만으로 신청합니다. 신청자를 구글이 확인해 주지 않으므로 기기 이름과 IP를 보고 허용하세요. 구글 로그인은 나중에 여기서 켤 수 있습니다.': ['Clients currently apply with the group name only. Google does not verify the applicant, so check the device name and IP before allowing. Google sign-in can be turned on here later.', '現在、クライアントはグループ名だけで申請します。申請者をGoogleが確認しないため、デバイス名とIPを見て許可してください。Googleログインは後からここでオンにできます。', '目前客户端仅凭群组名称申请。申请人未经 Google 验证，请查看设备名称和 IP 后再允许。之后可在此开启 Google 登录。', 'Clients bewerben sich derzeit nur mit dem Gruppennamen. Google prüft die Person nicht – bitte Gerätename und IP ansehen, bevor Sie freigeben. Die Google-Anmeldung lässt sich später hier einschalten.'],
  '설정': ['Set up', '設定', '设置', 'Einrichten'],
  'Qwen 새 버전 알림': ['Qwen new-version notice', 'Qwen 新バージョン通知', 'Qwen 新版本通知', 'Hinweis auf neue Qwen-Version'],
  '알릴 새 모델 태그가 없습니다. 태그를 넣으면 클라이언트에 "새 버전" 알림이 뜹니다(받을지는 각자 선택).': ['No new model tag to announce. Enter a tag and clients see a "new version" notice (each decides whether to update).', '通知する新しいモデルタグがありません。タグを入力するとクライアントに「新バージョン」通知が表示されます（更新するかは各自が選択）。', '没有要通知的新模型标签。填入标签后，客户端会显示“新版本”通知（是否更新由各自决定）。', 'Kein neues Modell-Tag zum Ankündigen. Nach Eingabe eines Tags sehen Clients den Hinweis „Neue Version“ (jeder entscheidet selbst).'],
  '알리는 태그: {0}': ['Announced tag: {0}', '通知中のタグ: {0}', '通知的标签：{0}', 'Angekündigtes Tag: {0}'],
  'Qwen 최신 모델 태그 (예: qwen3)': ['Latest Qwen model tag (e.g. qwen3)', 'Qwen 最新モデルのタグ（例: qwen3）', 'Qwen 最新模型标签（例如：qwen3）', 'Neuestes Qwen-Modell-Tag (z. B. qwen3)'],
  '태그 입력': ['Enter tag', 'タグを入力', '输入标签', 'Tag eingeben'],
  '그룹 ({0})': ['Groups ({0})', 'グループ（{0}）', '群组（{0}）', 'Gruppen ({0})'],
  '새 그룹 이름': ['New group name', '新しいグループ名', '新群组名称', 'Neuer Gruppenname'],
  '그룹을 만들었습니다': ['Group created', 'グループを作成しました', '已创建群组', 'Gruppe erstellt'],
  '그룹 만들기': ['Create group', 'グループを作成', '创建群组', 'Gruppe erstellen'],
  '허용 {0}명': ['{0} allowed', '許可 {0}人', '已允许 {0} 人', '{0} freigegeben'],
  ' · 대기 {0}명': [' · {0} waiting', ' · 待機 {0}人', ' · 等待 {0} 人', ' · {0} wartend'],
  '업데이트 시작': ['Start update', '更新開始', '开始更新', 'Update starten'],
  '"{0}" 그룹의 클라이언트에 업데이트를 배포할까요?': ['Roll the update out to the clients in group "{0}"?', '「{0}」グループのクライアントに更新を配布しますか？', '要向“{0}”群组的客户端推送更新吗？', 'Update an die Clients der Gruppe „{0}“ verteilen?'],
  '"{0}" 그룹 업데이트를 시작했습니다': ['Update started for group "{0}"', '「{0}」グループの更新を開始しました', '已开始“{0}”群组的更新', 'Update für Gruppe „{0}“ gestartet'],
  '그룹 삭제': ['Delete group', 'グループを削除', '删除群组', 'Gruppe löschen'],
  '"{0}" 그룹을 삭제할까요? 소속 계정은 대기 상태로 돌아갑니다.': ['Delete group "{0}"? Its accounts go back to waiting.', '「{0}」グループを削除しますか？所属アカウントは待機状態に戻ります。', '要删除“{0}”群组吗？其成员账号将回到等待状态。', 'Gruppe „{0}“ löschen? Ihre Konten gehen zurück in den Wartestatus.'],
  '삭제했습니다': ['Deleted', '削除しました', '已删除', 'Gelöscht'],
  '신청 계정 ({0})': ['Applicants ({0})', '申請アカウント（{0}）', '申请账号（{0}）', 'Anträge ({0})'],
  '아직 이용 신청한 계정이 없습니다.': ['No accounts have applied yet.', '利用申請したアカウントはまだありません。', '还没有账号申请使用。', 'Bisher hat sich kein Konto beworben.'],
  '허용': ['Allowed', '許可', '已允许', 'Freigegeben'],
  '차단': ['Blocked', 'ブロック', '已屏蔽', 'Gesperrt'],
  '대기': ['Waiting', '待機', '等待', 'Wartend'],
  '그룹: {0}{1} · IP {2} · 위치 {3}': ['Group: {0}{1} · IP {2} · location {3}', 'グループ: {0}{1} · IP {2} · 場所 {3}', '群组：{0}{1} · IP {2} · 位置 {3}', 'Gruppe: {0}{1} · IP {2} · Standort {3}'],
  '허용 켜기/끄기': ['Allow on/off', '許可のオン/オフ', '允许 开/关', 'Freigabe ein/aus'],
  '허용을 껐습니다': ['Access turned off', '許可をオフにしました', '已关闭允许', 'Freigabe ausgeschaltet'],
  '계정 차단': ['Block account', 'アカウントをブロック', '屏蔽账号', 'Konto sperren'],
  '차단했습니다': ['Blocked', 'ブロックしました', '已屏蔽', 'Gesperrt'],
  '계정 삭제': ['Delete account', 'アカウントを削除', '删除账号', 'Konto löschen'],
  '{0} 계정을 목록에서 삭제할까요?': ['Remove account {0} from the list?', '{0} アカウントを一覧から削除しますか？', '要从列表中删除账号 {0} 吗？', 'Konto {0} aus der Liste entfernen?'],
  'ROYALBOSS Admin 처음 설정': ['ROYALBOSS Admin first-time setup', 'ROYALBOSS Admin 初期設定', 'ROYALBOSS Admin 初始设置', 'ROYALBOSS Admin – Ersteinrichtung'],
  '관리자 비밀번호 (12자 이상)': ['Admin password (12+ characters)', '管理者パスワード（12文字以上）', '管理员密码（至少 12 位）', 'Administrator-Passwort (mind. 12 Zeichen)'],
  '비밀번호 확인': ['Confirm password', 'パスワードの確認', '确认密码', 'Passwort bestätigen'],
  '12자 이상으로 정해 주세요': ['Use at least 12 characters', '12文字以上にしてください', '请设置至少 12 位', 'Bitte mindestens 12 Zeichen verwenden'],
  '두 비밀번호가 다릅니다': ['The two passwords do not match', '2つのパスワードが一致しません', '两次输入的密码不一致', 'Die beiden Passwörter stimmen nicht überein'],
  '다음': ['Next', '次へ', '下一步', 'Weiter'],
  '휴대폰 인증 앱(Google Authenticator 등)으로 아래 QR을 찍고, 나온 6자리를 넣으세요.': ['Scan the QR below with an authenticator app on your phone (Google Authenticator etc.) and enter the 6 digits shown.', 'スマホの認証アプリ（Google Authenticator など）で下のQRを読み取り、表示された6桁を入力してください。', '用手机验证器应用（Google Authenticator 等）扫描下方二维码，并输入显示的 6 位数字。', 'Scannen Sie den QR-Code mit einer Authenticator-App (z. B. Google Authenticator) und geben Sie die 6 Ziffern ein.'],
  '직접 입력용 키: {0}': ['Key for manual entry: {0}', '手入力用キー: {0}', '手动输入用密钥：{0}', 'Schlüssel zur manuellen Eingabe: {0}'],
  '6자리 코드': ['6-digit code', '6桁コード', '6 位验证码', '6-stelliger Code'],
  '코드가 맞지 않습니다. 휴대폰 시간이 자동인지 확인하세요': ['The code is wrong. Check that the phone\'s time is set automatically', 'コードが一致しません。スマホの時刻が自動設定か確認してください', '验证码不正确。请确认手机时间为自动设置', 'Der Code stimmt nicht. Prüfen Sie, ob die Handy-Uhrzeit automatisch eingestellt ist'],
  '완료': ['Done', '完了', '完成', 'Fertig'],
  'ROYALBOSS 앱': ['ROYALBOSS app', 'ROYALBOSS アプリ', 'ROYALBOSS 应用', 'ROYALBOSS-App'],
  '대시보드': ['Dashboard', 'ダッシュボード', '仪表盘', 'Übersicht'],
  '개선 요청': ['Requests', '改善リクエスト', '改进建议', 'Wünsche'],
  '시스템': ['System', 'システム', '系统', 'System'],
  '그룹': ['Groups', 'グループ', '群组', 'Gruppen'],
  '계정': ['Accounts', 'アカウント', '账号', 'Konten'],
  'AI 비서': ['AI assistant', 'AIアシスタント', 'AI 助手', 'KI-Assistent'],
  '접속': ['Access', '接続', '接入', 'Zugang'],
  '로그': ['Logs', 'ログ', '日志', 'Protokoll'],
  '기능 개선 요청 ({0})': ['Feature requests ({0})', '機能改善リクエスト（{0}）', '功能改进建议（{0}）', 'Verbesserungswünsche ({0})'],
  '아직 요청이 없습니다': ['No requests yet', 'リクエストはまだありません', '还没有建议', 'Noch keine Wünsche'],
  '답변 (요청한 사람 앱에 보입니다)': ['Reply (shown in the requester\'s app)', '回答（依頼者のアプリに表示されます）', '回复（会显示在提出者的应用中）', 'Antwort (wird in der App der anfragenden Person angezeigt)'],
  '답변': ['Reply', '回答', '回复', 'Antworten'],
  '시스템 안정화는 윈도우에서 동작합니다': ['System stabilization works on Windows', 'システム安定化はWindowsで動作します', '系统稳定功能在 Windows 上运行', 'Die Systemstabilisierung funktioniert unter Windows'],
  '낮춘 프로그램 {0}개': ['{0} program(s) lowered', '下げたプログラム {0}件', '已降低 {0} 个程序', '{0} Programm(e) gesenkt'],
  '메모리': ['Memory', 'メモリ', '内存', 'Speicher'],
  '지금 메모리 정리': ['Clean memory now', '今すぐメモリ整理', '立即清理内存', 'Speicher jetzt bereinigen'],
  '낮춘 우선순위 모두 되돌리기': ['Restore all lowered priorities', '下げた優先度をすべて元に戻す', '恢复所有被降低的优先级', 'Alle gesenkten Prioritäten zurücksetzen'],
  '자동 안정화': ['Automatic stabilization', '自動安定化', '自动稳定', 'Automatische Stabilisierung'],
  'CPU 균형 (ProBalance 방식)': ['CPU balance (ProBalance style)', 'CPUバランス（ProBalance方式）', 'CPU 平衡（ProBalance 方式）', 'CPU-Ausgleich (ProBalance-Prinzip)'],
  'CPU가 30초 이상 높으면, 보고 있지 않은 프로그램 중 많이 쓰는 것의 우선순위를 잠시 낮추고 진정되면 되돌립니다': ['When CPU stays high for 30+ seconds, the heaviest background programs get a lower priority for a while and are restored once it calms down', 'CPUが30秒以上高い場合、見ていないプログラムのうち負荷の高いものの優先度を一時的に下げ、落ち着いたら元に戻します', 'CPU 持续偏高超过 30 秒时，会暂时降低后台高占用程序的优先级，平稳后恢复', 'Bleibt die CPU länger als 30 Sekunden hoch, wird die Priorität der stärksten Hintergrundprogramme vorübergehend gesenkt und danach wiederhergestellt'],
  '메모리 자동 정리': ['Automatic memory cleanup', 'メモリ自動整理', '自动清理内存', 'Automatische Speicherbereinigung'],
  '사용률이 기준을 넘으면 작업 집합을 비웁니다 (최소 {0}분 간격)': ['Empties working sets when usage exceeds the threshold (at least {0} min apart)', '使用率が基準を超えるとワーキングセットを解放します（最短{0}分間隔）', '使用率超过阈值时清空工作集（至少间隔 {0} 分钟）', 'Leert Arbeitssätze, wenn die Auslastung die Schwelle überschreitet (mind. {0} Min. Abstand)'],
  'CPU 높음 기준': ['CPU high threshold', 'CPU高負荷の基準', 'CPU 偏高阈值', 'CPU-Schwelle (hoch)'],
  '프로그램 CPU 기준': ['Per-program CPU threshold', 'プログラムCPUの基準', '单个程序 CPU 阈值', 'CPU-Schwelle je Programm'],
  '메모리 정리 기준': ['Memory cleanup threshold', 'メモリ整理の基準', '内存清理阈值', 'Schwelle für Speicherbereinigung'],
  '건드리지 않을 프로그램 (쉼표로, 예: obs64, game)': ['Programs to leave alone (comma-separated, e.g. obs64, game)', '触れないプログラム（カンマ区切り、例: obs64, game）', '不处理的程序（逗号分隔，例如：obs64, game）', 'Auszunehmende Programme (kommagetrennt, z. B. obs64, game)'],
  '윈도우 보호 프로그램(Defender 등)·시스템 프로그램·다른 사용자 프로그램은 건드리지 않습니다. 관리자 권한·레지스트리·서비스 변경 없음, 프로그램 강제 종료 없음.': ['Windows protection (Defender etc.), system programs and other users\' programs are never touched. No admin rights, registry or service changes, and no programs are force-closed.', 'Windowsの保護プログラム（Defender など）・システムプログラム・他のユーザーのプログラムには触れません。管理者権限・レジストリ・サービスの変更なし、プログラムの強制終了なし。', '不会触碰 Windows 防护程序（Defender 等）、系统程序和其他用户的程序。不使用管理员权限，不修改注册表和服务，不强制结束程序。', 'Windows-Schutzprogramme (Defender usw.), Systemprogramme und Programme anderer Benutzer bleiben unberührt. Keine Adminrechte, keine Registry- oder Dienständerungen, kein erzwungenes Beenden.'],
  '많이 쓰는 프로그램': ['Heaviest programs', '負荷の高いプログラム', '高占用程序', 'Programme mit hoher Last'],
  '안정화 기록': ['Stabilization log', '安定化の記録', '稳定记录', 'Stabilisierungsprotokoll'],
  '승인 대기 ({0})': ['Awaiting approval ({0})', '承認待ち（{0}）', '待批准（{0}）', 'Wartet auf Freigabe ({0})'],
  '대기 중인 요청이 없습니다': ['No pending requests', '待機中のリクエストはありません', '没有待处理的请求', 'Keine offenen Anfragen'],
  '승인': ['Approve', '承認', '批准', 'Freigeben'],
  '거절': ['Decline', '拒否', '拒绝', 'Ablehnen'],
  '새 API 업체 (정기 리서치 · 승인해야 앱에 알림)': ['New API providers (regular research · apps are notified only after approval)', '新しいAPIプロバイダー（定期リサーチ · 承認するとアプリに通知）', '新的 API 服务商（定期调研 · 批准后才通知应用）', 'Neue API-Anbieter (regelmäßige Recherche · Apps werden erst nach Freigabe benachrichtigt)'],
  '마지막 리서치: {0}': ['Last research: {0}', '最後のリサーチ: {0}', '上次调研：{0}', 'Letzte Recherche: {0}'],
  '새 업체 {0}곳': ['{0} new provider(s)', '新しいプロバイダー {0}件', '{0} 个新服务商', '{0} neue Anbieter'],
  '지금 리서치': ['Research now', '今すぐリサーチ', '立即调研', 'Jetzt recherchieren'],
  '{0}\n키 발급: {1}': ['{0}\nKey page: {1}', '{0}\nキー発行: {1}', '{0}\n密钥申请：{1}', '{0}\nSchlüsselseite: {1}'],
  '기기 ({0})': ['Devices ({0})', 'デバイス（{0}）', '设备（{0}）', 'Geräte ({0})'],
  '오프라인': ['Offline', 'オフライン', '离线', 'Offline'],
  '지금 AI: {0} · 작업 {1}개 · IP {2}': ['Current AI: {0} · {1} job(s) · IP {2}', '現在のAI: {0} · 作業 {1}件 · IP {2}', '当前 AI：{0} · 任务 {1} 个 · IP {2}', 'Aktuelle KI: {0} · {1} Aufgabe(n) · IP {2}'],
  '보냈습니다 (최대 90초 안에 실행)': ['Sent (runs within 90 seconds at most)', '送信しました（最大90秒以内に実行）', '已发送（最多 90 秒内执行）', 'Gesendet (Ausführung innerhalb von höchstens 90 Sekunden)'],
  '보낼 알림': ['Notification to send', '送信する通知', '要发送的通知', 'Zu sendender Hinweis'],
  '알림 보내기': ['Send notification', '通知を送信', '发送通知', 'Hinweis senden'],
  '새 계정 이름': ['New account name', '新しいアカウント名', '新账号名称', 'Neuer Kontoname'],
  '만들었습니다': ['Created', '作成しました', '已创建', 'Erstellt'],
  '계정 만들기': ['Create account', 'アカウントを作成', '创建账号', 'Konto erstellen'],
  '정지': ['Suspend', '停止', '停用', 'Sperren'],
  '{0} 계정을 삭제할까요?': ['Delete account {0}?', '{0} アカウントを削除しますか？', '要删除账号 {0} 吗？', 'Konto {0} löschen?'],
  '프로젝트 실행 자동 허용 (끄면 매번 승인)': ['Allow project runs automatically (off = approval each time)', 'プロジェクト実行を自動許可（オフなら毎回承認）', '自动允许项目运行（关闭则每次需批准）', 'Projektausführung automatisch erlauben (aus = jedes Mal Freigabe)'],
  '앱 업데이트 자동 (끄면 관리자가 "업데이트 시작")': ['Automatic app updates (off = the admin presses "Start update")', 'アプリ更新を自動（オフなら管理者が「更新開始」）', '应用自动更新（关闭则由管理员点击“开始更新”）', 'Automatische App-Updates (aus = Administrator drückt „Update starten“)'],
  '개인정보 허용 API: {0}': ['APIs allowed personal data: {0}', '個人情報を許可したAPI: {0}', '允许个人信息的 API：{0}', 'APIs mit erlaubten persönlichen Daten: {0}'],
  '업체 허용': ['Allow provider', 'プロバイダーを許可', '允许服务商', 'Anbieter erlauben'],
  '개인정보를 허용할 업체 id (예: claude, chatgpt, gemini)': ['Provider id to allow personal data for (e.g. claude, chatgpt, gemini)', '個人情報を許可するプロバイダーID（例: claude, chatgpt, gemini）', '允许个人信息的服务商 id（例如：claude, chatgpt, gemini）', 'Anbieter-ID, für die persönliche Daten erlaubt werden (z. B. claude, chatgpt, gemini)'],
  '터널: {0}': ['Tunnel: {0}', 'トンネル: {0}', '隧道：{0}', 'Tunnel: {0}'],
  '어디서든 접속 (공개 주소)': ['Access from anywhere (public address)', 'どこからでも接続（公開アドレス）', '随处访问（公开地址）', 'Zugriff von überall (öffentliche Adresse)'],
  '이 PC에서': ['From this PC', 'このPCから', '在本机', 'Von diesem PC'],
  '앱은 IP가 바뀌어도 ① 같은 와이파이 자동 탐색 ② 최근 주소 ③ 아래 랑데부 위치 순서로 이 관리 서버를 다시 찾습니다. 가짜 서버는 서버 ID·서명으로 걸러냅니다.': ['Even if the IP changes, apps find this admin server again via ① same Wi-Fi auto-discovery ② the last address ③ the rendezvous location below. Fake servers are filtered out by server ID and signature.', 'IPが変わっても、アプリは ① 同じWi-Fiの自動探索 ② 最近のアドレス ③ 下のランデブー場所 の順でこの管理サーバーを再検索します。偽サーバーはサーバーID・署名で除外します。', '即使 IP 变化，应用也会按 ① 同一 Wi-Fi 自动搜索 ② 最近地址 ③ 下方的会合位置 的顺序重新找到本管理服务器。伪造服务器会通过服务器 ID 和签名被过滤。', 'Auch bei geänderter IP finden Apps diesen Verwaltungsserver wieder: ① automatische Suche im selben WLAN ② letzte Adresse ③ Rendezvous-Ort unten. Gefälschte Server werden über Server-ID und Signatur aussortiert.'],
  '고정 주소 (선택 · Cloudflare 이름 있는 터널)': ['Fixed address (optional · Cloudflare named tunnel)', '固定アドレス（任意 · Cloudflare 名前付きトンネル）', '固定地址（可选 · Cloudflare 命名隧道）', 'Feste Adresse (optional · benannter Cloudflare-Tunnel)'],
  '터널 토큰': ['Tunnel token', 'トンネルトークン', '隧道令牌', 'Tunnel-Token'],
  '고정 주소 (예: https://admin.mydomain.com)': ['Fixed address (e.g. https://admin.mydomain.com)', '固定アドレス（例: https://admin.mydomain.com）', '固定地址（例如：https://admin.mydomain.com）', 'Feste Adresse (z. B. https://admin.mydomain.com)'],
  '저장 후 터널 다시 시작': ['Save and restart the tunnel', '保存してトンネルを再起動', '保存并重启隧道', 'Speichern und Tunnel neu starten'],
  '랑데부 위치 (선택 · 빠른 터널 주소가 바뀔 때 앱에 알려줌)': ['Rendezvous location (optional · tells apps when the quick tunnel address changes)', 'ランデブー場所（任意 · クイックトンネルのアドレスが変わった時にアプリへ通知）', '会合位置（可选 · 快速隧道地址变化时通知应用）', 'Rendezvous-Ort (optional · teilt Apps mit, wenn sich die Schnelltunnel-Adresse ändert)'],
  'Gist 수정 토큰 (gist 권한만)': ['Gist edit token (gist scope only)', 'Gist 編集トークン（gist 権限のみ）', 'Gist 编辑令牌（仅 gist 权限）', 'Gist-Bearbeitungstoken (nur gist-Berechtigung)'],
  '앱이 읽을 주소 (Gist raw URL)': ['Address the apps read (Gist raw URL)', 'アプリが読むアドレス（Gist raw URL）', '应用读取的地址（Gist raw URL）', 'Adresse, die Apps lesen (Gist-Raw-URL)'],
  'AI에 연결하지 못했습니다: {0}': ['Could not reach the AI: {0}', 'AIに接続できませんでした: {0}', '无法连接到 AI：{0}', 'KI nicht erreichbar: {0}'],
  '예) 계정 만들어 홍길동 비밀번호 …, 승인 대기 보여줘': ['e.g. 계정 만들어 홍길동 비밀번호 … (create account), 승인 대기 보여줘 (show pending approvals)', '例）계정 만들어 홍길동 비밀번호 …（アカウント作成）、승인 대기 보여줘（承認待ちを表示）', '例如：계정 만들어 홍길동 비밀번호 …（创建账号）、승인 대기 보여줘（显示待批准）', 'z. B. 계정 만들어 홍길동 비밀번호 … (Konto erstellen), 승인 대기 보여줘 (offene Freigaben zeigen)'],
  '{0}메모리 정리: 프로그램 {1}개 · 약 {2}GB 확보 (사용률 {3}%)': ['{0}memory cleanup: {1} programs · about {2} GB freed (usage {3}%)', '{0}メモリ整理: プログラム {1}件 · 約{2}GB確保（使用率 {3}%）', '{0}内存清理：程序 {1} 个 · 释放约 {2}GB（使用率 {3}%）', '{0}Speicherbereinigung: {1} Programme · ca. {2} GB frei (Auslastung {3} %)'],
  '자동 ': ['Automatic ', '自動', '自动', 'Automatische '],
  ' · 업데이트 배포 중': [' · update rolling out', ' · 更新を配布中', ' · 正在推送更新', ' · Update wird verteilt'],
  ' (없는 그룹)': [' (group does not exist)', '（存在しないグループ）', '（群组不存在）', ' (Gruppe existiert nicht)'],
  '실행 중 작업 모두 중지': ['Stop all running jobs', '実行中の作業をすべて停止', '停止所有运行中的任务', 'Alle laufenden Aufgaben stoppen'],
  '앱 다시 시작': ['Restart app', 'アプリを再起動', '重启应用', 'App neu starten'],
  '앱 잠금': ['Lock app', 'アプリをロック', '锁定应用', 'App sperren'],
  '잠금 해제': ['Unlock', 'ロック解除', '解锁', 'Entsperren'],
  '권한 즉시 동기화': ['Sync permissions now', '権限を今すぐ同期', '立即同步权限', 'Berechtigungen jetzt synchronisieren'],
  '설정 원격 적용': ['Apply settings remotely', '設定をリモート適用', '远程应用设置', 'Einstellungen aus der Ferne anwenden'],
  '{0} 명령을 보낼까요?': ['Send the command "{0}"?', '「{0}」コマンドを送信しますか？', '要发送“{0}”指令吗？', 'Befehl „{0}“ senden?'],
  '개인정보 허용': ['Allow personal data', '個人情報の許可', '允许个人信息', 'Persönliche Daten erlauben'],
  '프로젝트 실행': ['Project run', 'プロジェクト実行', '项目运行', 'Projektausführung'],
  '앱 업데이트': ['App update', 'アプリ更新', '应用更新', 'App-Update'],
  '아직 없음': ['none yet', 'まだありません', '暂无', 'noch keine'],
  '온라인': ['Online', 'オンライン', '在线', 'Online'],
  '다시 켜기': ['Re-enable', '再開', '重新启用', 'Wieder aktivieren'],
  '없음 (Claude Code·Gemini CLI·Codex CLI만)': ['none (only Claude Code, Gemini CLI, Codex CLI)', 'なし（Claude Code・Gemini CLI・Codex CLI のみ）', '无（仅 Claude Code·Gemini CLI·Codex CLI）', 'keine (nur Claude Code, Gemini CLI, Codex CLI)'],
  '내부망': ['local network', '内部ネットワーク', '内网', 'lokales Netz'],
  '구글 로그인 사용 중': ['Google sign-in is on', 'Googleログイン使用中', '已启用 Google 登录', 'Google-Anmeldung aktiv'],
  '변경': ['Change', '変更', '更改', 'Ändern'],
  '차단 중에는 허용할 수 없습니다': ['Cannot allow while blocked', 'ブロック中は許可できません', '屏蔽期间无法允许', 'Während der Sperre keine Freigabe möglich'],
  '신청한 그룹이 없습니다': ['The requested group does not exist', '申請したグループが存在しません', '申请的群组不存在', 'Die beantragte Gruppe existiert nicht'],
  '허용했습니다': ['Allowed', '許可しました', '已允许', 'Freigegeben'],
  '차단 해제': ['Unblock', 'ブロック解除', '解除屏蔽', 'Entsperren'],
  '차단을 풀었습니다': ['Unblocked', 'ブロックを解除しました', '已解除屏蔽', 'Entsperrt'],
  'PC의 {0} 붙여넣기': ['Paste {0} from the PC', 'PCの{0}を貼り付け', '粘贴电脑上的{0}', '{0} vom PC einfügen'],
  '이 기기에서는 구글 로그인을 아직 지원하지 않습니다': ['Google sign-in is not supported on this device yet', 'このデバイスではGoogleログインにまだ対応していません', '此设备暂不支持 Google 登录', 'Die Google-Anmeldung wird auf diesem Gerät noch nicht unterstützt'],
  '구글 로그인이 취소되었거나 실패했습니다': ['Google sign-in was cancelled or failed', 'Googleログインがキャンセルされたか失敗しました', 'Google 登录已取消或失败', 'Die Google-Anmeldung wurde abgebrochen oder ist fehlgeschlagen'],
  '{0} 계정으로 연결했습니다': ['Connected as {0}', '{0} アカウントで接続しました', '已使用账号 {0} 连接', 'Als {0} verbunden'],
  '관리자 승인을 기다리는 중입니다': ['Waiting for admin approval', '管理者の承認を待っています', '正在等待管理员批准', 'Warten auf Freigabe durch den Administrator'],
  '만료됨 — 재발급 필요': ['Expired — renew the key', '期限切れ — 再発行が必要', '已过期 — 需要重新获取', 'Abgelaufen – bitte erneuern'],
  '오늘 만료': ['Expires today', '本日期限切れ', '今天到期', 'Läuft heute ab'],
  '{0}일 후 만료': ['Expires in {0} day(s)', '{0}日後に期限切れ', '{0} 天后到期', 'Läuft in {0} Tag(en) ab'],
  '불법·부적합 기능은 추가할 수 없습니다': ['Illegal or inappropriate features cannot be added', '違法・不適切な機能は追加できません', '无法添加违法或不当的功能', 'Illegale oder unangemessene Funktionen können nicht hinzugefügt werden'],
  '전체 디자인·핵심 기능 변경은 개선 요청으로 적용되지 않습니다': ['Changes to the overall design or core features are not applied through requests', '全体デザイン・主要機能の変更は改善リクエストでは適用されません', '整体设计和核心功能的更改不通过改进建议实施', 'Änderungen am Gesamtdesign oder an Kernfunktionen werden nicht über Wünsche umgesetzt'],
  '기존 기능 삭제는 개선 요청으로 적용되지 않습니다': ['Removing existing features is not applied through requests', '既存機能の削除は改善リクエストでは適用されません', '删除现有功能不通过改进建议实施', 'Das Entfernen vorhandener Funktionen wird nicht über Wünsche umgesetzt'],
  '편의성 개선안으로 접수되었습니다': ['Received as a usability improvement', '使いやすさの改善案として受け付けました', '已作为易用性改进建议受理', 'Als Verbesserung der Bedienbarkeit aufgenommen'],
  '이 부분을 그리다 문제가 생겼습니다.\n{0}': ['Something went wrong drawing this part.\n{0}', 'この部分の表示中に問題が発生しました。\n{0}', '显示这一部分时出现问题。\n{0}', 'Beim Darstellen dieses Bereichs ist ein Problem aufgetreten.\n{0}'],
  '개인정보 전송 동의': ['Consent to send personal data', '個人情報送信の同意', '同意发送个人信息', 'Zustimmung zum Senden persönlicher Daten'],
  '{0}(으)로 개인정보({1})가 든 원문을 보냅니다. 보낼까요?\n동의하지 않으면 가려서 보냅니다.': ['The original text containing personal data ({1}) will be sent to {0}. Send it?\nIf you do not agree, it is sent masked.', '個人情報（{1}）を含む原文を {0} に送信します。送信しますか？\n同意しない場合はマスクして送信します。', '将向 {0} 发送包含个人信息（{1}）的原文。要发送吗？\n如不同意，将遮蔽后发送。', 'Der Originaltext mit persönlichen Daten ({1}) wird an {0} gesendet. Senden?\nOhne Zustimmung wird er maskiert gesendet.'],
  '가리고 보내기': ['Send masked', 'マスクして送信', '遮蔽后发送', 'Maskiert senden'],
  '원문 전송 동의': ['Agree to send original', '原文の送信に同意', '同意发送原文', 'Original senden'],
  '관리 서버를 먼저 찾아야 합니다': ['The admin server has to be found first', '先に管理サーバーを見つける必要があります', '需要先找到管理服务器', 'Zuerst muss der Verwaltungsserver gefunden werden'],
  '이 서버에 구글 로그인이 아직 설정되지 않았습니다. 관리자에게 문의하세요': ['Google sign-in is not set up on this server yet. Ask the admin', 'このサーバーにはGoogleログインがまだ設定されていません。管理者にお問い合わせください', '此服务器尚未设置 Google 登录，请联系管理员', 'Auf diesem Server ist die Google-Anmeldung noch nicht eingerichtet. Bitte den Administrator fragen'],
  '로그인 시간이 지났습니다. 다시 시도해 주세요': ['The sign-in timed out. Please try again', 'ログインがタイムアウトしました。もう一度お試しください', '登录超时，请重试', 'Zeitüberschreitung bei der Anmeldung. Bitte erneut versuchen'],
  '구글 로그인 중 문제가 생겼습니다: {0}': ['There was a problem during Google sign-in: {0}', 'Googleログイン中に問題が発生しました: {0}', 'Google 登录时出现问题：{0}', 'Problem bei der Google-Anmeldung: {0}'],
  '<p>이 창을 닫고 ROYALBOSS로 돌아가세요.</p></body>': ['<p>Close this window and return to ROYALBOSS.</p></body>', '<p>このウィンドウを閉じて ROYALBOSS に戻ってください。</p></body>', '<p>请关闭此窗口并返回 ROYALBOSS。</p></body>', '<p>Schließen Sie dieses Fenster und kehren Sie zu ROYALBOSS zurück.</p></body>'],
  '구글 로그인을 취소했습니다': ['Google sign-in was cancelled', 'Googleログインをキャンセルしました', '已取消 Google 登录', 'Google-Anmeldung abgebrochen'],
  '직접 API 키로 연결': ['Connect directly with an API key', 'APIキーで直接接続', '通过 API 密钥直接连接', 'Direkt per API-Schlüssel verbinden'],
  '이 기기는 로컬 모델 미지원 — 서버(허브) 경유 또는 직접 키 필요': ['This device cannot run local models — use the server (hub) or a direct key', 'このデバイスはローカルモデル非対応 — サーバー（ハブ）経由または直接キーが必要', '此设备不支持本地模型 — 需通过服务器（主机）或直接使用密钥', 'Dieses Gerät unterstützt keine lokalen Modelle – über den Server (Hub) oder mit direktem Schlüssel nutzen'],
  'Ollama가 실행 중이 아님 — 설치/실행 후 자동 연결': ['Ollama is not running — connects automatically once installed and started', 'Ollama が起動していません — インストール/起動後に自動接続', 'Ollama 未运行 — 安装/启动后自动连接', 'Ollama läuft nicht – verbindet sich nach Installation/Start automatisch'],
  'Qwen 모델을 받는 중 자동 연결': ['Connects automatically while the Qwen model downloads', 'Qwen モデルの取得中に自動接続', '下载 Qwen 模型期间自动连接', 'Verbindet sich automatisch, während das Qwen-Modell geladen wird'],
  'Ollama의 Qwen 모델로 연결': ['Connect with the Qwen model in Ollama', 'Ollama の Qwen モデルで接続', '通过 Ollama 中的 Qwen 模型连接', 'Mit dem Qwen-Modell in Ollama verbinden'],
  '이미 최신 버전입니다': ['Already on the latest version', 'すでに最新バージョンです', '已是最新版本', 'Bereits auf dem neuesten Stand'],
  '업데이트 서명 확인 실패: 인증된 관리자 PC의 서명이 아니어서 설치를 멈췄습니다': ['Update signature check failed: it is not signed by a verified admin PC, so the installation was stopped', '更新の署名確認に失敗: 認証済みの管理者PCの署名ではないため、インストールを中止しました', '更新签名验证失败：不是经认证的管理员电脑的签名，已停止安装', 'Signaturprüfung des Updates fehlgeschlagen: nicht von einem verifizierten Administrator-PC signiert, Installation gestoppt'],
  '관리자에게 "업데이트 시작" 승인을 요청했습니다': ['Asked the admin to approve "Start update"', '管理者に「更新開始」の承認を依頼しました', '已请求管理员批准“开始更新”', 'Freigabe „Update starten“ beim Administrator angefragt'],
  '관리자가 업데이트를 승인하지 않았습니다': ['The admin did not approve the update', '管理者が更新を承認しませんでした', '管理员未批准更新', 'Der Administrator hat das Update nicht freigegeben'],
  '설치할 새 버전이 없습니다': ['There is no new version to install', 'インストールする新しいバージョンがありません', '没有可安装的新版本', 'Keine neue Version zum Installieren'],
  'APK를 내려받습니다. 설치 화면에서 "설치"를 눌러 주세요': ['Downloading the APK. Tap "Install" on the installation screen', 'APKをダウンロードします。インストール画面で「インストール」を押してください', '正在下载 APK。请在安装界面点击“安装”', 'Die APK wird geladen. Im Installationsdialog auf „Installieren“ tippen'],
  '업데이트 파일이 없습니다: {0}': ['Update file not found: {0}', '更新ファイルがありません: {0}', '找不到更新文件：{0}', 'Update-Datei nicht gefunden: {0}'],
  '파일 확인 중 (SHA-256)…': ['Verifying the file (SHA-256)…', 'ファイルを確認中（SHA-256）…', '正在校验文件（SHA-256）…', 'Datei wird geprüft (SHA-256)…'],
  '업데이트 파일이 손상되었거나 바뀌었습니다. 설치를 멈췄습니다': ['The update file is damaged or was altered. Installation stopped', '更新ファイルが破損しているか改変されています。インストールを中止しました', '更新文件已损坏或被篡改，已停止安装', 'Die Update-Datei ist beschädigt oder wurde verändert. Installation gestoppt'],
  '아직 "{0}" 종목에 연결된 업체가 없습니다. "업데이트 검색"으로 찾거나 키를 등록해 주세요.': ['No provider is connected for "{0}" yet. Find one with "Search updates" or register a key.', '「{0}」の種類に接続されたプロバイダーがまだありません。「更新を検索」で探すか、キーを登録してください。', '“{0}”类型还没有已连接的服务商。请用“搜索更新”查找或登记密钥。', 'Für „{0}“ ist noch kein Anbieter verbunden. Über „Updates suchen“ finden oder einen Schlüssel hinterlegen.'],
  '{0}: {1} → 같은 종목 다음 업체로': ['{0}: {1} → next provider of the same type', '{0}: {1} → 同じ種類の次のプロバイダーへ', '{0}：{1} → 转到同类型的下一个服务商', '{0}: {1} → nächster Anbieter derselben Art'],
  '{0}로 생성했습니다.': ['Generated with {0}.', '{0} で生成しました。', '已使用 {0} 生成。', 'Mit {0} erzeugt.'],
  '{0}: {1} → 다음 업체로': ['{0}: {1} → next provider', '{0}: {1} → 次のプロバイダーへ', '{0}：{1} → 转到下一个服务商', '{0}: {1} → nächster Anbieter'],
  '{0} 오류: {1} → 다음 업체로': ['{0} error: {1} → next provider', '{0} エラー: {1} → 次のプロバイダーへ', '{0} 出错：{1} → 转到下一个服务商', '{0} Fehler: {1} → nächster Anbieter'],
  '"{0}" 종목 업체가 모두 한도에 걸려 있습니다. 잠시 후 다시 시도하거나 "업데이트 검색"으로 업체를 늘려 주세요.': ['All providers for "{0}" have hit their limits. Try again shortly or add providers with "Search updates".', '「{0}」の種類のプロバイダーがすべて上限に達しています。しばらくして再試行するか、「更新を検索」でプロバイダーを増やしてください。', '“{0}”类型的服务商都已达到限额。请稍后重试，或用“搜索更新”增加服务商。', 'Alle Anbieter für „{0}“ haben ihr Limit erreicht. Später erneut versuchen oder über „Updates suchen“ weitere Anbieter hinzufügen.'],
  '시도한 업체({0})가 모두 실패했습니다. 잠시 후 다시 시도해 주세요.': ['All providers tried ({0}) failed. Please try again shortly.', '試したプロバイダー（{0}）がすべて失敗しました。しばらくしてからもう一度お試しください。', '尝试的服务商（{0}）全部失败，请稍后重试。', 'Alle versuchten Anbieter ({0}) sind fehlgeschlagen. Bitte gleich noch einmal versuchen.'],
  '키 미등록 — "{0} API 연동해줘"로 무료 토큰을 먼저 넣어 주세요': ['No key — add a free token first with "{0} API 연동해줘"', 'キー未登録 — まず「{0} API 연동해줘」で無料トークンを登録してください', '未登记密钥 — 请先用“{0} API 연동해줘”添加免费令牌', 'Kein Schlüssel – zuerst mit „{0} API 연동해줘“ ein kostenloses Token hinterlegen'],
  '한도/대기({0})': ['limit/waiting ({0})', '上限/待機（{0}）', '限额/等待（{0}）', 'Limit/Wartezeit ({0})'],
  '이 업체 생성은 아직 준비 중': ['generation with this provider is not ready yet', 'このプロバイダーでの生成はまだ準備中', '该服务商的生成功能尚在准备中', 'Erzeugung mit diesem Anbieter ist noch in Vorbereitung'],
  '사용자 평가': ['user rating', 'ユーザー評価', '用户评价', 'Nutzerbewertung'],
  '일시 차단(연속 실패)': ['temporarily paused (repeated failures)', '一時停止（連続失敗）', '暂时停用（连续失败）', 'vorübergehend pausiert (wiederholte Fehler)'],
  '쿨다운': ['cooldown', 'クールダウン', '冷却中', 'Abkühlphase'],
  '데이터 지역 제한({0})': ['data region restriction ({0})', 'データ地域の制限（{0}）', '数据区域限制（{0}）', 'Datenregion eingeschränkt ({0})'],
  '하루 예산 {0}% 도달': ['daily budget at {0}%', '1日の予算が{0}%に到達', '每日预算已达 {0}%', 'Tagesbudget bei {0} %'],
  '남은 한도 {0}%': ['{0}% of the limit left', '残りの上限 {0}%', '剩余限额 {0}%', '{0} % des Limits übrig'],
  '월 예산 {0}% 도달': ['monthly budget at {0}%', '月間予算が{0}%に到達', '每月预算已达 {0}%', 'Monatsbudget bei {0} %'],
  '분당 요청 {0}/{1}': ['requests per minute {0}/{1}', '毎分リクエスト {0}/{1}', '每分钟请求 {0}/{1}', 'Anfragen pro Minute {0}/{1}'],
  '하루 하드 상한 도달(중지)': ['daily hard cap reached (stopped)', '1日のハード上限に到達（停止）', '已达每日硬上限（停止）', 'Tägliche harte Obergrenze erreicht (gestoppt)'],
  '월 하드 상한 도달(중지)': ['monthly hard cap reached (stopped)', '月間ハード上限に到達（停止）', '已达每月硬上限（停止）', 'Monatliche harte Obergrenze erreicht (gestoppt)'],
  '{0}: 건너뜀 ({1})': ['{0}: skipped ({1})', '{0}: スキップ（{1}）', '{0}：已跳过（{1}）', '{0}: übersprungen ({1})'],
  '{0}: 건너뜀 (코드 보호 — 외부 AI 차단)': ['{0}: skipped (code protection — external AI blocked)', '{0}: スキップ（コード保護 — 外部AIをブロック）', '{0}：已跳过（代码保护 — 屏蔽外部 AI）', '{0}: übersprungen (Code-Schutz – externe KI blockiert)'],
  '폴백 상한({0}개 업체 시도)에 도달해 멈췄습니다.': ['Stopped after reaching the fallback limit ({0} providers tried).', 'フォールバックの上限（{0}件のプロバイダーを試行）に達したため停止しました。', '已达到回退上限（尝试了 {0} 个服务商），已停止。', 'Gestoppt: Fallback-Grenze erreicht ({0} Anbieter versucht).'],
  '{0}: 개인정보 동의 {1}': ['{0}: personal data consent {1}', '{0}: 個人情報の同意 {1}', '{0}：个人信息同意 {1}', '{0}: Zustimmung zu persönlichen Daten {1}'],
  '{0}/{1}: 성공': ['{0}/{1}: ok', '{0}/{1}: 成功', '{0}/{1}：成功', '{0}/{1}: ok'],
  '{0}: 모델 교체 재시도 ({1}→{2})': ['{0}: retrying with another model ({1}→{2})', '{0}: モデルを替えて再試行（{1}→{2}）', '{0}：更换模型重试（{1}→{2}）', '{0}: neuer Versuch mit anderem Modell ({1}→{2})'],
  '{0}/{1}: 실패 {2} {3}': ['{0}/{1}: failed {2} {3}', '{0}/{1}: 失敗 {2} {3}', '{0}/{1}：失败 {2} {3}', '{0}/{1}: fehlgeschlagen {2} {3}'],
  '{0}: 연속 {1}회 실패 → {2}초 일시 차단(서킷)': ['{0}: {1} failures in a row → paused for {2} s (circuit breaker)', '{0}: 連続{1}回失敗 → {2}秒間一時停止（サーキット）', '{0}：连续失败 {1} 次 → 暂停 {2} 秒（熔断）', '{0}: {1} Fehler in Folge → {2} s pausiert (Schutzschalter)'],
  '로컬 AI(LM Studio 등)를 연결하거나, 관리 서버가 승인한 업체를 쓰거나, "코드 보호 꺼"라고 하세요.\n{0}': ['Connect a local AI (LM Studio, etc.), use a provider approved by the admin server, or say "코드 보호 꺼" (code protection off).\n{0}', 'ローカルAI（LM Studio など）を接続するか、管理サーバーが承認したプロバイダーを使うか、「코드 보호 꺼」（コード保護オフ）と言ってください。\n{0}', '请连接本地 AI（LM Studio 等）、使用管理服务器批准的服务商，或说“코드 보호 꺼”（关闭代码保护）。\n{0}', 'Lokale KI verbinden (LM Studio usw.), einen vom Verwaltungsserver freigegebenen Anbieter nutzen oder „코드 보호 꺼“ (Code-Schutz aus) sagen.\n{0}'],
  '{0}개 모델 확인': ['{0} model(s) found', '{0}モデルを確認', '已确认 {0} 个模型', '{0} Modell(e) gefunden'],
  '이 기능을 처리할 업체가 없습니다': ['No provider can handle this feature', 'この機能を処理できるプロバイダーがありません', '没有可处理此功能的服务商', 'Kein Anbieter kann diese Funktion übernehmen'],
  '보안: 디버거가 감지되었습니다. 키·프로젝트 실행이 잠깁니다.': ['Security: a debugger was detected. Keys and project runs are locked.', 'セキュリティ: デバッガーを検出しました。キー・プロジェクト実行をロックします。', '安全：检测到调试器。密钥和项目运行已锁定。', 'Sicherheit: Ein Debugger wurde erkannt. Schlüssel und Projektausführung sind gesperrt.'],
  '새 API 업체 {0}곳이 승인되었습니다. 키·모델 → 키 미등록 탭에서 확인하세요': ['{0} new API provider(s) approved. See Keys & Models → No key tab', '新しいAPIプロバイダー {0}件が承認されました。キー・モデル → キー未登録タブで確認してください', '已批准 {0} 个新的 API 服务商。请在 密钥·模型 → 未登记密钥 标签中查看', '{0} neue API-Anbieter freigegeben. Siehe Schlüssel & Modelle → Tab „Ohne Schlüssel“'],
  '동시 실행 한도({0}개)에 걸려 대기합니다': ['Waiting: the concurrent job limit ({0}) is reached', '同時実行の上限（{0}件）に達したため待機します', '已达同时运行上限（{0} 个），正在等待', 'Wartet: Grenze gleichzeitiger Aufgaben ({0}) erreicht'],
  '관리자 승인을 요청했습니다 ({0})': ['Asked the admin for approval ({0})', '管理者に承認を依頼しました（{0}）', '已请求管理员批准（{0}）', 'Freigabe beim Administrator angefragt ({0})'],
  '관리자가 승인하지 않아 실행하지 않았습니다': ['Not run because the admin did not approve', '管理者が承認しなかったため実行しませんでした', '管理员未批准，未执行', 'Nicht ausgeführt, da der Administrator nicht freigegeben hat'],
  '자동 복구를 {0}회 시도했지만 계속 "{1}"(으)로 막혀 중단합니다. 원인: {1}': ['Automatic recovery was tried {0} time(s) but kept getting stuck on "{1}", so it stops. Cause: {1}', '自動復旧を{0}回試みましたが「{1}」で止まり続けるため中断します。原因: {1}', '已尝试自动恢复 {0} 次，但仍卡在“{1}”，因此中止。原因：{1}', 'Automatische Wiederherstellung {0}-mal versucht, bleibt aber bei „{1}“ hängen – Abbruch. Ursache: {1}'],
  '문제 감지({0}: {1}) → 원인 분석 후 접근을 바꿔 자동 재시도 {2}/{3}': ['Problem detected ({0}: {1}) → analysing the cause and retrying with a different approach {2}/{3}', '問題を検出（{0}: {1}）→ 原因を分析し、方法を変えて自動再試行 {2}/{3}', '检测到问题（{0}：{1}）→ 分析原因后换一种方式自动重试 {2}/{3}', 'Problem erkannt ({0}: {1}) → Ursache wird analysiert, neuer Versuch mit anderem Ansatz {2}/{3}'],
  '같은 출력/동작이 반복됨(진척 없음)': ['the same output/action keeps repeating (no progress)', '同じ出力/動作の繰り返し（進捗なし）', '相同的输出/操作不断重复（没有进展）', 'dieselbe Ausgabe/Aktion wiederholt sich (kein Fortschritt)'],
  '다른 AI({0})로 바꾸고, 막혔던 단계를 건너뛰거나 더 작게 쪼개 진행합니다.': ['Switching to another AI ({0}) and skipping the stuck step or splitting it into smaller parts.', '別のAI（{0}）に切り替え、止まっていた手順を飛ばすか、より小さく分けて進めます。', '切换到其他 AI（{0}），跳过卡住的步骤或拆得更小再继续。', 'Wechsel zu einer anderen KI ({0}); der blockierte Schritt wird übersprungen oder kleiner aufgeteilt.'],
  '검색 중 문제가 있었습니다: {0}': ['There was a problem during the search: {0}', '検索中に問題が発生しました: {0}', '搜索时出现问题：{0}', 'Problem bei der Suche: {0}'],
  '{0}가 이미 설치되어 있습니다.': ['{0} is already installed.', '{0} はすでにインストールされています。', '{0} 已安装。', '{0} ist bereits installiert.'],
  'Node.js를 설치합니다 (winget)…': ['Installing Node.js (winget)…', 'Node.js をインストールします（winget）…', '正在安装 Node.js（winget）…', 'Node.js wird installiert (winget)…'],
  'Node.js 설치에 실패했습니다: {0}': ['Node.js installation failed: {0}', 'Node.js のインストールに失敗しました: {0}', 'Node.js 安装失败：{0}', 'Installation von Node.js fehlgeschlagen: {0}'],
  'Node.js 설치 완료. 새 경로를 적용합니다.': ['Node.js installed. Applying the new path.', 'Node.js のインストール完了。新しいパスを適用します。', 'Node.js 安装完成，正在应用新路径。', 'Node.js installiert. Der neue Pfad wird übernommen.'],
  '{0} 설치 중… (npm {1})': ['Installing {0}… (npm {1})', '{0} をインストール中…（npm {1}）', '正在安装 {0}…（npm {1}）', '{0} wird installiert… (npm {1})'],
  '설치 실패: {0}': ['Installation failed: {0}', 'インストール失敗: {0}', '安装失败：{0}', 'Installation fehlgeschlagen: {0}'],
  '{0} 설치 완료.': ['{0} installed.', '{0} のインストール完了。', '{0} 安装完成。', '{0} installiert.'],
  '로그인 창을 엽니다. 브라우저에서 본인 계정 승인만 눌러 주세요.': ['Opening the sign-in window. Just approve your own account in the browser.', 'ログイン画面を開きます。ブラウザーでご自身のアカウントの承認だけ押してください。', '正在打开登录窗口。请在浏览器中批准您自己的账号即可。', 'Das Anmeldefenster wird geöffnet. Im Browser nur das eigene Konto bestätigen.'],
  'Claude 사용량(5시간·7일) 감시를 켰습니다.': ['Claude usage monitoring (5-hour / 7-day) is on.', 'Claude 使用量（5時間・7日）の監視をオンにしました。', '已开启 Claude 用量（5 小时·7 天）监控。', 'Überwachung der Claude-Nutzung (5 Std. / 7 Tage) eingeschaltet.'],
  '{0} 연동 완료.': ['{0} connected.', '{0} の連携完了。', '{0} 连接完成。', '{0} verbunden.'],
  'ROYALBOSS 로그인 - {0}': ['ROYALBOSS sign-in - {0}', 'ROYALBOSS ログイン - {0}', 'ROYALBOSS 登录 - {0}', 'ROYALBOSS-Anmeldung - {0}'],
  '보안: 디버거가 감지되어 실행을 멈췄습니다.': ['Security: a debugger was detected, so the run was stopped.', 'セキュリティ: デバッガーを検出したため実行を停止しました。', '安全：检测到调试器，已停止运行。', 'Sicherheit: Debugger erkannt, Ausführung gestoppt.'],
  'Claude 사용량 {0}% → {1}로 인계': ['Claude usage {0}% → handing over to {1}', 'Claude 使用量 {0}% → {1} に引き継ぎ', 'Claude 用量 {0}% → 交给 {1}', 'Claude-Nutzung {0} % → Übergabe an {1}'],
  '{0} 실행': ['Running {0}', '{0} を実行', '运行 {0}', '{0} wird ausgeführt'],
  '사용자가 작업을 멈췄습니다': ['The user stopped the job', 'ユーザーが作業を停止しました', '用户已停止任务', 'Der Benutzer hat die Aufgabe gestoppt'],
  '{0} → {1}로 인계해 이어갑니다': ['{0} → handing over to {1} and continuing', '{0} → {1} に引き継いで続行します', '{0} → 交给 {1} 继续', '{0} → Übergabe an {1}, es geht weiter'],
  '모든 AI가 실패했습니다 (코드 {0})': ['All AIs failed (code {0})', 'すべてのAIが失敗しました（コード {0}）', '所有 AI 都失败了（代码 {0}）', 'Alle KIs sind fehlgeschlagen (Code {0})'],
  '결과: {0}': ['Result: {0}', '結果: {0}', '结果：{0}', 'Ergebnis: {0}'],
  '로그인되었습니다': ['Signed in', 'ログインしました', '登录成功', 'Angemeldet'],
  '로그인하지 못했습니다': ['Sign-in failed', 'ログインできませんでした', '登录失败', 'Anmeldung fehlgeschlagen'],
  '이 창을 닫고 ROYALBOSS로 돌아가세요.': ['Close this window and return to ROYALBOSS.', 'このウィンドウを閉じて ROYALBOSS に戻ってください。', '请关闭此窗口并返回 ROYALBOSS。', 'Schließen Sie dieses Fenster und kehren Sie zu ROYALBOSS zurück.'],
  '프로젝트 코드·개발 방식은 외부 AI로 보내지 않도록 보호 중입니다(설정에서 끌 수 있음). 로컬 AI(LM Studio 등)를 연결하거나, 관리 서버가 승인한 업체를 쓰거나, "코드 보호 꺼"라고 하세요.\n{0}': ['Project code and development methods are protected from being sent to external AIs (can be turned off in Settings). Connect a local AI (LM Studio, etc.), use a provider approved by the admin server, or say "코드 보호 꺼" (code protection off).\n{0}', 'プロジェクトのコード・開発手法は外部AIに送らないよう保護中です（設定でオフにできます）。ローカルAI（LM Studio など）を接続するか、管理サーバーが承認したプロバイダーを使うか、「코드 보호 꺼」（コード保護オフ）と言ってください。\n{0}', '项目代码和开发方式受保护，不会发送给外部 AI（可在设置中关闭）。请连接本地 AI（LM Studio 等）、使用管理服务器批准的服务商，或说“코드 보호 꺼”（关闭代码保护）。\n{0}', 'Projektcode und Entwicklungsmethoden sind vor dem Senden an externe KIs geschützt (in den Einstellungen abschaltbar). Lokale KI verbinden (LM Studio usw.), einen vom Verwaltungsserver freigegebenen Anbieter nutzen oder „코드 보호 꺼“ (Code-Schutz aus) sagen.\n{0}'],
  'Qwen 최신버전': ['Qwen (latest)', 'Qwen 最新版', 'Qwen 最新版', 'Qwen (neueste Version)'],
  '직접 API · 최신 버전': ['Direct API · latest version', '直接API · 最新バージョン', '直连 API · 最新版本', 'Direkte API · neueste Version'],
  '로컬(Ollama) · 최신 버전': ['Local (Ollama) · latest version', 'ローカル（Ollama）· 最新バージョン', '本地（Ollama）· 最新版本', 'Lokal (Ollama) · neueste Version'],
  '로컬(오프라인) · 자동 감지': ['Local (offline) · detected automatically', 'ローカル（オフライン）· 自動検出', '本地（离线）· 自动检测', 'Lokal (offline) · automatisch erkannt'],
  '꺼짐': ['Off', 'オフ', '已关闭', 'Aus'],
  'cloudflared 설치 중…': ['Installing cloudflared…', 'cloudflared をインストール中…', '正在安装 cloudflared…', 'cloudflared wird installiert…'],
  'cloudflared를 설치하지 못했습니다': ['cloudflared could not be installed', 'cloudflared をインストールできませんでした', '无法安装 cloudflared', 'cloudflared konnte nicht installiert werden'],
  '연결 중…': ['Connecting…', '接続中…', '正在连接…', 'Verbindung wird aufgebaut…'],
  '켜짐': ['On', 'オン', '已开启', 'Ein'],
  '끊김 (코드 {0}) · {1}초 뒤 다시 연결': ['Disconnected (code {0}) · reconnecting in {1} s', '切断（コード {0}）· {1}秒後に再接続', '已断开（代码 {0}）· {1} 秒后重连', 'Getrennt (Code {0}) · neue Verbindung in {1} s'],
  '처리하지 못했습니다: {0}': ['Could not do that: {0}', '処理できませんでした: {0}', '未能处理：{0}', 'Das hat nicht geklappt: {0}'],
  '예약된 정기 작업이 없습니다. 예) "매일 새 업체 리서치해줘"': ['No scheduled jobs. Example: "매일 새 업체 리서치해줘" (research new providers daily)', '予約された定期作業はありません。例）「매일 새 업체 리서치해줘」（毎日新しいプロバイダーをリサーチ）', '没有已安排的定期任务。例如：“매일 새 업체 리서치해줘”（每天调研新服务商）', 'Keine geplanten Aufgaben. Beispiel: „매일 새 업체 리서치해줘“ (täglich neue Anbieter recherchieren)'],
  '{0}. {1} · 매 {2} {3}': ['{0}. {1} · every {2} {3}', '{0}. {1} · {2}ごと {3}', '{0}. {1} · 每 {2} {3}', '{0}. {1} · alle {2} {3}'],
  '{0}번 일정이 없습니다.': ['There is no schedule #{0}.', '{0}番の予定はありません。', '没有第 {0} 号日程。', 'Es gibt keinen Plan Nr. {0}.'],
  '{0}번 일정({1})을 취소했습니다.': ['Cancelled schedule #{0} ({1}).', '{0}番の予定（{1}）をキャンセルしました。', '已取消第 {0} 号日程（{1}）。', 'Plan Nr. {0} ({1}) abgebrochen.'],
  '정기 작업을 잡았습니다: {0} · 매 {1}. "일정 보여줘"로 확인, "일정 1번 취소"로 끌 수 있어요.': ['Scheduled: {0} · every {1}. Check with "일정 보여줘" and cancel with "일정 1번 취소".', '定期作業を設定しました: {0} · {1}ごと。「일정 보여줘」で確認、「일정 1번 취소」で解除できます。', '已安排定期任务：{0} · 每 {1}。可用“일정 보여줘”查看，用“일정 1번 취소”取消。', 'Geplant: {0} · alle {1}. Mit „일정 보여줘“ prüfen, mit „일정 1번 취소“ abbrechen.'],
  '얼마나 자주 할지 알려 주세요. 예) "6시간마다", "매일", "30분마다"': ['Say how often. Examples: "6시간마다" (every 6 hours), "매일" (daily), "30분마다" (every 30 minutes)', '頻度を教えてください。例）「6시간마다」（6時間ごと）、「매일」（毎日）、「30분마다」（30分ごと）', '请告诉我频率。例如：“6시간마다”（每 6 小时）、“매일”（每天）、“30분마다”（每 30 分钟）', 'Bitte die Häufigkeit nennen. Beispiele: „6시간마다“ (alle 6 Stunden), „매일“ (täglich), „30분마다“ (alle 30 Minuten)'],
  '{0} 계정을 만들었습니다. 기본 권한: 개인정보 차단, 프로젝트 실행은 매번 승인, 앱 업데이트는 관리자 시작.': ['Account {0} created. Default permissions: personal data blocked, project runs need approval each time, app updates are started by the admin.', '{0} アカウントを作成しました。既定の権限: 個人情報はブロック、プロジェクト実行は毎回承認、アプリ更新は管理者が開始。', '已创建账号 {0}。默认权限：屏蔽个人信息，项目运行每次需批准，应用更新由管理员启动。', 'Konto {0} erstellt. Standardrechte: persönliche Daten gesperrt, Projektausführung jeweils mit Freigabe, App-Updates startet der Administrator.'],
  '승인 대기 중인 요청이 없습니다.': ['No requests are awaiting approval.', '承認待ちのリクエストはありません。', '没有待批准的请求。', 'Keine Anfragen warten auf Freigabe.'],
  '{0}번 요청이 없습니다.': ['There is no request #{0}.', '{0}番のリクエストはありません。', '没有第 {0} 号请求。', 'Es gibt keine Anfrage Nr. {0}.'],
  '{0}번 {1} 요청을 {2}했습니다.': ['Request #{0} ({1}): {2}.', '{0}番の {1} リクエストを{2}しました。', '第 {0} 号 {1} 请求已{2}。', 'Anfrage Nr. {0} ({1}): {2}.'],
  '{0}건을 모두 승인했습니다.': ['Approved all {0}.', '{0}件をすべて承認しました。', '已全部批准 {0} 项。', 'Alle {0} freigegeben.'],
  '새로 발견된 업체가 없습니다.': ['No new providers were found.', '新しく見つかったプロバイダーはありません。', '没有发现新的服务商。', 'Keine neuen Anbieter gefunden.'],
  '새 업체 {0}곳을 찾았습니다. "새 업체 보여줘"로 확인하고 승인하세요.': ['Found {0} new provider(s). Review them with "새 업체 보여줘" and approve.', '新しいプロバイダー {0}件を見つけました。「새 업체 보여줘」で確認して承認してください。', '找到 {0} 个新服务商。请用“새 업체 보여줘”查看并批准。', '{0} neue Anbieter gefunden. Mit „새 업체 보여줘“ ansehen und freigeben.'],
  '{0}곳을 승인했습니다. 앱의 "키 미등록" 탭에 알림이 뜹니다.': ['Approved {0}. Apps show a notice on the "No key" tab.', '{0}件を承認しました。アプリの「キー未登録」タブに通知が表示されます。', '已批准 {0} 个。应用的“未登记密钥”标签会显示通知。', '{0} freigegeben. Apps zeigen einen Hinweis im Tab „Ohne Schlüssel“.'],
  '승인을 기다리는 새 업체가 없습니다.': ['No new providers are awaiting approval.', '承認待ちの新しいプロバイダーはありません。', '没有等待批准的新服务商。', 'Keine neuen Anbieter warten auf Freigabe.'],
  '{0}을(를) {1}했습니다.': ['{0}: {1}.', '{0} を{1}しました。', '{0} 已{1}。', '{0}: {1}.'],
  '연결된 기기가 없습니다.': ['No devices are connected.', '接続されたデバイスはありません。', '没有已连接的设备。', 'Keine Geräte verbunden.'],
  '· {0} ({1}) {2} v{3} · 마지막 {4} · 작업 {5}': ['· {0} ({1}) {2} v{3} · last seen {4} · jobs {5}', '· {0}（{1}）{2} v{3} · 最終 {4} · 作業 {5}', '· {0}（{1}）{2} v{3} · 最后 {4} · 任务 {5}', '· {0} ({1}) {2} v{3} · zuletzt {4} · Aufgaben {5}'],
  '{0}에 "{1}" 명령을 보냈습니다 (다음 연락 때 실행, 최대 90초).': ['Sent "{1}" to {0} (runs at its next check-in, within 90 seconds).', '{0} に「{1}」コマンドを送信しました（次の通信時に実行、最大90秒）。', '已向 {0} 发送“{1}”指令（下次联络时执行，最多 90 秒）。', '„{1}“ an {0} gesendet (Ausführung beim nächsten Kontakt, höchstens 90 Sekunden).'],
  '{0} 계정을 삭제했습니다.': ['Account {0} deleted.', '{0} アカウントを削除しました。', '已删除账号 {0}。', 'Konto {0} gelöscht.'],
  '어느 업체인지 알려 주세요. 예) {0} 개인정보 claude 허용': ['Say which provider. Example: {0} 개인정보 claude 허용', 'どのプロバイダーか教えてください。例）{0} 개인정보 claude 허용', '请说明是哪个服务商。例如：{0} 개인정보 claude 허용', 'Bitte den Anbieter nennen. Beispiel: {0} 개인정보 claude 허용'],
  '{0}: {1}에 개인정보 {2}.': ['{0}: personal data for {1} – {2}.', '{0}: {1} への個人情報を{2}。', '{0}：对 {1} 的个人信息 {2}。', '{0}: persönliche Daten für {1} – {2}.'],
  '{0}: 프로젝트 실행 {1}.': ['{0}: project runs – {1}.', '{0}: プロジェクト実行 {1}。', '{0}：项目运行 {1}。', '{0}: Projektausführung – {1}.'],
  '{0}: 앱 업데이트 {1}.': ['{0}: app updates – {1}.', '{0}: アプリ更新 {1}。', '{0}：应用更新 {1}。', '{0}: App-Updates – {1}.'],
  '{0} 계정을 정지했습니다.': ['Account {0} suspended.', '{0} アカウントを停止しました。', '已停用账号 {0}。', 'Konto {0} gesperrt.'],
  '{0} 계정을 다시 켰습니다.': ['Account {0} re-enabled.', '{0} アカウントを再開しました。', '已重新启用账号 {0}。', 'Konto {0} wieder aktiviert.'],
  '개선 요청이 없습니다.': ['There are no requests.', '改善リクエストはありません。', '没有改进建议。', 'Es gibt keine Wünsche.'],
  '새 업체·기능 리서치': ['New provider & feature research', '新しいプロバイダー・機能のリサーチ', '新服务商与功能调研', 'Recherche neuer Anbieter und Funktionen'],
  '업데이트 점검': ['Update check', '更新の点検', '更新检查', 'Update-Prüfung'],
  '업체 스카우팅': ['Provider scouting', 'プロバイダーのスカウト', '服务商搜寻', 'Anbieter-Scouting'],
  '{0}일': ['{0} day(s)', '{0}日', '{0} 天', '{0} Tag(e)'],
  '{0}시간': ['{0} hour(s)', '{0}時間', '{0} 小时', '{0} Std.'],
  '관리자 신원(루트 CA) 생성: {0}': ['Admin identity (root CA) created: {0}', '管理者ID（ルートCA）を生成: {0}', '已生成管理员身份（根 CA）：{0}', 'Administrator-Identität (Root-CA) erstellt: {0}'],
  '관리자 PC 인증서 발급: {0} ({1})': ['Admin PC certificate issued: {0} ({1})', '管理者PCの証明書を発行: {0}（{1}）', '已签发管理员电脑证书：{0}（{1}）', 'Zertifikat für Administrator-PC ausgestellt: {0} ({1})'],
  '관리자 PC {0}: {1}': ['Admin PC {0}: {1}', '管理者PC {0}: {1}', '管理员电脑 {0}：{1}', 'Administrator-PC {0}: {1}'],
  '업데이트 서명: {0} (v{1})': ['Update signed: {0} (v{1})', '更新に署名: {0}（v{1}）', '更新签名：{0}（v{1}）', 'Update signiert: {0} (v{1})'],
  '서명 완료: {0} — 발급자 {1}': ['Signed: {0} — issuer {1}', '署名完了: {0} — 発行者 {1}', '签名完成：{0} — 签发者 {1}', 'Signiert: {0} – Aussteller {1}'],
  '업데이트 정책 변경: {0}': ['Update policy changed: {0}', '更新ポリシーを変更: {0}', '更新策略已更改：{0}', 'Update-Richtlinie geändert: {0}'],
  '자동 업데이트 정책이 꺼져 있습니다(수동).': ['The automatic update policy is off (manual).', '自動更新ポリシーはオフです（手動）。', '自动更新策略已关闭（手动）。', 'Die Richtlinie für automatische Updates ist aus (manuell).'],
  '대상({0})이 정책 범위가 아님(정책={1}).': ['Target ({0}) is outside the policy scope (policy={1}).', '対象（{0}）がポリシーの範囲外（ポリシー={1}）。', '目标（{0}）不在策略范围内（策略={1}）。', 'Ziel ({0}) liegt außerhalb der Richtlinie (Richtlinie={1}).'],
  '이 업데이트는 그룹({0}) 전용입니다(내 그룹={1}).': ['This update is for group ({0}) only (my group={1}).', 'この更新はグループ（{0}）専用です（自分のグループ={1}）。', '此更新仅适用于群组（{0}）（我的群组={1}）。', 'Dieses Update gilt nur für Gruppe ({0}) (meine Gruppe={1}).'],
  '최소 적용 빌드({0}) 미만.': ['Below the minimum build ({0}).', '最小適用ビルド（{0}）未満。', '低于最低适用版本号（{0}）。', 'Unter dem Mindest-Build ({0}).'],
  '허용 시간대({0}~{1}시) 밖(현재 {2}시).': ['Outside the allowed hours ({0}–{1}h; now {2}h).', '許可時間帯（{0}〜{1}時）外（現在 {2}時）。', '不在允许时段（{0}~{1} 点）内（当前 {2} 点）。', 'Außerhalb des erlaubten Zeitfensters ({0}–{1} Uhr; jetzt {2} Uhr).'],
  '자동 적용 허용': ['Automatic install allowed', '自動適用を許可', '允许自动应用', 'Automatische Installation erlaubt'],
  '적용 가능(수동 실행)': ['Can be installed (manual run)', '適用可能（手動実行）', '可应用（手动执行）', 'Installierbar (manueller Start)'],
  '일정 추가: {0} 매 {1}분 {2}': ['Schedule added: {0} every {1} min {2}', '予定を追加: {0} {1}分ごと {2}', '已添加日程：{0} 每 {1} 分钟 {2}', 'Plan hinzugefügt: {0} alle {1} Min. {2}'],
  '일정 취소: {0}': ['Schedule cancelled: {0}', '予定をキャンセル: {0}', '已取消日程：{0}', 'Plan abgebrochen: {0}'],
  '새 API 업체 {0}곳 발견 (승인 대기)': ['{0} new API provider(s) found (awaiting approval)', '新しいAPIプロバイダー {0}件を発見（承認待ち）', '发现 {0} 个新的 API 服务商（待批准）', '{0} neue API-Anbieter gefunden (warten auf Freigabe)'],
  '새 업체 {0}: {1}': ['New provider {0}: {1}', '新しいプロバイダー {0}: {1}', '新服务商 {0}：{1}', 'Neuer Anbieter {0}: {1}'],
  '개선 요청 접수': ['Request received', '改善リクエストを受付', '已收到改进建议', 'Wunsch eingegangen'],
  '개선 요청 {0}': ['Request {0}', '改善リクエスト {0}', '改进建议 {0}', 'Wunsch {0}'],
  '공개 주소 변경: {0}{1}': ['Public address changed: {0}{1}', '公開アドレスを変更: {0}{1}', '公开地址已更改：{0}{1}', 'Öffentliche Adresse geändert: {0}{1}'],
  '원격 명령: {0} → {1} {2}': ['Remote command: {0} → {1} {2}', 'リモートコマンド: {0} → {1} {2}', '远程指令：{0} → {1} {2}', 'Fernbefehl: {0} → {1} {2}'],
  '관리자 설정': ['Admin setup', '管理者設定', '管理员设置', 'Administrator eingerichtet'],
  '계정 생성: {0} (인증 {1}{2})': ['Account created: {0} (auth {1}{2})', 'アカウント作成: {0}（認証 {1}{2}）', '已创建账号：{0}（认证 {1}{2}）', 'Konto erstellt: {0} (Anmeldung {1}{2})'],
  '인증 방식 변경: {0} → {1}{2}': ['Auth method changed: {0} → {1}{2}', '認証方式を変更: {0} → {1}{2}', '认证方式已更改：{0} → {1}{2}', 'Anmeldeverfahren geändert: {0} → {1}{2}'],
  '계정 삭제: {0}': ['Account deleted: {0}', 'アカウント削除: {0}', '已删除账号：{0}', 'Konto gelöscht: {0}'],
  '권한 변경: {0}.{1} = {2}': ['Permission changed: {0}.{1} = {2}', '権限を変更: {0}.{1} = {2}', '权限已更改：{0}.{1} = {2}', 'Berechtigung geändert: {0}.{1} = {2}'],
  '개인정보 {0}: {1} → {2}': ['Personal data {0}: {1} → {2}', '個人情報 {0}: {1} → {2}', '个人信息 {0}：{1} → {2}', 'Persönliche Daten {0}: {1} → {2}'],
  '승인 요청: {0} {1}': ['Approval requested: {0} {1}', '承認リクエスト: {0} {1}', '批准请求：{0} {1}', 'Freigabe angefragt: {0} {1}'],
  '구글 로그인 설정 변경': ['Google sign-in settings changed', 'Googleログイン設定を変更', 'Google 登录设置已更改', 'Einstellungen der Google-Anmeldung geändert'],
  'Qwen 최신 태그: {0}': ['Latest Qwen tag: {0}', 'Qwen 最新タグ: {0}', 'Qwen 最新标签：{0}', 'Neuestes Qwen-Tag: {0}'],
  '구글 멤버 접속 계정 생성': ['Access account created for Google member', 'Googleメンバー用の接続アカウントを作成', '已为 Google 成员创建接入账号', 'Zugangskonto für Google-Mitglied erstellt'],
  '그룹 생성: {0}': ['Group created: {0}', 'グループ作成: {0}', '已创建群组：{0}', 'Gruppe erstellt: {0}'],
  '그룹 삭제: {0}': ['Group deleted: {0}', 'グループ削除: {0}', '已删除群组：{0}', 'Gruppe gelöscht: {0}'],
  '그룹 가입 신청: {0} ({1})': ['Group application: {0} ({1})', 'グループ参加申請: {0}（{1}）', '群组加入申请：{0}（{1}）', 'Gruppenantrag: {0} ({1})'],
  '계정 또는 비밀번호가 틀렸습니다': ['Wrong account or password', 'アカウントまたはパスワードが違います', '账号或密码错误', 'Konto oder Passwort falsch'],
  '2단계 코드가 필요합니다': ['A two-step code is required', '2段階コードが必要です', '需要两步验证码', 'Ein Zwei-Faktor-Code ist erforderlich'],
  '2단계 코드가 틀렸습니다': ['The two-step code is wrong', '2段階コードが違います', '两步验证码错误', 'Der Zwei-Faktor-Code ist falsch'],
  '앱 로그인 ({0})': ['App sign-in ({0})', 'アプリログイン（{0}）', '应用登录（{0}）', 'App-Anmeldung ({0})'],
  '구글 로그인 확인에 실패했습니다': ['Google sign-in could not be verified', 'Googleログインの確認に失敗しました', 'Google 登录验证失败', 'Die Google-Anmeldung konnte nicht bestätigt werden'],
  '기기 정보가 없어 신청할 수 없습니다': ['Cannot apply without device information', 'デバイス情報がないため申請できません', '缺少设备信息，无法申请', 'Ohne Geräteinformationen ist kein Antrag möglich'],
  '이 주소에서 대기 중인 신청이 너무 많습니다. 관리자가 처리한 뒤 다시 신청하세요': ['Too many applications are waiting from this address. Apply again after the admin has handled them', 'このアドレスからの待機中の申請が多すぎます。管理者が処理した後に再度申請してください', '来自此地址的待处理申请过多。请在管理员处理后再申请', 'Von dieser Adresse warten zu viele Anträge. Bitte erneut beantragen, nachdem der Administrator sie bearbeitet hat'],
  '그런 이름의 그룹이 없습니다': ['There is no group with that name', 'その名前のグループはありません', '没有这个名称的群组', 'Es gibt keine Gruppe mit diesem Namen'],
  '로그인이 필요합니다': ['Sign-in required', 'ログインが必要です', '需要登录', 'Anmeldung erforderlich'],
  '내용을 1~4000자로 적어 주세요': ['Write between 1 and 4000 characters', '内容を1〜4000文字で入力してください', '请填写 1~4000 个字符', 'Bitte 1 bis 4000 Zeichen eingeben'],
  '없는 주소': ['Unknown address', '存在しないアドレス', '地址不存在', 'Unbekannte Adresse'],
  '잠시 후 다시 시도하세요': ['Try again shortly', 'しばらくしてからもう一度お試しください', '请稍后重试', 'Bitte gleich noch einmal versuchen'],
  '관리자 로그인 실패 ({0})': ['Admin sign-in failed ({0})', '管理者ログイン失敗（{0}）', '管理员登录失败（{0}）', 'Administrator-Anmeldung fehlgeschlagen ({0})'],
  '비밀번호 또는 2단계 코드가 틀렸습니다': ['Wrong password or two-step code', 'パスワードまたは2段階コードが違います', '密码或两步验证码错误', 'Passwort oder Zwei-Faktor-Code falsch'],
  '관리자 로그인 ({0})': ['Admin sign-in ({0})', '管理者ログイン（{0}）', '管理员登录（{0}）', 'Administrator-Anmeldung ({0})'],
  '관리자 로그인이 필요합니다': ['Admin sign-in required', '管理者ログインが必要です', '需要管理员登录', 'Administrator-Anmeldung erforderlich'],
  '랑데부 위치 설정': ['Rendezvous location set', 'ランデブー場所を設定', '已设置会合位置', 'Rendezvous-Ort festgelegt'],
  '새 요청': ['New', '新規', '新建议', 'Neu'],
  '확인함': ['Seen', '確認済み', '已查看', 'Gesehen'],
  '이렇게 말하면 됩니다.\n· 계정 만들어 홍길동 비밀번호 abcd1234\n· 홍길동 개인정보 claude 허용 / 차단\n· 홍길동 프로젝트 실행 자동 허용 / 매번 승인\n· 홍길동 업데이트 자동 / 관리자 시작 · 홍길동 정지 / 다시 켜기 · 홍길동 계정 삭제\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소\n· 기기 목록 · PC이름 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘': ['Say it like this (commands are recognized in Korean; NAME is an account name, the meaning is in brackets).\n· 계정 만들어 NAME 비밀번호 abcd1234 (create account)\n· NAME 개인정보 claude 허용 / 차단 (allow / block personal data for a provider)\n· NAME 프로젝트 실행 자동 허용 / 매번 승인 (project runs: automatic / approve each time)\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제 (updates auto / admin · suspend / re-enable · delete)\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인 (show pending · approve #1 · decline #2 · approve all)\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인 (research / show / approve new providers)\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소 (schedules)\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작 (devices: stop jobs / lock / unlock / start update / restart)\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘 (requests · address · logs)', '次のように言ってください（コマンドは韓国語で認識されます。NAME はアカウント名、かっこ内は意味）。\n· 계정 만들어 NAME 비밀번호 abcd1234（アカウント作成）\n· NAME 개인정보 claude 허용 / 차단（プロバイダーへの個人情報を許可 / ブロック）\n· NAME 프로젝트 실행 자동 허용 / 매번 승인（プロジェクト実行: 自動 / 毎回承認）\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제（更新 自動 / 管理者 · 停止 / 再開 · 削除）\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인（承認待ちを表示 · 1番を承認 · 2番を拒否 · すべて承認）\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인（新しいプロバイダーのリサーチ / 表示 / 承認）\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소（予定）\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작（デバイス: 作業停止 / ロック / 解除 / 更新開始 / 再起動）\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘（リクエスト · アドレス · ログ）', '请这样说（指令以韩语识别，NAME 为账号名，括号内为含义）。\n· 계정 만들어 NAME 비밀번호 abcd1234（创建账号）\n· NAME 개인정보 claude 허용 / 차단（允许 / 屏蔽对某服务商的个人信息）\n· NAME 프로젝트 실행 자동 허용 / 매번 승인（项目运行：自动 / 每次批准）\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제（更新 自动 / 管理员 · 停用 / 启用 · 删除）\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인（显示待批准 · 批准 1 号 · 拒绝 2 号 · 全部批准）\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인（调研 / 显示 / 批准新服务商）\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소（日程）\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작（设备：停止任务 / 锁定 / 解锁 / 开始更新 / 重启）\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘（建议 · 地址 · 日志）', 'So geht es (Befehle werden auf Koreanisch erkannt; NAME ist ein Kontoname, die Bedeutung steht in Klammern).\n· 계정 만들어 NAME 비밀번호 abcd1234 (Konto erstellen)\n· NAME 개인정보 claude 허용 / 차단 (persönliche Daten für einen Anbieter erlauben / sperren)\n· NAME 프로젝트 실행 자동 허용 / 매번 승인 (Projektausführung: automatisch / jedes Mal freigeben)\n· NAME 업데이트 자동 / 관리자 시작 · NAME 정지 / 다시 켜기 · NAME 계정 삭제 (Updates automatisch / Administrator · sperren / aktivieren · löschen)\n· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인 (offene Freigaben zeigen · Nr. 1 freigeben · Nr. 2 ablehnen · alle freigeben)\n· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인 (neue Anbieter recherchieren / zeigen / freigeben)\n· 매일 새 업체 리서치해줘 · 6시간마다 업데이트 점검 잡아줘 · 일정 보여줘 · 일정 1번 취소 (Zeitpläne)\n· 기기 목록 · PC-NAME 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작 (Geräte: Aufgaben stoppen / sperren / entsperren / Update starten / neu starten)\n· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘 (Wünsche · Adresse · Protokoll)'],
  '관리자 "업데이트 시작" 승인 필요.': ['Needs the admin to approve "Start update".', '管理者の「更新開始」承認が必要です。', '需要管理员批准“开始更新”。', 'Freigabe „Update starten“ durch den Administrator erforderlich.'],
  '폐기': ['revoked', '失効', '吊销', 'widerrufen'],
  '복구': ['restored', '復旧', '恢复', 'wiederhergestellt'],
  ' (랑데부 갱신)': [' (rendezvous updated)', '（ランデブー更新）', '（已更新会合位置）', ' (Rendezvous aktualisiert)'],
  ', {0}일마다 재인증': [', re-auth every {0} day(s)', '、{0}日ごとに再認証', '，每 {0} 天重新认证', ', erneute Anmeldung alle {0} Tage'],
  ', 재인증 {0}일': [', re-auth {0} day(s)', '、再認証 {0}日', '，重新认证 {0} 天', ', erneute Anmeldung {0} Tage'],
  '한도 도달': ['limit reached', '上限に到達', '已达限额', 'Limit erreicht'],
  '오류(코드 {0})': ['error (code {0})', 'エラー（コード {0}）', '错误（代码 {0}）', 'Fehler (Code {0})'],
  '승인 → 원문 전송': ['approved → original sent', '承認 → 原文を送信', '已同意 → 发送原文', 'erteilt → Original gesendet'],
  '없음 → 가림': ['none → masked', 'なし → マスク', '未同意 → 遮蔽', 'keine → maskiert'],
  '실패': ['failed', '失敗', '失败', 'fehlgeschlagen'],
  '무한루프': ['endless loop', '無限ループ', '死循环', 'Endlosschleife'],
  '반복 실패': ['repeated failure', '繰り返し失敗', '反复失败', 'wiederholter Fehler'],
  '프로젝트가 없습니다': ['Project not found', 'プロジェクトがありません', '没有该项目', 'Projekt nicht gefunden'],
  '이 PC는 루트 CA가 아닙니다 (루트 개인키 없음)': ['This PC is not the root CA (no root private key)', 'このPCはルートCAではありません（ルート秘密鍵なし）', '此电脑不是根 CA（没有根私钥）', 'Dieser PC ist nicht die Root-CA (kein privater Root-Schlüssel)'],
  '분당 호출 상한({0})에 도달해 멈췄습니다. 잠시 후 다시 시도하세요.': ['Stopped: the per-minute call limit ({0}) was reached. Try again shortly.', '毎分の呼び出し上限（{0}）に達したため停止しました。しばらくしてからもう一度お試しください。', '已达到每分钟调用上限（{0}），已停止。请稍后重试。', 'Gestoppt: Aufruflimit pro Minute ({0}) erreicht. Bitte gleich noch einmal versuchen.'],
  '세션 호출 상한({0})에 도달해 멈췄습니다(루프 방지). 새 작업으로 초기화하세요.': ['Stopped: the per-session call limit ({0}) was reached (loop guard). Start a new job to reset it.', 'セッションの呼び出し上限（{0}）に達したため停止しました（ループ防止）。新しい作業でリセットしてください。', '已达到会话调用上限（{0}），已停止（防止循环）。请开始新任务以重置。', 'Gestoppt: Aufruflimit pro Sitzung ({0}) erreicht (Schleifenschutz). Mit einer neuen Aufgabe zurücksetzen.'],
  '예산 하드 상한에 걸려 사용 가능한 AI를 모두 멈췄습니다. 설정에서 상한을 조정하거나 내일 다시 시도하세요.\n{0}': ['All available AIs were stopped by the hard budget cap. Adjust the cap in Settings or try again tomorrow.\n{0}', '予算のハード上限により、利用可能なAIをすべて停止しました。設定で上限を調整するか、明日もう一度お試しください。\n{0}', '因预算硬上限，所有可用 AI 均已停止。请在设置中调整上限或明天再试。\n{0}', 'Alle verfügbaren KIs wurden durch die harte Budgetgrenze gestoppt. Grenze in den Einstellungen anpassen oder morgen erneut versuchen.\n{0}'],
  '사용 가능한 AI가 없습니다.\n{0}': ['No AI is available.\n{0}', '利用可能なAIがありません。\n{0}', '没有可用的 AI。\n{0}', 'Keine KI verfügbar.\n{0}'],
  '시간 초과': ['timed out', 'タイムアウト', '超时', 'Zeitüberschreitung'],
  '빈 응답(내용 없음) — 다음 AI로 인계': ['empty response — handing over to the next AI', '空の応答（内容なし）— 次のAIに引き継ぎ', '空响应（无内容）— 交给下一个 AI', 'leere Antwort – Übergabe an die nächste KI'],
  '이 관리 서버의 신원 키가 기존에 신뢰한 키와 다릅니다. 가짜 서버일 수 있어 연결을 멈췄습니다.': ['This admin server\'s identity key differs from the one trusted before. It may be a fake server, so the connection was stopped.', 'この管理サーバーのIDキーが、これまで信頼していたキーと異なります。偽サーバーの可能性があるため接続を中止しました。', '此管理服务器的身份密钥与之前信任的不同。可能是伪造服务器，已停止连接。', 'Der Identitätsschlüssel dieses Verwaltungsservers weicht vom bisher vertrauten ab. Es könnte ein gefälschter Server sein – Verbindung gestoppt.'],
  '관리 서버에 연결된 계정이 없습니다. 설정 → 관리 서버에서 로그인하세요.': ['No account is connected to the admin server. Sign in under Settings → Admin server.', '管理サーバーに接続されたアカウントがありません。設定 → 管理サーバーでログインしてください。', '没有连接到管理服务器的账号。请在 设置 → 管理服务器 中登录。', 'Kein Konto mit dem Verwaltungsserver verbunden. Unter Einstellungen → Verwaltungsserver anmelden.'],
  '그룹 이름을 입력해 주세요': ['Enter the group name', 'グループ名を入力してください', '请输入群组名称', 'Bitte den Gruppennamen eingeben'],
  '"{0}" 그룹이 있는 서버를 같은 네트워크에서 찾지 못했습니다. 그룹 이름을 확인하거나 설정에 서버 주소를 넣어 주세요': ['No server with the group "{0}" was found on this network. Check the group name or enter the server address in Settings', '「{0}」グループのあるサーバーが同じネットワーク内で見つかりませんでした。グループ名を確認するか、設定にサーバーアドレスを入力してください', '在同一网络中未找到包含“{0}”群组的服务器。请检查群组名称，或在设置中填写服务器地址', 'Im Netzwerk wurde kein Server mit der Gruppe „{0}“ gefunden. Gruppennamen prüfen oder die Serveradresse in den Einstellungen eintragen'],
  '모르는 명령 {0}': ['Unknown command {0}', '不明なコマンド {0}', '未知指令 {0}', 'Unbekannter Befehl {0}'],
  'version.json 이 없습니다: {0}': ['version.json not found: {0}', 'version.json がありません: {0}', '找不到 version.json：{0}', 'version.json nicht gefunden: {0}'],
  '대기 중인 업체가 아닙니다: {0}': ['Not a pending provider: {0}', '待機中のプロバイダーではありません: {0}', '不是待批准的服务商：{0}', 'Kein wartender Anbieter: {0}'],
  '요청이 없습니다': ['No such request', 'リクエストがありません', '没有该请求', 'Anfrage nicht vorhanden'],
  '모르는 상태': ['Unknown status', '不明な状態', '未知状态', 'Unbekannter Status'],
  '모르는 명령: {0}': ['Unknown command: {0}', '不明なコマンド: {0}', '未知指令：{0}', 'Unbekannter Befehl: {0}'],
  '이미 있거나 잘못된 계정 이름입니다': ['The account name already exists or is invalid', 'すでに存在するか、無効なアカウント名です', '账号名称已存在或无效', 'Der Kontoname existiert bereits oder ist ungültig'],
  '계정이 없습니다: {0}': ['Account not found: {0}', 'アカウントがありません: {0}', '账号不存在：{0}', 'Konto nicht gefunden: {0}'],
  '관리자 툴에서 구글 로그인(클라이언트 ID)을 먼저 설정해야 합니다': ['Google sign-in (client ID) has to be set up in the admin tool first', '先に管理ツールでGoogleログイン（クライアントID）を設定する必要があります', '需要先在管理工具中设置 Google 登录（客户端 ID）', 'Die Google-Anmeldung (Client-ID) muss zuerst im Verwaltungsprogramm eingerichtet werden'],
  '허용되지 않는 로그인 경로입니다': ['This sign-in route is not allowed', '許可されていないログイン経路です', '不允许的登录途径', 'Dieser Anmeldeweg ist nicht erlaubt'],
  '그룹 이름을 입력하세요': ['Enter a group name', 'グループ名を入力してください', '请输入群组名称', 'Bitte einen Gruppennamen eingeben'],
  '신청한 그룹({0})이 없습니다. 그룹을 먼저 만드세요': ['The requested group ({0}) does not exist. Create the group first', '申請されたグループ（{0}）がありません。先にグループを作成してください', '申请的群组（{0}）不存在。请先创建群组', 'Die beantragte Gruppe ({0}) existiert nicht. Bitte zuerst die Gruppe anlegen'],
  '클라이언트 로그': ['Client logs', 'クライアントログ', '客户端日志', 'Client-Protokolle'],
  '기록이 없습니다': ['No such record', '記録がありません', '没有该记录', 'Kein Eintrag vorhanden'],
  '클라이언트 로그 {0}: {1}': ['Client log {0}: {1}', 'クライアントログ {0}: {1}', '客户端日志 {0}：{1}', 'Client-Protokoll {0}: {1}'],
  'Ollama 공유 {0}': ['Ollama sharing {0}', 'Ollama共有 {0}', 'Ollama 共享 {0}', 'Ollama-Freigabe {0}'],
  '켬': ['on', 'オン', '开', 'an'],
  '끔': ['off', 'オフ', '关', 'aus'],
  '공유 중인 Ollama가 없습니다': ['No shared Ollama available', '共有中のOllamaがありません', '没有共享的 Ollama', 'Kein freigegebenes Ollama vorhanden'],
  'Ollama가 응답하지 않습니다': ['Ollama is not responding', 'Ollamaが応答しません', 'Ollama 没有响应', 'Ollama antwortet nicht'],
  '패치 후 재발 없음': ['No recurrence after patch', 'パッチ後の再発なし', '补丁后未再出现', 'Nach Patch nicht mehr aufgetreten'],
  '재발': ['Recurred', '再発', '再次出现', 'Erneut aufgetreten'],
  '클라이언트 로그 ({0})': ['Client logs ({0})', 'クライアントログ ({0})', '客户端日志（{0}）', 'Client-Protokolle ({0})'],
  '클라이언트의 정지·멈춤·오류가 자동으로 모입니다. 다음 패치 대기열 {0}건 · 접속한 최신 클라이언트 빌드 {1}': ['Client crashes, freezes and errors are collected automatically. Next patch queue: {0} · newest connected client build: {1}', 'クライアントの停止・フリーズ・エラーが自動で集まります。次のパッチ待ち {0}件 · 接続中の最新クライアントビルド {1}', '客户端的崩溃、卡死和错误会自动汇总。下次补丁队列 {0} 项 · 已连接的最新客户端版本号 {1}', 'Abstürze, Hänger und Fehler der Clients werden automatisch gesammelt. Nächste Patch-Warteschlange: {0} · neuester verbundener Client-Build: {1}'],
  '아직 보고된 문제가 없습니다': ['No problems reported yet', 'まだ報告された問題はありません', '尚无上报的问题', 'Noch keine Probleme gemeldet'],
  '{0}회 · 기기 {1}대 · 빌드 {2}~{3}': ['{0} times · {1} devices · builds {2}–{3}', '{0}回 · 端末{1}台 · ビルド {2}〜{3}', '{0} 次 · {1} 台设备 · 版本号 {2}~{3}', '{0}-mal · {1} Geräte · Builds {2}–{3}'],
  '버전 {0} · 마지막 {1}': ['Version {0} · last {1}', 'バージョン {0} · 最後 {1}', '版本 {0} · 最近 {1}', 'Version {0} · zuletzt {1}'],
  'Free AI · Ollama 공유': ['Free AI · Ollama sharing', 'Free AI · Ollama共有', 'Free AI · Ollama 共享', 'Free AI · Ollama-Freigabe'],
  '이 서버 PC의 Ollama를 멤버에게 내주기': ['Share this server PC\'s Ollama with members', 'このサーバーPCのOllamaをメンバーに提供する', '把本服务器电脑的 Ollama 提供给成员', 'Ollama dieses Server-PCs für Mitglieder freigeben'],
  'Ollama를 설치하지 않은 PC에서 FreeLLMapi 토큰이 바닥나면, 이 서버의 오프라인 모델로 이어서 작업합니다.': ['When FreeLLMapi tokens run out on a PC without Ollama, work continues on this server\'s offline models.', 'Ollamaを入れていないPCでFreeLLMapiのトークンが尽きたら、このサーバーのオフラインモデルで作業を続けます。', '未安装 Ollama 的电脑上 FreeLLMapi 令牌用完时，会接着使用本服务器的离线模型继续工作。', 'Wenn auf einem PC ohne Ollama die FreeLLMapi-Tokens ausgehen, läuft die Arbeit mit den Offline-Modellen dieses Servers weiter.'],
  '이 PC에서 실행 중인 Ollama를 찾지 못했습니다': ['No running Ollama found on this PC', 'このPCで実行中のOllamaが見つかりません', '未在本机找到正在运行的 Ollama', 'Auf diesem PC wurde kein laufendes Ollama gefunden'],
  '공유 꺼짐': ['Sharing off', '共有オフ', '共享已关闭', 'Freigabe aus'],
  '공유 중인 모델 {0}개: {1}': ['Sharing {0} models: {1}', '共有中のモデル {0}個: {1}', '正在共享 {0} 个模型：{1}', '{0} Modelle freigegeben: {1}'],
  '{0} 연결하기 — 누르면 설치부터 연결까지 자동으로 진행합니다': ['Connect {0} — one click installs and connects automatically', '{0}を接続 — 押すとインストールから接続まで自動で進みます', '连接 {0} — 点击后自动完成安装到连接', '{0} verbinden – ein Klick installiert und verbindet automatisch'],
  '메인': ['Main', 'メイン', '主力', 'Haupt'],
  '함께': ['With', '併用', '搭配', 'Dazu'],
  '지금: {0}': ['Now: {0}', '現在: {0}', '当前：{0}', 'Jetzt: {0}'],
  'AI 프레임을 선택하세요': ['Choose an AI frame', 'AIフレームを選んでください', '请选择 AI 框架', 'KI-Frame wählen'],
  '비활성': ['Disabled', '無効', '已停用', 'Deaktiviert'],
  '연결됨': ['Connected', '接続済み', '已连接', 'Verbunden'],
  '통합 키 필요': ['Unified key needed', '統合キーが必要', '需要统一密钥', 'Sammelschlüssel nötig'],
  '관리자 서버 사용': ['Using admin server', '管理サーバーを使用', '使用管理服务器', 'Über Admin-Server'],
  '연결 안 됨': ['Not connected', '未接続', '未连接', 'Nicht verbunden'],
  '모델 {0}개: {1}': ['{0} models: {1}', 'モデル {0}個: {1}', '{0} 个模型：{1}', '{0} Modelle: {1}'],
  '연결하기': ['Connect', '接続する', '连接', 'Verbinden'],
  '{0}를 찾지 못했습니다. 연결하기를 눌러 설치하세요.': ['{0} was not found. Press Connect to install it.', '{0}が見つかりません。「接続する」を押してインストールしてください。', '未找到 {0}。请点击“连接”进行安装。', '{0} wurde nicht gefunden. Zum Installieren „Verbinden“ drücken.'],
  '상태 새로고침': ['Refresh status', '状態を更新', '刷新状态', 'Status aktualisieren'],
  'Free AI 연결': ['Free AI connections', 'Free AI 接続', 'Free AI 连接', 'Free-AI-Verbindungen'],
  '여러 무료 AI를 하나로 묶어 주는 프로그램입니다. 이 PC에서 따로 실행되고, ROYALBOSS가 통합 키 하나로 붙습니다.': ['A program that bundles many free AIs into one. It runs separately on this PC and ROYALBOSS connects with a single unified key.', '複数の無料AIを一つにまとめるプログラムです。このPCで別に動き、ROYALBOSSは統合キー一つで接続します。', '把多个免费 AI 汇成一个的程序。它在本机单独运行，ROYALBOSS 用一个统一密钥连接。', 'Ein Programm, das viele kostenlose KIs bündelt. Es läuft separat auf diesem PC, ROYALBOSS verbindet sich mit einem einzigen Sammelschlüssel.'],
  '이 PC 안에서 도는 오프라인 AI입니다. 인터넷 없이도 쓰고, 내용이 밖으로 나가지 않습니다.': ['Offline AI that runs inside this PC. Works without internet and nothing leaves the machine.', 'このPCの中で動くオフラインAIです。ネットなしで使え、内容が外に出ません。', '在本机内部运行的离线 AI。无需联网即可使用，内容不会外传。', 'Offline-KI, die auf diesem PC läuft. Funktioniert ohne Internet, nichts verlässt den Rechner.'],
  '관리자 서버 Ollama: 공유된 모델 없음': ['Admin server Ollama: no shared models', '管理サーバーOllama: 共有モデルなし', '管理服务器 Ollama：没有共享模型', 'Admin-Server-Ollama: keine freigegebenen Modelle'],
  '관리자 서버 Ollama: 모델 {0}개 공유 중 — 이 PC에 Ollama가 없어도 FreeLLMapi가 바닥나면 여기로 이어집니다.': ['Admin server Ollama: sharing {0} models — even without Ollama on this PC, work continues here when FreeLLMapi runs out.', '管理サーバーOllama: モデル{0}個を共有中 — このPCにOllamaがなくても、FreeLLMapiが尽きたらこちらに切り替わります。', '管理服务器 Ollama：正在共享 {0} 个模型 — 即使本机没有 Ollama，FreeLLMapi 用完后也会接到这里。', 'Admin-Server-Ollama: {0} Modelle freigegeben – auch ohne Ollama auf diesem PC geht es hier weiter, wenn FreeLLMapi erschöpft ist.'],
  '무료 업체 키를 직접 넣어 메이저 AI와 바로 붙여 씁니다. 켜면 왼쪽에 키·모델 메뉴가 나타납니다.': ['Enter free provider keys yourself and use them directly alongside the major AI. Turning this on shows the Keys & Models menu on the left.', '無料プロバイダーのキーを自分で入れて、メジャーAIと直接組み合わせて使います。オンにすると左にキー・モデルメニューが出ます。', '自行填入免费服务商密钥，直接与主力 AI 搭配使用。开启后左侧会出现“密钥·模型”菜单。', 'Eigene Schlüssel kostenloser Anbieter eintragen und direkt mit der großen KI nutzen. Beim Einschalten erscheint links das Menü „Schlüssel & Modelle“.'],
  'FreeLLMapi나 Ollama 중 하나를 비활성화하면 켤 수 있습니다.': ['Available once you disable either FreeLLMapi or Ollama.', 'FreeLLMapiかOllamaのどちらかを無効にするとオンにできます。', '停用 FreeLLMapi 或 Ollama 之一后即可开启。', 'Verfügbar, sobald FreeLLMapi oder Ollama deaktiviert ist.'],
  '키·모델 열기': ['Open Keys & Models', 'キー・モデルを開く', '打开密钥·模型', 'Schlüssel & Modelle öffnen'],
  '지금 프레임이 일하는 방식': ['How the current frame works', '現在のフレームの動き方', '当前框架的工作方式', 'So arbeitet der aktuelle Frame'],
  '아직 프레임을 고르지 않았습니다. 상단에서 메인 AI를 고르면 그 구성으로 일합니다. 고르기 전에는 예전처럼 자동으로 연결된 AI를 씁니다.': ['No frame chosen yet. Pick a main AI at the top and work runs with that setup. Until then, automatically connected AIs are used as before.', 'まだフレームを選んでいません。上部でメインAIを選ぶとその構成で動きます。選ぶまでは従来どおり自動接続のAIを使います。', '尚未选择框架。在顶部选择主力 AI 后将按该配置工作。选择之前仍像以前一样使用自动连接的 AI。', 'Noch kein Frame gewählt. Oben eine Haupt-KI wählen, dann wird mit dieser Zusammenstellung gearbeitet. Bis dahin werden wie bisher automatisch verbundene KIs genutzt.'],
  'Free AI 프레임: FreeLLMapi와 Ollama를 함께 씁니다. FreeLLMapi가 바닥나면 이 PC의 Ollama, 그것도 없으면 관리자 서버의 Ollama로 이어집니다.': ['Free AI frame: FreeLLMapi and Ollama are used together. When FreeLLMapi runs out, this PC\'s Ollama takes over, and if there is none, the admin server\'s Ollama.', 'Free AIフレーム: FreeLLMapiとOllamaを併用します。FreeLLMapiが尽きたらこのPCのOllama、それもなければ管理サーバーのOllamaに切り替わります。', 'Free AI 框架：同时使用 FreeLLMapi 和 Ollama。FreeLLMapi 用完后接本机 Ollama，若没有则接管理服务器的 Ollama。', 'Free-AI-Frame: FreeLLMapi und Ollama werden gemeinsam genutzt. Ist FreeLLMapi erschöpft, übernimmt Ollama auf diesem PC, sonst das Ollama des Admin-Servers.'],
  '{0}만 씁니다. 상단 "함께"에서 Free AI를 고르면 가벼운 일은 Free AI가 맡습니다.': ['Only {0} is used. Pick a Free AI under "With" at the top and light work goes to the Free AI.', '{0}だけを使います。上部の「併用」でFree AIを選ぶと、軽い作業はFree AIが担当します。', '仅使用 {0}。在顶部“搭配”中选择 Free AI 后，轻量工作交给 Free AI。', 'Es wird nur {0} genutzt. Oben unter „Dazu“ eine Free AI wählen, dann übernimmt sie die leichten Aufgaben.'],
  '개발·코딩처럼 무거운 일은 {0}, 리서치·회의·토론·아이디어·간단한 질문은 {1}가 맡습니다. 한쪽이 막히면 다른 쪽이 이어받습니다.': ['Heavy work such as development and coding goes to {0}; research, meetings, discussion, ideas and simple questions go to {1}. If one is blocked, the other takes over.', '開発・コーディングのような重い作業は{0}、リサーチ・会議・討論・アイデア・簡単な質問は{1}が担当します。片方が詰まるともう片方が引き継ぎます。', '开发、编码等重活由 {0} 负责，调研、会议、讨论、点子和简单问题由 {1} 负责。一方受阻时另一方接手。', 'Schwere Arbeit wie Entwicklung und Programmierung übernimmt {0}; Recherche, Besprechungen, Diskussionen, Ideen und einfache Fragen übernimmt {1}. Ist eine Seite blockiert, springt die andere ein.'],
  '5시간 한도': ['5-hour limit', '5時間の上限', '5 小时额度', '5-Stunden-Limit'],
  '7일 한도': ['7-day limit', '7日間の上限', '7 天额度', '7-Tage-Limit'],
  '사용 한도': ['Usage limit', '利用上限', '使用额度', 'Nutzungslimit'],
  '{0}일 한도': ['{0}-day limit', '{0}日間の上限', '{0} 天额度', '{0}-Tage-Limit'],
  '{0}시간 한도': ['{0}-hour limit', '{0}時間の上限', '{0} 小时额度', '{0}-Stunden-Limit'],
  '{0}분 한도': ['{0}-minute limit', '{0}分の上限', '{0} 分钟额度', '{0}-Minuten-Limit'],
  '1분 미만': ['under 1 min', '1分未満', '不到 1 分钟', 'unter 1 Min.'],
  '{0}시간 {1}분': ['{0} h {1} min', '{0}時間{1}分', '{0} 小时 {1} 分钟', '{0} Std. {1} Min.'],
  '{0}일 {1}시간': ['{0} d {1} h', '{0}日{1}時間', '{0} 天 {1} 小时', '{0} T. {1} Std.'],
  '상단에서 메이저 AI(Claude Code · Gemini · OpenAI)를 고르면 그 AI의 남은 토큰과 예상 사용 가능 시간을 여기서 보여 줍니다.': ['Pick a major AI (Claude Code · Gemini · OpenAI) at the top to see its remaining tokens and estimated time left here.', '上部でメジャーAI（Claude Code · Gemini · OpenAI）を選ぶと、そのAIの残りトークンと利用可能な予想時間をここに表示します。', '在顶部选择主力 AI（Claude Code · Gemini · OpenAI）后，这里会显示它的剩余令牌和预计可用时间。', 'Oben eine große KI (Claude Code · Gemini · OpenAI) wählen, dann erscheinen hier deren verbleibende Tokens und die geschätzte Restzeit.'],
  '{0} 토큰': ['{0} tokens', '{0} トークン', '{0} 令牌', '{0}-Tokens'],
  '공식 사용량 페이지': ['Official usage page', '公式の利用状況ページ', '官方用量页面', 'Offizielle Nutzungsseite'],
  'Gemini는 남은 한도를 기기에 알려주지 않습니다. 아래는 ROYALBOSS가 센 사용량이고, 정확한 남은 양은 공식 사용량 페이지에서 볼 수 있습니다.': ['Gemini does not report its remaining limit to the device. Below is the usage counted by ROYALBOSS; see the official usage page for the exact remainder.', 'Geminiは残りの上限を端末に知らせません。下はROYALBOSSが数えた利用量で、正確な残量は公式の利用状況ページで確認できます。', 'Gemini 不会把剩余额度告知设备。下面是 ROYALBOSS 统计的用量，准确剩余量请查看官方用量页面。', 'Gemini meldet das verbleibende Limit nicht an das Gerät. Unten steht die von ROYALBOSS gezählte Nutzung; den genauen Rest zeigt die offizielle Nutzungsseite.'],
  '{0}가 아직 한도 정보를 남기지 않았습니다. {0}로 한 번 작업하면 여기에 남은 양이 나타납니다.': ['{0} has not reported limit information yet. Run one task with {0} and the remainder appears here.', '{0}はまだ上限情報を残していません。{0}で一度作業すると、ここに残量が表示されます。', '{0} 尚未留下额度信息。用 {0} 执行一次任务后，这里会显示剩余量。', '{0} hat noch keine Limit-Informationen hinterlassen. Nach einer Aufgabe mit {0} erscheint hier der Rest.'],
  '남음 {0}%': ['{0}% left', '残り {0}%', '剩余 {0}%', '{0} % übrig'],
  '사용 {0}%': ['{0}% used', '使用 {0}%', '已用 {0}%', '{0} % genutzt'],
  '리셋: {0} ({1} 뒤)': ['Resets: {0} (in {1})', 'リセット: {0}（{1}後）', '重置：{0}（{1}后）', 'Zurücksetzung: {0} (in {1})'],
  '한도를 다 썼습니다. 리셋을 기다리거나 다른 프레임으로 바꾸세요.': ['The limit is used up. Wait for the reset or switch to another frame.', '上限を使い切りました。リセットを待つか、別のフレームに切り替えてください。', '额度已用完。请等待重置或切换到其他框架。', 'Das Limit ist aufgebraucht. Auf die Zurücksetzung warten oder einen anderen Frame wählen.'],
  '예상 사용 가능 시간: 지금 속도면 리셋 때까지 충분합니다.': ['Estimated time left: at the current pace it lasts until the reset.', '利用可能な予想時間: 今のペースならリセットまで足ります。', '预计可用时间：按当前速度足够用到重置。', 'Geschätzte Restzeit: Beim aktuellen Tempo reicht es bis zur Zurücksetzung.'],
  '예상 사용 가능 시간: 지금 속도면 약 {0} 뒤 바닥납니다.': ['Estimated time left: at the current pace it runs out in about {0}.', '利用可能な予想時間: 今のペースだと約{0}後に尽きます。', '预计可用时间：按当前速度约 {0} 后用完。', 'Geschätzte Restzeit: Beim aktuellen Tempo ist in etwa {0} Schluss.'],
  'ROYALBOSS가 센 사용량': ['Usage counted by ROYALBOSS', 'ROYALBOSSが数えた利用量', 'ROYALBOSS 统计的用量', 'Von ROYALBOSS gezählte Nutzung'],
  '오늘 {0} 대화 요청: {1}회': ['{0} chat requests today: {1}', '今日の{0}会話リクエスト: {1}回', '今天 {0} 对话请求：{1} 次', 'Heutige {0}-Chat-Anfragen: {1}'],
  'API 키 사용: 오늘 {0} tok · 이번 달 {1} tok': ['API key usage: {0} tok today · {1} tok this month', 'APIキー利用: 今日 {0} tok · 今月 {1} tok', 'API 密钥用量：今天 {0} tok · 本月 {1} tok', 'API-Schlüssel-Nutzung: heute {0} Tok · diesen Monat {1} Tok'],
  '오늘 예산으로 남은 토큰: {0} tok': ['Tokens left in today\'s budget: {0} tok', '今日の予算の残りトークン: {0} tok', '今日预算剩余令牌：{0} tok', 'Im heutigen Budget übrig: {0} Tok'],
  '실행 중인 프로젝트 작업: {0}개': ['Running project jobs: {0}', '実行中のプロジェクト作業: {0}件', '正在运行的项目任务：{0} 个', 'Laufende Projektaufgaben: {0}'],
  '한도 숫자는 각 브랜드가 알려줄 때만 표시합니다.': ['Limit figures are shown only when the brand reports them.', '上限の数値は各ブランドが知らせたときだけ表示します。', '额度数字仅在各品牌提供时显示。', 'Limit-Werte werden nur angezeigt, wenn die jeweilige Marke sie meldet.'],
  '한도 숫자는 {0}가 알려준 값 그대로입니다. 예상 시간만 지금까지의 사용 속도로 계산한 값입니다.': ['Limit figures are exactly as reported by {0}. Only the time estimate is calculated from your usage pace so far.', '上限の数値は{0}が知らせた値そのままです。予想時間だけがこれまでの利用ペースから計算した値です。', '额度数字为 {0} 提供的原值。只有预计时间是根据目前的使用速度计算的。', 'Die Limit-Werte stammen unverändert von {0}. Nur die Zeitschätzung wird aus dem bisherigen Nutzungstempo berechnet.'],
  '{0} 연결은 PC(허브)에서 합니다. 휴대폰은 허브와 연결하면 PC의 구성을 그대로 씁니다.': ['{0} is connected on the PC (hub). A phone linked to the hub uses the PC\'s setup as is.', '{0}の接続はPC（ハブ）で行います。スマホはハブとつなぐとPCの構成をそのまま使います。', '{0} 在电脑（主机）上连接。手机连接主机后直接使用电脑的配置。', '{0} wird am PC (Hub) verbunden. Ein mit dem Hub gekoppeltes Handy nutzt die Einrichtung des PCs.'],
  '이미 돼 있음': ['Already done', 'すでに完了', '已就绪', 'Bereits erledigt'],
  '진행 중…': ['In progress…', '進行中…', '进行中…', 'Läuft…'],
  '직접 해 주세요': ['Your turn', 'ご自身で操作', '需要您操作', 'Bitte selbst erledigen'],
  '{0} 연결': ['Connect {0}', '{0} 接続', '连接 {0}', '{0} verbinden'],
  '설치와 실행은 자동으로 진행합니다. 계정 로그인처럼 직접 해야 하는 단계에서만 멈춰서 안내합니다.': ['Installation and launch run automatically. It only pauses with guidance at steps you must do yourself, such as signing in.', 'インストールと起動は自動で進みます。アカウントのログインなどご自身で行う手順でだけ止まって案内します。', '安装和启动自动进行。只有账号登录等必须亲自操作的步骤才会暂停并给出指引。', 'Installation und Start laufen automatisch. Nur bei Schritten, die Sie selbst erledigen müssen (z. B. Anmeldung), wird angehalten und angeleitet.'],
  '로그인 완료': ['I\'ve signed in', 'ログイン完了', '已完成登录', 'Anmeldung erledigt'],
  '다시 시도': ['Try again', '再試行', '重试', 'Erneut versuchen'],
  '{0} 연결이 끝났습니다. 이제 상단에서 골라 바로 쓸 수 있어요.': ['{0} is connected. You can now pick it at the top and use it right away.', '{0}の接続が完了しました。上部で選んですぐ使えます。', '{0} 已连接。现在可以在顶部选择并立即使用。', '{0} ist verbunden. Jetzt oben auswählen und sofort nutzen.'],
  '토큰': ['Tokens', 'トークン', '令牌', 'Tokens'],
  '새 세션': ['New session', '新しいセッション', '新会话', 'Neue Sitzung'],
  '만들기': ['Create', '作成', '创建', 'Erstellen'],
  '프로젝트 연결': ['Connect project', 'プロジェクト接続', '连接项目', 'Projekt verbinden'],
  'AI 연동': ['Connect AI', 'AI連携', '连接 AI', 'KI verbinden'],
  '고정됨': ['Pinned', 'ピン留め', '已固定', 'Angeheftet'],
  '고정된 프로젝트가 없습니다': ['No pinned projects', 'ピン留めしたプロジェクトはありません', '没有已固定的项目', 'Keine angehefteten Projekte'],
  '폴더': ['Folders', 'フォルダー', '文件夹', 'Ordner'],
  '최근 항목': ['Recent', '最近の項目', '最近项目', 'Zuletzt verwendet'],
  '추론 강도·JSON 모드 같은 AI 고급 설정은 왼쪽 Free AI 메뉴 맨 위에 있습니다.': ['Advanced AI settings such as reasoning effort and JSON mode are at the top of the Free AI menu on the left.', '推論の強さ・JSONモードなどのAI詳細設定は、左のFree AIメニューの一番上にあります。', '推理强度、JSON 模式等 AI 高级设置位于左侧 Free AI 菜单的最上方。', 'Erweiterte KI-Einstellungen wie Denkaufwand und JSON-Modus stehen ganz oben im Menü „Free AI“ links.'],
  'AI 프레임을 해제했습니다. 예전처럼 자동으로 연결된 AI를 씁니다.': ['AI frame cleared. Automatically connected AIs are used as before.', 'AIフレームを解除しました。従来どおり自動接続のAIを使います。', '已取消 AI 框架。仍像以前一样使用自动连接的 AI。', 'KI-Frame aufgehoben. Es werden wie bisher automatisch verbundene KIs genutzt.'],
  '지금 AI 프레임: {0}': ['Current AI frame: {0}', '現在のAIフレーム: {0}', '当前 AI 框架：{0}', 'Aktueller KI-Frame: {0}'],
  '아직 AI 프레임을 고르지 않았습니다. 예: "클로드 프레임", "제미나이 + FreeLLMapi 프레임", "Free AI 프레임"': ['No AI frame chosen yet. e.g. "claude frame", "gemini + ollama frame", "Free AI frame"', 'まだAIフレームを選んでいません。例: 「claude frame」「gemini + freellmapi frame」「Free AI frame」', '尚未选择 AI 框架。例如：“claude frame”“gemini + freellmapi frame”“Free AI frame”', 'Noch kein KI-Frame gewählt. z. B. „claude frame“, „gemini + freellmapi frame“, „Free AI frame“'],
  'AI 프레임을 바꿨습니다: {0}': ['AI frame changed: {0}', 'AIフレームを変更しました: {0}', '已切换 AI 框架：{0}', 'KI-Frame geändert: {0}'],
  '프레임 상태 확인 실패: {0}': ['Frame status check failed: {0}', 'フレーム状態の確認に失敗: {0}', '框架状态检查失败：{0}', 'Frame-Statusprüfung fehlgeschlagen: {0}'],
  '연결 중 문제가 생겼습니다: {0}': ['A problem occurred while connecting: {0}', '接続中に問題が起きました: {0}', '连接时出现问题：{0}', 'Beim Verbinden ist ein Problem aufgetreten: {0}'],
  '{0}를 실행합니다…': ['Starting {0}…', '{0}を起動します…', '正在启动 {0}…', '{0} wird gestartet…'],
  '{0}가 설치돼 있지 않아 설치합니다. 몇 분 걸릴 수 있어요…': ['{0} is not installed, installing it now. This may take a few minutes…', '{0}が入っていないのでインストールします。数分かかる場合があります…', '未安装 {0}，正在安装。可能需要几分钟…', '{0} ist nicht installiert und wird jetzt installiert. Das kann einige Minuten dauern…'],
  '이 기기에서는 자동 설치를 지원하지 않습니다': ['Automatic installation is not supported on this device', 'この端末では自動インストールに対応していません', '此设备不支持自动安装', 'Automatische Installation wird auf diesem Gerät nicht unterstützt'],
  '{0} 설치에 실패했습니다: {1}': ['Failed to install {0}: {1}', '{0}のインストールに失敗しました: {1}', '{0} 安装失败：{1}', 'Installation von {0} fehlgeschlagen: {1}'],
  '{0} 설치 완료. 실행합니다…': ['{0} installed. Starting it…', '{0}のインストール完了。起動します…', '{0} 安装完成，正在启动…', '{0} installiert. Wird gestartet…'],
  '{0}가 아직 응답하지 않습니다. 잠시 뒤 연결 아이콘을 다시 눌러 주세요.': ['{0} is not responding yet. Press the connect icon again in a moment.', '{0}がまだ応答しません。少ししてから接続アイコンをもう一度押してください。', '{0} 尚未响应。请稍后再次点击连接图标。', '{0} antwortet noch nicht. Bitte gleich noch einmal auf das Verbinden-Symbol drücken.'],
  'FreeLLMapi가 켜져 있습니다. 트레이 아이콘 창에 있는 통합 키(freellmapi-…)를 복사해 여기에 붙여넣으면 연결이 끝납니다.': ['FreeLLMapi is running. Copy the unified key (freellmapi-…) from its tray window and paste it here to finish connecting.', 'FreeLLMapiは起動しています。トレイアイコンの画面にある統合キー（freellmapi-…）をコピーしてここに貼り付けると接続完了です。', 'FreeLLMapi 已启动。复制托盘图标窗口中的统一密钥（freellmapi-…）并粘贴到这里即可完成连接。', 'FreeLLMapi läuft. Den Sammelschlüssel (freellmapi-…) aus dem Tray-Fenster kopieren und hier einfügen, dann ist die Verbindung fertig.'],
  'Ollama 연결 완료. 모델 {0}개를 쓸 수 있습니다.': ['Ollama connected. {0} models are available.', 'Ollama接続完了。モデル{0}個が使えます。', 'Ollama 已连接。可使用 {0} 个模型。', 'Ollama verbunden. {0} Modelle stehen bereit.'],
  'FreeLLMapi 연결 완료.': ['FreeLLMapi connected.', 'FreeLLMapi接続完了。', 'FreeLLMapi 已连接。', 'FreeLLMapi verbunden.'],
  '지난 실행이 시작 직후 비정상 종료됨': ['The previous run ended abnormally right after start', '前回の起動直後に異常終了', '上次运行在启动后立即异常退出', 'Der letzte Start wurde direkt nach dem Start unerwartet beendet'],
  '이 키로는 FreeLLMapi가 응답하지 않습니다. 키를 다시 복사해 주세요.': ['FreeLLMapi does not respond with this key. Please copy the key again.', 'このキーではFreeLLMapiが応答しません。キーをもう一度コピーしてください。', 'FreeLLMapi 不接受此密钥。请重新复制密钥。', 'Mit diesem Schlüssel antwortet FreeLLMapi nicht. Bitte den Schlüssel erneut kopieren.'],
  'FreeLLMapi 설치': ['Install FreeLLMapi', 'FreeLLMapiをインストール', '安装 FreeLLMapi', 'FreeLLMapi installieren'],
  'FreeLLMapi 실행': ['Start FreeLLMapi', 'FreeLLMapiを起動', '启动 FreeLLMapi', 'FreeLLMapi starten'],
  '통합 키 붙여넣기': ['Paste the unified key', '統合キーを貼り付け', '粘贴统一密钥', 'Sammelschlüssel einfügen'],
  '작업 표시줄 오른쪽 아래의 FreeLLMapi 아이콘을 누르면 작은 창이 뜹니다. 거기 있는 통합 키(freellmapi-로 시작)를 복사해 아래 칸에 붙여넣고 확인을 누르세요.': ['Click the FreeLLMapi icon at the bottom right of the taskbar and a small window opens. Copy the unified key there (starts with freellmapi-), paste it in the box below and press Confirm.', 'タスクバー右下のFreeLLMapiアイコンを押すと小さな画面が開きます。そこの統合キー（freellmapi-で始まる）をコピーして下の欄に貼り付け、確認を押してください。', '点击任务栏右下角的 FreeLLMapi 图标会弹出一个小窗口。复制其中的统一密钥（以 freellmapi- 开头），粘贴到下方输入框并点击确认。', 'Unten rechts in der Taskleiste auf das FreeLLMapi-Symbol klicken, dann öffnet sich ein kleines Fenster. Den Sammelschlüssel dort (beginnt mit freellmapi-) kopieren, unten einfügen und bestätigen.'],
  'FreeLLMapi 창 열기': ['Open FreeLLMapi window', 'FreeLLMapiの画面を開く', '打开 FreeLLMapi 窗口', 'FreeLLMapi-Fenster öffnen'],
  '무료 업체 키 넣기 (선택)': ['Add free provider keys (optional)', '無料プロバイダーのキーを入れる（任意）', '填入免费服务商密钥（可选）', 'Schlüssel kostenloser Anbieter eintragen (optional)'],
  'FreeLLMapi 창의 Keys 화면에서 쓰고 싶은 무료 업체의 키를 넣으면 쓸 수 있는 양이 늘어납니다. 나중에 해도 됩니다. 다 했거나 건너뛰려면 다음을 누르세요.': ['On the Keys page of the FreeLLMapi window, add keys for the free providers you want and your available capacity grows. You can do this later. Press Next when done or to skip.', 'FreeLLMapi画面のKeysページで使いたい無料プロバイダーのキーを入れると使える量が増えます。後でもかまいません。終わったら、または飛ばすなら「次へ」を押してください。', '在 FreeLLMapi 窗口的 Keys 页面填入想用的免费服务商密钥，可用额度会增加。也可以以后再做。完成或想跳过时请点击“下一步”。', 'Auf der Seite „Keys“ im FreeLLMapi-Fenster Schlüssel der gewünschten kostenlosen Anbieter eintragen, dann steigt das verfügbare Kontingent. Das geht auch später. Zum Abschließen oder Überspringen „Weiter“ drücken.'],
  '연결 확인': ['Verify connection', '接続を確認', '验证连接', 'Verbindung prüfen'],
  'Ollama 설치': ['Install Ollama', 'Ollamaをインストール', '安装 Ollama', 'Ollama installieren'],
  'Ollama 실행': ['Start Ollama', 'Ollamaを起動', '启动 Ollama', 'Ollama starten'],
  '기본 모델 받기': ['Download a default model', '標準モデルを取得', '下载默认模型', 'Standardmodell laden'],
  'Node.js 준비': ['Prepare Node.js', 'Node.jsを準備', '准备 Node.js', 'Node.js vorbereiten'],
  '{0} 설치': ['Install {0}', '{0}をインストール', '安装 {0}', '{0} installieren'],
  '계정 로그인': ['Sign in to your account', 'アカウントにログイン', '登录账号', 'Am Konto anmelden'],
  '로그인 창을 열었습니다. 브라우저에서 {0} 계정으로 로그인하고 승인을 누르세요. 계정이 없으면 먼저 가입한 뒤 로그인하면 됩니다. 끝나면 아래 로그인 완료를 누르세요.': ['A sign-in window is open. In the browser, sign in with your {0} account and approve. If you have no account, sign up first and then sign in. When done, press "I\'ve signed in" below.', 'ログイン画面を開きました。ブラウザで{0}のアカウントにログインして承認を押してください。アカウントがなければ先に登録してからログインします。終わったら下の「ログイン完了」を押してください。', '已打开登录窗口。请在浏览器中用 {0} 账号登录并点击批准。没有账号请先注册再登录。完成后点击下方的“已完成登录”。', 'Ein Anmeldefenster ist geöffnet. Im Browser mit dem {0}-Konto anmelden und bestätigen. Ohne Konto zuerst registrieren, dann anmelden. Danach unten „Anmeldung erledigt“ drücken.'],
  '로그인 창 다시 열기': ['Open sign-in window again', 'ログイン画面をもう一度開く', '重新打开登录窗口', 'Anmeldefenster erneut öffnen'],
  '계정 가입 페이지': ['Sign-up page', 'アカウント登録ページ', '账号注册页面', 'Registrierungsseite'],
  '사용량 표시 켜기': ['Turn on usage display', '利用量表示をオン', '开启用量显示', 'Nutzungsanzeige einschalten'],
  '아직 로그인이 확인되지 않습니다. 브라우저에서 승인까지 마친 뒤 다시 로그인 완료를 눌러 주세요.': ['Sign-in is not confirmed yet. Finish the approval in the browser, then press "I\'ve signed in" again.', 'まだログインを確認できません。ブラウザで承認まで終えてから、もう一度「ログイン完了」を押してください。', '尚未确认登录。请在浏览器中完成批准后，再次点击“已完成登录”。', 'Die Anmeldung ist noch nicht bestätigt. Erst im Browser bestätigen, dann erneut „Anmeldung erledigt“ drücken.'],
  '연결 확인에 실패했습니다: {0}': ['Connection check failed: {0}', '接続確認に失敗しました: {0}', '连接验证失败：{0}', 'Verbindungsprüfung fehlgeschlagen: {0}'],
  '{0}가 아직 응답하지 않습니다. 잠시 뒤 다시 시도를 눌러 주세요.': ['{0} is not responding yet. Press Try again in a moment.', '{0}がまだ応答しません。少ししてから「再試行」を押してください。', '{0} 尚未响应。请稍后点击“重试”。', '{0} antwortet noch nicht. Bitte gleich „Erneut versuchen“ drücken.'],
  '통합 키를 붙여넣어 주세요. (freellmapi-로 시작)': ['Please paste the unified key. (starts with freellmapi-)', '統合キーを貼り付けてください。（freellmapi-で始まる）', '请粘贴统一密钥。（以 freellmapi- 开头）', 'Bitte den Sammelschlüssel einfügen. (beginnt mit freellmapi-)'],
  'FreeLLMapi 연결을 확인하지 못했습니다. 다시 시도를 눌러 주세요.': ['Could not verify the FreeLLMapi connection. Press Try again.', 'FreeLLMapiの接続を確認できませんでした。「再試行」を押してください。', '无法验证 FreeLLMapi 连接。请点击“重试”。', 'Die FreeLLMapi-Verbindung konnte nicht geprüft werden. Bitte „Erneut versuchen“ drücken.'],
  'Ollama 연결을 확인하지 못했습니다. 다시 시도를 눌러 주세요.': ['Could not verify the Ollama connection. Press Try again.', 'Ollamaの接続を確認できませんでした。「再試行」を押してください。', '无法验证 Ollama 连接。请点击“重试”。', 'Die Ollama-Verbindung konnte nicht geprüft werden. Bitte „Erneut versuchen“ drücken.'],
  '이 프레임에서 프로젝트를 돌릴 AI가 연결돼 있지 않습니다. 상단 프레임 바에서 연결해 주세요.': ['No AI is connected to run projects in this frame. Connect one from the frame bar at the top.', 'このフレームでプロジェクトを動かすAIが接続されていません。上部のフレームバーから接続してください。', '此框架下没有可运行项目的已连接 AI。请在顶部框架栏中连接。', 'In diesem Frame ist keine KI für Projekte verbunden. Bitte oben in der Frame-Leiste verbinden.'],
  '선택한 AI 프레임({0})에 지금 쓸 수 있는 AI가 없습니다. 상단 프레임 바에서 반짝이는 연결 아이콘을 눌러 연결하거나 다른 프레임을 고르세요.\n{1}': ['No AI is usable right now in the selected AI frame ({0}). Press the blinking connect icon in the frame bar at the top, or choose another frame.\n{1}', '選択したAIフレーム（{0}）で今使えるAIがありません。上部フレームバーの点滅する接続アイコンを押して接続するか、別のフレームを選んでください。\n{1}', '所选 AI 框架（{0}）当前没有可用的 AI。请点击顶部框架栏中闪烁的连接图标进行连接，或选择其他框架。\n{1}', 'Im gewählten KI-Frame ({0}) ist gerade keine KI nutzbar. Oben in der Frame-Leiste auf das blinkende Verbinden-Symbol drücken oder einen anderen Frame wählen.\n{1}'],
  '구독': ['subscription', 'サブスク', '订阅', 'Abo'],
  '이 기기에서는 CLI를 실행할 수 없습니다': ['The CLI cannot run on this device', 'この端末ではCLIを実行できません', '此设备无法运行 CLI', 'Die CLI kann auf diesem Gerät nicht ausgeführt werden'],
  '새 문제': ['New problem', '新しい問題', '新问题', 'Neues Problem'],
  '패치 대기': ['Queued for patch', 'パッチ待ち', '等待补丁', 'Für Patch vorgemerkt'],
  '패치 완료': ['Patched', 'パッチ済み', '已修补', 'Gepatcht'],
  '무시': ['Ignore', '無視', '忽略', 'Ignorieren'],
  '비정상 종료': ['Crash', '異常終了', '异常退出', 'Absturz'],
  '화면 멈춤': ['Freeze', '画面フリーズ', '界面卡死', 'Hänger'],
  '작업 멈춤': ['Stalled task', '作業の停止', '任务停滞', 'Aufgabe hängt'],
  '잘못된 동작': ['Wrong behavior', '誤動作', '行为异常', 'Fehlverhalten'],
  '관리자 서버 Ollama': ['Admin server Ollama', '管理サーバーOllama', '管理服务器 Ollama', 'Admin-Server-Ollama'],
  '이 프레임에 연결된 AI가 없습니다. 상단에서 반짝이는 연결 아이콘을 누르세요.': ['No AI is connected in this frame. Press the blinking connect icon at the top.', 'このフレームに接続済みのAIがありません。上部の点滅する接続アイコンを押してください。', '此框架下没有已连接的 AI。请点击顶部闪烁的连接图标。', 'In diesem Frame ist keine KI verbunden. Oben auf das blinkende Verbinden-Symbol drücken.'],
  '작업 표시줄 오른쪽 아래의 FreeLLMapi 아이콘을 누르면 작은 창이 뜹니다. 거기서 Copy Key를 누르면 여기서 자동으로 알아채고 다음으로 넘어갑니다. 넘어가지 않으면 아래 칸에 붙여넣고 확인을 누르세요.': ['Click the FreeLLMapi icon at the bottom right of the taskbar and a small window opens. Press Copy Key there and this wizard notices it and moves on automatically. If it does not, paste the key in the box below and press Confirm.', 'タスクバー右下のFreeLLMapiアイコンを押すと小さな画面が開きます。そこでCopy Keyを押すと、こちらで自動的に検知して次へ進みます。進まない場合は下の欄に貼り付けて確認を押してください。', '点击任务栏右下角的 FreeLLMapi 图标会弹出一个小窗口。在那里点击 Copy Key，这里会自动识别并进入下一步。若没有前进，请粘贴到下方输入框并点击确认。', 'Unten rechts in der Taskleiste auf das FreeLLMapi-Symbol klicken, dann öffnet sich ein kleines Fenster. Dort „Copy Key“ drücken – der Assistent erkennt das automatisch und geht weiter. Falls nicht, den Schlüssel unten einfügen und bestätigen.'],
  'Microsoft Store에서 받기': ['Get it from Microsoft Store', 'Microsoft Storeで入手', '从 Microsoft Store 获取', 'Aus dem Microsoft Store laden'],
  '설치 파일 받기': ['Download the installer', 'インストーラーをダウンロード', '下载安装程序', 'Installationsdatei laden'],
  '{0} 내려받기': ['Download {0}', '{0}をダウンロード', '下载 {0}', '{0} herunterladen'],
  '자동 설치가 되지 않았습니다. 아래에서 직접 설치한 뒤 다시 시도를 누르면 이어서 진행합니다.': ['Automatic installation did not work. Install it yourself from below, then press Try again to continue from here.', '自動インストールができませんでした。下からご自身でインストールした後、「再試行」を押すと続きから進みます。', '自动安装未成功。请从下方自行安装，然后点击“重试”继续。', 'Die automatische Installation hat nicht geklappt. Unten selbst installieren und dann „Erneut versuchen“ drücken, um fortzufahren.'],
  '로컬 AI 모델은 추후 추가될 예정입니다.': ['Local AI models will be added later.', 'ローカルAIモデルは今後追加予定です。', '本地 AI 模型将在以后添加。', 'Lokale KI-Modelle werden später hinzugefügt.'],
  'FreeLLMapi를 비활성화하면 켤 수 있습니다.': ['Available once you disable FreeLLMapi.', 'FreeLLMapiを無効にするとオンにできます。', '停用 FreeLLMapi 后即可开启。', 'Verfügbar, sobald FreeLLMapi deaktiviert ist.'],
  'Free AI 프레임: FreeLLMapi로 일합니다. FreeLLMapi를 끄고 Free API를 켜면 직접 넣은 무료 키로 일합니다.': ['Free AI frame: works through FreeLLMapi. If you turn FreeLLMapi off and Free API on, it works with the free keys you entered yourself.', 'Free AIフレーム: FreeLLMapiで動きます。FreeLLMapiをオフにしてFree APIをオンにすると、自分で入れた無料キーで動きます。', 'Free AI 框架：通过 FreeLLMapi 工作。关闭 FreeLLMapi 并开启 Free API 后，将使用你自己填入的免费密钥工作。', 'Free-AI-Frame: arbeitet über FreeLLMapi. Wird FreeLLMapi aus- und Free API eingeschaltet, arbeitet es mit den selbst eingetragenen kostenlosen Schlüsseln.'],
  '로컬 AI 모델 연결은 추후 추가될 예정입니다. 지금은 상단에서 Free AI(FreeLLMapi)를 골라 쓰면 됩니다.': ['Connecting local AI models will be added later. For now, choose Free AI (FreeLLMapi) in the top bar.', 'ローカルAIモデルの接続は今後追加予定です。今は上部でFree AI（FreeLLMapi）を選んでお使いください。', '本地 AI 模型连接将在以后添加。现在请在顶部选择 Free AI（FreeLLMapi）使用。', 'Die Anbindung lokaler KI-Modelle wird später hinzugefügt. Bitte vorerst oben Free AI (FreeLLMapi) wählen.'],
  '{0}은 지금 API 키로 연결합니다. 키·모델에서 Qwen 키를 넣은 뒤 다시 눌러 주세요. (로컬 AI 모델은 추후 추가 예정)': ['{0} currently connects with an API key. Enter a Qwen key under Keys & Models, then press again. (Local AI models will be added later)', '{0} は現在APIキーで接続します。「キー・モデル」でQwenのキーを入れてからもう一度押してください。（ローカルAIモデルは今後追加予定）', '{0} 目前通过 API 密钥连接。请在“密钥·模型”中填入 Qwen 密钥后再点一次。（本地 AI 模型将在以后添加）', '{0} wird derzeit per API-Schlüssel verbunden. Bitte unter „Schlüssel & Modelle“ einen Qwen-Schlüssel eintragen und erneut drücken. (Lokale KI-Modelle folgen später)'],
  '새 버전으로 바꾸는 중…': ['Switching to the new version…', '新しいバージョンに切り替え中…', '正在切换到新版本…', 'Wechsel zur neuen Version…'],
  '개인정보({0})가 들어 있어 Free AI로는 보내지 않았습니다.': ['Personal data ({0}) was found, so this was not sent to Free AI.', '個人情報（{0}）が含まれているため、Free AI には送信しませんでした。', '内容包含个人信息（{0}），因此未发送给 Free AI。', 'Persönliche Daten ({0}) gefunden – nicht an Free AI gesendet.'],
  '개인정보는 무료·외부 AI에 허용할 수 없습니다. 허용할 수 있는 곳: {0}': ['Personal data can never be allowed for free or external AI. Allowed only for: {0}', '個人情報を無料・外部のAIに許可することはできません。許可できるのは: {0}', '不能向免费或外部 AI 开放个人信息。仅可允许: {0}', 'Persönliche Daten können für kostenlose oder externe KI nie erlaubt werden. Erlaubt nur für: {0}'],
  '프레임 미선택': ['No frame selected', 'フレーム未選択', '未选择框架', 'Kein Frame gewählt'],
  '프레임별 메뉴 열기': ['Menus by frame', 'フレーム別メニュー', '按框架开放菜单', 'Menüs je Frame'],
  '모든 프레임에서 전부 열림': ['All menus open in every frame', 'すべてのフレームで全メニュー表示', '所有框架下全部开放', 'In allen Frames alles offen'],
  '제한한 프레임 {0}개 (채팅·설정은 항상 열림)': ['{0} frame(s) restricted (Chat and Settings always open)', '制限中のフレーム {0} 個（チャット・設定は常に表示）', '已限制 {0} 个框架（聊天和设置始终开放）', '{0} Frame(s) eingeschränkt (Chat und Einstellungen immer offen)'],
  '모르는 프레임입니다: {0}': ['Unknown frame: {0}', '不明なフレームです: {0}', '未知的框架: {0}', 'Unbekannter Frame: {0}'],
  '모르는 메뉴입니다: {0}': ['Unknown menu: {0}', '不明なメニューです: {0}', '未知的菜单: {0}', 'Unbekanntes Menü: {0}'],
  '메뉴 열기 변경: {0} · {1} = {2}': ['Menu access changed: {0} · {1} = {2}', 'メニュー表示を変更: {0} · {1} = {2}', '菜单开放已更改: {0} · {1} = {2}', 'Menüfreigabe geändert: {0} · {1} = {2}'],
  '전부': ['all', 'すべて', '全部', 'alle'],
  'PC 이름 {0} · 하드웨어 코드 {1}': ['PC name {0} · Hardware code {1}', 'PC名 {0} · ハードウェアコード {1}', '电脑名 {0} · 硬件码 {1}', 'PC-Name {0} · Hardware-Code {1}'],
  '비워 두면 기본 그룹으로 신청합니다': ['Leave empty to apply to the default group', '空欄なら基本グループに申請します', '留空则申请加入默认组', 'Leer lassen für die Standardgruppe'],
  '구글 계정 확인이 필요합니다': ['Google account verification required', 'Googleアカウントの確認が必要です', '需要验证 Google 账号', 'Google-Konto-Bestätigung erforderlich'],
  '그룹 이름 (비워 두면 기본 그룹)': ['Group name (empty = default group)', 'グループ名（空欄なら基本グループ）', '组名（留空为默认组）', 'Gruppenname (leer = Standardgruppe)'],
  '끝낼 시각을 알아볼 수 없습니다. 예) 18:30 · 오후 6시 · 2시간 · 30분': ['Could not read the end time. Examples: 18:30 · 2h · 30m', '終了時刻を読み取れません。例）18:30 · 2h · 30m', '无法识别结束时间。例如：18:30 · 2h · 30m', 'Endzeit nicht erkannt. Beispiele: 18:30 · 2h · 30m'],
  '테스트 중에도 종목을 추가할 수 있습니다': ['You can add items while the test is running', 'テスト中でも項目を追加できます', '测试进行中也可以添加项目', 'Auch während des Tests können Punkte ergänzt werden'],
  '테스트할 종목을 적고 Enter. 예) 전투 밸런스, 맵 이동, 저장·불러오기': ['Type what to test and press Enter. E.g. combat balance, map travel, save/load', 'テストする項目を入力して Enter。例）戦闘バランス、マップ移動、セーブ・ロード', '输入要测试的项目并按 Enter。例如：战斗平衡、地图移动、存档/读档', 'Testpunkt eingeben und Enter. Z. B. Kampfbalance, Kartenwechsel, Speichern/Laden'],
  '프로젝트': ['Project', 'プロジェクト', '项目', 'Projekt'],
  '언리얼 엔진 테스트는 언리얼 엔진이 설치된 윈도우 PC의 앱에서 실행합니다.': ['Unreal Engine tests run from the app on a Windows PC that has Unreal Engine installed.', 'Unreal Engine のテストは、Unreal Engine が入った Windows PC のアプリで実行します。', '虚幻引擎测试需在安装了虚幻引擎的 Windows 电脑上的应用中运行。', 'Unreal-Engine-Tests laufen in der App auf einem Windows-PC mit installierter Unreal Engine.'],
  '언리얼 프로젝트를 찾지 못했습니다. 언리얼 에디터에서 프로젝트를 연 뒤 "프로젝트 찾기"를 눌러 주세요.': ['No Unreal project found. Open your project in the Unreal Editor, then press "Find projects".', 'Unreal プロジェクトが見つかりません。Unreal Editor でプロジェクトを開いてから「プロジェクトを探す」を押してください。', '未找到虚幻项目。请在虚幻编辑器中打开项目后点击“查找项目”。', 'Kein Unreal-Projekt gefunden. Projekt im Unreal Editor öffnen und dann „Projekte suchen“ drücken.'],
  '에디터에 열려 있음': ['open in the editor', 'エディターで開いています', '已在编辑器中打开', 'im Editor geöffnet'],
  '엔진 실행 파일을 찾지 못함': ['engine executable not found', 'エンジンの実行ファイルが見つかりません', '未找到引擎可执行文件', 'Engine-Programm nicht gefunden'],
  '프로젝트 찾기': ['Find projects', 'プロジェクトを探す', '查找项目', 'Projekte suchen'],
  '1. 테스트할 종목': ['1. What to test', '1. テストする項目', '1. 测试项目', '1. Testpunkte'],
  '2. 테스트 진행 시간': ['2. Test time', '2. テスト時間', '2. 测试时间', '2. Testdauer'],
  '끝나는 날짜 (비우면 오늘)': ['End date (empty = today)', '終了日（空欄なら今日）', '结束日期（留空为今天）', 'Enddatum (leer = heute)'],
  '끝나는 시각 또는 길이': ['End time or length', '終了時刻または長さ', '结束时间或时长', 'Endzeit oder Dauer'],
  '18:30 · 2시간 · 30분': ['18:30 · 2h · 30m', '18:30 · 2h · 30m', '18:30 · 2h · 30m', '18:30 · 2h · 30m'],
  '크로스 체크 의견을 받을 AI 추가': ['Add AIs for cross-check opinions', 'クロスチェック用の AI を追加', '添加用于交叉检查的 AI', 'KIs für Gegenprüfung hinzufügen'],
  '다른 AI들이 시장 조사와 관련 자료 리서치를 함께 합니다(무료 AI, 개인정보는 가려서 보냄).': ['Other AIs also research the market and related material (free AI; personal data is masked).', '他の AI が市場調査と関連資料のリサーチも行います（無料 AI、個人情報は伏せて送信）。', '其他 AI 会同时进行市场调查和相关资料研究（免费 AI，个人信息会被遮盖）。', 'Weitere KIs recherchieren Markt und Material mit (kostenlose KI, persönliche Daten werden geschwärzt).'],
  '보안 위험 체크': ['Security risk check', 'セキュリティリスクのチェック', '安全风险检查', 'Sicherheitsrisiken prüfen'],
  '클라이언트 보안 위협을 Fable(Claude)로 검토해 리포트에 넣습니다.': ['Client security threats are reviewed with Fable (Claude) and added to the report.', 'クライアントのセキュリティ脅威を Fable（Claude）で検討し、レポートに含めます。', '使用 Fable（Claude）审查客户端安全威胁并写入报告。', 'Client-Sicherheitsbedrohungen werden mit Fable (Claude) geprüft und in den Bericht aufgenommen.'],
  '테스트 시작': ['Start test', 'テスト開始', '开始测试', 'Test starten'],
  '마무리 중': ['Finishing', '仕上げ中', '收尾中', 'Abschluss läuft'],
  '남은 시간 {0}시간 {1}분': ['{0} h {1} min left', '残り {0} 時間 {1} 分', '剩余 {0} 小时 {1} 分钟', 'Noch {0} Std. {1} Min.'],
  '테스트 중': ['Testing', 'テスト中', '测试中', 'Test läuft'],
  '+{0}분': ['+{0} min', '+{0} 分', '+{0} 分钟', '+{0} Min.'],
  '지금 끝내고 결과 보기': ['Finish now and show results', '今すぐ終了して結果を見る', '立即结束并查看结果', 'Jetzt beenden und Ergebnis zeigen'],
  '추가 테스트 사항': ['Additional test items', '追加のテスト項目', '追加测试项目', 'Zusätzliche Testpunkte'],
  '진행 기록': ['Progress log', '進行記録', '进度记录', 'Verlauf'],
  '테스트 결과': ['Test results', 'テスト結果', '测试结果', 'Testergebnis'],
  '오류 항목 · 검토할 부분': ['Errors · areas to review', 'エラー項目 · 検討が必要な箇所', '错误项 · 需要检查的部分', 'Fehler · zu prüfende Stellen'],
  '크로스 체크 · 시장 조사와 관련 자료': ['Cross-check · market research and references', 'クロスチェック · 市場調査と関連資料', '交叉检查 · 市场调查与相关资料', 'Gegenprüfung · Marktrecherche und Material'],
  '보안 위험 검토': ['Security risk review', 'セキュリティリスクの検討', '安全风险审查', 'Prüfung der Sicherheitsrisiken'],
  '새 테스트': ['New test', '新しいテスト', '新测试', 'Neuer Test'],
  '어떻게 프로젝트를 찾고 테스트하나요': ['How projects are found and tested', 'プロジェクトの探し方とテスト方法', '如何查找项目并测试', 'So werden Projekte gefunden und getestet'],
  '① 언리얼 에디터가 켜져 있으면 그 실행 정보에서 열려 있는 프로젝트(.uproject)와 엔진 위치를 읽습니다. 꺼져 있으면 최근에 연 프로젝트와 "문서/Unreal Projects" 폴더에서 찾습니다.': ['① If the Unreal Editor is running, the open project (.uproject) and engine location are read from its process info. Otherwise recent projects and the "Documents/Unreal Projects" folder are searched.', '① Unreal Editor が起動中なら、その実行情報から開いているプロジェクト（.uproject）とエンジンの場所を読み取ります。起動していなければ、最近開いたプロジェクトと「Documents/Unreal Projects」フォルダーから探します。', '① 如果虚幻编辑器正在运行，会从其进程信息读取已打开的项目（.uproject）和引擎位置。否则在最近打开的项目和“Documents/Unreal Projects”文件夹中查找。', '① Läuft der Unreal Editor, werden geöffnetes Projekt (.uproject) und Engine-Ort aus den Prozessdaten gelesen. Sonst wird in den zuletzt geöffneten Projekten und in „Dokumente/Unreal Projects“ gesucht.'],
  '② 테스트는 열려 있는 에디터를 건드리지 않고, 같은 엔진을 창 없이 따로 띄워 언리얼의 자동화 테스트(Automation Test)를 돌립니다.': ['② Tests do not touch the open editor: the same engine is started separately without a window to run Unreal\'s Automation Tests.', '② テストは開いているエディターに触れず、同じエンジンをウィンドウなしで別に起動して Unreal の自動化テスト（Automation Test）を実行します。', '② 测试不会影响已打开的编辑器：会另外以无窗口方式启动同一引擎来运行虚幻的自动化测试（Automation Test）。', '② Der offene Editor bleibt unberührt: Dieselbe Engine wird separat ohne Fenster gestartet und führt Unreals Automation Tests aus.'],
  '③ 적어 주신 종목과 이름이 맞는 테스트를 고르고, 못 찾으면 AI가 목록에서 고릅니다. 맞는 테스트가 없으면 프로젝트를 띄웠다 닫으며 오류만 봅니다.': ['③ Tests whose names match your items are chosen; if none match, the AI picks from the list. If there is still nothing, the project is started and closed and only errors are checked.', '③ 入力した項目と名前が合うテストを選び、見つからなければ AI が一覧から選びます。合うテストがなければ、プロジェクトを起動して閉じ、エラーだけを確認します。', '③ 选择名称与您的项目匹配的测试；找不到时由 AI 从列表中挑选。仍然没有时，只启动并关闭项目来检查错误。', '③ Es werden Tests gewählt, deren Namen zu Ihren Punkten passen; sonst wählt die KI aus der Liste. Gibt es keine, wird das Projekt nur gestartet und beendet und auf Fehler geprüft.'],
  '④ 끝나는 시각까지 반복하면서 통과·실패·불안정한 테스트와 로그의 오류를 모아 리포트를 만듭니다.': ['④ Tests repeat until the end time; passes, failures, unstable tests and log errors are collected into the report.', '④ 終了時刻まで繰り返し、合格・失敗・不安定なテストとログのエラーを集めてレポートを作ります。', '④ 一直重复到结束时间，汇总通过、失败、不稳定的测试和日志错误并生成报告。', '④ Bis zur Endzeit wird wiederholt; bestandene, fehlgeschlagene und instabile Tests sowie Logfehler fließen in den Bericht.'],
  '※ 종목을 제대로 검증하려면 프로젝트에 그 종목의 자동화 테스트(Functional Test 등)가 있어야 합니다.': ['※ To verify an item properly, the project needs automation tests (e.g. Functional Tests) for it.', '※ 項目をきちんと検証するには、プロジェクトにその項目の自動化テスト（Functional Test など）が必要です。', '※ 要正确验证某个项目，工程中需要有对应的自动化测试（如 Functional Test）。', '※ Für eine echte Prüfung braucht das Projekt passende Automation Tests (z. B. Functional Tests).'],
  '개선 의견 넣기': ['Send an improvement idea', '改善意見を送る', '提交改进意见', 'Verbesserungsidee senden'],
  '이 테스트 기능에 바라는 점을 적어 주세요': ['Tell us what you want from this test feature', 'このテスト機能への要望を書いてください', '请写下您对此测试功能的期望', 'Was wünschen Sie sich von dieser Testfunktion?'],
  '언리얼 엔진 게임 테스트': ['Unreal Engine game test', 'Unreal Engine ゲームテスト', '虚幻引擎游戏测试', 'Unreal-Engine-Spieltest'],
  '오늘의 무료 AI 리서치 (개선 후보)': ['Today\'s free-AI research (improvement candidates)', '今日の無料 AI リサーチ（改善候補）', '今日免费 AI 调研（改进候选）', 'Heutige Recherche der kostenlosen KI (Verbesserungskandidaten)'],
  '종목 추가: {0}': ['Item added: {0}', '項目を追加: {0}', '已添加项目: {0}', 'Punkt hinzugefügt: {0}'],
  '시간 연장: {0}분': ['Extended by {0} min', '{0} 分延長', '延长 {0} 分钟', 'Um {0} Min. verlängert'],
  '멈추는 중… 지금 돌고 있는 테스트가 끝나면 결과를 정리합니다': ['Stopping… results will be prepared when the current test ends', '停止中… 実行中のテストが終わったら結果をまとめます', '正在停止… 当前测试结束后整理结果', 'Wird beendet … Ergebnis folgt nach dem laufenden Test'],
  '테스트할 언리얼 프로젝트를 골라 주세요': ['Choose the Unreal project to test', 'テストする Unreal プロジェクトを選んでください', '请选择要测试的虚幻项目', 'Bitte das zu testende Unreal-Projekt wählen'],
  '이 프로젝트를 돌릴 언리얼 엔진 실행 파일을 찾지 못했습니다. 에디터를 켠 뒤 "프로젝트 찾기"를 다시 눌러 주세요': ['The Unreal Engine executable for this project was not found. Start the editor and press "Find projects" again', 'このプロジェクトを実行する Unreal Engine の実行ファイルが見つかりません。エディターを起動してから「プロジェクトを探す」をもう一度押してください', '未找到运行此项目的虚幻引擎可执行文件。请启动编辑器后再次点击“查找项目”', 'Das Unreal-Engine-Programm für dieses Projekt wurde nicht gefunden. Editor starten und „Projekte suchen“ erneut drücken'],
  '테스트할 종목을 하나 이상 적어 주세요': ['Enter at least one item to test', 'テストする項目を 1 つ以上入力してください', '请至少输入一个测试项目', 'Bitte mindestens einen Testpunkt eingeben'],
  '테스트를 끝낼 시각을 적어 주세요': ['Enter when the test should end', 'テストを終える時刻を入力してください', '请输入测试结束时间', 'Bitte die Endzeit des Tests eingeben'],
  'AI 응답 실패: {0}': ['AI did not answer: {0}', 'AI の応答に失敗: {0}', 'AI 响应失败: {0}', 'KI-Antwort fehlgeschlagen: {0}'],
  '실행이 제한 시간 안에 끝나지 않았습니다(멈춤 의심)': ['The run did not finish within the time limit (possible hang)', '実行が制限時間内に終わりませんでした（フリーズの疑い）', '运行未在限定时间内结束（疑似卡死）', 'Lauf endete nicht im Zeitlimit (möglicher Hänger)'],
  '테스트 시작: {0} · 끝나는 시각 {1}': ['Test started: {0} · ends {1}', 'テスト開始: {0} · 終了 {1}', '测试开始: {0} · 结束时间 {1}', 'Test gestartet: {0} · Ende {1}'],
  '테스트 목록 읽는 중': ['Reading the test list', 'テスト一覧を読み込み中', '正在读取测试列表', 'Testliste wird gelesen'],
  '테스트 목록을 읽지 못했습니다: {0}': ['Could not read the test list: {0}', 'テスト一覧を読み込めませんでした: {0}', '无法读取测试列表: {0}', 'Testliste konnte nicht gelesen werden: {0}'],
  '자동화 테스트 {0}개를 찾았습니다': ['Found {0} automation tests', '自動化テストを {0} 件見つけました', '找到 {0} 个自动化测试', '{0} Automation Tests gefunden'],
  'AI가 고른 테스트 {0}개': ['{0} tests picked by AI', 'AI が選んだテスト {0} 件', 'AI 挑选了 {0} 个测试', '{0} von der KI gewählte Tests'],
  '{0}바퀴 · {1}': ['Round {0} · {1}', '{0} 周目 · {1}', '第 {0} 轮 · {1}', 'Runde {0} · {1}'],
  '{0}: 맞는 자동화 테스트가 없어 기본 점검만 했습니다 (오류 {1}줄)': ['{0}: no matching automation test, basic check only ({1} error lines)', '{0}: 合う自動化テストがないため基本点検のみ（エラー {1} 行）', '{0}: 没有匹配的自动化测试，仅做基本检查（错误 {1} 行）', '{0}: kein passender Automation Test, nur Basisprüfung ({1} Fehlerzeilen)'],
  '결과 파일을 읽지 못했습니다(종료 코드 {0})': ['Could not read the result file (exit code {0})', '結果ファイルを読み込めませんでした（終了コード {0}）', '无法读取结果文件（退出码 {0}）', 'Ergebnisdatei nicht lesbar (Exit-Code {0})'],
  '{0}: 통과 {1} · 실패 {2}': ['{0}: passed {1} · failed {2}', '{0}: 合格 {1} · 失敗 {2}', '{0}: 通过 {1} · 失败 {2}', '{0}: bestanden {1} · fehlgeschlagen {2}'],
  '결과 정리 중': ['Preparing results', '結果をまとめています', '正在整理结果', 'Ergebnis wird aufbereitet'],
  '테스트 도중 기록된 오류가 없습니다.': ['No errors were recorded during the test.', 'テスト中に記録されたエラーはありません。', '测试期间未记录到错误。', 'Während des Tests wurden keine Fehler aufgezeichnet.'],
  '테스트 종료': ['Test finished', 'テスト終了', '测试结束', 'Test beendet'],
  '진행': ['Run', '進行', '进行', 'Ablauf'],
  '{0}바퀴': ['{0} rounds', '{0} 周', '{0} 轮', '{0} Runden'],
  '시간이 끝나 실행하지 못했습니다': ['Not run: time ran out', '時間切れで実行できませんでした', '时间已到，未能运行', 'Nicht ausgeführt: Zeit abgelaufen'],
  '실행 {0}회 · 테스트 {1}개 · 통과 {2} · 실패 {3}': ['{0} runs · {1} tests · passed {2} · failed {3}', '実行 {0} 回 · テスト {1} 件 · 合格 {2} · 失敗 {3}', '运行 {0} 次 · 测试 {1} 个 · 通过 {2} · 失败 {3}', '{0} Läufe · {1} Tests · bestanden {2} · fehlgeschlagen {3}'],
  '맞는 자동화 테스트가 없어 기본 점검(실행·종료)만 했습니다': ['No matching automation test: basic check (start and quit) only', '合う自動化テストがないため、基本点検（起動・終了）のみ行いました', '没有匹配的自动化测试，仅做了基本检查（启动和退出）', 'Kein passender Automation Test: nur Basisprüfung (Start und Beenden)'],
  '실패 {0}회': ['failed {0}×', '失敗 {0} 回', '失败 {0} 次', '{0}× fehlgeschlagen'],
  '불안정(통과와 실패를 오감)': ['Unstable (passes and fails)', '不安定（合格と失敗を行き来）', '不稳定（时过时不过）', 'Instabil (mal bestanden, mal nicht)'],
  '오류 줄': ['Error lines', 'エラー行', '错误行', 'Fehlerzeilen'],
  '경고': ['Warnings', '警告', '警告', 'Warnungen'],
  '충돌 발생': ['crash detected', 'クラッシュ発生', '发生崩溃', 'Absturz erkannt'],
  'AI 작업': ['AI work', 'AI 作業', 'AI 工作', 'KI-Arbeit'],
  '메일 주소 형식이 아닙니다': ['That is not a valid email address', 'メールアドレスの形式ではありません', '邮箱地址格式不正确', 'Das ist keine gültige E-Mail-Adresse'],
  '복구 메일 설정 변경': ['Recovery email settings changed', '復旧メール設定を変更', '恢复邮箱设置已更改', 'Wiederherstellungs-E-Mail geändert'],
  '복구 메일과 메일 서버를 먼저 저장하세요': ['Save the recovery email and mail server first', '先に復旧メールとメールサーバーを保存してください', '请先保存恢复邮箱和邮件服务器', 'Speichern Sie zuerst Wiederherstellungs-E-Mail und Mailserver'],
  'ROYALBOSS 복구 메일 확인': ['ROYALBOSS recovery email check', 'ROYALBOSS 復旧メールの確認', 'ROYALBOSS 恢复邮箱确认', 'ROYALBOSS: Test der Wiederherstellungs-E-Mail'],
  '이 메일이 보이면 복구 메일 설정이 맞습니다.': ['If you can read this, your recovery email is set up correctly.', 'このメールが届いていれば、復旧メールの設定は正しいです。', '如果您看到这封邮件，说明恢复邮箱设置正确。', 'Wenn Sie diese E-Mail sehen, ist die Wiederherstellungs-E-Mail richtig eingerichtet.'],
  '복구 메일 확인 발송': ['Recovery email test sent', '復旧メールの確認を送信', '已发送恢复邮箱确认邮件', 'Test-E-Mail gesendet'],
  '아직 처음 설정을 하지 않았습니다': ['First-time setup has not been done yet', 'まだ初期設定が済んでいません', '尚未完成初始设置', 'Die Ersteinrichtung wurde noch nicht durchgeführt'],
  '복구 메일이 등록되어 있지 않습니다. 관리자 PC의 관리자 툴에서 비밀번호를 다시 정하세요': ['No recovery email is registered. Reset the password in the admin tool on the admin PC', '復旧メールが登録されていません。管理者PCの管理ツールでパスワードを再設定してください', '尚未登记恢复邮箱。请在管理员电脑的管理工具中重设密码', 'Keine Wiederherstellungs-E-Mail hinterlegt. Setzen Sie das Passwort im Admin-Tool auf dem Admin-PC neu'],
  '방금 보냈습니다. 1분 뒤에 다시 시도하세요': ['Just sent. Try again in 1 minute', '送信したばかりです。1分後にもう一度お試しください', '刚刚已发送。请1分钟后再试', 'Gerade gesendet. Versuchen Sie es in 1 Minute erneut'],
  '너무 많이 요청했습니다. 한 시간 뒤에 다시 시도하세요': ['Too many requests. Try again in an hour', 'リクエストが多すぎます。1時間後にもう一度お試しください', '请求过多。请一小时后再试', 'Zu viele Anfragen. Versuchen Sie es in einer Stunde erneut'],
  'ROYALBOSS 관리자 복구 코드': ['ROYALBOSS admin recovery code', 'ROYALBOSS 管理者復旧コード', 'ROYALBOSS 管理员恢复码', 'ROYALBOSS Admin-Wiederherstellungscode'],
  '관리자 로그인 복구 코드': ['Admin sign-in recovery code', '管理者ログイン復旧コード', '管理员登录恢复码', 'Wiederherstellungscode für die Admin-Anmeldung'],
  '10분 안에 한 번만 쓸 수 있습니다. 요청한 적이 없다면 이 메일을 무시하세요.': ['It works once, within 10 minutes. If you did not request it, ignore this email.', '10分以内に1回だけ使えます。心当たりがなければこのメールを無視してください。', '10分钟内仅可使用一次。如非本人请求，请忽略此邮件。', 'Er gilt einmalig für 10 Minuten. Wenn Sie ihn nicht angefordert haben, ignorieren Sie diese E-Mail.'],
  '요청한 곳': ['Requested from', 'リクエスト元', '请求来源', 'Angefordert von'],
  '관리자 복구 코드 발송 ({0})': ['Admin recovery code sent ({0})', '管理者復旧コードを送信 ({0})', '已发送管理员恢复码 ({0})', 'Admin-Wiederherstellungscode gesendet ({0})'],
  '관리자 복구 코드 틀림 ({0})': ['Wrong admin recovery code ({0})', '管理者復旧コードが違います ({0})', '管理员恢复码错误 ({0})', 'Falscher Admin-Wiederherstellungscode ({0})'],
  '관리자 복구 코드로 로그인 ({0})': ['Admin signed in with recovery code ({0})', '復旧コードで管理者ログイン ({0})', '使用恢复码登录管理员 ({0})', 'Admin-Anmeldung per Wiederherstellungscode ({0})'],
  '관리자 비밀번호·2단계 다시 정함': ['Admin password and 2-step reset', '管理者パスワード・2段階を再設定', '已重设管理员密码和两步验证', 'Admin-Passwort und 2-Stufen-Code neu gesetzt'],
  '복구 메일 발송 실패: {0}': ['Recovery email failed: {0}', '復旧メールの送信に失敗: {0}', '恢复邮件发送失败：{0}', 'Wiederherstellungs-E-Mail fehlgeschlagen: {0}'],
  '복구 메일을 보내지 못했습니다. 관리자 PC에서 메일 서버 설정을 확인하세요': ['Could not send the recovery email. Check the mail server settings on the admin PC', '復旧メールを送信できませんでした。管理者PCでメールサーバー設定を確認してください', '无法发送恢复邮件。请在管理员电脑上检查邮件服务器设置', 'Die Wiederherstellungs-E-Mail konnte nicht gesendet werden. Prüfen Sie den Mailserver auf dem Admin-PC'],
  '복구 코드가 틀렸거나 시간이 지났습니다': ['The recovery code is wrong or has expired', '復旧コードが違うか、期限切れです', '恢复码错误或已过期', 'Der Wiederherstellungscode ist falsch oder abgelaufen'],
  '확인 메일을 보내는 중…': ['Sending a test email…', '確認メールを送信中…', '正在发送确认邮件…', 'Test-E-Mail wird gesendet…'],
  '확인 메일을 보냈습니다. {0} 메일함을 확인하세요': ['Test email sent. Check the inbox of {0}', '確認メールを送信しました。{0} の受信箱を確認してください', '已发送确认邮件。请查看 {0} 的收件箱', 'Test-E-Mail gesendet. Prüfen Sie das Postfach von {0}'],
  '보내지 못했습니다: {0}': ['Could not send: {0}', '送信できませんでした: {0}', '发送失败：{0}', 'Senden fehlgeschlagen: {0}'],
  '관리자 비밀번호 다시 정하기': ['Reset admin password', '管理者パスワードを再設定', '重设管理员密码', 'Admin-Passwort neu festlegen'],
  '비밀번호와 인증 앱 등록을 새로 합니다. 예전 것은 더 쓸 수 없습니다.': ['This sets a new password and a new authenticator registration. The old ones stop working.', 'パスワードと認証アプリの登録を新しくします。以前のものは使えなくなります。', '将重新设置密码并重新登记验证器应用。旧的将无法再使用。', 'Passwort und Authenticator werden neu eingerichtet. Die alten funktionieren dann nicht mehr.'],
  '다시 정하기': ['Reset', '再設定', '重设', 'Neu festlegen'],
  '관리자 로그인 복구': ['Admin sign-in recovery', '管理者ログインの復旧', '管理员登录恢复', 'Wiederherstellung der Admin-Anmeldung'],
  '비밀번호나 인증 앱을 잃어버리면 로그인 화면의 "잃어버렸어요"를 누르세요. 복구 메일로 8자리 숫자가 갑니다.': ['If you lose the password or authenticator, press "I lost it" on the sign-in screen. An 8-digit number is sent to the recovery email.', 'パスワードや認証アプリをなくしたら、ログイン画面の「なくしました」を押してください。復旧メールに8桁の数字が届きます。', '如果丢失密码或验证器，请在登录页面点击"我丢失了"。8位数字会发送到恢复邮箱。', 'Wenn Sie Passwort oder Authenticator verlieren, klicken Sie im Anmeldebildschirm auf "Verloren". Eine 8-stellige Zahl geht an die Wiederherstellungs-E-Mail.'],
  '복구 메일을 미리 등록해 두세요. 등록하지 않으면 비밀번호를 잃어버렸을 때 이 PC에서만 다시 정할 수 있습니다.': ['Register a recovery email in advance. Without it, a lost password can only be reset on this PC.', '復旧メールを事前に登録してください。登録しないと、パスワードをなくしたときこのPCでしか再設定できません。', '请提前登记恢复邮箱。否则丢失密码时只能在这台电脑上重设。', 'Hinterlegen Sie vorab eine Wiederherstellungs-E-Mail. Ohne sie lässt sich ein verlorenes Passwort nur an diesem PC neu festlegen.'],
  '복구 메일 주소': ['Recovery email address', '復旧メールアドレス', '恢复邮箱地址', 'Wiederherstellungs-E-Mail'],
  '코드를 보낼 메일 서버(보내는 메일 계정)': ['Mail server that sends the code (sending account)', 'コードを送るメールサーバー（送信用アカウント）', '发送验证码的邮件服务器（发件账户）', 'Mailserver für den Versand des Codes (Absenderkonto)'],
  '메일 서버 주소 (SMTP)': ['Mail server address (SMTP)', 'メールサーバーアドレス (SMTP)', '邮件服务器地址 (SMTP)', 'Mailserver-Adresse (SMTP)'],
  '포트': ['Port', 'ポート', '端口', 'Port'],
  '보내는 메일 계정': ['Sending mail account', '送信用メールアカウント', '发件邮箱账户', 'Absender-Mailkonto'],
  '메일 계정의 앱 비밀번호': ['App password of the mail account', 'メールアカウントのアプリパスワード', '邮箱账户的应用专用密码', 'App-Passwort des Mailkontos'],
  '저장된 값이 있습니다. 바꿀 때만 입력하세요': ['A value is saved. Type only to change it', '保存済みの値があります。変更するときだけ入力してください', '已有保存的值。仅在更改时输入', 'Ein Wert ist gespeichert. Nur zum Ändern eingeben'],
  'Gmail·네이버는 평소 비밀번호가 아니라 "앱 비밀번호"를 만들어 넣어야 합니다(2단계 인증을 켠 뒤 계정 보안 메뉴에서 발급).': ['Gmail and Naver need an "app password", not your usual password (turn on 2-step verification, then create one in the account security menu).', 'Gmail・Naverは通常のパスワードではなく「アプリパスワード」が必要です（2段階認証を有効にし、アカウントのセキュリティメニューで発行）。', 'Gmail 和 Naver 需要"应用专用密码"，而不是平时的密码（开启两步验证后在账户安全菜单中生成）。', 'Gmail und Naver brauchen ein "App-Passwort", nicht Ihr normales Passwort (2-Stufen-Bestätigung einschalten, dann im Sicherheitsmenü des Kontos erstellen).'],
  '저장하고 확인 메일 보내기': ['Save and send a test email', '保存して確認メールを送信', '保存并发送确认邮件', 'Speichern und Test-E-Mail senden'],
  '비밀번호를 잃어버렸을 때 8자리 코드를 받을 메일입니다': ['The email that receives the 8-digit code if you lose the password', 'パスワードをなくしたとき8桁コードを受け取るメールです', '丢失密码时接收8位验证码的邮箱', 'E-Mail, die den 8-stelligen Code erhält, wenn Sie das Passwort verlieren'],
  '복구 메일 주소를 넣어 주세요': ['Please enter a recovery email address', '復旧メールアドレスを入力してください', '请输入恢复邮箱地址', 'Bitte geben Sie eine Wiederherstellungs-E-Mail ein'],
  '구글 클라이언트 ID를 먼저 넣어 주세요': ['Enter the Google client ID first', '先に Google クライアント ID を入力してください', '请先输入 Google 客户端 ID', 'Bitte zuerst die Google-Client-ID eingeben'],
  '브라우저에서 구글 계정을 고르세요…': ['Choose your Google account in the browser…', 'ブラウザで Google アカウントを選んでください…', '请在浏览器中选择 Google 账号…', 'Wählen Sie im Browser Ihr Google-Konto…'],
  '구글 계정으로 로그인하면 그 계정이 이 관리자 서버의 관리자가 됩니다. 관리자 구글 계정에는 2단계 인증을 꼭 켜 두세요.': ['The Google account you sign in with becomes the admin of this server. Be sure to turn on 2-Step Verification for that Google account.', 'ログインした Google アカウントがこの管理サーバーの管理者になります。管理者の Google アカウントでは必ず 2 段階認証を有効にしてください。', '用 Google 账号登录后，该账号即成为此管理服务器的管理员。请务必为管理员 Google 账号开启两步验证。', 'Das Google-Konto, mit dem Sie sich anmelden, wird Administrator dieses Servers. Aktivieren Sie für dieses Konto unbedingt die Bestätigung in zwei Schritten.'],
  '관리자 계정을 잃어버렸을 때 8자리 코드를 받을 메일입니다': ['Email that receives an 8-digit code if you lose the admin account', '管理者アカウントを失ったときに 8 桁のコードを受け取るメールです', '丢失管理员账号时接收 8 位验证码的邮箱', 'E-Mail, die bei Verlust des Admin-Kontos einen 8-stelligen Code erhält'],
  '이 설치 파일에는 구글 로그인 정보가 들어 있지 않습니다. 구글 클라우드 콘솔에서 만든 "데스크톱 앱" 클라이언트를 넣어 주세요.': ['This installer has no Google sign-in client built in. Enter a "Desktop app" client created in Google Cloud Console.', 'このインストーラーには Google ログイン情報が入っていません。Google Cloud Console で作成した「デスクトップ アプリ」クライアントを入力してください。', '此安装文件未内置 Google 登录信息。请填写在 Google Cloud 控制台创建的“桌面应用”客户端。', 'Dieses Installationsprogramm enthält keinen Google-Anmeldeclient. Geben Sie einen in der Google Cloud Console erstellten Client vom Typ "Desktop-App" ein.'],
  '구글 계정으로 시작': ['Start with Google account', 'Google アカウントで開始', '使用 Google 账号开始', 'Mit Google-Konto starten'],
  '구글 로그인 준비 전: 비밀번호로 임시 시작': ['Before Google sign-in is ready: start with a temporary password', 'Google ログインの準備前: パスワードで仮に開始', 'Google 登录准备好之前：先用密码临时开始', 'Vor der Google-Anmeldung: vorübergehend mit Passwort starten'],
  '비밀번호로 시작': ['Start with password', 'パスワードで開始', '使用密码开始', 'Mit Passwort starten'],
  '나중에 관리자 툴의 그룹 화면에서 구글 로그인을 켜면 구글 계정으로 바꿀 수 있습니다.': ['You can switch to a Google account later by turning on Google sign-in in the admin tool\'s Groups screen.', '後で管理ツールのグループ画面で Google ログインを有効にすると Google アカウントに切り替えられます。', '之后在管理工具的群组页面开启 Google 登录，即可改用 Google 账号。', 'Später können Sie im Gruppen-Bildschirm des Admin-Tools die Google-Anmeldung aktivieren und zum Google-Konto wechseln.'],
  '규칙': ['Rules', 'ルール', '规则', 'Regeln'],
  '소스 공개로 바꿀까요?': ['Switch to open source?', 'ソース公開に切り替えますか?', '要切换为公开源代码吗？', 'Auf Quellcode-Veröffentlichung umstellen?'],
  '공개판에는 GPL 계열 구성 요소가 들어갈 수 있어, 이 배포판의 소스를 공개해야 할 수 있습니다. 사용자 PC도 공개판 업데이트를 받게 됩니다.': ['The public build may include GPL-family components, so you may have to publish this release\'s source code. User PCs will also receive public-build updates.', '公開版には GPL 系のコンポーネントが入る可能性があり、この配布版のソースを公開する必要が生じることがあります。ユーザー PC も公開版の更新を受け取ります。', '公开版可能包含 GPL 类组件，可能需要公开该发行版的源代码。用户电脑也会接收公开版更新。', 'Die öffentliche Version kann GPL-Komponenten enthalten, daher müssen Sie den Quellcode dieser Version eventuell veröffentlichen. Benutzer-PCs erhalten dann auch Updates der öffentlichen Version.'],
  '공개로 바꾸기': ['Switch to public', '公開に切り替える', '切换为公开', 'Auf öffentlich umstellen'],
  '배포판 소스 공개 설정': ['Release source code setting', '配布版のソース公開設定', '发行版源代码公开设置', 'Quellcode-Einstellung der Version'],
  '비공개(기본): GPL 계열 구성 요소가 들어오면 빌드를 막고, 사용자 PC는 비공개판만 받습니다. GitHub 저장소의 공개 여부를 바꾸는 기능은 아닙니다.': ['Private (default): the build stops if a GPL-family component is added, and user PCs receive private builds only. This does not change whether the GitHub repository is public.', '非公開(既定): GPL 系コンポーネントが入るとビルドを止め、ユーザー PC は非公開版だけを受け取ります。GitHub リポジトリの公開設定を変える機能ではありません。', '不公开（默认）：一旦加入 GPL 类组件就阻止构建，用户电脑只接收不公开版。此功能不会更改 GitHub 仓库的公开状态。', 'Privat (Standard): Der Build wird gestoppt, wenn eine GPL-Komponente hinzukommt, und Benutzer-PCs erhalten nur private Versionen. Die Sichtbarkeit des GitHub-Repositorys wird dadurch nicht geändert.'],
  '비공개': ['Private', '非公開', '不公开', 'Privat'],
  '공개': ['Public', '公開', '公开', 'Öffentlich'],
  '이 관리자 툴은 {0}판입니다.': ['This admin tool is a {0} build.', 'この管理ツールは{0}版です。', '此管理工具是{0}版。', 'Dieses Admin-Tool ist eine {0}-Version.'],
  '계정당 기본 설치 PC 대수: {0}대': ['Default PCs per account: {0}', 'アカウントごとの既定のインストール PC 台数: {0} 台', '每个账号默认可安装电脑数：{0} 台', 'Standardanzahl PCs pro Konto: {0}'],
  '구글 계정 하나로 쓸 수 있는 PC 수입니다. 사람마다 다르게 하려면 아래 계정에서 바꾸세요.': ['Number of PCs one Google account can use. To set it per person, change it on the account below.', '1 つの Google アカウントで使える PC の台数です。人ごとに変えるには下のアカウントで変更してください。', '一个 Google 账号可使用的电脑数量。如需按人设置，请在下方账号中修改。', 'Anzahl der PCs pro Google-Konto. Um sie pro Person festzulegen, ändern Sie sie unten beim Konto.'],
  '설치 PC {0}/{1}대': ['Installed PCs {0}/{1}', 'インストール PC {0}/{1} 台', '已安装电脑 {0}/{1} 台', 'Installierte PCs {0}/{1}'],
  '대수 줄이기': ['Fewer PCs', '台数を減らす', '减少台数', 'Weniger PCs'],
  '대수 늘리기': ['More PCs', '台数を増やす', '增加台数', 'Mehr PCs'],
  '마지막 사용 {0}': ['Last used {0}', '最終使用 {0}', '最近使用 {0}', 'Zuletzt verwendet {0}'],
  '이 PC를 해제했습니다': ['This PC was released', 'この PC を解除しました', '已解除此电脑', 'Dieser PC wurde freigegeben'],
  '정리 완료: 지금 {0}줄': ['Tidied: {0} rules now', '整理完了: 現在 {0} 行', '整理完成：现在 {0} 条', 'Aufgeräumt: jetzt {0} Regeln'],
  ' · 중복으로 지운 줄 {0}': [' · {0} duplicates removed', ' · 重複で削除した行 {0}', ' · 删除重复 {0} 条', ' · {0} Duplikate entfernt'],
  ' · 부딪히는 규칙 {0}건(아래에서 고르세요)': [' · {0} conflicting rules (choose below)', ' · 矛盾するルール {0} 件(下で選んでください)', ' · 冲突规则 {0} 条（请在下方选择）', ' · {0} widersprüchliche Regeln (unten wählen)'],
  ' · 정리하면 숫자나 금지어가 빠져서 원문을 그대로 두었습니다': [' · Tidying would drop numbers or prohibitions, so the original was kept', ' · 整理すると数字や禁止語が抜けるため原文のままにしました', ' · 整理会丢失数字或禁止词，因此保留原文', ' · Beim Aufräumen gingen Zahlen oder Verbote verloren, daher bleibt der Originaltext'],
  '상위 규칙 (ROYALBOSS 전체)': ['Upper rules (all of ROYALBOSS)', '上位ルール (ROYALBOSS 全体)', '上级规则（ROYALBOSS 全局）', 'Obere Regeln (ganz ROYALBOSS)'],
  '하위 규칙 (유료 3사 전용)': ['Lower rules (paid AI only)', '下位ルール (有料 3 社専用)', '下级规则（仅付费三家 AI）', 'Untere Regeln (nur kostenpflichtige KI)'],
  '모든 사용자 PC의 ROYALBOSS가 지키는 규칙입니다. 하위 규칙과 부딪히면 상위 규칙이 우선합니다.': ['Rules ROYALBOSS follows on every user PC. If they conflict with lower rules, upper rules win.', 'すべてのユーザー PC の ROYALBOSS が守るルールです。下位ルールと矛盾する場合は上位ルールが優先します。', '所有用户电脑上的 ROYALBOSS 都遵守的规则。与下级规则冲突时以上级规则为准。', 'Regeln, die ROYALBOSS auf jedem Benutzer-PC einhält. Bei Widerspruch zu unteren Regeln haben obere Regeln Vorrang.'],
  'ROYALBOSS가 유료 Claude·ChatGPT·Gemini를 부를 때만 앞에 붙는 규칙입니다.': ['Rules added in front only when ROYALBOSS calls paid Claude, ChatGPT or Gemini.', 'ROYALBOSS が有料の Claude・ChatGPT・Gemini を呼ぶときだけ先頭に付くルールです。', '仅在 ROYALBOSS 调用付费 Claude·ChatGPT·Gemini 时附加在前面的规则。', 'Regeln, die nur vorangestellt werden, wenn ROYALBOSS kostenpflichtiges Claude, ChatGPT oder Gemini aufruft.'],
  '추가할 규칙 (한 줄에 하나, 여러 줄 가능)': ['Rules to add (one per line, several lines OK)', '追加するルール (1 行に 1 つ、複数行可)', '要添加的规则（每行一条，可多行）', 'Hinzuzufügende Regeln (eine pro Zeile, mehrere möglich)'],
  '추가하고 자동 정리': ['Add and tidy automatically', '追加して自動整理', '添加并自动整理', 'Hinzufügen und automatisch aufräumen'],
  '지금 규칙 ({0}줄)': ['Current rules ({0})', '現在のルール ({0} 行)', '当前规则（{0} 条）', 'Aktuelle Regeln ({0})'],
  '아직 규칙이 없습니다.': ['No rules yet.', 'まだルールがありません。', '还没有规则。', 'Noch keine Regeln.'],
  '이 줄 빼기': ['Remove this rule', 'この行を外す', '移除此条', 'Diese Regel entfernen'],
  '부딪히는 규칙 ({0}건) — 자동으로 지우지 않습니다': ['Conflicting rules ({0}) — not removed automatically', '矛盾するルール ({0} 件) — 自動では削除しません', '冲突规则（{0} 条）— 不会自动删除', 'Widersprüchliche Regeln ({0}) — werden nicht automatisch entfernt'],
  '상위 규칙과 부딪힘 → 상위 우선': ['Conflicts with an upper rule → upper rule wins', '上位ルールと矛盾 → 上位が優先', '与上级规则冲突 → 以上级为准', 'Widerspricht einer oberen Regel → obere Regel hat Vorrang'],
  '뜻이 부딪힐 수 있음': ['May conflict in meaning', '意味が矛盾する可能性', '含义可能冲突', 'Möglicher inhaltlicher Widerspruch'],
  '하위 규칙 빼기': ['Remove lower rule', '下位ルールを外す', '移除下级规则', 'Untere Regel entfernen'],
  'A 남기기': ['Keep A', 'A を残す', '保留 A', 'A behalten'],
  'B 남기기': ['Keep B', 'B を残す', '保留 B', 'B behalten'],
  '이번 정리에서 바뀐 줄': ['Lines changed in this tidy-up', '今回の整理で変わった行', '本次整理中变化的条目', 'Bei diesem Aufräumen geänderte Zeilen'],
  '정리 기록 ({0}개 버전)': ['Tidy history ({0} versions)', '整理履歴 ({0} 個のバージョン)', '整理记录（{0} 个版本）', 'Verlauf ({0} Versionen)'],
  '{0}번 · {1} · {2}줄': ['#{0} · {1} · {2} rules', '{0} 番 · {1} · {2} 行', '第 {0} 版 · {1} · {2} 条', 'Nr. {0} · {1} · {2} Regeln'],
  '지금 버전': ['Current version', '現在のバージョン', '当前版本', 'Aktuelle Version'],
  '{0}번 버전으로 되돌렸습니다': ['Reverted to version {0}', '{0} 番のバージョンに戻しました', '已恢复到第 {0} 版', 'Auf Version {0} zurückgesetzt'],
  '되돌리기': ['Revert', '元に戻す', '恢复', 'Zurücksetzen'],
  '원문 보관 ({0}줄)': ['Originals kept ({0})', '原文の保管 ({0} 行)', '原文存档（{0} 条）', 'Gespeicherte Originale ({0})'],
  '배포판 소스: {0}': ['Release source: {0}', '配布版ソース: {0}', '发行版源代码：{0}', 'Quellcode der Version: {0}'],
  '구글 계정을 확인하지 못했습니다': ['Could not verify the Google account', 'Google アカウントを確認できませんでした', '无法确认 Google 账号', 'Google-Konto konnte nicht bestätigt werden'],
  '이 관리자 서버는 다른 구글 계정({0})으로 설치되었습니다': ['This admin server was installed with a different Google account ({0})', 'この管理サーバーは別の Google アカウント ({0}) でインストールされています', '此管理服务器是用另一个 Google 账号（{0}）安装的', 'Dieser Admin-Server wurde mit einem anderen Google-Konto ({0}) eingerichtet'],
  '관리자 구글 계정 지정: {0}': ['Admin Google account set: {0}', '管理者 Google アカウント指定: {0}', '已指定管理员 Google 账号：{0}', 'Admin-Google-Konto festgelegt: {0}'],
  '관리자 비밀번호 다시 정함': ['Admin password reset', '管理者パスワードを再設定', '已重设管理员密码', 'Admin-Passwort neu festgelegt'],
  '회사 저장 위치 설정: {0} ({1})': ['Company storage set: {0} ({1})', '会社の保存先設定: {0} ({1})', '公司存储位置设置：{0}（{1}）', 'Firmenspeicher festgelegt: {0} ({1})'],
  '회사 구글 드라이브 연결: {0}': ['Company Google Drive connected: {0}', '会社の Google ドライブを接続: {0}', '已连接公司 Google 云端硬盘：{0}', 'Firmen-Google-Drive verbunden: {0}'],
  'NAS 공유 폴더 경로를 넣어 주세요': ['Enter the NAS shared folder path', 'NAS 共有フォルダーのパスを入力してください', '请输入 NAS 共享文件夹路径', 'Bitte den Pfad des NAS-Freigabeordners eingeben'],
  '폴더를 찾지 못했습니다: {0}': ['Folder not found: {0}', 'フォルダーが見つかりません: {0}', '找不到文件夹：{0}', 'Ordner nicht gefunden: {0}'],
  '이 폴더에 쓸 수 없습니다: {0}': ['Cannot write to this folder: {0}', 'このフォルダーに書き込めません: {0}', '无法写入此文件夹：{0}', 'In diesen Ordner kann nicht geschrieben werden: {0}'],
  'NAS 공유 폴더 쓰기 확인: {0}': ['NAS shared folder write check passed: {0}', 'NAS 共有フォルダーの書き込み確認: {0}', 'NAS 共享文件夹写入确认：{0}', 'Schreibtest NAS-Freigabeordner bestanden: {0}'],
  '규칙 종류가 맞지 않습니다': ['Unknown rule type', 'ルールの種類が正しくありません', '规则类型不正确', 'Unbekannter Regeltyp'],
  '규칙 정리({0}): {1}줄, 지운 줄 {2}': ['Rules tidied ({0}): {1} rules, {2} removed', 'ルール整理({0}): {1} 行、削除 {2} 行', '规则整理（{0}）：{1} 条，删除 {2} 条', 'Regeln aufgeräumt ({0}): {1} Regeln, {2} entfernt'],
  '상위': ['upper', '上位', '上级', 'obere'],
  '하위': ['lower', '下位', '下级', 'untere'],
  '추가할 규칙을 입력하세요': ['Enter rules to add', '追加するルールを入力してください', '请输入要添加的规则', 'Bitte Regeln zum Hinzufügen eingeben'],
  '빼기': ['Remove', '外す', '移除', 'Entfernen'],
  '없는 버전입니다': ['No such version', '存在しないバージョンです', '没有该版本', 'Diese Version gibt es nicht'],
  '규칙 되돌리기({0}): {1}번 버전': ['Rules reverted ({0}): version {1}', 'ルールを戻す({0}): {1} 番のバージョン', '规则恢复（{0}）：第 {1} 版', 'Regeln zurückgesetzt ({0}): Version {1}'],
  '계정당 기본 설치 PC 대수: {0}': ['Default PCs per account: {0}', 'アカウントごとの既定のインストール PC 台数: {0}', '每个账号默认可安装电脑数：{0}', 'Standardanzahl PCs pro Konto: {0}'],
  '설치 PC 대수 {0}대: {1}': ['Installed PC limit {0}: {1}', 'インストール PC 台数 {0} 台: {1}', '可安装电脑数 {0} 台：{1}', 'PC-Limit {0}: {1}'],
  '설치 PC 해제: {0} ({1})': ['Installed PC released: {0} ({1})', 'インストール PC 解除: {0} ({1})', '已解除安装电脑：{0}（{1}）', 'Installierter PC freigegeben: {0} ({1})'],
  '이 PC로 옮기기: {0} 해제': ['Move to this PC: {0} released', 'この PC へ移す: {0} を解除', '迁移到此电脑：已解除 {0}', 'Auf diesen PC umziehen: {0} freigegeben'],
  '구글 로그인(클라이언트 ID)을 먼저 설정하세요': ['Set up Google sign-in (client ID) first', '先に Google ログイン(クライアント ID)を設定してください', '请先设置 Google 登录（客户端 ID）', 'Bitte zuerst die Google-Anmeldung (Client-ID) einrichten'],
  '회사 저장 위치': ['Company storage', '会社の保存先', '公司存储位置', 'Firmenspeicher'],
  '지정한 그룹 사용자의 공유 자료는 개인 드라이브가 아니라 회사 저장소에 모입니다. 회사 계정·NAS 접속 정보는 이 관리자 서버에만 있고 사용자 PC에는 가지 않습니다.': ['Shared data of users in the chosen groups goes to company storage instead of personal drives. Company account and NAS credentials stay on this admin server and are never sent to user PCs.', '指定したグループのユーザーの共有資料は、個人ドライブではなく会社の保存先に集まります。会社アカウント・NAS の接続情報はこの管理サーバーだけにあり、ユーザー PC には送られません。', '所选群组用户的共享资料会存到公司存储，而不是个人云端硬盘。公司账号和 NAS 连接信息只保存在此管理服务器上，不会发送到用户电脑。', 'Gemeinsame Daten der Benutzer in den gewählten Gruppen landen im Firmenspeicher statt im persönlichen Drive. Firmenkonto- und NAS-Zugangsdaten bleiben auf diesem Admin-Server und gehen nie an Benutzer-PCs.'],
  '회사 이름': ['Company name', '会社名', '公司名称', 'Firmenname'],
  '사용 안 함': ['Off', '使用しない', '不使用', 'Aus'],
  '회사 구글 드라이브': ['Company Google Drive', '会社の Google ドライブ', '公司 Google 云端硬盘', 'Firmen-Google-Drive'],
  'NAS 공유 폴더': ['NAS shared folder', 'NAS 共有フォルダー', 'NAS 共享文件夹', 'NAS-Freigabeordner'],
  '회사 구글 계정이 아직 연결되지 않았습니다': ['No company Google account connected yet', '会社の Google アカウントはまだ接続されていません', '尚未连接公司 Google 账号', 'Noch kein Firmen-Google-Konto verbunden'],
  '연결된 회사 계정: {0}': ['Connected company account: {0}', '接続された会社アカウント: {0}', '已连接的公司账号：{0}', 'Verbundenes Firmenkonto: {0}'],
  '회사 구글 드라이브를 연결했습니다': ['Company Google Drive connected', '会社の Google ドライブを接続しました', '已连接公司 Google 云端硬盘', 'Firmen-Google-Drive verbunden'],
  '회사 구글 계정 연결': ['Connect company Google account', '会社の Google アカウントを接続', '连接公司 Google 账号', 'Firmen-Google-Konto verbinden'],
  '다른 계정으로 바꾸기': ['Switch to another account', '別のアカウントに変更', '换成其他账号', 'Anderes Konto verwenden'],
  'NAS 공유 폴더 경로 (예: {0})': ['NAS shared folder path (e.g. {0})', 'NAS 共有フォルダーのパス (例: {0})', 'NAS 共享文件夹路径（例：{0}）', 'Pfad des NAS-Freigabeordners (z. B. {0})'],
  '이 폴더에 쓸 수 있습니다': ['This folder is writable', 'このフォルダーに書き込めます', '可以写入此文件夹', 'In diesen Ordner kann geschrieben werden'],
  '저장하고 쓰기 확인': ['Save and test writing', '保存して書き込み確認', '保存并检查写入', 'Speichern und Schreiben testen'],
  '쓰기 확인됨': ['Write check passed', '書き込み確認済み', '已确认可写入', 'Schreibtest bestanden'],
  '아직 쓰기 확인 전': ['Write not checked yet', 'まだ書き込み未確認', '尚未检查写入', 'Schreiben noch nicht getestet'],
  '회사 저장소를 쓸 그룹': ['Groups that use company storage', '会社の保存先を使うグループ', '使用公司存储的群组', 'Gruppen mit Firmenspeicher'],
  '그룹을 먼저 만드세요': ['Create a group first', '先にグループを作成してください', '请先创建群组', 'Bitte zuerst eine Gruppe erstellen'],
  '비밀번호를 새로 정합니다. 예전 비밀번호는 더 쓸 수 없습니다.': ['Set a new password. The old password will no longer work.', 'パスワードを新しく設定します。以前のパスワードは使えなくなります。', '将设置新密码。旧密码将无法再使用。', 'Neues Passwort festlegen. Das alte Passwort funktioniert dann nicht mehr.'],
  '새 비밀번호를 저장했습니다.': ['New password saved.', '新しいパスワードを保存しました。', '已保存新密码。', 'Neues Passwort gespeichert.'],
  '관리자 구글 계정이나 비밀번호를 잃어버리면 웹 콘솔에서 "메일로 코드 받기"를 누르세요. 복구 메일로 8자리 숫자가 갑니다.': ['If you lose the admin Google account or password, press "Get code by email" in the web console. An 8-digit code is sent to the recovery email.', '管理者の Google アカウントやパスワードを失ったら、Web コンソールで「メールでコードを受け取る」を押してください。復旧メールに 8 桁の数字が届きます。', '如果丢失管理员 Google 账号或密码，请在网页控制台点击“通过邮件获取验证码”。8 位数字会发送到恢复邮箱。', 'Wenn Sie das Admin-Google-Konto oder Passwort verlieren, klicken Sie in der Web-Konsole auf "Code per E-Mail". Ein 8-stelliger Code geht an die Wiederherstellungs-E-Mail.'],
  '총괄: ROYALBOSS가 나누고 배정': ['Lead: ROYALBOSS splits and assigns work', '統括: ROYALBOSS が分けて割り当て', '总控：由 ROYALBOSS 拆分和分配', 'Leitung: ROYALBOSS teilt auf und verteilt'],
  '로컬 AI: 분류·요약·1차 오류 분석 (토큰 0)': ['Local AI: sorting, summaries, first error analysis (0 tokens)', 'ローカル AI: 分類・要約・一次エラー分析 (トークン 0)', '本地 AI：分类·摘要·初步错误分析（0 令牌）', 'Lokale KI: Einordnen, Zusammenfassen, erste Fehleranalyse (0 Token)'],
  '무료 실무: 리서치·문서·간단한 일': ['Free worker: research, documents, simple tasks', '無料実務: リサーチ・文書・簡単な作業', '免费实务：调研·文档·简单任务', 'Kostenlose Arbeit: Recherche, Dokumente, einfache Aufgaben'],
  '코딩 AI: 코드 수정과 위험한 일 (처음부터)': ['Coding AI: code changes and risky work (from the start)', 'コーディング AI: コード修正と危険な作業 (最初から)', '编码 AI：代码修改与高风险任务（从一开始）', 'Coding-KI: Codeänderungen und riskante Aufgaben (von Anfang an)'],
  '검수: 다른 계열 AI가 결과 확인': ['Review: an AI from a different family checks the result', '検収: 別系統の AI が結果を確認', '验收：由不同系列的 AI 检查结果', 'Prüfung: eine KI anderer Herkunft prüft das Ergebnis'],
  '이번 일: {0} · 난이도 {1}{2}': ['This task: {0} · difficulty {1}{2}', '今回の作業: {0} · 難易度 {1}{2}', '本次任务：{0} · 难度 {1}{2}', 'Diese Aufgabe: {0} · Schwierigkeit {1}{2}'],
  ' · 위험': [' · risky', ' · 危険', ' · 高风险', ' · riskant'],
  '지금: {0} · {1}': ['Now: {0} · {1}', '現在: {0} · {1}', '当前：{0} · {1}', 'Jetzt: {0} · {1}'],
  '이 PC로 옮기기': ['Move to this PC', 'この PC へ移す', '迁移到此电脑', 'Auf diesen PC umziehen'],
  '회사 NAS 공유 폴더': ['the company NAS shared folder', '会社の NAS 共有フォルダー', '公司 NAS 共享文件夹', 'den NAS-Freigabeordner der Firma'],
  '이 계정은 {0} 소속입니다. 공유 자료(리서치·만든 툴 목록 등)는 개인 드라이브가 아니라 {1}에 저장됩니다. 비밀 값과 개인정보는 올리지 않습니다.': ['This account belongs to {0}. Shared data (research, list of tools you made, etc.) is saved to {1}, not your personal drive. Secrets and personal data are never uploaded.', 'このアカウントは {0} 所属です。共有資料(リサーチ・作成したツール一覧など)は個人ドライブではなく {1} に保存されます。秘密の値や個人情報はアップロードしません。', '此账号属于 {0}。共享资料（调研、自建工具列表等）将保存到 {1}，而不是个人云端硬盘。机密信息和个人信息不会上传。', 'Dieses Konto gehört zu {0}. Gemeinsame Daten (Recherche, Liste eigener Tools usw.) werden in {1} statt im persönlichen Drive gespeichert. Geheimnisse und personenbezogene Daten werden nie hochgeladen.'],
  '확인했습니다': ['Got it', '確認しました', '我已了解', 'Verstanden'],
  '검수': ['Review', '検収', '验收', 'Prüfung'],
  '자동 업데이트 실패: {0}': ['Automatic update failed: {0}', '自動更新に失敗: {0}', '自动更新失败：{0}', 'Automatisches Update fehlgeschlagen: {0}'],
  '따로 떼어 둔 작업 폴더에서 진행합니다(합격하면 원래 폴더에 합침)': ['Working in a separate work folder (merged into the original folder if it passes)', '別に分けた作業フォルダーで進めます(合格すると元のフォルダーに統合)', '在单独的工作文件夹中进行（通过后合并回原文件夹）', 'Arbeit in einem separaten Arbeitsordner (wird bei Erfolg in den Originalordner übernommen)'],
  '무료 AI로 {0}번 막혀 유료 코딩 AI로 넘깁니다(짧은 지시서만 보냄)': ['Free AI got stuck {0} times, handing over to the paid coding AI (sending a short brief only)', '無料 AI で {0} 回止まったので有料コーディング AI に渡します(短い指示書のみ送信)', '免费 AI 卡住了 {0} 次，转交给付费编码 AI（只发送简短说明）', 'Kostenlose KI ist {0}-mal gescheitert, Übergabe an die kostenpflichtige Coding-KI (nur kurze Anweisung)'],
  '검사를 통과해 원래 폴더에 합쳤습니다': ['Checks passed and changes were merged into the original folder', '検査に合格し元のフォルダーに統合しました', '检查通过，已合并到原文件夹', 'Prüfungen bestanden, Änderungen in den Originalordner übernommen'],
  '원래 폴더와 겹치는 변경이 있어 합치지 못했습니다. 결과는 {0} 에 남겨 두었습니다': ['Could not merge because of overlapping changes in the original folder. The result was left in {0}', '元のフォルダーと重なる変更があり統合できませんでした。結果は {0} に残しました', '与原文件夹有重叠修改，无法合并。结果已保留在 {0}', 'Zusammenführen wegen überlappender Änderungen im Originalordner nicht möglich. Ergebnis liegt in {0}'],
  '작업이 통과하지 못해 바뀐 내용을 버렸습니다. 원래 폴더는 그대로입니다': ['The task did not pass, so the changes were discarded. The original folder is unchanged', '作業が合格しなかったため変更を破棄しました。元のフォルダーはそのままです', '任务未通过，已丢弃修改。原文件夹保持不变', 'Die Aufgabe hat nicht bestanden, Änderungen verworfen. Der Originalordner ist unverändert'],
  '검사 통과: {0}': ['Check passed: {0}', '検査合格: {0}', '检查通过：{0}', 'Prüfung bestanden: {0}'],
  '검사 실패({0}): {1}': ['Check failed ({0}): {1}', '検査失敗({0}): {1}', '检查失败（{0}）：{1}', 'Prüfung fehlgeschlagen ({0}): {1}'],
  '오늘 유료 승격 상한({0}번)에 닿아 관리자 승인을 요청했습니다': ['Today\'s paid escalation limit ({0}) was reached, so admin approval was requested', '本日の有料昇格上限({0} 回)に達したため管理者の承認を求めました', '已达到今日付费升级上限（{0} 次），已请求管理员批准', 'Tageslimit für kostenpflichtige Eskalation ({0}) erreicht, Admin-Freigabe angefragt'],
  '유료 승격이 승인되지 않아 멈췄습니다': ['Stopped because paid escalation was not approved', '有料昇格が承認されなかったため停止しました', '付费升级未获批准，已停止', 'Angehalten, da die kostenpflichtige Eskalation nicht genehmigt wurde'],
  '로컬 AI': ['Local AI', 'ローカル AI', '本地 AI', 'Lokale KI'],
  '무료 실무': ['Free worker', '無料実務', '免费实务', 'Kostenlose Arbeit'],
  '코딩 AI': ['Coding AI', 'コーディング AI', '编码 AI', 'Coding-KI'],
  '새 버전 {0}을(를) 자동으로 설치합니다': ['Installing new version {0} automatically', '新しいバージョン {0} を自動でインストールします', '正在自动安装新版本 {0}', 'Neue Version {0} wird automatisch installiert'],
  '이 계정은 설치 PC {0}대를 모두 쓰고 있습니다. "이 PC로 옮기기"를 누르면 가장 오래 안 쓴 PC를 해제하고 이 PC에서 씁니다. 대수를 늘리려면 관리자에게 문의하세요.': ['This account is already using all {0} of its PCs. Press "Move to this PC" to release the PC unused the longest and use this one. Ask your admin to allow more PCs.', 'このアカウントはインストール PC {0} 台をすべて使っています。「この PC へ移す」を押すと、最も長く使っていない PC を解除してこの PC で使えます。台数を増やすには管理者に問い合わせてください。', '此账号已用满 {0} 台安装电脑。点击“迁移到此电脑”将解除最久未用的电脑并在此电脑使用。如需增加台数，请联系管理员。', 'Dieses Konto nutzt bereits alle {0} PCs. Mit "Auf diesen PC umziehen" wird der am längsten ungenutzte PC freigegeben und dieser verwendet. Für mehr PCs wenden Sie sich an den Administrator.'],
  '동작 중': ['Running', '稼働中', '运行中', 'Läuft'],
  '최상위': ['Top', '最上位', '最上层', 'Oberste Ebene'],
  '그 아래 유료·무료 AI에게 나눠 줌': ['hands work down to paid/free AI', '下の有料・無料AIに振り分け', '分配给下层付费/免费 AI', 'verteilt an bezahlte/kostenlose KI darunter'],
  '이 세션 아낀 토큰 {0}': ['Saved this session {0}', 'このセッションの節約 {0}', '本会话节省 {0}', 'In dieser Sitzung gespart {0}'],
  '지휘판': ['Command board', '指揮盤', '指挥板', 'Leitstand'],
  '위로 접기 (위로 밀어도 접혀요)': ['Fold up (or swipe up)', '上に折りたたむ（上にスワイプでも可）', '向上折叠（也可上滑）', 'Nach oben einklappen (oder nach oben wischen)'],
  '첫 설정이 끝나면 접을 수 있어요': ['You can fold it after first setup', '初期設定が終わると折りたためます', '完成首次设置后即可折叠', 'Nach der Ersteinrichtung einklappbar'],
  '상위 규칙 {0}개는 모든 AI에, 하위 규칙 {1}개는 유료 3사에만 붙어요': ['{0} upper rules apply to every AI, {1} lower rules only to the 3 paid AIs', '上位ルール {0} 件はすべてのAIに、下位ルール {1} 件は有料3社だけに適用されます', '{0} 条上层规则适用于所有 AI，{1} 条下层规则仅适用于 3 家付费 AI', '{0} obere Regeln gelten für alle KIs, {1} untere nur für die 3 bezahlten'],
  '규칙 상위 {0} · 하위 {1}': ['Rules upper {0} · lower {1}', 'ルール 上位 {0} · 下位 {1}', '规则 上层 {0} · 下层 {1}', 'Regeln oben {0} · unten {1}'],
  '로컬 AI 총괄 {0} · {1}': ['Local AI in charge {0} · {1}', 'ローカルAI統括 {0} · {1}', '本地 AI 总控 {0} · {1}', 'Lokale KI leitet {0} · {1}'],
  '아낀 토큰(추정) 이번 달 {0} · 이 세션 {1}': ['Tokens saved (est.) this month {0} · this session {1}', '節約トークン（推定）今月 {0} · このセッション {1}', '节省 token（估算）本月 {0} · 本会话 {1}', 'Gesparte Tokens (geschätzt) Monat {0} · Sitzung {1}'],
  '토큰 절약 표시와 AI 배정': ['Token savings and AI assignment', 'トークン節約表示とAI割り当て', 'token 节省显示与 AI 分配', 'Token-Ersparnis und KI-Zuweisung'],
  '토큰 절약 표시': ['Show token savings', 'トークン節約を表示', '显示 token 节省', 'Token-Ersparnis anzeigen'],
  '이 세션 AI 배정': ['AI assignment for this session', 'このセッションのAI割り当て', '本会话的 AI 分配', 'KI-Zuweisung dieser Sitzung'],
  '지휘판 열기': ['Open command board', '指揮盤を開く', '打开指挥板', 'Leitstand öffnen'],
  '펼치기': ['Expand', '展開', '展开', 'Ausklappen'],
  '최상위 · 총괄': ['Top · in charge', '最上位 · 統括', '最上层 · 总控', 'Oberste Ebene · Leitung'],
  '유료 AI · 상위+하위 규칙': ['Paid AI · upper + lower rules', '有料AI · 上位＋下位ルール', '付费 AI · 上层+下层规则', 'Bezahlte KI · obere + untere Regeln'],
  '무료 AI · 상위 규칙': ['Free AI · upper rules', '無料AI · 上位ルール', '免费 AI · 上层规则', 'Kostenlose KI · obere Regeln'],
  '{0} · 규칙 {1}개': ['{0} · {1} rules', '{0} · ルール {1} 件', '{0} · 规则 {1} 条', '{0} · {1} Regeln'],
  '맡은 일: {0}': ['Role: {0}', '担当: {0}', '负责: {0}', 'Aufgabe: {0}'],
  '상태: {0}': ['Status: {0}', '状態: {0}', '状态: {0}', 'Status: {0}'],
  '적용 규칙: {0}개': ['Rules applied: {0}', '適用ルール: {0} 件', '适用规则: {0} 条', 'Angewandte Regeln: {0}'],
  '방금 일을 맡았어요': ['Just handled a task', '直前の作業を担当しました', '刚刚处理了任务', 'Hat gerade eine Aufgabe übernommen'],
  '로컬 AI 설치': ['Install local AI', 'ローカルAIをインストール', '安装本地 AI', 'Lokale KI installieren'],
  '사양·메모리 보기': ['View specs and memory', 'スペック・メモリを見る', '查看配置与内存', 'Ausstattung und Speicher ansehen'],
  '이 AI를 유료 메인으로': ['Make this the main paid AI', 'このAIを有料メインに', '设为付费主力 AI', 'Als bezahlte Haupt-KI festlegen'],
  '규칙 보기': ['View rules', 'ルールを見る', '查看规则', 'Regeln ansehen'],
  '지금 적용 중인 규칙': ['Rules in effect now', '現在適用中のルール', '当前生效的规则', 'Aktuell geltende Regeln'],
  '상위 규칙 (모든 AI)': ['Upper rules (all AIs)', '上位ルール（すべてのAI）', '上层规则（所有 AI）', 'Obere Regeln (alle KIs)'],
  '하위 규칙 (유료 3사에만)': ['Lower rules (paid 3 only)', '下位ルール（有料3社のみ）', '下层规则（仅 3 家付费）', 'Untere Regeln (nur die 3 bezahlten)'],
  '규칙은 관리자 툴의 "규칙" 메뉴에서 추가하고, 중복은 자동으로 정리돼요.': ['Add rules in the admin tool\'s "Rules" menu; duplicates are tidied automatically.', 'ルールは管理ツールの「ルール」メニューで追加し、重複は自動で整理されます。', '在管理工具的“规则”菜单中添加规则，重复项会自动整理。', 'Regeln im Menü "Regeln" des Admin-Tools hinzufügen; Duplikate werden automatisch bereinigt.'],
  '자동으로 나누기': ['Split automatically', '自動で振り分け', '自动分配', 'Automatisch aufteilen'],
  '채팅·요약·리서치·문구·이미지·이름은 무료 AI, 간단한 코딩은 로컬 AI, 어려운 일은 유료 AI': ['Chat, summaries, research, copy, images and names go to free AI; simple coding to local AI; hard work to paid AI', 'チャット・要約・リサーチ・文言・画像・名前は無料AI、簡単なコーディングはローカルAI、難しい作業は有料AI', '聊天、摘要、调研、文案、图片、命名交给免费 AI，简单编码交给本地 AI，难活交给付费 AI', 'Chat, Zusammenfassung, Recherche, Texte, Bilder, Namen → kostenlose KI; einfache Programmierung → lokale KI; Schweres → bezahlte KI'],
  '자동이어도 기획·중요한 일은 아래에서 고른 AI가 해요': ['Even on auto, planning and important work go to the AI chosen below', '自動でも企画・重要な作業は下で選んだAIが行います', '即使自动，策划和重要工作也由下方所选 AI 负责', 'Auch automatisch übernimmt Planung und Wichtiges die unten gewählte KI'],
  '종류마다 맡길 AI를 고르세요': ['Choose an AI for each kind of work', '種類ごとに任せるAIを選んでください', '为每类工作选择 AI', 'Wählen Sie für jede Art eine KI'],
  '지우기·배포·결제처럼 위험한 일은 어떤 설정에서도 유료 코딩 AI가 해요.': ['Risky work such as deleting, deploying or payments always goes to the paid coding AI.', '削除・デプロイ・決済など危険な作業は、どの設定でも有料コーディングAIが行います。', '删除、部署、支付等高风险工作在任何设置下都由付费编码 AI 处理。', 'Riskantes wie Löschen, Deployment oder Zahlungen übernimmt immer die bezahlte Programmier-KI.'],
  '로그인되어 있어요': ['Already signed in', 'ログイン済みです', '已登录', 'Bereits angemeldet'],
  '아래 버튼으로 구글 계정에 한 번 로그인해 주세요': ['Sign in once with your Google account using the button below', '下のボタンでGoogleアカウントに一度ログインしてください', '请用下方按钮登录一次 Google 账号', 'Melden Sie sich einmal mit dem Button unten bei Google an'],
  '관리자 서버가 구글 로그인을 켜면 여기서 한 번만 로그인해요': ['When the admin server turns on Google sign-in, you sign in here once', '管理サーバーがGoogleログインを有効にすると、ここで一度だけログインします', '管理服务器开启 Google 登录后，在此登录一次即可', 'Sobald der Admin-Server Google-Anmeldung aktiviert, melden Sie sich hier einmal an'],
  '브라우저에서 로그인하는 중…': ['Signing in in the browser…', 'ブラウザでログイン中…', '正在浏览器中登录…', 'Anmeldung im Browser…'],
  '로그인했어요': ['Signed in', 'ログインしました', '已登录', 'Angemeldet'],
  '관리자 승인을 기다리는 중이에요. 설정은 계속 진행해요': ['Waiting for admin approval. Setup continues', '管理者の承認待ちです。設定は続けます', '正在等待管理员批准，设置继续进行', 'Warte auf Admin-Freigabe. Die Einrichtung läuft weiter'],
  '로그인하지 못했어요: {0}': ['Could not sign in: {0}', 'ログインできませんでした: {0}', '登录失败: {0}', 'Anmeldung fehlgeschlagen: {0}'],
  '이 기기에서는 로컬 AI를 쓰지 않아요': ['Local AI is not used on this device', 'この端末ではローカルAIを使いません', '此设备不使用本地 AI', 'Auf diesem Gerät wird keine lokale KI genutzt'],
  'PC 사양을 재는 중…': ['Measuring PC specs…', 'PCスペックを測定中…', '正在检测电脑配置…', 'PC-Ausstattung wird ermittelt…'],
  '{0} · 로컬 AI 런타임(Ollama) 설치 중…': ['{0} · installing local AI runtime (Ollama)…', '{0} · ローカルAIランタイム（Ollama）をインストール中…', '{0} · 正在安装本地 AI 运行时（Ollama）…', '{0} · Lokale KI-Laufzeit (Ollama) wird installiert…'],
  'Ollama 설치 실패': ['Ollama install failed', 'Ollamaのインストールに失敗', 'Ollama 安装失败', 'Ollama-Installation fehlgeschlagen'],
  '{0} · 추천 {1} 받는 중 {2}%': ['{0} · downloading recommended {1} {2}%', '{0} · 推奨 {1} をダウンロード中 {2}%', '{0} · 正在下载推荐的 {1} {2}%', '{0} · Empfohlenes {1} wird geladen {2}%'],
  '{0} 받기 실패': ['Failed to download {0}', '{0} のダウンロードに失敗', '{0} 下载失败', 'Download von {0} fehlgeschlagen'],
  '{0} · 총괄 로컬 AI: {1}': ['{0} · local AI in charge: {1}', '{0} · 統括ローカルAI: {1}', '{0} · 总控本地 AI: {1}', '{0} · leitende lokale KI: {1}'],
  '로컬 AI 설치를 마치지 못했어요: {0}. 나중에 채팅에 "로컬 AI 설치해줘"라고 하면 이어서 해요': ['Local AI setup did not finish: {0}. Later, type "로컬 AI 설치해줘" in chat to continue', 'ローカルAIの設定が完了しませんでした: {0}。後でチャットに「로컬 AI 설치해줘」と入力すると続きを行います', '本地 AI 安装未完成: {0}。之后在聊天中输入“로컬 AI 설치해줘”即可继续', 'Lokale KI wurde nicht fertig eingerichtet: {0}. Später im Chat "로컬 AI 설치해줘" eingeben, um fortzufahren'],
  '둘째 로컬 AI {0} 받는 중 {1}%': ['Downloading second local AI {0} {1}%', '2つ目のローカルAI {0} をダウンロード中 {1}%', '正在下载第二个本地 AI {0} {1}%', 'Zweite lokale KI {0} wird geladen {1}%'],
  '쓰던 프로젝트·세션을 찾는 중…': ['Finding your projects and sessions…', '使っていたプロジェクト・セッションを探しています…', '正在查找以前的项目和会话…', 'Bisherige Projekte und Sitzungen werden gesucht…'],
  '둘째 로컬 AI: {0}': ['Second local AI: {0}', '2つ目のローカルAI: {0}', '第二个本地 AI: {0}', 'Zweite lokale KI: {0}'],
  '이 PC에서 쓰던 기록이 없어요': ['No history found on this PC', 'このPCに使用履歴がありません', '此电脑上没有使用记录', 'Auf diesem PC wurde kein Verlauf gefunden'],
  '가져옴(프로젝트/세션): {0}': ['Imported (projects/sessions): {0}', '取り込み（プロジェクト/セッション）: {0}', '已导入（项目/会话）: {0}', 'Importiert (Projekte/Sitzungen): {0}'],
  '가져오기를 마치지 못했어요: {0}': ['Import did not finish: {0}', '取り込みが完了しませんでした: {0}', '导入未完成: {0}', 'Import nicht abgeschlossen: {0}'],
  '무료 AI를 찾는 중…': ['Looking for free AI…', '無料AIを探しています…', '正在查找免费 AI…', 'Kostenlose KI wird gesucht…'],
  'FreeLLMapi 연결됨': ['FreeLLMapi connected', 'FreeLLMapi 接続済み', 'FreeLLMapi 已连接', 'FreeLLMapi verbunden'],
  'FreeLLMapi가 아직 없어요. 아래 "무료 AI 연결"을 누르면 설치·키 안내까지 이어서 해요': ['FreeLLMapi is not set up yet. Press "Connect free AI" below to install it and get key guidance', 'FreeLLMapiはまだありません。下の「無料AIを接続」を押すとインストールとキー案内まで続けます', '尚未安装 FreeLLMapi。点击下方“连接免费 AI”即可安装并获取密钥指引', 'FreeLLMapi fehlt noch. Unten "Kostenlose KI verbinden" drücken, um sie zu installieren und Schlüsselhinweise zu erhalten'],
  '구글 로그인 한 번': ['One Google sign-in', 'Googleログイン1回', '一次 Google 登录', 'Einmal Google-Anmeldung'],
  'PC 사양 조사 → 로컬 AI 몸체 설치 (총괄)': ['Check PC specs → install main local AI (in charge)', 'PCスペック確認 → ローカルAI本体をインストール（統括）', '检测电脑配置 → 安装本地 AI 主体（总控）', 'PC prüfen → lokale Haupt-KI installieren (Leitung)'],
  '둘째 로컬 AI → 쓰던 프로젝트·세션 가져오기': ['Second local AI → import your projects and sessions', '2つ目のローカルAI → 使っていたプロジェクト・セッションを取り込み', '第二个本地 AI → 导入以前的项目和会话', 'Zweite lokale KI → bisherige Projekte und Sitzungen importieren'],
  '무료 API 연결 (반자동)': ['Connect free APIs (semi-automatic)', '無料API接続（半自動）', '连接免费 API（半自动）', 'Kostenlose APIs verbinden (halbautomatisch)'],
  'ROYALBOSS 첫 설정': ['ROYALBOSS first setup', 'ROYALBOSS 初期設定', 'ROYALBOSS 首次设置', 'ROYALBOSS Ersteinrichtung'],
  '구글 로그인 한 번이면 끝이에요. 나머지는 자동으로 진행돼요.': ['One Google sign-in is all you do. The rest runs automatically.', 'Googleログイン1回で終わりです。残りは自動で進みます。', '只需登录一次 Google，其余自动完成。', 'Nur einmal bei Google anmelden – der Rest läuft automatisch.'],
  '구글 계정으로 로그인': ['Sign in with Google', 'Googleアカウントでログイン', '使用 Google 账号登录', 'Mit Google anmelden'],
  '무료 AI 연결': ['Connect free AI', '無料AIを接続', '连接免费 AI', 'Kostenlose KI verbinden'],
  '시작하기': ['Get started', '始める', '开始使用', 'Loslegen'],
  '나중에 마저 하기 (설치는 뒤에서 계속돼요)': ['Finish later (installs continue in the background)', '後で続ける（インストールは裏で続きます）', '稍后完成（安装在后台继续）', 'Später abschließen (Installation läuft im Hintergrund weiter)'],
  '쓰던 프로젝트·세션': ['Your projects and sessions', '使っていたプロジェクト・セッション', '以前的项目和会话', 'Bisherige Projekte und Sitzungen'],
  '이 PC에서 찾은 Claude Code·Codex·Gemini 기록이 아직 없어요': ['No Claude Code, Codex or Gemini history found on this PC yet', 'このPCでClaude Code・Codex・Geminiの履歴はまだ見つかっていません', '此电脑上尚未找到 Claude Code、Codex、Gemini 的记录', 'Auf diesem PC noch kein Verlauf von Claude Code, Codex oder Gemini gefunden'],
  '세션 {0}개 더 있어요': ['{0} more sessions', 'あと {0} 件のセッションがあります', '还有 {0} 个会话', '{0} weitere Sitzungen'],
  '웹 대화 내보내기 파일 넣기': ['Add a web chat export file', 'Web会話のエクスポートファイルを追加', '添加网页对话导出文件', 'Web-Chat-Exportdatei hinzufügen'],
  'claude.ai·ChatGPT의 conversations.json': ['conversations.json from claude.ai or ChatGPT', 'claude.ai・ChatGPTの conversations.json', 'claude.ai、ChatGPT 的 conversations.json', 'conversations.json von claude.ai oder ChatGPT'],
  '이 파일에서 대화 목록을 찾지 못했어요. 내보내기 안의 conversations.json을 골라 주세요.': ['No chat list found in this file. Pick conversations.json from the export.', 'このファイルに会話一覧が見つかりません。エクスポート内の conversations.json を選んでください。', '此文件中找不到对话列表。请选择导出中的 conversations.json。', 'In dieser Datei wurde keine Chatliste gefunden. Wählen Sie conversations.json aus dem Export.'],
  '웹 대화 {0}개를 왼쪽 메뉴에 넣었어요': ['Added {0} web chats to the left menu', 'Web会話 {0} 件を左メニューに追加しました', '已将 {0} 个网页对话加入左侧菜单', '{0} Web-Chats zum linken Menü hinzugefügt'],
  '이 세션 아낀 토큰(추정) {0}': ['Saved this session (est.) {0}', 'このセッションの節約（推定）{0}', '本会话节省（估算）{0}', 'In dieser Sitzung gespart (geschätzt) {0}'],
  'AI 배정: 자동 · 기획 {0}': ['AI assignment: auto · planning {0}', 'AI割り当て: 自動 · 企画 {0}', 'AI 分配: 自动 · 策划 {0}', 'KI-Zuweisung: automatisch · Planung {0}'],
  'AI 배정: 수동': ['AI assignment: manual', 'AI割り当て: 手動', 'AI 分配: 手动', 'KI-Zuweisung: manuell'],
  '로컬 AI 설치 전': ['Local AI not installed', 'ローカルAI未インストール', '尚未安装本地 AI', 'Lokale KI nicht installiert'],
  '총괄 · 일 나누기 · 대화 요약': ['In charge · splits work · summarizes chats', '統括 · 作業の振り分け · 会話要約', '总控 · 分配任务 · 对话摘要', 'Leitung · verteilt Arbeit · fasst Chats zusammen'],
  '둘째 로컬 AI · 요약·가져오기': ['Second local AI · summaries and imports', '2つ目のローカルAI · 要約・取り込み', '第二个本地 AI · 摘要与导入', 'Zweite lokale KI · Zusammenfassungen und Importe'],
  '코드 수정 · 어려운 일': ['Code changes · hard work', 'コード修正 · 難しい作業', '修改代码 · 难活', 'Codeänderungen · schwere Aufgaben'],
  '검수 · 어려운 일': ['Review · hard work', '検収 · 難しい作業', '审查 · 难活', 'Prüfung · schwere Aufgaben'],
  '리서치 · 문구 · 이미지 · 간단한 일': ['Research · copy · images · simple work', 'リサーチ · 文言 · 画像 · 簡単な作業', '调研 · 文案 · 图片 · 简单工作', 'Recherche · Texte · Bilder · einfache Aufgaben'],
  '키 연결 업체 {0}곳': ['{0} providers with keys', 'キー接続の事業者 {0} 社', '已接入密钥的服务商 {0} 家', '{0} Anbieter mit Schlüssel'],
  '지금: {0} · 규칙 {1}개 · 연결 {2}/{3}': ['Now: {0} · {1} rules · connected {2}/{3}', '現在: {0} · ルール {1} 件 · 接続 {2}/{3}', '当前: {0} · 规则 {1} 条 · 已连接 {2}/{3}', 'Jetzt: {0} · {1} Regeln · verbunden {2}/{3}'],
  '기획·중요한 일': ['Planning and important work', '企画・重要な作業', '策划与重要工作', 'Planung und Wichtiges'],
  '쉬운 코딩': ['Easy coding', '簡単なコーディング', '简单编码', 'Einfache Programmierung'],
  '어려운 코딩': ['Hard coding', '難しいコーディング', '复杂编码', 'Schwierige Programmierung'],
  '리서치·문구': ['Research and copy', 'リサーチ・文言', '调研与文案', 'Recherche und Texte'],
  '무료 AI': ['Free AI', '無料AI', '免费 AI', 'Kostenlose KI'],
  '유료 AI': ['Paid AI', '有料AI', '付费 AI', 'Bezahlte KI'],
  '세션 가져오기 실패: {0}': ['Session import failed: {0}', 'セッションの取り込みに失敗: {0}', '会话导入失败: {0}', 'Sitzungsimport fehlgeschlagen: {0}'],
  'ROYALBOSS 대화': ['ROYALBOSS chat', 'ROYALBOSS の会話', 'ROYALBOSS 对话', 'ROYALBOSS-Chat'],
  '추정치예요. 같은 일을 모두 유료 AI로 했을 때와 비교한 값이에요.': ['Estimate: compared with doing the same work entirely on paid AI.', '推定値です。同じ作業をすべて有料AIで行った場合との比較です。', '估算值：与全部用付费AI完成同样工作相比。', 'Schätzung: verglichen damit, dieselbe Arbeit komplett mit bezahlter KI zu erledigen.'],
  '끌어서 다른 칸에 놓으면 이 세션에서 그 AI가 맡아요': ['Drag it to another column and that AI takes it in this session', '別の列にドラッグすると、このセッションではそのAIが担当します', '拖到另一栏，本会话中就由那个AI负责', 'In eine andere Spalte ziehen – dann übernimmt diese KI in dieser Sitzung'],
  '이 세션 일 나누기 — 끌어서 바꿔 보세요': ['Split this session\'s work — drag to try it', 'このセッションの作業分担 — ドラッグで試してみましょう', '本会话的分工 — 拖动试试看', 'Arbeit dieser Sitzung aufteilen – zum Ausprobieren ziehen'],
  '추정치예요. 보통 개발 세션의 일 비중으로 셌고, 같은 일을 모두 유료 AI로 했을 때와 비교해요. 위험한 일은 언제나 유료 AI가 해요.': ['Estimate based on a typical development session\'s mix of work, compared with doing it all on paid AI. Risky tasks always go to paid AI.', '一般的な開発セッションの作業比率による推定で、すべて有料AIで行った場合と比較します。危険な作業は常に有料AIが行います。', '按一般开发会话的工作比例估算，与全部用付费AI相比。危险操作始终由付费AI执行。', 'Schätzung anhand der üblichen Arbeitsverteilung einer Entwicklungssitzung, verglichen mit ausschließlich bezahlter KI. Riskante Aufgaben übernimmt immer bezahlte KI.'],
  '유료 AI 몫': ['Paid AI share', '有料AIの割合', '付费AI占比', 'Anteil bezahlte KI'],
  '유료 {0}% · 아끼는 비율 {1}% (추정)': ['Paid {0}% · saving {1}% (est.)', '有料 {0}% · 節約 {1}%(推定)', '付费 {0}% · 节省 {1}%(估算)', 'Bezahlt {0}% · Ersparnis {1}% (geschätzt)'],
  '아껴 쓰기': ['Save', '節約', '节省', 'Sparen'],
  '품질 우선': ['Quality first', '品質優先', '质量优先', 'Qualität zuerst'],
  '균형(기본)': ['Balanced (default)', 'バランス(既定)', '均衡(默认)', 'Ausgewogen (Standard)'],
  '이 PC에 이미 {0}이(가) 있어 새로 설치하지 않았어요. 그 프로그램 연결은 다음 버전에서 해요': ['{0} is already on this PC, so nothing new was installed. Connecting to it comes in the next version.', 'このPCにはすでに{0}があるため、新たにインストールしませんでした。接続は次のバージョンで対応します。', '此电脑已有{0}，因此未新安装。连接该程序将在下个版本支持。', '{0} ist auf diesem PC bereits vorhanden, daher wurde nichts neu installiert. Die Anbindung folgt in der nächsten Version.'],
  '{0}이(가) 이미 실행 중이라 로컬 AI를 하나 더 켜지 않았어요. 그 프로그램을 끄면 ROYALBOSS가 켭니다': ['{0} is already running, so no second local AI was started. Close it and ROYALBOSS will start its own.', '{0}がすでに実行中のため、ローカルAIをもう1つ起動しませんでした。そのプログラムを閉じるとROYALBOSSが起動します。', '{0}已在运行，因此没有再启动一个本地AI。关闭该程序后ROYALBOSS会启动。', '{0} läuft bereits, daher wurde keine weitere lokale KI gestartet. Schließen Sie das Programm, dann startet ROYALBOSS.'],
  '이 PC에는 로컬 AI 모델을 {0}개까지만 둬요(지금 {1}: {2}). 여러 개를 함께 돌리면 메모리·그래픽카드에 무리가 가서 막았어요. 쓰지 않는 모델을 지우면 받을 수 있어요': ['This PC keeps at most {0} local AI models (now {1}: {2}). Running many strains memory and the graphics card, so this was blocked. Delete an unused model to download another.', 'このPCに置けるローカルAIモデルは{0}個までです(現在{1}: {2})。複数を動かすとメモリ・グラフィックカードに負担がかかるため止めました。使わないモデルを削除すると取得できます。', '此电脑最多保留{0}个本地AI模型(当前{1}: {2})。同时运行多个会加重内存和显卡负担，因此已阻止。删除不用的模型后即可下载。', 'Auf diesem PC sind höchstens {0} lokale KI-Modelle erlaubt (jetzt {1}: {2}). Mehrere gleichzeitig belasten Speicher und Grafikkarte, daher blockiert. Löschen Sie ein ungenutztes Modell, um ein anderes zu laden.'],
  '내 구성': ['My setup', 'マイ構成', '我的配置', 'Meine Einstellung'],
  '지금 구성을 "내 구성"으로 저장': ['Save the current setup as "My setup"', '現在の構成を「マイ構成」として保存', '将当前配置保存为"我的配置"', 'Aktuelle Einstellung als „Meine Einstellung“ speichern'],
  '방금 {0}%p': ['just now {0}%p', '今 {0}%p', '刚才 {0}%p', 'eben {0} %-Pkt.'],
  '이 PC에서 쓰던 프로젝트 ({0})': ['Projects used on this PC ({0})', 'このPCで使っていたプロジェクト({0})', '此电脑上用过的项目({0})', 'Auf diesem PC genutzte Projekte ({0})'],
  'Claude Code·Codex·Gemini 기록에서 찾았어요. "연결"을 누르면 위 목록에 들어가 여기서 일을 시킬 수 있어요.': ['Found in Claude Code, Codex and Gemini history. Press "Connect" to add it above and give it work here.', 'Claude Code・Codex・Geminiの履歴から見つけました。「接続」を押すと上の一覧に入り、ここから作業を指示できます。', '从Claude Code、Codex、Gemini记录中找到。点"连接"即可加入上方列表并在此派活。', 'Aus dem Verlauf von Claude Code, Codex und Gemini gefunden. „Verbinden“ fügt es oben hinzu, dann können Sie hier Aufgaben geben.'],
  '세션 {0}개': ['{0} sessions', 'セッション{0}件', '{0}个会话', '{0} Sitzungen'],
  'FreeLLMapi를 찾았어요. 키만 넣으면 돼요. 아래 "무료 AI 연결"을 누르면 키 넣기까지 안내해요': ['FreeLLMapi was found; only the key is missing. Press "Connect free AI" below and it guides you through adding the key.', 'FreeLLMapiを見つけました。キーを入れるだけです。下の「無料AI接続」を押すとキーの入力まで案内します。', '已找到FreeLLMapi，只差密钥。点下方"连接免费AI"会引导填入密钥。', 'FreeLLMapi gefunden, nur der Schlüssel fehlt. Unten „Kostenlose KI verbinden“ drücken – die Schlüsseleingabe wird erklärt.'],
  'PC ROYALBOSS 리모트': ['PC ROYALBOSS remote', 'PC ROYALBOSS リモート', 'PC ROYALBOSS 遥控', 'PC-ROYALBOSS-Fernbedienung'],
  'PC ROYALBOSS → 설정 → 휴대폰 연결 허용을 켜고, 나오는 연결 코드를 여기에 붙여 넣으세요. 연결하면 PC 화면이 그대로 보이고 똑같이 조작할 수 있습니다.': ['On the PC, open ROYALBOSS → Settings → turn on Allow phone connection, then paste the pairing code here. Once connected you see the PC screen as is and can operate it the same way.', 'PCのROYALBOSS → 設定 → スマホ接続を許可をオンにし、表示される接続コードをここに貼り付けてください。接続するとPC画面がそのまま表示され、同じように操作できます。', '在 PC 的 ROYALBOSS → 设置 → 打开允许手机连接，把显示的连接码粘贴到这里。连接后会原样显示 PC 画面，并可同样操作。', 'Am PC in ROYALBOSS → Einstellungen → Handy-Verbindung erlauben einschalten und den angezeigten Verbindungscode hier einfügen. Danach siehst du den PC-Bildschirm unverändert und bedienst ihn genauso.'],
  'PC {0} 조작 중': ['Controlling PC {0}', 'PC {0} を操作中', '正在操作 PC {0}', 'PC {0} wird bedient'],
  'PC에 연결하는 중…': ['Connecting to the PC…', 'PCに接続中…', '正在连接 PC…', 'Verbinde mit dem PC…'],
  'PC와 연결이 끊겼습니다. 다시 연결합니다…': ['Lost connection to the PC. Reconnecting…', 'PCとの接続が切れました。再接続します…', '与 PC 的连接已断开，正在重新连接…', 'Verbindung zum PC getrennt. Verbinde neu…'],
  '글자 입력': ['Type text', '文字入力', '输入文字', 'Text eingeben'],
  '화면 맞춤': ['Fit screen', '画面に合わせる', '适应屏幕', 'Bildschirm einpassen'],
  '뒤로': ['Back', '戻る', '返回', 'Zurück'],
  '다시 연결': ['Reconnect', '再接続', '重新连接', 'Neu verbinden'],
  '다른 PC에 연결': ['Connect to another PC', '別のPCに接続', '连接其他 PC', 'Mit anderem PC verbinden'],
  'PC 화면을 받는 중…': ['Receiving the PC screen…', 'PC画面を受信中…', '正在接收 PC 画面…', 'PC-Bildschirm wird empfangen…'],
  'PC ROYALBOSS가 켜져 있고 같은 와이파이인지 확인하세요': ['Check that ROYALBOSS is running on the PC and you are on the same Wi-Fi', 'PCでROYALBOSSが起動していて同じWi-Fiか確認してください', '请确认 PC 上的 ROYALBOSS 已打开且在同一 Wi-Fi', 'Prüfe, ob ROYALBOSS am PC läuft und du im selben WLAN bist'],
  'PC 화면의 글자칸에 그대로 입력됩니다': ['Typed straight into the text field on the PC screen', 'PC画面の入力欄にそのまま入力されます', '将直接输入到 PC 画面的文本框', 'Wird direkt in das Textfeld auf dem PC-Bildschirm getippt'],
  '지우기': ['Delete', '削除', '删除', 'Löschen'],
  '휴대폰에서 조작 중': ['Phone is controlling', 'スマホから操作中', '手机正在操作', 'Handy steuert'],
  '휴대폰 ROYALBOSS 앱 첫 화면에 이 코드를 붙여 넣으면 이 PC 화면을 휴대폰에서 그대로 보고 똑같이 조작할 수 있습니다.': ['Paste this code on the first screen of the ROYALBOSS phone app to see and operate this PC screen from your phone exactly as here.', 'スマホのROYALBOSSアプリの最初の画面にこのコードを貼り付けると、このPC画面をスマホでそのまま見て同じように操作できます。', '在手机 ROYALBOSS 应用首屏粘贴此代码，即可在手机上原样查看并同样操作此 PC 画面。', 'Füge diesen Code auf dem ersten Bildschirm der ROYALBOSS-Handy-App ein, um diesen PC-Bildschirm vom Handy aus genauso zu sehen und zu bedienen.'],
  '프로젝트 틀 파일을 만들까요?': ['Create the project template files?', 'プロジェクトのテンプレートファイルを作りますか?', '要创建项目模板文件吗?', 'Projektvorlagen-Dateien anlegen?'],
  '{0} 폴더에 아래 파일이 없어요. 만들면 AI가 할 일·결정·버그를 이 파일에 적어 가며 일해요.\n\n{1}': ['These files are missing in {0}. If created, the AI keeps tasks, decisions and bugs in them as it works.\n\n{1}', '{0} フォルダに次のファイルがありません。作成すると、AIが作業・決定・バグをこれらに記録しながら作業します。\n\n{1}', '{0} 文件夹中没有以下文件。创建后AI会在其中记录任务、决定和缺陷。\n\n{1}', 'In {0} fehlen diese Dateien. Wenn angelegt, notiert die KI darin Aufgaben, Entscheidungen und Fehler.\n\n{1}'],
  '만들지 않고 연결': ['Connect without creating', '作成せずに接続', '不创建直接连接', 'Ohne Anlegen verbinden'],
  '만들고 연결': ['Create and connect', '作成して接続', '创建并连接', 'Anlegen und verbinden'],
  '휴대폰 ROYALBOSS 앱 첫 화면에 이 코드를 붙여 넣으면 이 PC의 기능을 휴대폰에서 같은 메뉴로 쓸 수 있습니다. 실행은 이 PC가 합니다.': ['Paste this code on the first screen of the ROYALBOSS phone app to use this PC\'s features from your phone with the same menus. This PC does the work.', 'スマホのROYALBOSSアプリの最初の画面にこのコードを貼り付けると、このPCの機能をスマホから同じメニューで使えます。実行はこのPCが行います。', '在手机 ROYALBOSS 应用首屏粘贴此代码，即可在手机上用相同菜单使用此 PC 的功能。实际执行由此 PC 完成。', 'Füge diesen Code auf dem ersten Bildschirm der ROYALBOSS-Handy-App ein, um die Funktionen dieses PCs mit denselben Menüs vom Handy aus zu nutzen. Die Arbeit erledigt dieser PC.'],
  'PC ROYALBOSS → 설정 → 휴대폰 연결 허용을 켜고, 나오는 연결 코드를 여기에 붙여 넣으세요. 연결하면 PC의 기능을 휴대폰에서 그대로 쓸 수 있고, 실행은 PC가 합니다.': ['On the PC, open ROYALBOSS → Settings → turn on Allow phone connection, then paste the pairing code here. Once connected you can use the PC\'s features from your phone; the PC does the work.', 'PCのROYALBOSS → 設定 → スマホ接続を許可をオンにし、表示される接続コードをここに貼り付けてください。接続するとPCの機能をスマホからそのまま使え、実行はPCが行います。', '在 PC 的 ROYALBOSS → 设置 → 打开允许手机连接，把显示的连接码粘贴到这里。连接后可在手机上直接使用 PC 的功能，实际执行由 PC 完成。', 'Am PC in ROYALBOSS → Einstellungen → Handy-Verbindung erlauben einschalten und den angezeigten Verbindungscode hier einfügen. Danach nutzt du die Funktionen des PCs vom Handy aus; die Arbeit erledigt der PC.'],
  'PC에 말하기 (명령·질문 모두 PC가 처리)': ['Talk to the PC (commands and questions are handled by the PC)', 'PCに話す（命令も質問もPCが処理）', '对 PC 说（命令和问题都由 PC 处理）', 'Mit dem PC sprechen (Befehle und Fragen erledigt der PC)'],
  'PC에 등록된 프로젝트가 없습니다': ['No projects registered on the PC', 'PCに登録されたプロジェクトはありません', 'PC 上没有已登记的项目', 'Auf dem PC sind keine Projekte eingetragen'],
  '다시 읽기': ['Reload', '再読み込み', '重新读取', 'Neu laden'],
  '메인 AI': ['Main AI', 'メインAI', '主 AI', 'Haupt-KI'],
  'PC에서 {0} 연결하기': ['Connect {0} on the PC', 'PCで{0}を接続', '在 PC 上连接 {0}', '{0} am PC verbinden'],
  '이 세션의 AI 배정: 자동': ['AI assignment for this session: automatic', 'このセッションのAI割り当て: 自動', '此会话的 AI 分配：自动', 'KI-Zuweisung für diese Sitzung: automatisch'],
  '규칙 위 {0}개 · 아래 {1}개': ['Rules: {0} upper · {1} lower', 'ルール 上位 {0}件 · 下位 {1}件', '规则 上层 {0} 条 · 下层 {1} 条', 'Regeln: {0} oben · {1} unten'],
  'PC가 앞의 일을 처리하는 중입니다': ['The PC is still working on the previous request', 'PCが前の作業を処理中です', 'PC 正在处理上一个请求', 'Der PC arbeitet noch an der vorigen Anfrage'],
  '연결 코드를 가진 휴대폰은 이 PC의 채팅·프로젝트·세션 제목을 보고 조작할 수 있어요. 믿을 수 있는 와이파이에서만 켜고, 코드를 다른 사람에게 주지 마세요.': ['A phone with the pairing code can see and operate this PC\'s chat, projects and session titles. Turn this on only on a Wi-Fi you trust and don\'t share the code.', '接続コードを持つスマホは、このPCのチャット・プロジェクト・セッション名を見て操作できます。信頼できるWi-Fiでのみオンにし、コードを他人に渡さないでください。', '持有连接码的手机可以查看并操作此 PC 的聊天、项目和会话标题。请只在可信的 Wi-Fi 上开启，不要把代码交给他人。', 'Ein Handy mit dem Verbindungscode kann Chat, Projekte und Sitzungstitel dieses PCs sehen und bedienen. Nur in einem vertrauenswürdigen WLAN einschalten und den Code nicht weitergeben.'],
  'PC에 닿지 않습니다. PC가 켜져 있고 절전 상태가 아닌지, 같은 와이파이인지, 윈도우 방화벽에서 ROYALBOSS가 허용됐는지 확인하세요.': ['Can\'t reach the PC. Check that it is on and not asleep, on the same Wi-Fi, and that Windows Firewall allows ROYALBOSS.', 'PCに接続できません。PCが起動中でスリープしていないか、同じWi-Fiか、WindowsファイアウォールでROYALBOSSが許可されているか確認してください。', '无法连接 PC。请确认 PC 已开机且未休眠、在同一 Wi-Fi，并且 Windows 防火墙已允许 ROYALBOSS。', 'PC nicht erreichbar. Prüfe, ob er an ist und nicht schläft, im selben WLAN ist und die Windows-Firewall ROYALBOSS erlaubt.'],
  'PC는 v{0}, 휴대폰은 v{1}입니다. 설정에서 업데이트해 버전을 맞추세요.': ['PC is v{0}, phone is v{1}. Update in Settings so the versions match.', 'PCはv{0}、スマホはv{1}です。設定から更新してバージョンを合わせてください。', 'PC 为 v{0}，手机为 v{1}。请在设置中更新以统一版本。', 'PC hat v{0}, Handy hat v{1}. Aktualisiere in den Einstellungen, damit die Versionen gleich sind.'],
  '최상위 지휘 OpenClaw · {0}': ['Top command: OpenClaw · {0}', '最上位の指揮 OpenClaw · {0}', '最高指挥 OpenClaw · {0}', 'Oberste Leitung: OpenClaw · {0}'],
  '창구 켜기': ['Turn on endpoint', '窓口をオン', '开启接口', 'Endpunkt einschalten'],
  '로컬 AI 총괄로 되돌리기': ['Return command to local AI', 'ローカルAIの統括に戻す', '交还给本地 AI 统筹', 'Leitung an lokale KI zurückgeben'],
  '최상위 지휘로 쓰기': ['Use as top command', '最上位の指揮に使う', '设为最高指挥', 'Als oberste Leitung nutzen'],
  '최상위 지휘: {0}': ['Top command: {0}', '最上位の指揮: {0}', '最高指挥：{0}', 'Oberste Leitung: {0}'],
  '최상위 지휘를 로컬 AI로 되돌렸습니다. OpenClaw는 켜진 채로 두고 일만 맡기지 않아요.': ['Top command is back with the local AI. OpenClaw stays running but gets no work.', '最上位の指揮をローカルAIに戻しました。OpenClawは起動したままで、仕事は任せません。', '最高指挥已交还本地 AI。OpenClaw 保持运行，但不再分配任务。', 'Die oberste Leitung liegt wieder bei der lokalen KI. OpenClaw läuft weiter, bekommt aber keine Aufgaben.'],
  'OpenClaw를 최상위 지휘로 바꿨습니다. 애매한 일 나누기와 로컬 칸 일은 OpenClaw가 먼저 맡아요.': ['OpenClaw is now the top command. It decides unclear task splits first and takes local-slot work.', 'OpenClawを最上位の指揮にしました。曖昧な仕事の振り分けとローカル枠の仕事はOpenClawが先に担当します。', '已将 OpenClaw 设为最高指挥。模糊任务的分配和本地栏的工作由 OpenClaw 先处理。', 'OpenClaw ist jetzt die oberste Leitung. Unklare Aufgabenverteilung und Arbeit im lokalen Feld übernimmt zuerst OpenClaw.'],
  '두뇌 모델: {0}': ['Brain model: {0}', '頭脳モデル: {0}', '大脑模型：{0}', 'Gehirn-Modell: {0}'],
  '두뇌가 PC 밖(클라우드) 모델이라 개인정보·프로젝트 코드는 OpenClaw에 넘기지 않아요. OpenClaw 두뇌를 ollama/… 로컬 모델로 바꾸면 풀려요.': ['Its brain is a cloud model outside this PC, so personal data and project code are not passed to OpenClaw. Switch OpenClaw\'s brain to a local ollama/… model to lift this.', '頭脳がPC外（クラウド）のモデルなので、個人情報とプロジェクトコードはOpenClawに渡しません。OpenClawの頭脳をollama/…のローカルモデルにすると解除されます。', '其大脑是 PC 之外（云端）的模型，因此不会把个人信息和项目代码交给 OpenClaw。把 OpenClaw 的大脑换成 ollama/… 本地模型即可解除。', 'Das Gehirn ist ein Cloud-Modell außerhalb dieses PCs, daher gehen persönliche Daten und Projektcode nicht an OpenClaw. Mit einem lokalen ollama/…-Modell als Gehirn wird das aufgehoben.'],
  '위험한 일(지우기·배포·결제)은 그대로 유료 코딩 AI가, 개인정보 차단·호출 상한은 OpenClaw보다 위에서 계속 지켜요.': ['Risky work (deleting, deploying, payments) still goes to the paid coding AI, and the personal-data block and call limits stay above OpenClaw.', '危険な作業（削除・デプロイ・決済）は引き続き有料コーディングAIが担当し、個人情報ブロックと呼び出し上限はOpenClawより上で守り続けます。', '危险操作（删除、部署、支付）仍由付费编程 AI 处理，个人信息拦截和调用上限继续位于 OpenClaw 之上。', 'Riskante Arbeit (Löschen, Deployen, Zahlungen) bleibt bei der bezahlten Coding-KI; Datenschutzsperre und Aufruflimits stehen weiter über OpenClaw.'],
  'OpenClaw가 이 PC에서 실행 중이 아니에요. OpenClaw(무료, MIT)를 설치·실행한 뒤 다시 눌러 주세요.\n윈도우: OpenClaw Windows Hub 설치 또는 PowerShell에서 `iwr -useb https://openclaw.ai/install.ps1 | iex`\n두뇌 모델은 이미 있는 로컬 모델(ollama/…)로 고르면 토큰 0이고 개인정보도 PC 밖으로 안 나가요.': ['OpenClaw isn\'t running on this PC. Install and start OpenClaw (free, MIT), then press again.\nWindows: install OpenClaw Windows Hub, or in PowerShell run `iwr -useb https://openclaw.ai/install.ps1 | iex`\nPick a local model you already have (ollama/…) as its brain: zero tokens, and personal data stays on the PC.', 'このPCでOpenClawが動いていません。OpenClaw（無料・MIT）をインストールして起動してから、もう一度押してください。\nWindows: OpenClaw Windows Hubをインストール、またはPowerShellで `iwr -useb https://openclaw.ai/install.ps1 | iex`\n頭脳モデルに既存のローカルモデル（ollama/…）を選べばトークン0で、個人情報もPCの外に出ません。', '此 PC 上没有运行 OpenClaw。请安装并启动 OpenClaw（免费，MIT）后再点一次。\nWindows：安装 OpenClaw Windows Hub，或在 PowerShell 运行 `iwr -useb https://openclaw.ai/install.ps1 | iex`\n大脑模型选已有的本地模型（ollama/…）即可零 token，个人信息也不会离开 PC。', 'OpenClaw läuft auf diesem PC nicht. Installiere und starte OpenClaw (kostenlos, MIT) und drücke dann erneut.\nWindows: OpenClaw Windows Hub installieren oder in PowerShell `iwr -useb https://openclaw.ai/install.ps1 | iex` ausführen\nWähle als Gehirn ein vorhandenes lokales Modell (ollama/…): null Tokens, und persönliche Daten bleiben auf dem PC.'],
  'OpenClaw는 실행 중이지만 ROYALBOSS가 일을 맡길 창구(OpenAI 호환)가 꺼져 있어요. 채팅에 "OpenClaw 창구 켜줘"라고 하면 OpenClaw 명령으로 켜요.\n직접 하려면: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`': ['OpenClaw is running, but the endpoint ROYALBOSS uses to hand it work (OpenAI-compatible) is off. Say "OpenClaw 창구 켜줘" in chat and it will be turned on with an OpenClaw command.\nTo do it yourself: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`', 'OpenClawは起動中ですが、ROYALBOSSが仕事を渡す窓口（OpenAI互換）がオフです。チャットで「OpenClaw 창구 켜줘」と言えばOpenClawのコマンドでオンにします。\n自分で行う場合: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`', 'OpenClaw 正在运行，但 ROYALBOSS 用来派活的接口（OpenAI 兼容）是关闭的。在聊天里说“OpenClaw 창구 켜줘”即可用 OpenClaw 命令开启。\n手动开启：`openclaw config set gateway.http.endpoints.chatCompletions.enabled true`', 'OpenClaw läuft, aber der Endpunkt, über den ROYALBOSS Aufgaben übergibt (OpenAI-kompatibel), ist aus. Sag im Chat „OpenClaw 창구 켜줘“, dann wird er per OpenClaw-Befehl eingeschaltet.\nSelbst machen: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`'],
  'OpenClaw 게이트웨이 키를 읽지 못했어요. OpenClaw 설정(~/.openclaw/openclaw.json)의 gateway.auth.token을 확인하거나 OPENCLAW_GATEWAY_TOKEN 환경 변수를 넣어 주세요.': ['Couldn\'t read the OpenClaw gateway key. Check gateway.auth.token in the OpenClaw config (~/.openclaw/openclaw.json) or set the OPENCLAW_GATEWAY_TOKEN environment variable.', 'OpenClawゲートウェイのキーを読み取れませんでした。OpenClaw設定（~/.openclaw/openclaw.json）のgateway.auth.tokenを確認するか、環境変数OPENCLAW_GATEWAY_TOKENを設定してください。', '无法读取 OpenClaw 网关密钥。请检查 OpenClaw 配置（~/.openclaw/openclaw.json）中的 gateway.auth.token，或设置环境变量 OPENCLAW_GATEWAY_TOKEN。', 'Der OpenClaw-Gateway-Schlüssel konnte nicht gelesen werden. Prüfe gateway.auth.token in der OpenClaw-Konfiguration (~/.openclaw/openclaw.json) oder setze die Umgebungsvariable OPENCLAW_GATEWAY_TOKEN.'],
  'OpenClaw 연결됨': ['OpenClaw connected', 'OpenClaw 接続済み', 'OpenClaw 已连接', 'OpenClaw verbunden'],
  'PC에서만 할 수 있어요.': ['This can only be done on the PC.', 'PCでのみ行えます。', '只能在 PC 上操作。', 'Das geht nur am PC.'],
  'OpenClaw 명령이 실패했어요: {0}': ['The OpenClaw command failed: {0}', 'OpenClawのコマンドが失敗しました: {0}', 'OpenClaw 命令失败：{0}', 'Der OpenClaw-Befehl ist fehlgeschlagen: {0}'],
  'OpenClaw 명령을 찾지 못했어요({0}). OpenClaw가 설치됐는지 확인해 주세요.': ['Couldn\'t find the OpenClaw command ({0}). Check that OpenClaw is installed.', 'OpenClawのコマンドが見つかりません（{0}）。OpenClawがインストールされているか確認してください。', '找不到 OpenClaw 命令（{0}）。请确认已安装 OpenClaw。', 'OpenClaw-Befehl nicht gefunden ({0}). Prüfe, ob OpenClaw installiert ist.'],
  'OpenClaw 창구를 켰어요. 이제 "OpenClaw 지휘"라고 하면 최상위 지휘로 바뀌어요.': ['The OpenClaw endpoint is on. Now say "OpenClaw 지휘" to make it the top command.', 'OpenClawの窓口をオンにしました。「OpenClaw 지휘」と言えば最上位の指揮に切り替わります。', '已开启 OpenClaw 接口。现在说“OpenClaw 지휘”即可设为最高指挥。', 'Der OpenClaw-Endpunkt ist an. Sag jetzt „OpenClaw 지휘“, um es zur obersten Leitung zu machen.'],
  '최상위 지휘 · 일 나누기 (두뇌: {0})': ['Top command · splits work (brain: {0})', '最上位の指揮 · 仕事の振り分け（頭脳: {0}）', '最高指挥 · 分配任务（大脑：{0}）', 'Oberste Leitung · verteilt Arbeit (Gehirn: {0})'],
  '누르면 최상위 지휘로 쓸 수 있어요': ['Tap to use as top command', '押すと最上位の指揮にできます', '点击可设为最高指挥', 'Antippen, um es als oberste Leitung zu nutzen'],
  'OpenClaw 아래 · 대화 요약 · 쉬운 일': ['Under OpenClaw · chat summaries · easy work', 'OpenClawの下 · 会話要約 · 簡単な作業', 'OpenClaw 之下 · 对话摘要 · 简单任务', 'Unter OpenClaw · Chat-Zusammenfassungen · einfache Arbeit'],
  'OpenClaw 게이트웨이가 이 PC 밖으로도 열려 있어(bind: {0}) 최상위 지휘로 쓰지 않았어요. `openclaw config set gateway.bind loopback` 후 다시 해 주세요.': ['The OpenClaw gateway is open beyond this PC (bind: {0}), so it was not made the top command. Run `openclaw config set gateway.bind loopback` and try again.', 'OpenClawゲートウェイがこのPCの外にも開いているため（bind: {0}）、最上位の指揮にしませんでした。`openclaw config set gateway.bind loopback` の後にもう一度お試しください。', 'OpenClaw 网关对本机以外也开放（bind：{0}），因此未设为最高指挥。请执行 `openclaw config set gateway.bind loopback` 后重试。', 'Das OpenClaw-Gateway ist auch außerhalb dieses PCs offen (bind: {0}), daher wurde es nicht zur obersten Leitung. Führe `openclaw config set gateway.bind loopback` aus und versuche es erneut.'],
  'OpenClaw 버전({0})을 확인하지 못했거나 {1}보다 낮아요. 다른 세션 대화가 보이는 보안 문제(CVE-2026-27004)가 있어 업데이트 후 다시 해 주세요.': ['Couldn\'t confirm the OpenClaw version ({0}), or it is older than {1}. That version has a security issue where other sessions\' chats are visible (CVE-2026-27004); update and try again.', 'OpenClawのバージョン（{0}）を確認できないか、{1}より古いです。他のセッションの会話が見えるセキュリティ問題（CVE-2026-27004）があるため、更新してからもう一度お試しください。', '无法确认 OpenClaw 版本（{0}），或低于 {1}。该版本存在可看到其他会话对话的安全问题（CVE-2026-27004），请更新后重试。', 'Die OpenClaw-Version ({0}) ließ sich nicht prüfen oder ist älter als {1}. Dort gibt es eine Sicherheitslücke, durch die Chats anderer Sitzungen sichtbar sind (CVE-2026-27004); bitte aktualisieren und erneut versuchen.'],
  'OpenClaw가 멈추거나 꺼지면 바로 로컬 AI 총괄이 이어받아요.': ['If OpenClaw stops or is turned off, the local AI takes over command right away.', 'OpenClawが止まったりオフになったりすると、すぐにローカルAIの統括が引き継ぎます。', '若 OpenClaw 停止或关闭，本地 AI 统筹会立即接手。', 'Wenn OpenClaw stoppt oder aus ist, übernimmt sofort wieder die lokale KI die Leitung.'],
  '권장: OpenClaw 세션 보기 범위가 넓어요({0}). `openclaw config set tools.sessions.visibility self`로 좁혀 주세요.': ['Recommended: OpenClaw\'s session visibility is wide ({0}). Narrow it with `openclaw config set tools.sessions.visibility self`.', '推奨: OpenClawのセッション表示範囲が広いです（{0}）。`openclaw config set tools.sessions.visibility self` で狭めてください。', '建议：OpenClaw 会话可见范围过宽（{0}）。请用 `openclaw config set tools.sessions.visibility self` 收窄。', 'Empfohlen: Die Sitzungssichtbarkeit von OpenClaw ist weit ({0}). Mit `openclaw config set tools.sessions.visibility self` einschränken.'],
  '{0}: 건너뜀 (개인정보 — 두뇌가 PC 밖 모델)': ['{0}: skipped (personal data — its brain is a model outside this PC)', '{0}: スキップ（個人情報 — 頭脳がPC外のモデル）', '{0}：已跳过（个人信息 — 大脑是 PC 外的模型）', '{0}: übersprungen (persönliche Daten – Gehirn ist ein Modell außerhalb dieses PCs)'],
};
