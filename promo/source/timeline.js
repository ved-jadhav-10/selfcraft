// The whole video in one place: what each scene says, shows and when.
// Loaded by the page (window.TL) and by the Node scripts (module.exports).
// Music is 100 bpm: a beat is 0.6 s, a bar 2.4 s, and every cut lands on a beat.
(function (root) {
  const c = {
    blue: ['#D3E5EF', '#183347'], purple: ['#E8DEEE', '#412454'], yellow: ['#FDECC8', '#402C1B'],
    green: ['#DBEDDB', '#1C3829'], orange: ['#FADEC9', '#49290E'], pink: ['#F5E0E9', '#4C2337'],
    red: ['#FFE2DD', '#5D1715'], gray: ['#E9E8E5', '#32302C'], ink: ['#37352F', '#FFFFFF'],
  };
  const list = [
    { id: 'intro', dur: 3.6, color: c.ink },
    { id: 'today', dur: 7.2, color: c.blue, title: ['Your day', 'on one page'], sub: ['Habits, tasks, meals,', 'sleep and mood together.'],
      phones: [{ clip: 'today', speed: 1 }] },
    { id: 'habits', dur: 4.8, color: c.purple, title: ['Build habits', 'that stick'], sub: ['Streaks and a 20-week', 'history for every habit.'],
      phones: [{ clip: 'habits', speed: 1 }] },
    { id: 'plan', dur: 7.2, color: c.yellow, title: ['Plan it', 'your way'], chips: ['Tasks', 'Board', 'Schedule'],
      phones: [{ clip: 'plan', speed: 1.04 }] },
    { id: 'food', dur: 4.8, color: c.green, title: ['Log meals', 'in seconds'], sub: ['Calories and macros.', 'Search or scan a barcode.'],
      phones: [{ clip: 'food', speed: 1.2, cam: [[0, 70], [1.75, 70], [2.35, -130], [3.0, -130], [3.6, 70]] }] },
    { id: 'workouts', dur: 4.8, color: c.orange, title: ['Track every', 'workout'], sub: ['Routines, live sets', 'and a rest timer.'],
      phones: [{ clip: 'workouts', speed: 1.1, cam: [[0, 70], [1.5, 70], [2.3, -130]] }] },
    { id: 'rest', dur: 3.6, color: c.blue, title: ['Sleep and', 'fasting'], sub: ['See how you rest and', 'when your fast ends.'],
      phones: [{ clip: 'sleep' }, { clip: 'fasting' }] },
    { id: 'feel', dur: 3.6, color: c.pink, title: ['Mood', 'and body'], sub: ['A daily journal, plus', 'weight and measurements.'],
      phones: [{ clip: 'mood' }, { clip: 'body' }] },
    { id: 'aim', dur: 3.6, color: c.green, title: ['Focus', 'and goals'], sub: ['Timed deep work and', 'milestones to tick off.'],
      phones: [{ clip: 'focus' }, { clip: 'goals', offset: 0.4 }] },
    { id: 'life', dur: 3.6, color: c.yellow, title: ['Money and', 'reading'], sub: ['Monthly budgets, books', 'and a watchlist.'],
      phones: [{ clip: 'finance' }, { clip: 'reading' }] },
    { id: 'insights', dur: 4.8, color: c.purple, title: ['See what', 'works for you'], sub: ['Weekly insights link sleep', 'and workouts to your mood.'],
      phones: [{ clip: 'insights', speed: 1.15 }] },
    { id: 'reminders', dur: 4.8, color: c.red, title: ['Never lose', 'track'], sub: ['Reminders for your plans,', 'and an Android widget.'],
      phones: [{ home: true }] },
    { id: 'private', dur: 4.8, color: c.gray, title: ['Your data,', 'your phone'], sub: ['No account needed. Backup,', 'restore and dark mode built in.'],
      phones: [{ clip: 'settings', speed: 1 }] },
    { id: 'outro', dur: 5.4, color: c.ink },
  ];
  let t = 0;
  for (const s of list) { s.start = t; t = +(t + s.dur).toFixed(3); s.end = t; }
  const TL = { scenes: list, total: t, fps: 60, notifyAt: 1.5 };
  if (typeof module !== 'undefined') module.exports = TL; else root.TL = TL;
})(this);
