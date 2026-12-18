import 'package:material_ui/material_ui.dart';

/// 간단한 다국어 사전. 키가 없으면 한국어로, 그것도 없으면 키 그대로.
class T {
  static const supported = <Locale>[Locale('ko'), Locale('en'), Locale('ja'), Locale('zh'), Locale('de')];
  static const names = {'ko': '한국어', 'en': 'English', 'ja': '日本語', 'zh': '中文', 'de': 'Deutsch'};
  static String lang = 'ko';

  static String of(String key) => _d[lang]?[key] ?? _d['ko']![key] ?? key;

  static const Map<String, Map<String, String>> _d = {
    'ko': {
      'chat': '채팅', 'projects': '프로젝트', 'keys': '키·모델', 'settings': '설정', 'feedback': '개선 요청', 'admin': '관리',
      'send': '보내기', 'typeHere': '명령이나 질문을 입력하세요. 예) 클로드 연동해줘, 프로젝트 연결해줘',
      'nowUsing': '지금 사용 중', 'next': '다음 전환', 'none': '없음',
      'refreshNow': '지금 갱신', 'lastUpdate': '마지막 갱신', 'updateAvailable': '새 버전이 있습니다',
      'checkUpdate': '업데이트 확인', 'language': '언어', 'theme': '테마', 'fontSize': '글자 크기',
      'background': '배경', 'switchAt': '전환 기준', 'cpuLimit': 'CPU 상한', 'memLimit': '메모리 상한',
      'maxJobs': '동시 실행 프로젝트', 'efficiency': '백그라운드 효율 모드', 'stability': '안정성',
      'privacy': '개인정보 보호', 'piiBlocked': '개인정보는 무료·외부 API로 보내지 않습니다',
      'adminServer': '관리 서버', 'account': '계정', 'login': '로그인', 'logout': '로그아웃',
      'hub': '허브 연결', 'pairCode': '연결 코드', 'lan': '휴대폰 연결 허용 (같은 와이파이)',
      'getKey': '키 발급', 'keyless': '키 없이 연결됨', 'connected': '연결됨', 'notConnected': '키 필요',
      'errors': '최근 오류', 'safeMode': '안전 모드로 시작했습니다', 'off': '끄기',
      'premium': '유료·우선 AI', 'keyed': '키 넣은 무료 API', 'free': '키 없는 무료 API',
      'addProject': '프로젝트 추가', 'run': '실행', 'manual': '사용 설명서',
    },
    'en': {
      'chat': 'Chat', 'projects': 'Projects', 'keys': 'Keys & Models', 'settings': 'Settings', 'feedback': 'Requests', 'admin': 'Admin',
      'send': 'Send', 'typeHere': 'Type a command or question. e.g. connect Claude, connect project',
      'nowUsing': 'Using now', 'next': 'Next switch', 'none': 'None',
      'refreshNow': 'Refresh now', 'lastUpdate': 'Last update', 'updateAvailable': 'A new version is available',
      'checkUpdate': 'Check update', 'language': 'Language', 'theme': 'Theme', 'fontSize': 'Font size',
      'background': 'Background', 'switchAt': 'Switch at', 'cpuLimit': 'CPU cap', 'memLimit': 'Memory cap',
      'maxJobs': 'Concurrent projects', 'efficiency': 'Background efficiency mode', 'stability': 'Stability',
      'privacy': 'Privacy', 'piiBlocked': 'Personal data is never sent to free or external APIs',
      'adminServer': 'Admin server', 'account': 'Account', 'login': 'Log in', 'logout': 'Log out',
      'hub': 'Hub connection', 'pairCode': 'Pairing code', 'lan': 'Allow phone connection (same Wi-Fi)',
      'getKey': 'Get key', 'keyless': 'Connected, no key', 'connected': 'Connected', 'notConnected': 'Key needed',
      'errors': 'Recent errors', 'safeMode': 'Started in safe mode', 'off': 'Off',
      'premium': 'Paid / priority AI', 'keyed': 'Free APIs with key', 'free': 'Free APIs, no key',
      'addProject': 'Add project', 'run': 'Run', 'manual': 'Manual',
    },
    'ja': {
      'chat': 'チャット', 'projects': 'プロジェクト', 'keys': 'キー・モデル', 'settings': '設定', 'feedback': '改善リクエスト', 'admin': '管理',
      'send': '送信', 'typeHere': 'コマンドや質問を入力', 'nowUsing': '使用中', 'next': '次の切替',
      'language': '言語', 'theme': 'テーマ', 'fontSize': '文字サイズ', 'background': '背景',
      'refreshNow': '今すぐ更新', 'checkUpdate': '更新を確認', 'updateAvailable': '新しいバージョンがあります',
      'getKey': 'キー発行', 'connected': '接続済み', 'keyless': 'キー不要で接続', 'notConnected': 'キーが必要',
    },
    'zh': {
      'chat': '聊天', 'projects': '项目', 'keys': '密钥·模型', 'settings': '设置', 'feedback': '改进建议', 'admin': '管理',
      'send': '发送', 'typeHere': '输入命令或问题', 'nowUsing': '正在使用', 'next': '下一个切换',
      'language': '语言', 'theme': '主题', 'fontSize': '字体大小', 'background': '背景',
      'refreshNow': '立即更新', 'checkUpdate': '检查更新', 'updateAvailable': '有新版本',
      'getKey': '获取密钥', 'connected': '已连接', 'keyless': '无需密钥', 'notConnected': '需要密钥',
    },
    'de': {
      'chat': 'Chat', 'projects': 'Projekte', 'keys': 'Schlüssel & Modelle', 'settings': 'Einstellungen', 'feedback': 'Wünsche', 'admin': 'Verwaltung',
      'send': 'Senden', 'typeHere': 'Befehl oder Frage eingeben', 'nowUsing': 'Aktiv', 'next': 'Nächster Wechsel',
      'language': 'Sprache', 'theme': 'Design', 'fontSize': 'Schriftgröße', 'background': 'Hintergrund',
      'refreshNow': 'Jetzt aktualisieren', 'checkUpdate': 'Nach Update suchen', 'updateAvailable': 'Eine neue Version ist verfügbar',
      'getKey': 'Schlüssel holen', 'connected': 'Verbunden', 'keyless': 'Ohne Schlüssel verbunden', 'notConnected': 'Schlüssel nötig',
    },
  };
}
