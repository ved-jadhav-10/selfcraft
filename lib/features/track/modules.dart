import 'package:material_ui/material_ui.dart';

/// A page listed on the Track tab. [id] is also the route segment under /track.
class TrackModule {
  const TrackModule(this.id, this.name, this.description, this.icon);

  final String id;
  final String name;
  final String description;
  final IconData icon;

  String get route => '/track/$id';
}

/// Every Track page. Each new feature adds a row here.
const trackModules = [
  TrackModule('habits', 'Habits', 'Daily routines, streaks and history', Icons.check_circle_rounded),
  TrackModule('food', 'Food', 'Meals, calories and macros', Icons.restaurant_rounded),
  TrackModule('workouts', 'Workouts', 'Routines and training log', Icons.fitness_center_rounded),
  TrackModule('sleep', 'Sleep', 'Bedtime, wake time and quality', Icons.bed_rounded),
  TrackModule('fasting', 'Fasting', 'Intermittent fasting timer', Icons.hourglass_bottom_rounded),
  TrackModule('mood', 'Mood & Journal', 'How the days feel, plus a journal', Icons.sentiment_satisfied_rounded),
  TrackModule('body', 'Body', 'Weight and measurements', Icons.monitor_weight_rounded),
  TrackModule('focus', 'Focus', 'Timed focus blocks for deep work', Icons.center_focus_strong_rounded),
  TrackModule('goals', 'Goals', 'Long-term goals and milestones', Icons.flag_rounded),
  TrackModule('finance', 'Finance', 'Income, spending and categories', Icons.account_balance_wallet_rounded),
  TrackModule('reading', 'Reading & Watchlist', 'Books, movies and series', Icons.menu_book_rounded),
];
