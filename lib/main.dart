import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'app/app_state.dart';
import 'core/errors.dart';
import 'core/i18n.dart';
import 'core/themes.dart';
import 'core/updates.dart';
import 'hub/screen_share.dart';
import 'ui/remote_screen.dart';
import 'ui/shell.dart';

/// 개인정보 전송 동의 다이얼로그를 띄우기 위한 전역 내비게이터 키.
final rbNavKey = GlobalKey<NavigatorState>();

// ignore: unused_element
AppLifecycleListener? _exitHook;

/// ROYALBOSS: 무료·유료 AI를 한 채팅으로 묶고, 코딩 AI 프로젝트를 말로 부리는 앱.
Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // 업데이트 직후 새 버전이 거듭 죽으면 이전 버전으로 자동 롤백, 아니면 옛 파일 정리
    if (!Platform.isAndroid && Updates.startGuard()) {
      await Process.start(Platform.resolvedExecutable, [], mode: ProcessStartMode.detached);
      exit(0);
    }
    // 앱 오류 방지: 어떤 오류도 앱을 끄지 않고 기록만 한다
    FlutterError.onError = (d) {
      ErrorLog.add(d.exception, d.stack);
      FlutterError.presentError(d);
    };
    PlatformDispatcher.instance.onError = (e, st) {
      ErrorLog.add(e, st);
      return true;
    };
    ErrorWidget.builder = (d) => Material(
          child: Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(T.s('이 부분을 그리다 문제가 생겼습니다.\n{0}', [ErrorLog.redact('${d.exception}')])))),
        );
    final app = await AppState.create();
    ScreenShare.I.navigator = rbNavKey;
    runApp(RoyalBossApp(app));
    // v1.5.3: 창을 닫아 ROYALBOSS를 끄면 연결된 로컬 AI도 함께 끈다(모델 내리기 → 서버 끄기 → 저장).
    // 갑자기 죽는 경우는 로컬 AI 전용 JobObject가 윈도우 쪽에서 함께 끝낸다.
    _exitHook = AppLifecycleListener(onExitRequested: () async {
      await app.shutdown();
      return AppExitResponse.exit;
    });
    unawaited(app.start());
  }, (e, st) => ErrorLog.add(e, st));
}

class RoyalBossApp extends StatelessWidget {
  const RoyalBossApp(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.settings]),
      builder: (context, _) {
        final s = app.settings;
        T.lang = s.lang;
        // 개인정보 차단이 켜진 상태에서 메이저3로 원문을 보낼 때 매번 묻는 다이얼로그.
        app.piiConsentHandler ??= (p, found) async {
          final ctx = rbNavKey.currentContext;
          if (ctx == null) return false;
          final kinds = found.map((f) => f.kind).toSet().join(', ');
          final ok = await showDialog<bool>(
            context: ctx,
            builder: (c) => AlertDialog(
              title: Text(T.s('개인정보 전송 동의')),
              content: Text(T.s('{0}(으)로 개인정보({1})가 든 원문을 보냅니다. 보낼까요?\n동의하지 않으면 가려서 보냅니다.', [p.name, kinds])),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(T.s('가리고 보내기'))),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(T.s('원문 전송 동의'))),
              ],
            ),
          );
          return ok ?? false;
        };
        return MaterialApp(
          title: 'ROYALBOSS',
          navigatorKey: rbNavKey,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(s.theme, s.fontScale),
          locale: Locale(s.lang),
          supportedLocales: T.supported,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // 휴대폰은 PC ROYALBOSS의 리모트: PC 화면을 그대로 보고 똑같이 조작한다(v1.5.7).
          // PC는 화면을 휴대폰에 보낼 수 있게 맨 바깥을 감싼다(대화상자·메뉴까지 함께).
          builder: app.isHub ? (context, child) => ScreenShare.I.wrap(child ?? const SizedBox.shrink(), label: T.s('휴대폰에서 조작 중')) : null,
          home: Platform.isAndroid || Platform.isIOS ? RemoteHome(app) : Shell(app),
        );
      },
    );
  }
}
