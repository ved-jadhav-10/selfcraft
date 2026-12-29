import 'finders.dart';
import 'recorder.dart';

void main() {
  clip('sleep', '/track/sleep', (r) => r.hold(100));
  clip('fasting', '/track/fasting', fasting: true, (r) => r.hold(5000));
  clip('mood', '/track/mood', (r) => r.hold(100));
  clip('body', '/track/body', (r) => r.hold(100));
  clip('focus', '/track/focus', focusing: true, (r) => r.hold(5000));
  clip('goals', '/track/goals', (r) async {
    await r.hold(2000);
    await r.tap(box('Run 15 km'), after: 3000);
  });
}
