import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selfcraft/app.dart';
import 'package:selfcraft/core/db/app_database.dart';
import 'package:selfcraft/core/db/providers.dart';
import 'package:selfcraft/core/router/app_router.dart';
import 'package:selfcraft/core/settings/providers.dart';
import 'package:selfcraft/core/utils/clock.dart';
import 'package:selfcraft/core/utils/today_provider.dart';
import 'package:selfcraft/features/workouts/providers.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_seed.dart';

const _out = String.fromEnvironment('OUT');
const _frame = Duration(microseconds: 16667);

/// Drives the real app and writes one PNG per changed frame, plus a manifest
/// listing which image each 60 fps frame shows and where taps landed.
class Recorder {
  Recorder(this.tester, this.name, this.db, this._ticks) {
    tester.binding.addPersistentFrameCallback((_) => _drawn++);
  }

  final WidgetTester tester;
  final String name;
  final AppDatabase db;
  final StreamController<DateTime> _ticks;
  final _frames = <int>[];
  final _taps = <Map<String, num>>[];
  var _images = 0;
  var _drawn = 0;

  /// The demo clock, moving with the recorded frames.
  DateTime get now => demoNow.add(_frame * _frames.length);

  Directory get _dir => Directory('$_out/$name');

  Future<void> work([int ms = 60]) => tester.runAsync(() => Future.delayed(Duration(milliseconds: ms)));

  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await work();
      await tester.pumpAndSettle();
    }
  }

  Future<void> _shoot() async {
    final b = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
    await tester.runAsync(() async {
      final image = await b.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await File('${_dir.path}/${_images.toString().padLeft(4, '0')}.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
    _images++;
  }

  /// Advances one frame; only draws a new image when something changed.
  Future<void> step({bool force = false}) async {
    if (_frames.length % 60 == 59) {
      _ticks.add(now);
      await work(5);
    }
    final before = _drawn;
    await tester.pump(_frame);
    if (force || _images == 0 || _drawn != before) await _shoot();
    _frames.add(_images - 1);
  }

  Future<void> hold(int ms) async {
    for (var i = 0; i < ms * 60 / 1000; i++) {
      await step();
    }
  }

  Future<void> tap(Finder f, {int after = 500}) async {
    final p = tester.getCenter(f);
    _taps.add({'frame': _frames.length, 'x': p.dx, 'y': p.dy});
    await hold(130);
    await tester.tapAt(p);
    await work(40); // let the database write land
    await step(force: true);
    await work(40);
    await hold(after);
  }

  Future<void> scroll(double by, int ms, {Finder? of}) async {
    final f = of ?? find.byWidgetPredicate((w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical).hitTestable();
    final pos = tester.state<ScrollableState>(f.first).position;
    final from = pos.pixels, n = (ms * 60 / 1000).round();
    for (var i = 1; i <= n; i++) {
      final e = Curves.easeInOutCubic.transform(i / n);
      pos.jumpTo((from + by * e).clamp(pos.minScrollExtent, pos.maxScrollExtent));
      await step();
    }
  }

  void save() => File('${_dir.path}/clip.json').writeAsStringSync(jsonEncode({'frames': _frames, 'taps': _taps}));
}

Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final font in manifest) {
    final loader = FontLoader(font['family'] as String);
    for (final f in font['fonts'] as List) {
      loader.addFont(rootBundle.load(f['asset'] as String));
    }
    await loader.load();
  }
}

/// Starts the app on [route] with the demo data and hands over to [script].
void clip(String name, String route, Future<void> Function(Recorder r) script,
    {bool fasting = false, bool focusing = false, bool dark = false}) {
  testWidgets(name, (tester) async {
    await tester.runAsync(loadFonts);
    final db = AppDatabase(NativeDatabase.memory());
    final ticks = StreamController<DateTime>.broadcast();
    late final Recorder r;
    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      todayProvider.overrideWithValue(demoToday),
      nowProvider.overrideWith((ref) => ticks.stream),
      clockProvider.overrideWithValue(() => r.now),
    ]);
    container.listen(nowProvider, (_, _) {});
    ticks.add(demoNow); // timers must never see the real clock
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
    addTearDown(() async {
      await ticks.close();
      container.dispose();
      await db.close();
    });
    await tester.runAsync(() => seedDemo(db, fasting: fasting, focusing: focusing));
    if (dark) await tester.runAsync(() => container.read(settingsRepositoryProvider).set('theme_mode', 'dark'));

    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 40 * 3, bottom: 20 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 40 * 3, bottom: 20 * 3);
    addTearDown(tester.view.reset);

    r = Recorder(tester, name, db, ticks);
    if (r._dir.existsSync()) r._dir.deleteSync(recursive: true);
    r._dir.createSync(recursive: true);

    debugDisableShadows = false;
    appRouter.go(route);
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('shot'),
      child: UncontrolledProviderScope(container: container, child: const App()),
    ));
    await r.settle();
    try {
      await script(r);
    } finally {
      debugDisableShadows = true;
    }
    r.save();

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
