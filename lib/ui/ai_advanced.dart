import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';

/// AI 고급 설정(추론 강도 · JSON 모드). Free AI 화면 맨 위에 놓인다.
class AiAdvanced extends StatefulWidget {
  const AiAdvanced(this.app, {super.key});
  final AppState app;
  @override
  State<AiAdvanced> createState() => _AiAdvancedState();
}

class _AiAdvancedState extends State<AiAdvanced> {
  void save() {
    widget.app.settings.save();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final st = widget.app.settings;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(T.s('추론(생각) 강도'), style: th.textTheme.labelLarge),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final e in {'off': T.s('기본'), 'low': T.s('낮음'), 'medium': T.s('보통'), 'high': T.s('높음'), 'max': T.s('최대')}.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: st.thinkingEffort == e.key,
            onSelected: (_) {
              st.thinkingEffort = e.key;
              save();
            },
          ),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(T.s('높일수록 어려운 문제를 더 깊이 생각합니다(추론형 모델). Claude·ChatGPT에 자동 적용.'), style: th.textTheme.bodySmall),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(T.s('구조화 출력 (JSON) 모드')),
        subtitle: Text(T.s('답을 항상 올바른 JSON으로 받습니다. 다른 프로그램과 연동할 때 편합니다.')),
        value: st.jsonMode,
        onChanged: (v) {
          st.jsonMode = v;
          save();
        },
      ),
    ]);
  }
}
