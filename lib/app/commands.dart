import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/frame.dart';
import '../core/i18n.dart';
import '../core/keys.dart';
import '../core/localai.dart';
import '../core/media.dart';
import '../core/models.dart';
import '../core/themes.dart';
import '../hub/cli.dart';
import 'app_state.dart';
import 'local_commands.dart';

/// 채팅 한 줄을 명령으로 해석한다. 수작업 없이 말로 연동·연결·실행.
///  - "클로드 연동해줘" / "제미나이 연결" / "코덱스 설치해줘"  → CLI 설치 + 로그인 창 + 사용량 감시
///  - "그록 API 연동해줘" / "groq 키"                          → 키 발급 페이지 열기 → 키 붙여넣으면 자동 저장·확인
///  - 키를 그냥 붙여넣기                                       → 모양으로 업체를 알아내 저장
///  - "프로젝트 연결해줘" / "D:\PROJECT\abc 연결해줘"           → 찾아서 바로 연결
///  - "@abc 로그인 버그 고쳐줘" / "abc에 테스트 추가해줘"         → 그 프로젝트에 명령 (토큰이 떨어지면 다른 AI로 인계)
///  - "멈춰" · "상태" · "업데이트" · "테마 3" · "글자 크게" · "영어로" · "대화 지우기" · "도움말"
///  - 그 밖의 말 → 가장 품질 좋은 AI와 대화 (전환돼도 이어짐)
class Commands {
  Commands(this.app);
  final AppState app;
  List<String>? _capture;

  void out(String s) {
    final c = _capture;
    if (c != null) {
      c.add(s);
    } else {
      app.say(s);
    }
  }

  /// 원격(휴대폰)에서 온 명령: 안내문을 모아서 돌려준다.
  Future<List<String>> handleCollect(String text) async {
    _capture = [];
    try {
      final handled = await _command(text, allowChat: false);
      if (!handled) _capture!.add(T.s('명령으로 알아듣지 못했습니다. 일반 대화는 채팅으로 보내 주세요.'));
      return _capture!;
    } finally {
      _capture = null;
    }
  }

  Future<void> handle(String text) async {
    try {
      if (await _command(text, allowChat: true)) return;
    } catch (e) {
      // 어떤 지저분한 입력에도 앱이 죽지 않게: 명령 해석 실패는 일반 대화로 넘긴다.
      out(T.s('명령으로 처리하다 문제가 있어 일반 대화로 진행합니다.'));
    }
    final fusion = text.startsWith('/fusion ') || text.contains('여러 AI') || text.contains('여러 ai');
    await app.askAi(fusion ? 'fusion' : (app.settings.getString('chatStrategy') ?? 'auto'));
  }

  static final _connectWord = RegExp(r'연동|연결|설치|깔아|깔기|붙여|등록|connect|install|link|로그인|login', caseSensitive: false);
  static final _localWord =
      RegExp(r'오프라인|로컬|offline|\blocal\b|ollama|오라마|lm ?studio|llama\.?cpp|localai|gpt4all|kobold|vllm|jan\b', caseSensitive: false);
  static final _apiWord = RegExp(r'\bapi\b|키|key', caseSensitive: false);
  static final _path = RegExp(r'([A-Za-z]:\\[^\n"<>|?*]+|(?:/[\w.\-가-힣]+){2,})');

