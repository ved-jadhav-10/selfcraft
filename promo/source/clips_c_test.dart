import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'finders.dart';
import 'recorder.dart';

void main() {
  clip('food', '/track/food', (r) async {
    await r.hold(900);
    await r.scroll(300, 600);
    await r.tap(find.byTooltip('Add to Dinner'), after: 650);
    await r.tap(find.text('Tomato pasta').last, after: 600);
    await r.tap(find.byType(FilledButton).last, after: 500);
    await r.scroll(-300, 600);
    await r.hold(1800);
  });
  clip('workouts', '/track/workouts', (r) async {
    await r.hold(1000);
    await r.tap(find.text('Start'), after: 800);
    await r.tap(box('Set 1 done').first, after: 900);
    await r.tap(box('Set 2 done').first, after: 700);
    await r.tap(box('Set 3 done').first, after: 2000);
  });
}
