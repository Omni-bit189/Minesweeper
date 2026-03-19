import 'dart:async';
import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../models/theme_model.dart';
import '../db/scores_db.dart';
import '../widgets/cell_widget.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  final GameTheme gameTheme;

  const GameScreen({super.key, required this.difficulty, required this.gameTheme});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameModel _game;
  int _elapsedSeconds = 0;
  Timer? _timer;
  bool _flagMode = false;
  double _cellSizeMultiplier = 1.0;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  GameTheme get theme => widget.gameTheme;

  @override
  void initState() {
    super.initState();
    _game = GameModel(widget.difficulty);
    _shakeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnimation = Tween<double>(begin: 0, end: 12)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _elapsedSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _stopTimer() => _timer?.cancel();

  void _handleTap(int row, int col) {
    if (_flagMode) {
      if (_game.status == GameStatus.idle ||
          _game.status == GameStatus.playing) {
        setState(() => _game.toggleFlag(row, col));
      }
    } else {
      if (_game.status == GameStatus.idle) _startTimer();
      setState(() => _game.reveal(row, col));
      if (_game.status == GameStatus.lost) {
        _stopTimer();
        _shakeController.forward(from: 0);
        Future.delayed(
            const Duration(milliseconds: 600), () => _showResultDialog(false));
      } else if (_game.status == GameStatus.won) {
        _stopTimer();
        Future.delayed(
            const Duration(milliseconds: 400), () => _showResultDialog(true));
      }
    }
  }

  void _handleLongPress(int row, int col) {
    if (_flagMode) {
      if (_game.status == GameStatus.idle) _startTimer();
      setState(() => _game.reveal(row, col));
      if (_game.status == GameStatus.lost) {
        _stopTimer();
        _shakeController.forward(from: 0);
        Future.delayed(
            const Duration(milliseconds: 600), () => _showResultDialog(false));
      } else if (_game.status == GameStatus.won) {
        _stopTimer();
        Future.delayed(
            const Duration(milliseconds: 400), () => _showResultDialog(true));
      }
    } else {
      if (_game.status == GameStatus.idle ||
          _game.status == GameStatus.playing) {
        setState(() => _game.toggleFlag(row, col));
      }
    }
  }

  void _resetGame() {
    _stopTimer();
    setState(() {
      _game.reset();
      _elapsedSeconds = 0;
      _cellSizeMultiplier = 1.0;
    });
  }

  void _showResultDialog(bool won) async {
    if (!mounted) return;
    bool newRecord = false;
    if (won) {
      newRecord =
          await ScoresDb.saveIfBest(widget.difficulty.name, _elapsedSeconds);
    }
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: theme.dialogBg,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          won ? '🎉 You Won!' : '💥 Game Over',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28, color: theme.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              won
                  ? 'Cleared in ${_formatTime(_elapsedSeconds)}!'
                  : 'Better luck next time.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.textSecondary, fontSize: 16),
            ),
            if (won && newRecord) ...[
              const SizedBox(height: 8),
              Text(
                '🏆 New Best Time!',
                style: TextStyle(
                    color: theme.accentColor, fontWeight: FontWeight.bold),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              widget.difficulty.name,
              style: TextStyle(
                  color: theme.accentColor, letterSpacing: 2, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Menu', style: TextStyle(color: theme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  won ? Colors.green.shade700 : Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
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
              _buildTopBar(),
              const SizedBox(height: 8),
              _buildStatusBar(),
              const SizedBox(height: 8),
              _buildModeToggle(),
              const SizedBox(height: 8),
              Expanded(child: _buildBoard()),
              _buildZoomSlider(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios, color: theme.textSecondary),
            onPressed: () {
              _stopTimer();
              Navigator.pop(context);
            },
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                theme.type == AppTheme.matrix
                    ? '> MINESWEEPER_'
                    : 'MINESWEEPER',
                style: TextStyle(
                  color: theme.titleColor,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  fontSize: 16,
                ),
              ),
              Text(
                widget.difficulty.name.toUpperCase(),
                style: TextStyle(
                    color: theme.textSecondary,
                    letterSpacing: 3,
                    fontSize: 11),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.refresh, color: theme.textSecondary),
            onPressed: _resetGame,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: theme.statusBarBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.statusBarBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StatusBadge(
            icon: '🚩',
            value: '${_game.remainingMines}',
            label: 'Mines',
            color: Colors.red.shade300,
          ),
          GestureDetector(
            onTap: _resetGame,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.statusBarBg,
                shape: BoxShape.circle,
                border: Border.all(color: theme.statusBarBorder),
              ),
              child: Text(
                _game.status == GameStatus.won
                    ? '😎'
                    : _game.status == GameStatus.lost
                        ? '😵'
                        : '🙂',
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
          _StatusBadge(
            icon: '⏱',
            value: _formatTime(_elapsedSeconds),
            label: 'Time',
            color: theme.accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 60),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.statusBarBg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: theme.statusBarBorder),
      ),
      child: Row(
        children: [
          _PillOption(
            label: '👆 Reveal',
            active: !_flagMode,
            theme: theme,
            onTap: () => setState(() => _flagMode = false),
          ),
          _PillOption(
            label: '🚩 Flag',
            active: _flagMode,
            theme: theme,
            onTap: () => setState(() => _flagMode = true),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(Icons.zoom_out, color: theme.textSecondary, size: 18),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor: theme.accentColor,
                inactiveTrackColor: theme.statusBarBorder,
                thumbColor: theme.accentColor,
                overlayColor: theme.accentColor.withValues(alpha: 0.2),
                trackHeight: 2,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 16),
              ),
              child: Slider(
                value: _cellSizeMultiplier,
                min: 0.5,
                max: 2.5,
                onChanged: (val) =>
                    setState(() => _cellSizeMultiplier = val),
              ),
            ),
          ),
          Icon(Icons.zoom_in, color: theme.textSecondary, size: 18),
        ],
      ),
    );
  }

  Widget _buildBoard() {
    final d = widget.difficulty;
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            _shakeController.isAnimating
                ? _shakeAnimation.value *
                    ((_shakeController.value * 10).round().isEven ? 1 : -1)
                : 0,
            0,
          ),
          child: child,
        );
      },
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final baseCellW = (constraints.maxWidth - 16) / d.cols;
            final baseCellH = (constraints.maxHeight - 16) / d.rows;
            final baseSize =
                (baseCellW < baseCellH ? baseCellW : baseCellH)
                    .clamp(10.0, 44.0);
            final cellSize =
                (baseSize * _cellSizeMultiplier).clamp(10.0, 80.0);

            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(d.rows, (r) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(d.cols, (c) {
                          return CellWidget(
                            cell: _game.grid[r][c],
                            size: cellSize,
                            onTap: () => _handleTap(r, c),
                            onLongPress: () => _handleLongPress(r, c),
                            gameStatus: _game.status,
                            gameTheme: theme,
                          );
                        }),
                      );
                    }),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PillOption extends StatelessWidget {
  final String label;
  final bool active;
  final GameTheme theme;
  final VoidCallback onTap;

  const _PillOption({
    required this.label,
    required this.active,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? theme.pillActiveBg : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? theme.pillActiveText : theme.pillInactiveText,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  final Color color;

  const _StatusBadge({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        Text(
          label,
          style: TextStyle(
              color: color.withValues(alpha: 0.6),
              fontSize: 11,
              letterSpacing: 1),
        ),
      ],
    );
  }
}