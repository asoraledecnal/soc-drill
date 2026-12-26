import 'package:flutter_test/flutter_test.dart';
import 'package:soc_drill/data/drills.dart';
import 'package:soc_drill/data/questions.dart';
import 'package:soc_drill/store.dart';

void main() {
  test('there are 20 drills and 8 questions per topic', () {
    expect(drills, hasLength(20));
    for (final t in quizTopics) {
      expect(questions.where((q) => q.topic == t), hasLength(8), reason: t);
    }
    expect(questions, hasLength(40));
  });

  test('ids are unique', () {
    expect({for (final i in allItems) i.id}, hasLength(allItems.length));
  });

  test('every part has four or more distinct options and a valid answer', () {
    for (final i in allItems) {
      for (final p in i.parts) {
        final why = '${i.id} ${p.skill}';
        expect(p.options.toSet(), hasLength(p.options.length), reason: why);
        expect(p.options.length, p.skill == 'Verdict' ? 2 : 4, reason: why);
        expect(p.accepted, isNotEmpty, reason: why);
        expect(p.options, containsAll(p.accepted), reason: why);
      }
    }
  });

  test('drills mix real threats and normal activity', () {
    final real = drills.where((d) => d.threat).length;
    expect(real, inInclusiveRange(10, 14));
  });

  test('addresses are documentation or private ranges', () {
    final ip = RegExp(r'\b\d{1,3}(?:\.\d{1,3}){3}\b');
    final ok = RegExp(r'^(192\.0\.2|198\.51\.100|203\.0\.113|10\.\d+\.\d+)\.');
    for (final d in drills) {
      for (final m in ip.allMatches('${d.log} ${d.context}')) {
        expect(ok.hasMatch(m[0]!), isTrue, reason: '${d.id} ${m[0]}');
      }
    }
  });
}
