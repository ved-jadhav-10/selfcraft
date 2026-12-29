import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selfcraft/core/db/app_database.dart';
import 'package:selfcraft/core/db/providers.dart';
import 'package:selfcraft/core/db/tables/habits.dart';
import 'package:selfcraft/core/theme/app_theme.dart';
import 'package:selfcraft/core/utils/today_provider.dart';
import 'package:selfcraft/features/habits/providers.dart';
import 'package:selfcraft/features/today/ui/today_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('creating a habit from a template', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      todayProvider.overrideWithValue(DateTime(2026, 12, 2)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: lightTheme, home: const Scaffold(body: TodayScreen())),
    ));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drink water'));
    await tester.pump();
    await tester.tap(find.text('Add habit'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    final habits = (await tester.runAsync(
        () => container.read(habitRepositoryProvider).watchActive().first))!;
    expect(habits.single.name, 'Drink water');
    expect(habits.single.type, HabitType.count);
    expect(habits.single.target, 8);
    expect(habits.single.unit, 'glasses');

    // It shows on Today with count controls.
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    expect(find.text('0/8 glasses'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
  });
}
