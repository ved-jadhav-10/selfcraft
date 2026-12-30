import 'package:flutter_test/flutter_test.dart';
import 'package:selfcraft/core/theme/app_theme.dart';
import 'package:selfcraft/core/widgets/icon_picker.dart';
import 'package:selfcraft/core/widgets/n_checkbox.dart';
import 'package:selfcraft/core/widgets/stat_tile.dart';
import 'package:selfcraft/core/widgets/toggle_section.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(theme: lightTheme, home: Scaffold(body: child));

void main() {
  testWidgets('NCheckbox reports the toggled value', (tester) async {
    bool? result;
    await tester.pumpWidget(_wrap(NCheckbox(value: false, onChanged: (v) => result = v)));

    await tester.tap(find.byType(NCheckbox));
    expect(result, isTrue);
  });

  testWidgets('ToggleSection hides its child when collapsed', (tester) async {
    await tester.pumpWidget(_wrap(const ToggleSection(title: 'Habits', child: Text('inside'))));
    expect(find.text('inside'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pump();
    expect(find.text('inside'), findsNothing);
  });

  testWidgets('icon picker returns the chosen key', (tester) async {
    String? picked;
    await tester.pumpWidget(_wrap(Builder(
      builder: (context) => TextButton(
        onPressed: () async => picked = await showIconPicker(context),
        child: const Text('open'),
      ),
    )));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_rounded));
    await tester.pumpAndSettle();

    expect(picked, 'star');
  });

  testWidgets('a long stat stays on one line inside its column', (tester) async {
    await tester.pumpWidget(_wrap(const SizedBox(
      width: 320,
      child: Row(children: [
        Expanded(child: StatTile(value: '80', label: 'Income')),
        Expanded(child: StatTile(value: '-1,234,567.89', label: 'Net')),
      ]),
    )));

    final short = tester.getRect(find.text('80'));
    final long = tester.getRect(find.text('-1,234,567.89'));
    expect(long.width, lessThanOrEqualTo(148.01)); // half of 320, less the gap
    expect(long.height, lessThan(short.height)); // shrunk, not wrapped
    expect(tester.getTopLeft(find.text('Net')).dy, tester.getTopLeft(find.text('Income')).dy);
  });
}
