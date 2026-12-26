import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Future<void> _reset(BuildContext context, Store s) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This deletes your results and streak from this device. You cannot undo it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep progress'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (yes ?? false) await s.reset();
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    if (s.overall.total == 0) {
      return const PageBody(
        children: [
          SizedBox(height: 24),
          Text('No results yet', style: heading),
          SizedBox(height: 8),
          Text(
            'Finish one item on the Study tab and your results appear here.',
          ),
        ],
      );
    }
    final skills = s.skills.entries.toList()
      ..sort((a, b) => a.value.rate.compareTo(b.value.rate));
    final weak = s.weakest;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          Text(label, style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
    return PageBody(
      children: [
        Panel(
          padding: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              stat('${(s.overall.rate * 100).round()}%', 'answers correct'),
              const SizedBox(width: 12),
              stat('${s.streak}', s.streak == 1 ? 'day streak' : 'days streak'),
              const SizedBox(width: 12),
              stat(
                '${s.strongIn(allItems)}/${allItems.length}',
                'items strong',
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text('By skill, weakest first', style: heading),
        if (weak != null) ...[
          const SizedBox(height: 4),
          Text(
            'Work on $weak next.',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 12),
        Panel(
          child: Column(
            children: [
              for (final (n, e) in skills.indexed) ...[
                if (n > 0) const SizedBox(height: 18),
                Meter(
                  e.key,
                  '${e.value.right} of ${e.value.total} correct',
                  e.value.rate,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _reset(context, s),
            child: const Text('Reset progress'),
          ),
        ),
      ],
    );
  }
}
