import 'recorder.dart';

/// One still per screen, for choosing shots.
void main() {
  for (final p in ['today', 'plan', 'insights', 'track', 'settings', for (final m in ['habits', 'food', 'workouts', 'sleep', 'fasting', 'mood', 'body', 'focus', 'goals', 'finance', 'reading']) 'track/$m']) {
    clip('still_${p.split('/').last}', '/$p', fasting: true, focusing: p == 'track/focus', (r) async {
      await r.step();
      await r.scroll(620, 34);
    });
  }
}
