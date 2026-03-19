import 'package:flutter/material.dart';
import 'models/theme_model.dart';
import 'screens/difficulty_screen.dart';

void main() {
  runApp(const MinesweeperApp());
}

class MinesweeperApp extends StatefulWidget {
  const MinesweeperApp({super.key});

  static _MinesweeperAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MinesweeperAppState>();

  @override
  State<MinesweeperApp> createState() => _MinesweeperAppState();
}

class _MinesweeperAppState extends State<MinesweeperApp> {
  GameTheme currentTheme = GameTheme.dark;

  void setTheme(GameTheme theme) => setState(() => currentTheme = theme);

  @override
  Widget build(BuildContext context) {
    final isDark = currentTheme.type != AppTheme.light;
    return MaterialApp(
      title: 'Minesweeper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          brightness: isDark ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'monospace',
      ),
      home: DifficultyScreen(gameTheme: currentTheme),
    );
  }
}