import 'package:flutter/material.dart';

enum AppTheme { dark, light, matrix }

class GameTheme {
  final String name;
  final String emoji;
  final AppTheme type;

  final List<Color> backgroundGradient;
  final Color cellHidden1;
  final Color cellHidden2;
  final Color cellHiddenBorder;
  final Color cellRevealed;
  final Color cellRevealedBorder;
  final Color cellMine;
  final Color cellMineBorder;
  final Color statusBarBg;
  final Color statusBarBorder;
  final Color titleColor;
  final Color subtitleColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentColor;
  final Color cardBorder;
  final Color cardBg;
  final Color pillActiveBg;
  final Color pillActiveText;
  final Color pillInactiveBg;
  final Color pillInactiveText;
  final Color dialogBg;

  const GameTheme({
    required this.name,
    required this.emoji,
    required this.type,
    required this.backgroundGradient,
    required this.cellHidden1,
    required this.cellHidden2,
    required this.cellHiddenBorder,
    required this.cellRevealed,
    required this.cellRevealedBorder,
    required this.cellMine,
    required this.cellMineBorder,
    required this.statusBarBg,
    required this.statusBarBorder,
    required this.titleColor,
    required this.subtitleColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentColor,
    required this.cardBorder,
    required this.cardBg,
    required this.pillActiveBg,
    required this.pillActiveText,
    required this.pillInactiveBg,
    required this.pillInactiveText,
    required this.dialogBg,
  });

  static const dark = GameTheme(
    name: 'Dark', emoji: '🌙', type: AppTheme.dark,
    backgroundGradient: [Color(0xFF0D1B2A), Color(0xFF1B2A4A), Color(0xFF0D1B2A)],
    cellHidden1: Color(0xFF1E3A5F), cellHidden2: Color(0xFF152744),
    cellHiddenBorder: Color(0xFF1A3A6A),
    cellRevealed: Color(0xFF0A1628), cellRevealedBorder: Color(0x12FFFFFF),
    cellMine: Color(0xFF7F1010), cellMineBorder: Color(0xFFB71C1C),
    statusBarBg: Color(0x0DFFFFFF), statusBarBorder: Color(0x1AFFFFFF),
    titleColor: Color(0xFF64B5F6), subtitleColor: Color(0xFF90CAF9),
    textPrimary: Colors.white, textSecondary: Color(0xFF9E9E9E),
    accentColor: Color(0xFF42A5F5),
    cardBorder: Color(0xFF1E3A6A), cardBg: Color(0x1A42A5F5),
    pillActiveBg: Color(0xFF1565C0), pillActiveText: Colors.white,
    pillInactiveBg: Color(0x1AFFFFFF), pillInactiveText: Color(0xFFBBBBBB),
    dialogBg: Color(0xFF1B2A4A),
  );

  static const light = GameTheme(
    name: 'Light', emoji: '☀️', type: AppTheme.light,
    backgroundGradient: [Color(0xFFE3EAF4), Color(0xFFF0F4FB), Color(0xFFE3EAF4)],
    cellHidden1: Color(0xFFBBCFE8), cellHidden2: Color(0xFF9AB8D8),
    cellHiddenBorder: Color(0xFF8AAAC8),
    cellRevealed: Color(0xFFDDE6F0), cellRevealedBorder: Color(0xFFBBCCDD),
    cellMine: Color(0xFFFFCDD2), cellMineBorder: Color(0xFFE57373),
    statusBarBg: Color(0x1A000000), statusBarBorder: Color(0x22000000),
    titleColor: Color(0xFF1565C0), subtitleColor: Color(0xFF1976D2),
    textPrimary: Color(0xFF1A237E), textSecondary: Color(0xFF546E7A),
    accentColor: Color(0xFF1976D2),
    cardBorder: Color(0xFF90A4AE), cardBg: Color(0x33FFFFFF),
    pillActiveBg: Color(0xFF1565C0), pillActiveText: Colors.white,
    pillInactiveBg: Color(0x22000000), pillInactiveText: Color(0xFF546E7A),
    dialogBg: Color(0xFFF0F4FB),
  );

  static const matrix = GameTheme(
    name: 'Matrix', emoji: '💻', type: AppTheme.matrix,
    backgroundGradient: [Color(0xFF000000), Color(0xFF001100), Color(0xFF000000)],
    cellHidden1: Color(0xFF001A00), cellHidden2: Color(0xFF000D00),
    cellHiddenBorder: Color(0xFF00AA00),
    cellRevealed: Color(0xFF000800), cellRevealedBorder: Color(0xFF003300),
    cellMine: Color(0xFF1A0000), cellMineBorder: Color(0xFF880000),
    statusBarBg: Color(0x1A00FF00), statusBarBorder: Color(0x4400FF00),
    titleColor: Color(0xFF00FF41), subtitleColor: Color(0xFF00CC33),
    textPrimary: Color(0xFF00FF41), textSecondary: Color(0xFF00AA22),
    accentColor: Color(0xFF00FF41),
    cardBorder: Color(0xFF00AA00), cardBg: Color(0x1A00FF00),
    pillActiveBg: Color(0xFF00AA00), pillActiveText: Color(0xFF000000),
    pillInactiveBg: Color(0x1A00FF00), pillInactiveText: Color(0xFF00AA22),
    dialogBg: Color(0xFF001100),
  );

  static const List<GameTheme> all = [dark, light, matrix];

  static List<Color> numberColors(AppTheme type) {
    if (type == AppTheme.matrix) {
      return const [
        Colors.transparent,
        Color(0xFF00FF41), Color(0xFF00CC33), Color(0xFF008822),
        Color(0xFF00FF99), Color(0xFF33FF00), Color(0xFF00FF66),
        Color(0xFF66FF00), Color(0xFF00AA11),
      ];
    }
    if (type == AppTheme.light) {
      return const [
        Colors.transparent,
        Color(0xFF1565C0), Color(0xFF2E7D32), Color(0xFFC62828),
        Color(0xFF4527A0), Color(0xFFBF360C), Color(0xFF00695C),
        Color(0xFF880E4F), Color(0xFF4E342E),
      ];
    }
    return const [
      Colors.transparent,
      Color(0xFF42A5F5), Color(0xFF66BB6A), Color(0xFFEF5350),
      Color(0xFF7E57C2), Color(0xFFFF7043), Color(0xFF26C6DA),
      Color(0xFFEC407A), Color(0xFF8D6E63),
    ];
  }
}