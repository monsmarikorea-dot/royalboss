import 'package:material_ui/material_ui.dart';
import 'i18n.dart';

/// 기본 테마 20종 (다크 10 + 라이트 10).
/// 고급스러운 방향: 순검정 대신 따뜻한 near-black, 포인트 색은 하나만 절제해서 쓴다
/// ("precious, not functional"). 기본값(0번)은 ROYALBOSS 시그니처 — 골드 on near-black.
class RbTheme {
  const RbTheme(this.name, this.dark, this.bg, this.surface, this.text, this.accent);
  final String name;
  final bool dark;
  final Color bg, surface, text, accent;
}

const themes = <RbTheme>[
  // --- 다크 (따뜻한 near-black + 귀한 포인트 색) ---
  RbTheme('Royal', true, Color(0xFF0B0B0D), Color(0xFF17151C), Color(0xFFF4F1EA), Color(0xFFE8C572)), // 시그니처 골드
  RbTheme('Onyx', true, Color(0xFF0C0C0E), Color(0xFF17171A), Color(0xFFECECEE), Color(0xFFC9CDD6)), // 플래티넘
  RbTheme('Midnight', true, Color(0xFF0B1020), Color(0xFF141A2E), Color(0xFFE6EAF5), Color(0xFF6E97FF)),
  RbTheme('Noir Emerald', true, Color(0xFF0A0F0C), Color(0xFF141B16), Color(0xFFE8F0EA), Color(0xFF3ED598)),
  RbTheme('Obsidian', true, Color(0xFF000000), Color(0xFF0E0E0E), Color(0xFFF2F2F2), Color(0xFFFFFFFF)),
  RbTheme('Nord', true, Color(0xFF2E3440), Color(0xFF3B4252), Color(0xFFECEFF4), Color(0xFF88C0D0)),
  RbTheme('Dracula', true, Color(0xFF282A36), Color(0xFF343746), Color(0xFFF8F8F2), Color(0xFFBD93F9)),
  RbTheme('Tokyo Night', true, Color(0xFF1A1B26), Color(0xFF24283B), Color(0xFFC0CAF5), Color(0xFF7AA2F7)),
  RbTheme('Sapphire', true, Color(0xFF0A1020), Color(0xFF121A2C), Color(0xFFDCE6F5), Color(0xFF4FC3F7)),
  RbTheme('Copper', true, Color(0xFF140F0C), Color(0xFF201711), Color(0xFFF3E7DD), Color(0xFFD98B5A)),
  // --- 라이트 (맑고 절제된) ---
  RbTheme('Porcelain', false, Color(0xFFFAFAF8), Color(0xFFFFFFFF), Color(0xFF1A1A1C), Color(0xFFB08D3A)), // 따뜻한 골드 포인트
  RbTheme('Snow', false, Color(0xFFFFFFFF), Color(0xFFF5F6F8), Color(0xFF111111), Color(0xFF2B2B2E)),
  RbTheme('Sand', false, Color(0xFFF6F1E8), Color(0xFFFFFBF4), Color(0xFF2B2620), Color(0xFFB7791F)),
  RbTheme('Solarized Light', false, Color(0xFFFDF6E3), Color(0xFFEEE8D5), Color(0xFF073642), Color(0xFF268BD2)),
  RbTheme('GitHub Light', false, Color(0xFFFFFFFF), Color(0xFFF6F8FA), Color(0xFF1F2328), Color(0xFF0969DA)),
  RbTheme('Mint', false, Color(0xFFF3FBF7), Color(0xFFFFFFFF), Color(0xFF15302A), Color(0xFF10A37F)),
  RbTheme('Sky', false, Color(0xFFF2F8FF), Color(0xFFFFFFFF), Color(0xFF102A43), Color(0xFF2186EB)),
  RbTheme('Rose', false, Color(0xFFFFF5F7), Color(0xFFFFFFFF), Color(0xFF3A1A22), Color(0xFFE5486D)),
  RbTheme('Champagne', false, Color(0xFFFBF7EF), Color(0xFFFFFFFF), Color(0xFF2A2318), Color(0xFFC8A24A)),
  RbTheme('High Contrast', false, Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0xFF000000), Color(0xFF0000EE)),
];

/// 테마를 한글/짧은 이름으로도 고를 수 있게 한 별칭표 (영문명 → 사용자들이 실제로 칠 말).
/// "로얄로 바꿔", "민트 테마" 처럼 말해도 알아듣게 한다.
const themeAliases = <String, List<String>>{
  'Royal': ['로얄', '로열', '골드', '골드테마'],
  'Onyx': ['오닉스', '플래티넘'],
  'Midnight': ['미드나잇', '미드나이트', '한밤'],
  'Noir Emerald': ['느와르', '에메랄드', '누아르'],
  'Obsidian': ['옵시디언', '흑요석', '순검정'],
  'Nord': ['노드'],
  'Dracula': ['드라큘라'],
  'Tokyo Night': ['도쿄', '토쿄', '도쿄나잇'],
  'Sapphire': ['사파이어'],
  'Copper': ['코퍼', '구리'],
  'Porcelain': ['포슬린', '포세린', '자기'],
  'Snow': ['스노우', '스노', '눈'],
  'Sand': ['샌드', '모래'],
  'Solarized Light': ['솔라라이즈드', '솔라라이즈', '솔라'],
  'GitHub Light': ['깃허브', '깃헙', 'github'],
  'Mint': ['민트'],
  'Sky': ['스카이', '하늘'],
  'Rose': ['로즈', '장미'],
  'Champagne': ['샴페인', '샴페인골드'],
  'High Contrast': ['고대비', '하이콘트라스트', '하이 콘트라스트'],
};

