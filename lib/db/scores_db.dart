import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ScoreEntry {
  final String difficulty;
  final int seconds;
  final String date;

  ScoreEntry({
    required this.difficulty,
    required this.seconds,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'difficulty': difficulty,
        'seconds': seconds,
        'date': date,
      };

  factory ScoreEntry.fromMap(Map<String, dynamic> map) => ScoreEntry(
        difficulty: map['difficulty'],
        seconds: map['seconds'],
        date: map['date'],
      );
}

class ScoresDb {
  static const _prefix = 'best_score_';

  static String _key(String difficulty) =>
      '$_prefix${difficulty.toLowerCase()}';

  /// Saves score if it's better than existing. Returns true if saved.
  static Future<bool> saveIfBest(String difficulty, int seconds) async {
    final existing = await getBest(difficulty);
    if (existing == null || seconds < existing.seconds) {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final entry = ScoreEntry(
        difficulty: difficulty,
        seconds: seconds,
        date: dateStr,
      );
      await prefs.setString(_key(difficulty), jsonEncode(entry.toMap()));
      return true;
    }
    return false;
  }

  static Future<ScoreEntry?> getBest(String difficulty) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(difficulty));
    if (raw == null) return null;
    return ScoreEntry.fromMap(jsonDecode(raw));
  }

  static Future<Map<String, ScoreEntry?>> getAllBests() async {
    final difficulties = ['Easy', 'Medium', 'Hard'];
    final Map<String, ScoreEntry?> result = {};
    for (final d in difficulties) {
      result[d] = await getBest(d);
    }
    return result;
  }
}