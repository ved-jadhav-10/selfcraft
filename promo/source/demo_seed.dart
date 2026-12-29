import 'package:drift/drift.dart' show Value;
import 'package:selfcraft/core/db/app_database.dart';
import 'package:selfcraft/core/db/tables/events.dart';
import 'package:selfcraft/core/db/tables/food.dart';
import 'package:selfcraft/core/db/tables/habits.dart';
import 'package:selfcraft/core/db/tables/life.dart';
import 'package:selfcraft/core/db/tables/tasks.dart';
import 'package:selfcraft/core/settings/settings_repository.dart';
import 'package:selfcraft/features/body/data/body_repository.dart';
import 'package:selfcraft/features/fasting/data/fasting_repository.dart';
import 'package:selfcraft/features/finance/data/finance_repository.dart';
import 'package:selfcraft/features/focus/data/focus_repository.dart';
import 'package:selfcraft/features/food/data/food_repository.dart';
import 'package:selfcraft/features/goals/data/goal_repository.dart';
import 'package:selfcraft/features/habits/data/habit_repository.dart';
import 'package:selfcraft/features/mood/data/mood_repository.dart';
import 'package:selfcraft/features/reading/data/reading_repository.dart';
import 'package:selfcraft/features/schedule/data/event_repository.dart';
import 'package:selfcraft/features/sleep/data/sleep_repository.dart';
import 'package:selfcraft/features/tasks/data/task_repository.dart';
import 'package:selfcraft/features/workouts/data/workout_repository.dart';

/// The moment the promo recordings are set at: Friday 11 December 2026, 11:20.
final demoNow = DateTime(2026, 12, 11, 11, 20);
final demoToday = DateTime(2026, 12, 11);

