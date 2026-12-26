import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soc_drill/data/drills.dart';
import 'package:soc_drill/data/questions.dart';
import 'package:soc_drill/main.dart';
import 'package:soc_drill/models.dart';
import 'package:soc_drill/screens/session.dart';
import 'package:soc_drill/store.dart';
import 'package:soc_drill/widgets.dart';

/// Set SHOTS=/some/folder to also save a picture of the main screens.
final _shots = Platform.environment['SHOTS'];

Future<void> _shot(WidgetTester t, String name) async {
  if (_shots == null) return;
  final old = autoUpdateGoldenFiles;
  autoUpdateGoldenFiles = true;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(Uri.file('$_shots/$name.png')),
  );
  autoUpdateGoldenFiles = old;
}

void _size(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> _answer(WidgetTester t, StudyItem item) async {
  for (final p in item.parts) {
    await _tap(t, find.widgetWithText(OptionTile, p.accepted.first));
  }
}

void main() {
  setUpAll(() async {
    Future<ByteData> read(String p) async =>
        ByteData.sublistView(await File(p).readAsBytes());
    final roboto = FontLoader('Roboto');
    for (final f in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(read('fonts/Roboto-$f.ttf'));
    }
    await roboto.load();
    await (FontLoader(
      'RobotoMono',
    )..addFont(read('fonts/RobotoMono.ttf'))).load();
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root != null) {
      await (FontLoader('MaterialIcons')..addFont(
            read(
              '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
            ),
          ))
          .load();
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<Store> session(WidgetTester t, List<StudyItem> items) async {
    final store = await Store.load();
    await t.pumpWidget(
      StoreScope(
        store: store,
        child: MaterialApp(
          home: SessionScreen(title: 'Test', items: items),
        ),
      ),
    );
    return store;
  }

  testWidgets('a drill can be answered, checked and finished', (t) async {
    _size(t, const Size(400, 860));
    final store = await session(t, [drills[1]]);
    expect(find.text('Answer all 4 to check'), findsOneWidget);
    await _answer(t, drills[1]);
    await _tap(t, find.text('Check answer'));
    expect(find.text('Passed'), findsOneWidget);
    expect(store.overall.right, 4);
    await _tap(t, find.text('See results'));
    expect(find.text('1 of 1 passed'), findsOneWidget);
  });

  testWidgets('a wrong answer shows the right one and is listed', (t) async {
    _size(t, const Size(400, 860));
    final q = questions.first;
    await session(t, [q]);
    await _tap(t, find.text(q.options[1]));
    await _tap(t, find.text('Check answer'));
    expect(find.text('Review this one again'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    // Answers are locked after checking.
    await _tap(t, find.text(q.options.first));
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    await _tap(t, find.text('See results'));
    expect(find.text('0 of 1 passed'), findsOneWidget);
    expect(find.text(q.title), findsOneWidget);
  });

  testWidgets('main screens, in light and dark', (t) async {
    _size(t, const Size(400, 860));
    final store = await Store.load();
    await t.pumpWidget(SocDrillApp(store: store));
    await _shot(t, 'study');
    await _tap(t, find.text('Progress'));
    expect(find.text('No results yet'), findsOneWidget);
    for (final (n, i) in allItems.indexed) {
      store.record(i, [for (final (k, _) in i.parts.indexed) (n + k) % 4 != 1]);
    }
    await t.pumpAndSettle();
    expect(find.text('No results yet'), findsNothing);
    await _shot(t, 'progress');
    await _tap(t, find.text('Study'));
    await _tap(t, find.text(triageTopic));
    await _shot(t, 'drill');
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await t.pumpAndSettle();
    await _shot(t, 'drill_dark');
    final item = t.widget<AlertPanel>(find.byType(AlertPanel)).drill;
    await _answer(t, item);
    await _tap(t, find.text('Check answer'));
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -3000));
    await t.pumpAndSettle();
    await _shot(t, 'checked_dark');
  });

  testWidgets('about opens, and reset asks first', (t) async {
    final store = await Store.load();
    store.record(questions.first, [true]);
    await t.pumpWidget(SocDrillApp(store: store));
    await _tap(t, find.byTooltip('About'));
    expect(find.text('About SOC Drill'), findsOneWidget);
    await _tap(t, find.text('Close'));
    await _tap(t, find.text('Progress'));
    await _tap(t, find.text('Reset progress'));
    await _tap(t, find.text('Keep progress'));
    expect(store.overall.total, 1);
    await _tap(t, find.text('Reset progress'));
    await _tap(t, find.text('Reset'));
    expect(store.overall.total, 0);
    expect(find.text('No results yet'), findsOneWidget);
  });

  testWidgets('wide browser window', (t) async {
    _size(t, const Size(1280, 800));
    await t.pumpWidget(SocDrillApp(store: await Store.load()));
    await _shot(t, 'wide');
    await _tap(t, find.text('Start 10-item session'));
    await _shot(t, 'wide_session');
  });

  testWidgets('every item fits a small phone with large text', (t) async {
    _size(t, const Size(320, 568));
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await session(t, allItems);
    for (final (n, i) in allItems.indexed) {
      await _answer(t, i);
      await _tap(t, find.text('Check answer'));
      await _tap(
        t,
        find.text(n + 1 == allItems.length ? 'See results' : 'Next'),
      );
    }
    expect(find.text('60 of 60 passed'), findsOneWidget);
    await t.pumpWidget(SocDrillApp(store: await Store.load()));
    await _tap(t, find.text('Progress'));
  });
}
