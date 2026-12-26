import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/drills.dart';
import 'data/questions.dart';
import 'models.dart';

const List<StudyItem> allItems = [...drills, ...questions];

/// Days to wait after reaching each box. A wrong answer goes back to box 0.
const _waitDays = [0, 1, 3, 7, 14, 30];
const _strongBox = 3;

class Review {
  const Review(this.box, this.due);
  final int box;

  /// Day number, see [Store.dayOf].
  final int due;
}

class Tally {
  const Tally([this.right = 0, this.total = 0]);
  final int right, total;
  Tally add(bool ok) => Tally(right + (ok ? 1 : 0), total + 1);
  double get rate => total == 0 ? 0 : right / total;
}

/// Saves progress on the device only, as one JSON value.
class Store extends ChangeNotifier {
  Store._(this._prefs, this._now);
  static const _key = 'progress';

  final SharedPreferences _prefs;
  final DateTime Function() _now;
  Map<String, Review> _cards = {};
  Map<String, Tally> _skills = {};
  Set<int> _days = {};

  static Future<Store> load({DateTime Function() now = DateTime.now}) async {
    final s = Store._(await SharedPreferences.getInstance(), now);
    final text = s._prefs.getString(_key);
    if (text != null) {
      try {
        s._read(jsonDecode(text) as Map<String, dynamic>);
      } catch (e) {
        // Unreadable progress must not stop the app from opening.
        debugPrint('Progress could not be read: $e');
      }
    }
    return s;
  }

  void _read(Map<String, dynamic> j) {
    final cards = {
      for (final e in (j['cards'] as Map<String, dynamic>).entries)
        e.key: Review(
          ((e.value as List)[0] as int).clamp(0, _waitDays.length - 1),
          e.value[1] as int,
        ),
    };
    final skills = {
      for (final e in (j['skills'] as Map<String, dynamic>).entries)
        e.key: Tally((e.value as List)[0] as int, e.value[1] as int),
    };
    // Impossible totals mean the saved data was changed or damaged.
    if (skills.values.any((t) => t.right < 0 || t.right > t.total)) {
      throw const FormatException('skills');
    }
    final days = {for (final d in j['days'] as List) d as int};
    _cards = cards;
    _skills = skills;
    _days = days;
  }

  /// Calendar days since 1970 for the local date, safe across clock changes.
  static int dayOf(DateTime t) =>
      DateTime.utc(t.year, t.month, t.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  int get today => dayOf(_now());

  bool isNew(StudyItem i) => !_cards.containsKey(i.id);
  bool isDue(StudyItem i) => (_cards[i.id]?.due ?? today + 1) <= today;
  bool isStrong(StudyItem i) => (_cards[i.id]?.box ?? 0) >= _strongBox;

  int get dueCount => allItems.where(isDue).length;
  int get newCount => allItems.where(isNew).length;
  int strongIn(Iterable<StudyItem> items) => items.where(isStrong).length;

  Map<String, Tally> get skills => _skills;
  Tally get overall => _skills.values.fold(
    const Tally(),
    (a, b) => Tally(a.right + b.right, a.total + b.total),
  );

  /// Weakest skill with enough answers to mean something.
  String? get weakest {
    final seen = _skills.entries.where((e) => e.value.total >= 5).toList()
      ..sort((a, b) => a.value.rate.compareTo(b.value.rate));
    return seen.isEmpty || seen.first.value.rate == 1 ? null : seen.first.key;
  }

  /// Days in a row. Today counts once studied; missing it does not break the
  /// streak until tomorrow.
  int get streak {
    var d = _days.contains(today) ? today : today - 1;
    var n = 0;
    while (_days.contains(d)) {
      n++;
      d--;
    }
    return n;
  }

  /// Items to review first, then new ones, then the rest.
  List<StudyItem> pick(Iterable<StudyItem> from, int count, [Random? random]) {
    final list = from.toList()..shuffle(random);
    return [
      ...list.where(isDue),
      ...list.where(isNew),
      ...list.where((i) => !isNew(i) && !isDue(i)),
    ].take(count).toList();
  }

  /// Saves one checked item. [results] has one entry per part, in order.
  /// Returns whether the item counts as passed.
  bool record(StudyItem item, List<bool> results) {
    final parts = item.parts;
    assert(results.length == parts.length);
    // A drill passes with one slip, but never with the wrong verdict.
    final slips = results.where((r) => !r).length;
    final passed = results.first && slips <= (item is Drill ? 1 : 0);
    for (final (n, p) in parts.indexed) {
      _skills[p.skill] = (_skills[p.skill] ?? const Tally()).add(results[n]);
    }
    final old = _cards[item.id];
    if (!passed) {
      _cards[item.id] = Review(0, today);
    } else if (old == null || old.due <= today) {
      // Early practice does not move a card up, so cramming cannot fake it.
      final box = min((old?.box ?? 0) + 1, _waitDays.length - 1);
      _cards[item.id] = Review(box, today + _waitDays[box]);
    }
    _days.add(today);
    notifyListeners();
    _prefs.setString(
      _key,
      jsonEncode({
        'cards': {
          for (final e in _cards.entries) e.key: [e.value.box, e.value.due],
        },
        'skills': {
          for (final e in _skills.entries)
            e.key: [e.value.right, e.value.total],
        },
        'days': _days.toList(),
      }),
    );
    return passed;
  }

  Future<void> reset() async {
    _cards = {};
    _skills = {};
    _days = {};
    notifyListeners();
    await _prefs.remove(_key);
  }
}
