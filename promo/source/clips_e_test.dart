import 'recorder.dart';

void main() {
  clip('finance', '/track/finance', (r) => r.hold(100));
  clip('reading', '/track/reading', (r) => r.hold(100));
  clip('insights', '/insights', (r) async {
    await r.hold(1700);
    await r.scroll(640, 1500);
    await r.hold(3000);
  });
}
