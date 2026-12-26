import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.title, required this.items});
  final String title;
  final List<StudyItem> items;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final _scroll = ScrollController();
  final _missed = <StudyItem>[];
  int _at = 0;
  late List<Part> _parts;
  late List<List<String>> _options;
  late List<String?> _answers;
  bool _checked = false;
  bool _passed = false;

  bool get _done => _at >= widget.items.length;
  StudyItem get _item => widget.items[_at];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _load() {
    _checked = false;
    if (_done) return;
    _parts = _item.parts;
    _options = [
      for (final p in _parts)
        p.shuffle ? ([...p.options]..shuffle()) : p.options,
    ];
    _answers = List.filled(_parts.length, null);
  }

  void _next() {
    setState(() {
      _at++;
      _load();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _check() {
    final passed = StoreScope.of(context).record(_item, [
      for (final (n, p) in _parts.indexed) p.accepted.contains(_answers[n]),
    ]);
    setState(() {
      _checked = true;
      _passed = passed;
      if (!passed) _missed.add(_item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.items.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (!_done)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('${_at + 1} of $total')),
            ),
        ],
      ),
      body: SafeArea(child: _done ? _summary(context) : _question(context)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: SizedBox(
                width: double.infinity,
                child: _done
                    ? FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Finish'),
                      )
                    : _checked
                    ? FilledButton(
                        onPressed: _next,
                        child: Text(_at + 1 == total ? 'See results' : 'Next'),
                      )
                    : FilledButton(
                        onPressed: _answers.contains(null) ? null : _check,
                        child: Text(
                          _answers.contains(null) && _parts.length > 1
                              ? 'Answer all ${_parts.length} to check'
                              : 'Check answer',
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _question(BuildContext context) {
    final item = _item;
    return PageBody(
      controller: _scroll,
      children: [
        if (item is Drill) ...[AlertPanel(item), const SizedBox(height: 24)],
        for (final (n, p) in _parts.indexed) ...[
          Text(p.prompt, style: heading),
          const SizedBox(height: 10),
          for (final o in _options[n])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OptionTile(
                text: o,
                selected: _answers[n] == o,
                correct: _checked ? p.accepted.contains(o) : null,
                onTap: _checked ? null : () => setState(() => _answers[n] = o),
              ),
            ),
          const SizedBox(height: 16),
        ],
        if (_checked)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _passed ? 'Passed' : 'Review this one again',
                  style: heading,
                ),
                const SizedBox(height: 6),
                Text(item.why, style: const TextStyle(height: 1.45)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final total = widget.items.length;
    return PageBody(
      children: [
        const SizedBox(height: 16),
        Text(
          '${total - _missed.length} of $total passed',
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          _missed.isEmpty
              ? 'Nothing missed. Items come back on later days to check that they stick.'
              : 'The items below go first in your next session.',
        ),
        const SizedBox(height: 20),
        for (final m in _missed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    m.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(m.why, style: const TextStyle(height: 1.45)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The alert as a ticket: level first, then the raw evidence.
class AlertPanel extends StatelessWidget {
  const AlertPanel(this.drill, {super.key});
  final Drill drill;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = Tones.of(context).level(drill.level);
    final label = TextStyle(
      color: cs.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Panel(
      padding: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: tone),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Level ${drill.level}',
                  style: TextStyle(color: tone, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  drill.title,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${drill.host} at ${drill.time}, rule ${drill.rule}',
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Text('Log', style: label),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    drill.log,
                    style: const TextStyle(
                      fontFamily: 'RobotoMono',
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('What you know', style: label),
                const SizedBox(height: 6),
                Text(drill.context, style: const TextStyle(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.text,
    required this.selected,
    required this.correct,
    required this.onTap,
  });
  final String text;
  final bool selected;

  /// Null until the answer is checked.
  final bool? correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tones = Tones.of(context);
    final (color, icon, status) = switch (correct) {
      true => (tones.good, Icons.check_circle, 'correct'),
      false when selected => (tones.bad, Icons.cancel, 'wrong'),
      null when selected => (cs.primary, Icons.radio_button_checked, null),
      _ => (cs.outlineVariant, Icons.radio_button_unchecked, null),
    };
    final active = selected || correct == true;
    return Semantics(
      button: true,
      selected: selected,
      label: status == null ? text : '$text, $status',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: active
            ? Color.alphaBlend(
                color.withValues(alpha: 0.10),
                cs.surfaceContainer,
              )
            : cs.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color, width: active ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: active ? color : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(text, style: const TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
