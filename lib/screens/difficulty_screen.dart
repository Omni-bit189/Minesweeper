import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../models/theme_model.dart';
import '../db/scores_db.dart';
import '../main.dart';
import 'game_screen.dart';

class DifficultyScreen extends StatefulWidget {
  final GameTheme gameTheme;
  const DifficultyScreen({super.key, required this.gameTheme});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  int _difficultyIndex = 0;
  Map<String, ScoreEntry?> _bests = {};

  static const _difficulties = [Difficulty.easy, Difficulty.medium, Difficulty.hard];
  static const _descriptions = ['9×9 grid • 10 mines', '16×16 grid • 40 mines', '16×30 grid • 99 mines'];
  static const _diffColors = [Color(0xFF2E7D32), Color(0xFFF57F17), Color(0xFFC62828)];

  @override
  void initState() {
    super.initState();
    _loadBests();
  }

  Future<void> _loadBests() async {
    final bests = await ScoresDb.getAllBests();
    if (mounted) setState(() => _bests = bests);
  }

  GameTheme get theme => widget.gameTheme;

  @override
  Widget build(BuildContext context) {
    final difficulty = _difficulties[_difficultyIndex];
    final color = _diffColors[_difficultyIndex];
    final best = _bests[difficulty.name];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Theme switcher row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: GameTheme.all.map((t) {
                    final active = t.type == theme.type;
                    return GestureDetector(
                      onTap: () => MinesweeperApp.of(context)?.setTheme(t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? theme.accentColor.withValues(alpha: 0.3) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: active ? theme.accentColor : theme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          '${t.emoji} ${t.name}',
                          style: TextStyle(
                            color: active ? theme.accentColor : theme.textSecondary,
                            fontSize: 12,
                            fontWeight: active ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const Spacer(),

              // Title
              const Text('💣', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 16),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [theme.titleColor, theme.subtitleColor],
                ).createShader(bounds),
                child: Text(
                  theme.type == AppTheme.matrix ? '> MINESWEEPER_' : 'MINESWEEPER',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 6,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select your difficulty',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textSecondary,
                  letterSpacing: 2,
                ),
              ),

              const Spacer(),

              // Difficulty carousel
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    // Carousel selector
                    Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    _ArrowButton(
      icon: Icons.chevron_left,
      theme: theme,
      onTap: () => setState(() {
        _difficultyIndex = (_difficultyIndex - 1 + 3) % 3;
      }),
    ),
    const SizedBox(width: 16),
    Expanded(
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          // swipe left = next difficulty
          if (details.primaryVelocity! < -200) {
            setState(() => _difficultyIndex = (_difficultyIndex + 1) % 3);
          }
          // swipe right = previous difficulty
          else if (details.primaryVelocity! > 200) {
            setState(() => _difficultyIndex = (_difficultyIndex - 1 + 3) % 3);
          }
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) =>
              FadeTransition(opacity: anim, child: child),
          child: _DifficultyDisplay(
            key: ValueKey(_difficultyIndex),
            difficulty: _difficulties[_difficultyIndex],
            description: _descriptions[_difficultyIndex],
            color: _diffColors[_difficultyIndex],
            theme: theme,
          ),
        ),
      ),
    ),
    const SizedBox(width: 16),
    _ArrowButton(
      icon: Icons.chevron_right,
      theme: theme,
      onTap: () => setState(() {
        _difficultyIndex = (_difficultyIndex + 1) % 3;
      }),
    ),
  ],
),

                    const SizedBox(height: 20),

                    // Dot indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _difficultyIndex == i ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _difficultyIndex == i
                              ? theme.accentColor
                              : theme.textSecondary.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )),
                    ),

                    const SizedBox(height: 20),

                    // Best time display
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: best != null
                          ? Container(
                              key: ValueKey(difficulty.name),
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                              decoration: BoxDecoration(
                                color: theme.statusBarBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: theme.statusBarBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('🏆', style: TextStyle(fontSize: 16)),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Best: ${_formatTime(best.seconds)}',
                                    style: TextStyle(
                                      color: theme.accentColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '• ${best.date}',
                                    style: TextStyle(
                                      color: theme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              key: ValueKey('no-${difficulty.name}'),
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                              child: Text(
                                'No record yet',
                                style: TextStyle(color: theme.textSecondary, fontSize: 13),
                              ),
                            ),
                    ),

                    const SizedBox(height: 28),

                    // Play button
                    GestureDetector(
                      onTap: () => _startGame(context, difficulty),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 20, spreadRadius: 2),
                          ],
                        ),
                        child: Text(
                          'PLAY ${difficulty.name.toUpperCase()}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  void _startGame(BuildContext context, Difficulty difficulty) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => GameScreen(difficulty: difficulty, gameTheme: theme),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
    _loadBests(); // refresh after returning
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final GameTheme theme;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.theme, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: theme.statusBarBg,
          shape: BoxShape.circle,
          border: Border.all(color: theme.statusBarBorder),
        ),
        child: Icon(icon, color: theme.accentColor, size: 28),
      ),
    );
  }
}

class _DifficultyDisplay extends StatelessWidget {
  final Difficulty difficulty;
  final String description;
  final Color color;
  final GameTheme theme;

  const _DifficultyDisplay({
    super.key,
    required this.difficulty,
    required this.description,
    required this.color,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
        color: color.withValues(alpha: 0.10),
      ),
      child: Column(
        children: [
          Text(difficulty.emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          Text(
            difficulty.name.toUpperCase(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(fontSize: 13, color: theme.textSecondary, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}