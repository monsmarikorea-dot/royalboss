import 'dart:async';
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'app/app_state.dart';
import 'core/errors.dart';
import 'core/i18n.dart';
import 'core/themes.dart';
import 'ui/shell.dart';

/// ROYALBOSS: 무료·유료 AI를 한 채팅으로 묶고, 코딩 AI 프로젝트를 말로 부리는 앱.
Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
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
          child: Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('이 부분을 그리다 문제가 생겼습니다.\n${ErrorLog.redact('${d.exception}')}'))),
        );
    final app = await AppState.create();
    runApp(RoyalBossApp(app));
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
        return MaterialApp(
          title: 'ROYALBOSS',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(s.theme, s.fontScale),
          locale: Locale(s.lang),
          supportedLocales: T.supported,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Shell(app),
        );
      },
    );
  }
}
