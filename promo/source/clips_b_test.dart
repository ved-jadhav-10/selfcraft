import 'package:flutter_test/flutter_test.dart';

import 'finders.dart';
import 'recorder.dart';

void main() {
  clip('plan', '/plan', (r) async {
    await r.hold(1100);
    await r.tap(box('Reply to Sam'), after: 1050);
    await r.tap(find.text('Board'), after: 700);
    await r.tap(find.byTooltip('Move to Doing').first, after: 1250);
    await r.tap(find.text('Schedule'), after: 3000);
  });
  clip('settings', '/settings', (r) async {
    await r.hold(1500);
    await r.tap(find.text('Dark'), after: 3600);
  });
}
