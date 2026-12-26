import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soc_drill/data/drills.dart';
import 'package:soc_drill/data/questions.dart';
import 'package:soc_drill/store.dart';

void main() {
  var now = DateTime(2026, 12, 26, 21);
  Future<Store> open() => Store.load(now: () => now);
  void days(int n) => now = DateTime(now.year, now.month, now.day + n, 21);

  setUp(() {
    now = DateTime(2026, 12, 26, 21);
    SharedPreferences.setMockInitialValues({});
  });

  final q = questions.first;
  final d = drills.first;

  test('a correct item becomes strong after three spaced reviews', () async {
    final s = await open();
    expect(s.record(q, [true]), isTrue);
    expect(s.isDue(q), isFalse);
    days(1);
    expect(s.isDue(q), isTrue);
    s.record(q, [true]);
    days(3);
    s.record(q, [true]);
    expect(s.isStrong(q), isTrue);
  });

  test('repeating on the same day does not make an item strong', () async {
    final s = await open();
    for (var i = 0; i < 6; i++) {
      s.record(q, [true]);
    }
    expect(s.isStrong(q), isFalse);
  });

  test('a miss is due again at once and comes first', () async {
    final s = await open();
    s.record(q, [false]);
    expect(s.pick(allItems, 10).first, q);
  });

  test('a drill allows one slip but not a wrong verdict', () async {
    final s = await open();
    expect(s.record(d, [true, false, true, true]), isTrue);
    expect(s.record(d, [true, false, false, true]), isFalse);
    expect(s.record(d, [false, true, true, true]), isFalse);
  });

  test('progress survives a restart, and reset clears it', () async {
    final s = await open();
    s.record(d, [true, true, true, false]);
    var again = await open();
    expect(again.overall.total, 4);
    expect(again.overall.right, 3);
    expect(again.isNew(d), isFalse);
    await again.reset();
    again = await open();
    expect(again.overall.total, 0);
    expect(again.isNew(d), isTrue);
  });

  test('damaged progress does not stop the app', () async {
    SharedPreferences.setMockInitialValues({'progress': '{"cards": 5'});
    expect((await open()).overall.total, 0);
  });

  test('impossible totals are rejected', () async {
    for (final (right, total, kept) in [
      (-1, 5, false),
      (0, 5, true),
      (5, 5, true),
      (6, 5, false),
    ]) {
      SharedPreferences.setMockInitialValues({
        'progress':
            '{"cards":{},"skills":{"Verdict":[$right,$total]},"days":[]}',
      });
      final s = await open();
      expect(s.overall.total, kept ? total : 0, reason: '$right of $total');
    }
  });

  test('decision table: every mix of right and wrong parts', () async {
    final s = await open();
    for (var mask = 0; mask < 16; mask++) {
      final r = [for (var b = 0; b < 4; b++) mask & (1 << b) != 0];
      final slips = r.where((x) => !x).length;
      expect(s.record(d, r), r[0] && slips <= 1, reason: '$r');
    }
  });

  test('state transitions: each box waits its exact number of days', () async {
    final s = await open();
    for (final wait in [1, 3, 7, 14, 30, 30]) {
      expect(s.record(q, [true]), isTrue);
      days(wait - 1);
      expect(s.isDue(q), isFalse, reason: 'day before $wait');
      days(1);
      expect(s.isDue(q), isTrue, reason: 'day $wait');
    }
    expect(s.isStrong(q), isTrue);
    s.record(q, [false]);
    expect(s.isStrong(q), isFalse);
    expect(s.isDue(q), isTrue);
  });

  test('weakest skill needs five answers', () async {
    final s = await open();
    for (var i = 0; i < 4; i++) {
      s.record(q, [false]);
    }
    expect(s.weakest, isNull);
    s.record(q, [false]);
    expect(s.weakest, q.topic);
  });

  test('streak counts days in a row and breaks after a missed day', () async {
    final s = await open();
    s.record(q, [true]);
    days(1);
    expect(s.streak, 1);
    s.record(q, [true]);
    expect(s.streak, 2);
    days(2);
    expect(s.streak, 0);
  });
}
