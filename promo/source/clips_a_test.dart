import 'package:flutter_test/flutter_test.dart';

import 'finders.dart';
import 'recorder.dart';

void main() {
  clip('today', '/today', fasting: true, (r) async {
    await r.hold(1100);
    await r.scroll(620, 1200);
    await r.hold(200);
    await r.tap(labeled('Increase Drink water'), after: 200);
    await r.tap(labeled('Increase Drink water'), after: 350);
    await r.tap(box('Meditate'), after: 350);
    await r.tap(box('Stretch'), after: 300);
    await r.scroll(-620, 900);
    await r.hold(1500);
  });
  clip('habits', '/track/habits', (r) async {
    await r.hold(900);
    await r.tap(find.text('Meditate'), after: 4500);
  });
}