  Future<bool> _command(String raw, {required bool allowChat}) async {
    final t = raw.trim();
    final low = t.toLowerCase();

    // 1. 키 붙여넣기
    final km = KeyStore.keyPattern.firstMatch(t);
    if (km != null) {
      final id = app.pendingKeyProvider ?? KeyStore.detectProvider(km.group(0)!);
      final p = id == null ? null : app.catalog.byId(id);
      if (p == null) {
        out(T.s('키 모양으로 업체를 알 수 없습니다. "업체이름 키 연동해줘"라고 먼저 말한 뒤 붙여넣어 주세요.'));
        return true;
      }
      app.pendingKeyProvider = null;
      // 채팅 기록에는 키를 남기지 않는다
      if (app.chat.isNotEmpty && app.chat.last.role == 'user') {
        app.chat
          ..removeLast()
          ..add(ChatMessage('user', T.s('[{0} 키를 붙여넣음 · 보안 저장소에만 보관]', [p.name])));
      }
      out(await app.saveKey(p, km.group(0)!));
      return true;
    }

    // 1-1. AI 프레임 바꾸기 — "클로드 프레임", "제미나이 + FreeLLMapi 프레임", "Free AI 프레임", "프레임 해제"
    if (RegExp(r'프레임|frame', caseSensitive: false).hasMatch(low)) {
      final f = app.frame;
      if (RegExp(r'해제|끄|없애|off|clear|none', caseSensitive: false).hasMatch(low)) {
        await app.selectFrameMain('');
        out(T.s('AI 프레임을 해제했습니다. 예전처럼 자동으로 연결된 AI를 씁니다.'));
        return true;
      }
      final tool = cliByText(low.replaceAll('freellmapi', '').replaceAll('free ai', ''));
      final major = tool == null ? null : AiFrame.cliOf.entries.firstWhere((e) => e.value == tool.id).key;
      final wantsFreeLlm = RegExp(r'freellm|프리llm|프리엘엘엠', caseSensitive: false).hasMatch(low);
      if (major != null) {
        await app.selectFrameMain(major);
        final c = wantsFreeLlm ? 'freellmapi' : '';
        if (c.isNotEmpty && f.companion != c) await app.selectFrameCompanion(c);
        if (c.isEmpty && app.settings.frameCompanion.isNotEmpty && RegExp(r'만|only', caseSensitive: false).hasMatch(low)) {
          await app.selectFrameCompanion(app.settings.frameCompanion);
        }
      } else if (RegExp(r'free ?ai|프리 ?ai|무료', caseSensitive: false).hasMatch(low) || wantsFreeLlm) {
        await app.selectFrameMain('free');
      } else {
        out(f.active ? T.s('지금 AI 프레임: {0}', [f.label]) : T.s('아직 AI 프레임을 고르지 않았습니다. 예: "클로드 프레임", "제미나이 + FreeLLMapi 프레임", "Free AI 프레임"'));
        return true;
      }
      out(T.s('AI 프레임을 바꿨습니다: {0}', [f.label]));
      return true;
    }

    // 2. 멈춤 — "멈춰/멈춰줘/중지/중지해줘/그만/그만해/정지/스톱" 같은 자연스러운 말도 다 받음
    //    (한글 뒤에는 ASCII 기준 \b 가 안 걸리므로 접두사 매칭 + stop 만 단어경계)
    if (RegExp(r'^(멈춰|멈춤|중지|그만|정지|스톱)').hasMatch(low) ||
        RegExp(r'^stop\b', caseSensitive: false).hasMatch(low) ||
        low.contains('작업 멈춰') ||
        low.contains('작업 중지')) {
      if (app.remoteMode) return _remote(t);
      out(T.s('작업 {0}개를 멈췄습니다.', [app.cli.stopAll()]));
      return true;
    }

    // 3. 대화 지우기 / 도움말 / 상태 / 업데이트
    if (RegExp(r'(대화|채팅|기록|히스토리)\s*(지우|지워|삭제|비우|클리어)').hasMatch(low) ||
        low == '/clear' ||
        RegExp(r'^(clear|reset)\b.*\b(chat|conversation|history)\b', caseSensitive: false).hasMatch(low)) {
      app.clearChat();
      return true;
    }
    if (low == '도움말' || low == 'help' || low == '/help' || low.contains('뭘 할 수')) {
      out(help);
      return true;
    }
    if (low.contains('연동 설정') || low.contains('api 주소') || low.contains('setup')) {
      out(app.setupGuide);
      return true;
    }
    if (RegExp(r'^(상태|사용량|status)').hasMatch(low) ||
        RegExp(r'상태\s*(어때|보여|알려|확인|좀)').hasMatch(low) ||
        low.contains('지금 상태') ||
        low.contains('지금 어떤 ai')) {
      out(statusText());
      return true;
    }
    // 업데이트 검색: 최대 10분 리서치 → 더 나은 무료 업체·조건을 찾으면 바로 설치.
    if (RegExp(r'(업데이트|업체|무료\s*ai|새것|새\s*업체|새로운).{0,6}(검색|찾아|찾기|스캔|리서치)|리서치\s*업데이트|더\s*좋은.{0,8}(찾|검색)').hasMatch(low)) {
      if (app.remoteMode) return _remote(t);
      if (app.updateSearch.running) {
        out(T.s('이미 업데이트 검색이 진행 중입니다. 남은 시간 약 {0}분.', [app.updateSearch.remaining.inMinutes]));
        return true;
      }
      out(T.s('업데이트 검색을 시작합니다. 최대 10분간 더 나은 무료 업체·조건을 찾고, 찾으면 바로 설치할게요. (끝나면 결과를 알려드립니다)'));
      unawaited(app.updateSearch.start().then((_) => out(app.updateSearch.status)));
      return true;
    }
    if ((low.contains('업데이트') || RegExp(r'\b(update|upgrade)\b', caseSensitive: false).hasMatch(low)) && !low.contains('프로젝트') && !RegExp(r'\bproject\b', caseSensitive: false).hasMatch(low)) {
      if (!await app.updates.check()) {
        out(T.s('지금이 최신 버전입니다.'));
        return true;
      }
      out(T.s('새 버전 {0}이 있습니다. 관리자 승인 후 설치합니다.', [app.updates.latestVersion]));
      out(await app.updates.start(onStatus: out));
      return true;
    }

    // 3-1. 기능 개선 요청 ("개선 요청: 다크모드 글자 더 진하게")
    final fb = RegExp(r'^(?:기능\s*)?(?:개선|기능)\s*요청\s*[:：]?\s*([\s\S]+)$').firstMatch(t) ??
        RegExp(r'^(?:feature\s*request|feedback|improve(?:ment)?|suggestion)\s*[:：]\s*([\s\S]+)$',
                caseSensitive: false)
            .firstMatch(t.trim());
    if (fb != null) {
      out(await app.sendFeedback(fb.group(1)!));
      return true;
    }

    // 4. 설정 말로 바꾸기
    if (await _settings(low)) return true;

    // 5. 프로젝트 연결
    if ((low.contains('프로젝트') && RegExp(r'연결|추가|가져|등록|불러|찾아').hasMatch(low)) ||
        (RegExp(r'\bproject\b', caseSensitive: false).hasMatch(low) && RegExp(r'connect|add|import|find|link', caseSensitive: false).hasMatch(low)) ||
        (_path.hasMatch(t) && _connectWord.hasMatch(low))) {
      if (app.remoteMode) return _remote(t);
      if (!app.isHub) {
        out(T.s('프로젝트 연결은 PC(허브)에서 합니다. 설정 → 허브 연결에서 PC와 연결하면 휴대폰에서도 말로 할 수 있습니다.'));
        return true;
      }
      await connectProjects(t);
      return true;
    }

    // 4-9. API 키 만료일 등록/해제: "openai 키 만료일 2027-01-31" / "openai 키 만료일 삭제"
    final exp = RegExp(r'^(\S+)\s*(?:api\s*)?키\s*만료일?\s*(\d{4}-\d{2}-\d{2}|삭제|해제|없음)', caseSensitive: false).firstMatch(t);
    if (exp != null) {
      final who = exp.group(1)!.toLowerCase();
      Provider? prov;
      for (final p in app.catalog.providers) {
        if (p.id.toLowerCase() == who || p.name.toLowerCase() == who) prov = p;
      }
      if (prov == null) {
        out(T.s('"{0}" 업체를 찾지 못했습니다. 키 화면의 업체 이름으로 말해 주세요.', [who]));
        return true;
      }
      final v = exp.group(2)!;
      final clear = !RegExp(r'^\d').hasMatch(v);
      if (!clear && DateTime.tryParse(v) == null) {
        out(T.s('날짜를 읽지 못했습니다. 2027-01-31 형식으로 말해 주세요.'));
        return true;
      }
      await app.setKeyExpiry(prov.id, clear ? null : v);
      out(clear ? T.s('{0} 키 만료일을 지웠습니다.', [prov.name]) : T.s('{0} 키 만료일을 {1} 로 등록했습니다. 7일 전부터 경고합니다.', [prov.name, v]));
      return true;
    }

    // 5-0. "Qwen 최신버전" 자동 연동 (직접 API)
    if ((low.contains('qwen') || low.contains('큐원') || low.contains('쿠원') || low.contains('퀜')) &&
        (_connectWord.hasMatch(low) || low.contains('연동') || low.contains('ai') || low.contains('모델'))) {
      if (app.remoteMode) return _remote(t);
      out(T.s('Qwen 최신버전을 연결하는 중…'));
      out(await app.connectQwen());
      return true;
    }

    // 5-0. v1.5.3 로컬 AI 센터(사양·설치·메모리 배분·우선순위·요약 모델)
    final lc = LocalCommands.match(low);
    if (lc != null) {
      if (app.remoteMode) return _remote(t);
      return LocalCommands.run(app, lc, t, out);
    }

    // 5-1. 오프라인/로컬 AI 연결 — 추후 추가 예정(지금은 안내만)
    if (_localWord.hasMatch(low) &&
        (_connectWord.hasMatch(low) || low.contains('ai') || low.contains('모델') || low.contains('취합') || low.contains('찾아'))) {
      if (!AiFrame.localModelsReady) {
        out(T.s('로컬 AI 모델 연결은 추후 추가될 예정입니다. 지금은 상단에서 Free AI(FreeLLMapi)를 골라 쓰면 됩니다.'));
        return true;
      }
      if (app.remoteMode) return _remote(t);
      final local = LocalAI(app.settings);
      if (!local.supported) {
        out(T.s('오프라인·로컬 AI 연결은 PC(윈도우)에서만 됩니다. 휴대폰은 PC(허브)와 연결하면 PC의 로컬 모델을 그대로 쓸 수 있어요.'));
        return true;
      }
      out(T.s('이 PC에서 돌고 있는 로컬 AI를 찾는 중… (LM Studio·llama.cpp·Jan·GPT4All·vLLM 등)'));
      final found = await local.detectAndRegister(app.catalog.addProviders);
      local.close();
      if (found.isEmpty) {
        out(T.s('실행 중인 로컬 AI를 찾지 못했습니다. LM Studio(1234)·llama.cpp(8080) 같은 서버를 먼저 켠 뒤 다시 말해 주세요.'));
      } else {
        final lines = found
            .map((p) => T.s('· {0}: {1}', [p.name, p.models.isEmpty ? T.s('모델 확인 중') : T.s('{0}개 모델 ({1})', [p.models.length, '${p.models.take(3).join(', ')}${p.models.length > 3 ? ' …' : ''}'])]))
            .join('\n');
        out(T.s('로컬 AI {0}곳을 연결했습니다. 키 없이 바로 쓸 수 있어요.\n{1}', [found.length, lines]));
      }
      return true;
    }

    // 6. CLI 연동 (Claude Code / Gemini CLI / Codex CLI) — "api"·"키"가 없을 때
    final tool = cliByText(low);
    if (tool != null && _connectWord.hasMatch(low) && !_apiWord.hasMatch(low)) {
      if (app.remoteMode) return _remote(t);
      if (!app.isHub) {
        out(T.s('{0}는 PC(허브)에 설치합니다. 휴대폰을 허브와 연결하면 여기서 말해도 PC에서 설치됩니다.', [tool.name]));
        return true;
      }
      await for (final s in app.cli.connect(tool)) {
        out(s);
      }
      for (final p in app.projects) {
        if (!p.order.contains(tool.id)) p.order.add(tool.id);
      }
      await app.saveLocal();
      return true;
    }

    // 7. API 키 연동
    final prov = app.catalog.byName(low);
    if (prov != null && (_connectWord.hasMatch(low) || _apiWord.hasMatch(low))) {
      if (!prov.needsKey) {
        out(T.s('{0}는 키 없이 이미 연결되어 있습니다.', [prov.name]));
        return true;
      }
      app.pendingKeyProvider = prov.id;
      out(T.s('{0} 키 발급 페이지를 엽니다. 키를 복사해서 여기에 붙여넣기만 하면 자동으로 저장·확인합니다.', [prov.name]));
      await app.openKeyPage(prov);
      return true;
    }

    // 8. 프로젝트에 명령
    final target = _projectTarget(t);
    if (target != null) {
      if (app.remoteMode) return _remote(t);
      final (p, prompt) = target;
      out(T.s('{0}에 명령을 보냅니다.', [p.name]));
      await app.runProject(p, prompt, sink: (e) {
        if (e.kind != 'out') out(e.kind == 'switch' ? '↪ ${e.text}' : e.text);
      });
      final last = (app.jobLog[p.name] ?? []).where((e) => e.kind == 'out').map((e) => e.text).toList();
      if (last.isNotEmpty) out(last.skip(last.length > 12 ? last.length - 12 : 0).join('\n'));
      return true;
    }

    // 8-1. 생성형 미디어 만들기 (이미지·작곡/음악·동영상·3D·애니메이션)
    final mod = MediaGen.modalityOf(low);
    if (mod != null && RegExp(r'만들|만드|생성|그려|그리|뽑아|제작|작곡|make|generate|create|draw', caseSensitive: false).hasMatch(low)) {
      await app.generateMedia(mod, _mediaPrompt(t), out);
      return true;
    }

    // 9. 연결/설치/로그인 의도인데 대상을 못 집음 → 막다른 길 없이 클로드처럼 다음 할 일을 안내·유도한다.
    //    (구체 대상은 위에서 이미 처리됨. 여기 오는 건 "연결 어떻게 해?" "계정 연결하고 싶어" 같은 포괄 요청.)
    final accountWord = RegExp(r'계정|회원\s*가입|가입|sign\s?up|sign\s?in|소셜\s*로그인|구글\s*로그인|네이버\s*로그인|카카오\s*로그인');
    final connectAsk = RegExp(
      r'(연결|연동|설치|깔아|깔기|로그인|login|connect|install)\s*[은는을를이가도좀]?\s*(어떻게|어케|방법|해줘|해\b|하고\s*싶|할래|하려|하면|가능|도와|안내|유도|해야)'
      r'|(어떻게|어케|무엇|뭐|어디서|어디).{0,10}(연결|연동|설치|로그인)',
      caseSensitive: false,
    );
    if (accountWord.hasMatch(low) || connectAsk.hasMatch(low)) {
      final acct = accountWord.hasMatch(low) || RegExp(r'로그인|login', caseSensitive: false).hasMatch(low);
      out(connectGuide(acct));
      return true;
    }
    return false;
  }

