import 'package:material_ui/material_ui.dart';

import '../data/drills.dart';
import '../data/questions.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'session.dart';

class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});

  void _open(BuildContext c, String title, List<StudyItem> items) =>
      Navigator.of(c).push(
        MaterialPageRoute<void>(
          builder: (_) => SessionScreen(title: title, items: items),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final topics = <(String, List<StudyItem>)>[
      (triageTopic, drills),
      for (final t in quizTopics)
        (t, [...questions.where((q) => q.topic == t)]),
    ];
    final (title, note) = switch ((s.dueCount, s.newCount)) {
      (0, 0) => (
        'Nothing due today',
        'You have seen everything. Extra practice is fine.',
      ),
      (0, final n) => ('$n new to try', 'Nothing to review right now.'),
      (final d, final n) => (
        '$d to review',
        n == 0 ? 'Reviews come first.' : 'Reviews come first, then $n new.',
      ),
    };
    return PageBody(
      children: [
        Panel(
          padding: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(note, style: TextStyle(color: cs.onSurfaceVariant)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () =>
                    _open(context, "Today's session", s.pick(allItems, 10)),
                child: const Text('Start 10-item session'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text('Practice one topic', style: heading),
        const SizedBox(height: 12),
        Panel(
          padding: 0,
          child: Column(
            children: [
              for (final (n, (name, items)) in topics.indexed) ...[
                if (n > 0) const Divider(height: 1),
                InkWell(
                  onTap: () => _open(context, name, s.pick(items, 10)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Meter(
                      name,
                      '${s.strongIn(items)} of ${items.length} strong',
                      s.strongIn(items) / items.length,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'An item becomes strong after three correct reviews on different days.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