/// 색을 살짝 띄운(elevated) 표면 — near-black 위에 아주 옅은 포인트 틴트를 얹어 깊이를 준다.
Color _tint(Color base, Color accent, double amt) => Color.lerp(base, accent, amt) ?? base;

ThemeData buildTheme(int index, double fontScale) {
  final t = themes[index.clamp(0, themes.length - 1)];
  const r = 12.0; // 일관된 라운드(고급 느낌)
  final scheme = ColorScheme.fromSeed(
    seedColor: t.accent,
    brightness: t.dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    surface: t.surface,
    onSurface: t.text,
    primary: t.accent,
    // 포인트 색 위 글자는 대비가 확실하게
    onPrimary: t.dark ? const Color(0xFF0B0B0D) : Colors.white,
    outline: t.text.withValues(alpha: 0.14),
    outlineVariant: t.text.withValues(alpha: 0.08),
  );
  final border = t.text.withValues(alpha: 0.10); // 절제된 테두리
  final subtle = t.text.withValues(alpha: 0.60);
  final elevated = _tint(t.surface, t.accent, t.dark ? 0.04 : 0.02);

  // 색만 먼저 입히고(배율 1.0 = 안전), 글자 크기 배율은 아래에서 직접 건다.
  // (TextTheme.apply(fontSizeFactor:)는 fontSize가 null인 스타일이 하나라도 있으면
  //  배율≠1.0에서 assert로 죽는다 — 글자 크게/작게가 깨지던 잠복 버그. 그래서 직접 곱한다.)
  final colored = Typography.material2021().black.apply(bodyColor: t.text, displayColor: t.text);
  TextStyle? sc(TextStyle? s) => (s == null || s.fontSize == null) ? s : s.copyWith(fontSize: s.fontSize! * fontScale);
  final base = colored.copyWith(
    displayLarge: sc(colored.displayLarge), displayMedium: sc(colored.displayMedium), displaySmall: sc(colored.displaySmall),
    headlineLarge: sc(colored.headlineLarge), headlineMedium: sc(colored.headlineMedium), headlineSmall: sc(colored.headlineSmall),
    titleLarge: sc(colored.titleLarge), titleMedium: sc(colored.titleMedium), titleSmall: sc(colored.titleSmall),
    bodyLarge: sc(colored.bodyLarge), bodyMedium: sc(colored.bodyMedium), bodySmall: sc(colored.bodySmall),
    labelLarge: sc(colored.labelLarge), labelMedium: sc(colored.labelMedium), labelSmall: sc(colored.labelSmall),
  );
  // 타이포 위계: 큰 글자는 자간을 살짝 좁혀 또렷하게, 본문은 편안하게, 라벨은 넓게.
  final text = base.copyWith(
    headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.3),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: base.bodyLarge?.copyWith(height: 1.45),
    bodyMedium: base.bodyMedium?.copyWith(height: 1.45, color: t.text.withValues(alpha: 0.92)),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.2),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.bg,
    dividerColor: border,
    visualDensity: VisualDensity.comfortable,
    splashFactory: InkSparkle.splashFactory,
    textTheme: text,
    dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
    cardTheme: CardThemeData(
      color: elevated,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r), side: BorderSide(color: border)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: t.bg,
      foregroundColor: t.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.bg,
      indicatorColor: t.accent.withValues(alpha: t.dark ? 0.22 : 0.16),
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(color: s.contains(WidgetState.selected) ? t.text : subtle)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: t.bg,
      indicatorColor: t.accent.withValues(alpha: t.dark ? 0.22 : 0.16),
      selectedIconTheme: IconThemeData(color: t.text),
      unselectedIconTheme: IconThemeData(color: subtle),
      selectedLabelTextStyle: TextStyle(color: t.text, fontWeight: FontWeight.w600, fontSize: 12 * fontScale),
      unselectedLabelTextStyle: TextStyle(color: subtle, fontSize: 12 * fontScale),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r)),
        textStyle: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.2, fontSize: 14 * fontScale),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r - 2)),
        textStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14 * fontScale),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: elevated,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      labelStyle: TextStyle(color: t.text, fontSize: 12 * fontScale),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: elevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: t.accent, width: 1.5)),
      hintStyle: TextStyle(color: subtle),
    ),
  );
}

/// 배경 종류: 0 단색, 1 은은한 격자, 2 그레인 점, 3 가장자리 강조
List<String> get backgroundNames => [T.s('단색'), T.s('은은한 격자'), T.s('점 무늬'), T.s('가장자리 강조')];