  /// 연결/설치/로그인 의도인데 대상을 못 집었을 때: 막다른 길 없이, 지금 할 수 있는 다음 단계를
  /// 클로드처럼 자연스럽게 안내한다. 자동으로 안 되는 부분(본인 로그인)은 쉬운 말로 유도한다.
  String connectGuide(bool account) {
    final b = StringBuffer();
    if (account) {
      b.writeln(T.s('계정·로그인 연결은 이렇게 합니다. 본인 확인(로그인 승인)만 직접 해주시면 나머지는 자동이에요.'));
      b.writeln(T.s('· 클로드·제미나이·코덱스: "클로드 연동해줘"라고 하면 로그인 창을 열어 드려요. 창에서 로그인만 하면 끝.'));
      b.writeln(T.s('· 구글·네이버·카카오 로그인이 필요한 서비스: 연결할 때 로그인 창을 열어 드리니, 본인 확인만 하면 됩니다.'));
      b.writeln(T.s('· API 키만 있으면 되는 곳: "업체이름 API 연동해줘" → 키 발급 페이지를 열고, 받은 키를 여기에 붙여넣으면 자동 저장·확인돼요.'));
      b.write(T.s('어떤 걸 연결할지 말씀만 주세요. 중간에 막히면 어디서 막혔는지 알려드리고 바로 다음 단계를 안내할게요.'));
      return b.toString();
    }
    b.writeln(T.s('무엇을 연결할까요? 말만 하면 설치부터 연결까지 제가 알아서 할게요.'));
    b.writeln(T.s('· AI 연동: "클로드 연동해줘" · "제미나이 연동해줘" · "코덱스 연동해줘"'));
    final keyed = app.catalog.providers.where((p) => p.needsKey).map((p) => p.name).take(3).toList();
    if (keyed.isNotEmpty) {
      b.writeln(T.s('· API 키 업체: "{0} API 연동해줘" → 키 발급 페이지를 열어드려요 (예: {1} …)', [keyed.first, keyed.join(', ')]));
    } else {
      b.writeln(T.s('· API 키 업체: "업체이름 API 연동해줘" → 키 발급 페이지를 열어드려요'));
    }
    if (app.isHub) {
      if (AiFrame.localModelsReady) b.writeln(T.s('· 오프라인·로컬 AI: "오프라인 AI 연결해줘" → LM Studio·llama.cpp 자동 감지·연결'));
      b.writeln(T.s('· 프로젝트: "프로젝트 연결해줘" 또는 "D:\\PROJECT\\이름 연결해줘"'));
    } else {
      b.writeln(T.s('· 오프라인 AI·프로젝트 연결은 PC(허브)에서 돼요. 설정 → 허브 연결로 PC와 이으면 여기서 말해도 PC에서 연결됩니다.'));
    }
    b.write(T.s('연결이 자동으로 안 되면 어디서 막혔는지 알려드리고, 쉬운 다음 단계를 바로 안내할게요.'));
    return b.toString();
  }