String _key(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime _ago(int n) => DateTime(demoToday.year, demoToday.month, demoToday.day - n);

/// Fills the app with a believable three months of use for the promo video.
Future<void> seedDemo(AppDatabase db, {bool fasting = false, bool focusing = false}) async {
  final today = _key(demoToday);
  final settings = SettingsRepository(db);
  await settings.set('theme_mode', 'light');
  await settings.set('budget_Food', '400');
  await settings.set('budget_Transport', '120');
  await settings.set('budget_Fun', '150');

  final habits = HabitRepository(db);
  final water = await habits.create(name: 'Drink water', icon: 'glass-water', color: 5, type: HabitType.count, target: 8, unit: 'cups');
  final read = await habits.create(name: 'Read', icon: 'book-open', color: 2, type: HabitType.duration, target: 20);
  final meditate = await habits.create(name: 'Meditate', icon: 'brain', color: 6);
  final stretch = await habits.create(name: 'Stretch', icon: 'activity', color: 7);
  final sugar = await habits.create(name: 'No sugar', icon: 'ban', color: 8, type: HabitType.avoid);
  await db.update(db.habits).write(HabitsCompanion(createdAt: Value(_ago(121))));
  for (var i = 120; i >= 1; i--) {
    final d = _key(_ago(i));
    await habits.setValue(water.id, d, i % 11 == 7 ? 5 : 8);
    if (i % 9 != 4 && !(i > 40 && i % 5 == 0)) await habits.setValue(read.id, d, 20.0 + i % 3 * 5);
    if (i <= 23 || i % 4 != 1) await habits.setValue(meditate.id, d, 1);
    if (i <= 12 || i % 6 != 2) await habits.setValue(stretch.id, d, 1);
    if (i % 17 == 16) await habits.setValue(sugar.id, d, 1);
  }
  await habits.setValue(water.id, today, 6);
  await habits.setValue(read.id, today, 20);

  final tasks = TaskRepository(db);
  final slides = await tasks.create(title: 'Finish project slides', day: today, priority: 3);
  await tasks.setStatus(slides.id, TaskStatus.doing);
  await tasks.create(title: 'Reply to Sam', day: today, priority: 2);
  final bill = await tasks.create(title: 'Pay the electricity bill', day: today);
  await tasks.setStatus(bill.id, TaskStatus.done);
  await tasks.create(title: 'Buy a birthday gift', day: _key(_ago(-1)), priority: 1);
  await tasks.create(title: 'Book the dentist', day: _key(_ago(-3)));
  final trip = await tasks.create(title: 'Plan the spring trip');
  await tasks.setStatus(trip.id, TaskStatus.doing);
  await tasks.create(title: 'Sort out old photos');
  for (var i = 1; i < 5; i++) {
    final t = await tasks.create(title: ['Send invoice', 'Water the plants', 'Call the bank', 'Weekly shop'][i - 1], day: _key(_ago(i)));
    await tasks.update(t.id, TasksCompanion(status: const Value(TaskStatus.done), completedAt: Value(_ago(i).add(const Duration(hours: 15)))));
  }

  final events = EventRepository(db);
  await events.create(title: 'Team standup', day: _key(_ago(4)), icon: 'users', color: 5, startMinute: 9 * 60 + 30, endMinute: 9 * 60 + 45, repeat: EventRepeat.weekdays);
  await events.create(title: 'Design review', day: today, icon: 'briefcase', color: 6, startMinute: 14 * 60, endMinute: 15 * 60);
  await events.create(title: 'Dinner with Maya', day: today, icon: 'utensils', color: 2, startMinute: 19 * 60, endMinute: 21 * 60);
  await events.create(title: 'Yoga class', day: _key(_ago(3)), icon: 'activity', color: 4, startMinute: 18 * 60, endMinute: 19 * 60, repeat: EventRepeat.weekly);
  await events.create(title: 'Flight home', day: _key(_ago(-9)), icon: 'plane', color: 3);

  final sleep = SleepRepository(db);
  final moods = MoodRepository(db);
  final body = BodyRepository(db);
  const workoutDays = [23, 21, 18, 16, 14, 11, 9, 7, 4, 2];
  const wake = [440, 425, 450, 435, 470, 480, 430];
  const bed = [15, 95, 5, -20, -10, 80, 10]; // minutes after 23:00
  const journal = ['Good, steady day. The walk at lunch helped.', 'Slept well and got a lot done.', 'Quiet evening with a book.', 'Tired, but made it to the gym.'];
  for (var i = 45; i >= 0; i--) {
    final d = _ago(i);
    final short = bed[i % 7] > 60;
    await sleep.save(
      day: _key(d),
      bedtime: DateTime(d.year, d.month, d.day - 1, 23, bed[i % 7]),
      wakeTime: DateTime(d.year, d.month, d.day, 0, wake[i % 7] - (short ? 50 : 0)),
      quality: short ? 3 : 4 + i % 2,
    );
    await moods.save(
      day: _key(d),
      mood: short ? 3 : (workoutDays.contains(i) ? 5 : 4),
      energy: short ? 2 : 4,
      tags: i.isEven ? ['work', 'exercise'] : ['family', 'relaxed'],
      journal: journal[i % 4],
    );
    if (i % 3 == 0) await body.save(day: _key(d), weight: 74.2 + i * 0.075 + (i % 2) * 0.25, waist: 82 + i * 0.05);
  }

  final food = FoodRepository(db);
  Future<Food> f(String n, String s, double k, double p, double c, double fat) =>
      food.createFood(name: n, servingLabel: s, kcal: k, protein: p, carbs: c, fat: fat);
  final oats = await f('Oats with berries', '1 bowl', 380, 14, 58, 10);
  final coffee = await f('Flat white', '1 cup', 120, 6, 10, 6);
  final bowl = await f('Chicken rice bowl', '1 bowl', 620, 42, 70, 16);
  final yogurt = await f('Greek yogurt', '150 g', 145, 15, 6, 7);
  final pasta = await f('Tomato pasta', '1 plate', 640, 22, 98, 16);
  for (var i = 9; i >= 0; i--) {
    final d = _key(_ago(i));
    await food.logFood(day: d, meal: MealType.breakfast, food: oats);
    await food.logFood(day: d, meal: MealType.breakfast, food: coffee);
    if (i > 0) await food.logFood(day: d, meal: MealType.dinner, food: pasta);
    await food.logFood(day: d, meal: MealType.lunch, food: bowl);
    await food.logFood(day: d, meal: MealType.snack, food: yogurt);
  }

  final workouts = WorkoutRepository(db);
  final all = await workouts.watchExercises().first;
  Exercise ex(String n) => all.firstWhere((e) => e.name == n);
  Future<void> routine(String n, String icon, int color, int mask, List<String> names) => workouts.saveRoutine(
        name: n, icon: icon, color: color, weekdayMask: mask,
        items: [for (final e in names) (exerciseId: ex(e).id, sets: 3, reps: 8)]);
  await routine('Push day', 'dumbbell', 5, 1 | 16, ['Bench press', 'Overhead press', 'Triceps pushdown']);
  await routine('Pull day', 'dumbbell', 4, 2, ['Deadlift', 'Barbell row', 'Barbell curl']);
  await routine('Leg day', 'flame', 2, 4, ['Squat', 'Leg press', 'Calf raise']);
  final routines = await workouts.watchRoutines().first;
  // Three weeks of finished sessions, slowly getting heavier.
  for (final (w, ago) in workoutDays.indexed) {
    final r = routines[w % 3];
    final id = await workouts.startSession(day: _key(_ago(ago)), routine: r);
    for (final (n, s) in (await workouts.watchSets(id).first).indexed) {
      await workouts.updateSet(s.set.id, reps: 8, weight: [60.0, 40.0, 25.0][(n ~/ 3) % 3] + (w ~/ 3) * 2.5, done: true);
    }
    await workouts.finishSession(id);
    final start = _ago(ago).add(const Duration(hours: 17, minutes: 30));
    await (db.update(db.workoutSessions)..where((t) => t.id.equals(id))).write(
        WorkoutSessionsCompanion(startedAt: Value(start), finishedAt: Value(start.add(Duration(minutes: 48 + w)))));
  }

  final goals = GoalRepository(db);
  final run = await goals.create(title: 'Run a half marathon', icon: 'trophy', color: 4, targetDay: '2027-04-18', milestones: ['Run 5 km', 'Run 10 km', 'Run 15 km', 'Race day']);
  final spanish = await goals.create(title: 'Hold a chat in Spanish', icon: 'languages', color: 3, targetDay: '2027-06-01', milestones: ['Learn 500 words', 'Finish the course', 'Talk for 15 minutes']);
  final save = await goals.create(title: 'Save for a new laptop', icon: 'piggy-bank', color: 6, milestones: ['First 500', 'Halfway', 'Done']);
  for (final g in await goals.watchGoals().first) {
    final n = g.goal.id == run.id ? 2 : g.goal.id == spanish.id ? 1 : g.goal.id == save.id ? 2 : 0;
    for (final m in g.milestones.take(n)) {
      await goals.setMilestoneDone(m.id, true);
    }
  }

  final finance = FinanceRepository(db);
  await finance.add(day: _key(_ago(10)), amount: 3200, isIncome: true, category: 'Salary');
  for (final (ago, amount, cat, note) in [
    (9, 850.0, 'Home', 'Rent'), (8, 64.0, 'Food', 'Weekly shop'), (7, 45.0, 'Transport', 'Train pass'),
    (6, 29.0, 'Fun', 'Cinema'), (5, 72.0, 'Bills', 'Electricity'), (4, 18.0, 'Food', 'Lunch'),
    (3, 40.0, 'Health', 'Gym'), (2, 58.0, 'Food', 'Weekly shop'), (1, 34.0, 'Fun', 'Concert'), (0, 13.0, 'Food', 'Lunch'),
  ]) {
    await finance.add(day: _key(_ago(ago)), amount: amount, category: cat, note: note);
  }

  final reading = ReadingRepository(db);
  await reading.saveBook(title: 'Pride and Prejudice', author: 'Jane Austen', totalPages: 432, pagesRead: 268, status: ReadStatus.reading, rating: 0);
  await reading.saveBook(title: 'Walden', author: 'Henry David Thoreau', totalPages: 352, pagesRead: 90, status: ReadStatus.reading);
  await reading.saveBook(title: 'Meditations', author: 'Marcus Aurelius', totalPages: 256, pagesRead: 256, status: ReadStatus.finished, rating: 5, today: _key(_ago(6)));
  await reading.saveBook(title: 'Frankenstein', author: 'Mary Shelley', totalPages: 280, status: ReadStatus.toRead);
  await reading.saveWatchItem(title: 'Metropolis', kind: WatchKind.movie, status: WatchStatus.want);

  final fasts = FastingRepository(db);
  for (var i = 8; i >= 1; i--) {
    // The Fasting page counts back from the real clock, so its clip uses real dates.
    final n = DateTime.now();
    final d = fasting ? DateTime(n.year, n.month, n.day - i) : _ago(i);
    final fst = await fasts.start(at: d.subtract(const Duration(hours: 4)), targetHours: 16);
    await fasts.end(fst.id, d.add(const Duration(hours: 12)));
  }
  if (fasting) await fasts.start(at: _ago(1).add(const Duration(hours: 19, minutes: 58)), targetHours: 16);

  final focus = FocusRepository(db);
  for (var i = 6; i >= 0; i--) {
    for (final (h, label) in [(9, 'Deep work'), (10, 'Writing')]) {
      if (i % 3 == 2 && h == 10) continue;
      final at = _ago(i).add(Duration(hours: h));
      final s = await focus.start(at: at, minutes: 45, label: label);
      await focus.finish(s.id, at.add(const Duration(minutes: 45)));
    }
  }
  if (focusing) await focus.start(at: demoNow.subtract(const Duration(minutes: 27, seconds: 14)), minutes: 45, label: 'Project slides');
}