  /// 생성 명령에서 종목·동작 단어를 걷어내고 "무엇을 만들지"만 남긴다.
  String _mediaPrompt(String t) {
    var s = t
        .replaceAll(RegExp(r'(이미지|그림|사진|일러스트|로고|음악|노래|작곡|비트|멜로디|동영상|영상|비디오|3d|삼디|모델링|애니메이션|애니)', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'(만들어?\s*줘|만들어|만들기|만드는|그려\s*줘|그려|그리는|생성해?\s*줘|생성|제작해?\s*줘|제작|뽑아\s*줘|해\s*줘|주세요|좀|make|generate|create|draw)', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return s.isEmpty ? t.trim() : s;
  }

  (Project, String)? _projectTarget(String t) {
    if (app.projects.isEmpty) return null;
    final at = RegExp(r'^@(\S+)\s+([\s\S]+)$').firstMatch(t);
    if (at != null) {
      for (final p in app.projects) {
        if (p.name.toLowerCase() == at.group(1)!.toLowerCase()) return (p, at.group(2)!);
      }
    }
    for (final p in app.projects) {
      final m = RegExp('^${RegExp.escape(p.name)}\\s*(?:프로젝트)?\\s*(?:에서|에게|에|한테)\\s+([\\s\\S]+)\$', caseSensitive: false).firstMatch(t);
      if (m != null) return (p, m.group(1)!);
    }
    return null;
  }

  Future<void> connectProjects(String t) async {
    final m = _path.firstMatch(t);
    if (m != null) {
      final path = m.group(1)!.trim().replaceAll(RegExp(r'\s*(연결|추가|등록).*$'), '');
      if (!Directory(path).existsSync()) {
        out(T.s('폴더가 없습니다: {0}', [path]));
        return;
      }
      final p = app.addProject(path);
      out(T.s('{0} 프로젝트를 연결했습니다. "@{0} 할 일"처럼 말하면 바로 명령합니다.', [p.name]));
      return;
    }
    out(T.s('프로젝트 폴더를 찾는 중…'));
    final found = await app.cli.scanProjects(app.settings.projectRoots);
    if (found.isEmpty) {
      out(T.s('프로젝트를 찾지 못했습니다. "D:\\PROJECT\\이름 연결해줘"처럼 폴더를 알려 주세요.'));
      return;
    }
    final names = <String>[];
    for (final d in found.take(30)) {
      names.add(app.addProject(d.path).name);
    }
    out(T.s('{0}개 프로젝트를 연결했습니다: {1}\n"@이름 할 일"처럼 말하면 바로 명령합니다.', [names.length, names.join(', ')]));
  }

  /// 문장에서 업체를 찾아 등장 순서대로 id를 돌려준다(한글 별칭 포함).
  static const _providerAlias = {
    'claude': ['클로드', '클라우드', '클로우드', '크로드'],
    'chatgpt': ['챗지피티', '챗gpt', '지피티'],
    'gemini': ['제미니', '제미나이'],
    'grok-xai': ['그록'],
  };
  List<String> _providerIdsIn(String low) {
    final found = <String, int>{};
    for (final p in app.catalog.providers) {
      final names = [p.id, p.name.toLowerCase(), ...(_providerAlias[p.id] ?? const [])];
      var at = -1;
      for (final n in names) {
        if (n.length < 2) continue;
        final i = low.indexOf(n);
        if (i >= 0 && (at < 0 || i < at)) at = i;
      }
      if (at >= 0) found[p.id] = at;
    }
    final ids = found.keys.toList()..sort((a, b) => found[a]!.compareTo(found[b]!));
    return ids;
  }

  Future<bool> _settings(String low) async {
    final s = app.settings;

    // AI 전환 모드(자동/수동) + 메인 채팅 AI 선택 + 전환 순서 지정
    if (RegExp(r'자동\s*전환|전환\s*자동|자동\s*모드|오토\s*전환|auto(matic)?\s*(switch|mode|fail\s*over)|switch.*auto', caseSensitive: false).hasMatch(low)) {
      s..switchMode = 'auto'..selectedProvider = '';
      await s.save();
      out(T.s('AI 전환을 자동으로 바꿨습니다. 토큰이 부족하거나 멈추면 가장 잘하는 다음 AI로 자동 인계됩니다.'));
      return true;
    }
    if (RegExp(r'수동\s*전환|전환\s*수동|수동\s*모드|manual\s*(switch|mode)|switch.*manual', caseSensitive: false).hasMatch(low)) {
      s.switchMode = 'manual';
      await s.save();
      out(T.s('AI 전환을 수동으로 바꿨습니다. 고른 AI를 먼저 쓰되, 그 AI가 멈추면 작업이 끊기지 않게 다음 AI로 넘어갑니다.'));
      return true;
    }
    if ((low.contains('순서') || low.contains('우선순위')) && (low.contains('전환') || low.contains('우선') || low.contains('순서'))) {
      final ids = _providerIdsIn(low);
      if (ids.length >= 2) {
        s.setProviderOrder(ids);
        await s.save();
        out(T.s('전환 순서를 {0} 로 정했습니다. 이 순서가 자동 능력순위보다 먼저 적용됩니다.', [ids.map((i) => app.catalog.byId(i)?.name ?? i).join(' → ')]));
        return true;
      }
    }
    if (!low.contains('테마') && !low.contains('theme') && !_connectWord.hasMatch(low) && !_apiWord.hasMatch(low) &&
        RegExp(r'(로|으로)\s*(답|대답|해|써|사용|바꿔|고정|설정)|선택|메인\s*ai').hasMatch(low)) {
      final pick = _providerIdsIn(low);
      if (pick.length == 1) {
        final p = app.catalog.byId(pick.first);
        s..selectedProvider = pick.first..switchMode = 'manual';
        await s.save();
        out(T.s('메인 채팅 AI를 {0}로 설정했습니다(수동). 그래도 멈추면 다음 AI로 자동 인계됩니다.', [p?.name ?? pick.first]));
        return true;
      }
    }

    final th = RegExp(r'테마\s*(\d{1,2})|theme\s*(\d{1,2})').firstMatch(low);
    if (th != null) {
      final n = int.parse(th.group(1) ?? th.group(2)!) - 1;
      if (n < 0 || n >= themes.length) {
        out(T.s('테마는 1~{0}번이 있습니다.', [themes.length]));
        return true;
      }
      s.theme = n;
      await s.save();
      out(T.s('테마를 {0}(으)로 바꿨습니다.', [themes[n].name]));
      return true;
    }
    // 이름(영문/한글 별칭)으로 테마 지정: "로얄로 바꿔", "민트 테마", "royal theme" 등
    final wantsTheme = low.contains('테마') || low.contains('theme');
    final wantsChange = wantsTheme || RegExp(r'바꿔|바꾸|변경|적용|로 해|으로 해').hasMatch(low);
    for (var i = 0; i < themes.length; i++) {
      final name = themes[i].name.toLowerCase();
      // 영문명은 'sand/sky/rose' 처럼 흔한 단어라 오작동 막게 '테마/theme' 가 있을 때만,
      // 한글 별칭은 뚜렷하므로 바꾼다는 뜻만 있으면 받는다.
      final byName = low.contains(name) && wantsTheme;
      final byAlias = (themeAliases[themes[i].name] ?? const []).any((a) => low.contains(a.toLowerCase())) && wantsChange;
      if (byName || byAlias) {
        s.theme = i;
        await s.save();
        out(T.s('테마를 {0}(으)로 바꿨습니다.', [themes[i].name]));
        return true;
      }
    }
    // 글자 크기를 절대값으로 ("글자 120%", "폰트 크기 90%")
    final fpct = RegExp(r'(?:글자|글씨|폰트|font)\D*(\d{2,3})\s*%').firstMatch(low) ??
        RegExp(r'(\d{2,3})\s*%\D*(?:글자|글씨|폰트|font)').firstMatch(low);
    if (fpct != null) {
      s.fontScale = (int.parse(fpct.group(1)!) / 100).clamp(0.85, 1.45);
      await s.save();
      out(T.s('글자 크기 {0}%', [(s.fontScale * 100).round()]));
      return true;
    }
    if (RegExp(r'글자|글씨|폰트|font').hasMatch(low) && RegExp(r'크게|작게|키워|줄여|bigger|smaller|기본').hasMatch(low)) {
      final up = RegExp(r'크게|키워|bigger').hasMatch(low);
      s.fontScale = low.contains('기본') ? 1.0 : (s.fontScale + (up ? 0.1 : -0.1)).clamp(0.85, 1.45);
      await s.save();
      out(T.s('글자 크기 {0}%', [(s.fontScale * 100).round()]));
      return true;
    }
    const langs = {
      '한국어': 'ko', 'korean': 'ko', '영어': 'en', 'english': 'en',
      '일본어': 'ja', 'japanese': 'ja', '중국어': 'zh', 'chinese': 'zh',
      '독일어': 'de', 'german': 'de', 'deutsch': 'de'
    };
    if (RegExp(r'언어|language|로 바꿔|로 해줘|로 보여|로 표시|로 설정|로 변경|switch|change|set|in\s', caseSensitive: false).hasMatch(low)) {
      for (final e in langs.entries) {
        if (low.contains(e.key)) {
          s.lang = e.value;
          await s.save();
          out('${T.names[e.value]}');
          return true;
        }
      }
    }

    // 개인정보 차단 / 코드 보호 토글 ("개인정보 차단 켜", "코드 보호 꺼")
    if (RegExp(r'개인정보|프라이버시|pii|privacy|personal\s*data', caseSensitive: false).hasMatch(low) &&
        RegExp(r'차단|보호|가림|마스킹|켜|꺼|끄|block|mask|protect|on|off', caseSensitive: false).hasMatch(low)) {
      final on = !RegExp(r'꺼|끄|해제|비활성|off|풀어|disable|unblock', caseSensitive: false).hasMatch(low);
      s.blockPii = on;
      await s.save();
      out(on
          ? T.s('개인정보 차단을 켰습니다. 로컬·관리자 승인 업체 외에는 전부 가립니다. 메이저3(Claude·ChatGPT·Gemini)로 원문을 보낼 때도 매번 동의를 받습니다.')
          : T.s('개인정보 차단을 껐습니다. 개인정보는 메이저3(Claude·ChatGPT·Gemini)로만 원문이 가고, 그 밖의 무료·외부 업체에는 여전히 가립니다.'));
      return true;
    }
    if (RegExp(r'코드\s*보호|소스\s*보호|코드.*(외부|공유).*(차단|막)|개발\s*방식.*(차단|보호)').hasMatch(low) ||
        (RegExp(r'코드\s*보호').hasMatch(low) && RegExp(r'켜|꺼|끄').hasMatch(low)) ||
        (RegExp(r'code\s*(protection|protect|guard)', caseSensitive: false).hasMatch(low) &&
            RegExp(r'on|off|켜|꺼|끄|enable|disable', caseSensitive: false).hasMatch(low))) {
      final on = !RegExp(r'꺼|끄|해제|비활성|off|풀어|disable', caseSensitive: false).hasMatch(low);
      s.protectProjectCode = on;
      await s.save();
      out(on
          ? T.s('프로젝트 코드·개발 방식 보호를 켰습니다. 코드가 들어있는 대화는 로컬 AI·관리자 승인 업체로만 가고, 외부 AI(메이저3 포함)로는 보내지 않습니다.')
          : T.s('코드 보호를 껐습니다. 코드도 다른 대화와 똑같이 처리됩니다(개인정보 차단 규칙은 그대로).'));
      return true;
    }

    // 데이터 레지던시 ("데이터 지역 한국으로", "데이터 해외로 보내지마")
    if (RegExp(r'데이터\s*(지역|레지던시|국가)|데이터.*(해외|국내)|레지던시').hasMatch(low) ||
        RegExp(r'(해외|국외).*(보내지|나가지|금지|차단)').hasMatch(low) ||
        RegExp(r'data\s*(residency|region|location)|keep\s*data\s*(in|within)', caseSensitive: false).hasMatch(low) ||
        (low.contains('데이터') && RegExp(r'한국|국내|유럽|미국|일본|중국|korea|europe|usa|japan|china|제한없|전체').hasMatch(low)) ||
        (RegExp(r'\bdata\b', caseSensitive: false).hasMatch(low) && RegExp(r'korea|europe|usa|japan|china|anywhere|unrestricted', caseSensitive: false).hasMatch(low))) {
      const regionNames = {
        '한국': 'kr', '국내': 'kr', 'korea': 'kr', 'kr': 'kr',
        '유럽': 'eu', 'eu': 'eu', 'europe': 'eu',
        '미국': 'us', 'us': 'us', 'usa': 'us',
        '일본': 'jp', 'jp': 'jp', 'japan': 'jp',
        '중국': 'cn', 'cn': 'cn', 'china': 'cn',
        '제한없': 'any', '전체': 'any', '아무': 'any', 'any': 'any',
        'anywhere': 'any', 'unrestricted': 'any',
      };
      var picked = '';
      for (final e in regionNames.entries) {
        if (low.contains(e.key)) {
          picked = e.value;
          break;
        }
      }
      // "해외로 보내지마"처럼 지역을 안 밝히면 국내(kr)로 묶는다.
      if (picked.isEmpty && RegExp(r'(해외|국외).*(보내지|나가지|금지|차단)').hasMatch(low)) picked = 'kr';
      if (picked.isEmpty) {
        out(T.s('데이터 지역을 한국/유럽/미국/일본/중국 중에서 정하거나 "데이터 지역 제한없음"이라고 말해 주세요.'));
        return true;
      }
      s.dataRegion = picked;
      await s.save();
      final label = {'kr': T.s('한국'), 'eu': T.s('유럽'), 'us': T.s('미국'), 'jp': T.s('일본'), 'cn': T.s('중국'), 'any': T.s('제한 없음')};
      out(picked == 'any'
          ? T.s('데이터 지역 제한을 껐습니다(모든 업체 사용).')
          : T.s('데이터를 {0} 지역(과 글로벌) 업체로만 보냅니다. 그 밖의 해외 업체는 건너뜁니다.', [label[picked]]));
      return true;
    }

    // 시간대 ("시간대 서울", "시간대 +9", "타임존 -5") — 예산 하루/월 경계 기준
    if (RegExp(r'시간대|타임존|time\s*zone|timezone').hasMatch(low)) {
      const zones = {
        '서울': 540, 'seoul': 540, '한국': 540, '도쿄': 540, 'tokyo': 540,
        'utc': 0, '그리니치': 0, '런던': 0, 'london': 0,
        '베를린': 60, 'berlin': 60, '파리': 60, 'paris': 60,
        '뉴욕': -300, 'new york': -300, 'ny': -300,
        'la': -480, '로스앤젤레스': -480, 'los angeles': -480,
        '베이징': 480, 'beijing': 480, '상하이': 480,
      };
      int? mins;
      for (final e in zones.entries) {
        if (low.contains(e.key)) {
          mins = e.value;
          break;
        }
      }
      final h = RegExp(r'(?:utc|gmt)?\s*([+-]\s*\d{1,2})(?::?(\d{2}))?').firstMatch(low);
      if (mins == null && h != null) {
        final hh = int.parse(h.group(1)!.replaceAll(' ', ''));
        final mm = int.tryParse(h.group(2) ?? '0') ?? 0;
        mins = hh * 60 + (hh < 0 ? -mm : mm);
      }
      if (mins == null) {
        out(T.s('시간대를 "시간대 서울" 또는 "시간대 +9"처럼 말해 주세요.'));
        return true;
      }
      s.tzOffsetMinutes = mins.clamp(-720, 840);
      await s.save();
      final sign = s.tzOffsetMinutes >= 0 ? '+' : '-';
      final am = s.tzOffsetMinutes.abs();
      out(T.s('시간대를 UTC{0}{1}:{2}(으)로 맞췄습니다. 예산은 이 시간대 자정에 초기화됩니다.', [sign, (am ~/ 60).toString().padLeft(2, '0'), (am % 60).toString().padLeft(2, '0')]));
      return true;
    }
    return false;
  }

  /// 휴대폰 → 허브로 명령 전달 (허브 PC에서 실제 설치·연결·실행).
  Future<bool> _remote(String t) async {
    try {
      final r = await http
          .post(Uri.parse('${app.settings.hubUrl}/api/remote/command'),
              headers: {'authorization': 'Bearer ${app.settings.hubToken}', 'content-type': 'application/json'}, body: jsonEncode({'text': t}))
          .timeout(const Duration(minutes: 30));
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      for (final m in (j['messages'] as List? ?? [])) {
        out('[PC] $m');
      }
    } catch (e) {
      await app.findHub();
      out(T.s('허브 PC에 연결하지 못했습니다. PC에서 ROYALBOSS가 켜져 있는지 확인하세요.'));
    }
    return true;
  }

  String statusText() {
    final r = app.router;
    final cur = r.current;
    final b = StringBuffer(T.s('지금 대화 AI: {0}', [cur?.name ?? T.s('없음')]));
    final nx = r.nextAfter(cur);
    if (nx != null) b.write(T.s(' → 다음: {0}', [nx.name]));
    b.write(T.s('\n전환 기준: 사용량 {0}%', [app.settings.switchAtPercent]));
    final cu = app.cli.claudeUsedPercent();
    if (cu != null) b.write(T.s('\nClaude Code 사용량: {0}%', [cu.round()]));
    b.write(T.s('\n설치된 CLI: {0}', [cliTools.where((c) => app.cli.installed[c.id] == true).map((c) => c.name).join(', ').ifEmpty(T.s('없음'))]));
    b.write(T.s('\n실행 중 작업: {0}개 · 연결된 프로젝트 {1}개', [app.cli.running, app.projects.length]));
    b.write(T.s('\n관리 서버: {0}', [app.policy.status]));
    return b.toString();
  }

  static String get help => T.s('이렇게 말하면 됩니다.\n· 클로드 연동해줘 / 제미나이 연동해줘 / 코덱스 연동해줘\n· 그록 API 연동해줘 → 열린 페이지에서 키 복사 → 여기에 붙여넣기\n· 프로젝트 연결해줘 / D:\\PROJECT\\이름 연결해줘\n· @프로젝트이름 할 일  (예: @shop 결제 버그 고쳐줘)\n· 상태 · 멈춰 · 업데이트 · 테마 3 · 글자 크게 · 영어로 바꿔 · 대화 지우기\n· /fusion 질문 → 여러 AI 답을 합쳐서');
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
