import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../models/theme_model.dart';

class CellWidget extends StatefulWidget {
  final Cell cell;
  final double size;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final GameStatus gameStatus;
  final GameTheme gameTheme;

  const CellWidget({
    super.key,
    required this.cell,
    required this.size,
    required this.onTap,
    required this.onLongPress,
    required this.gameStatus,
    required this.gameTheme,
  });

  @override
  State<CellWidget> createState() => _CellWidgetState();
}

class _CellWidgetState extends State<CellWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurveTween(curve: Curves.easeInOut).animate(_controller),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cell = widget.cell;
    final s = widget.size;

    return GestureDetector(
      onTap: () {
        _controller.forward().then((_) => _controller.reverse());
        widget.onTap();
      },
      onLongPress: widget.onLongPress,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          width: s,
          height: s,
          margin: const EdgeInsets.all(1.2),
          decoration: _cellDecoration(cell),
          child: Center(child: _cellContent(cell, s)),
        ),
      ),
    );
  }

  BoxDecoration _cellDecoration(Cell cell) {
    final t = widget.gameTheme;
    if (cell.state == CellState.revealed) {
      if (cell.isMine) {
        return BoxDecoration(
          color: t.cellMine,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: t.cellMineBorder, width: 1),
        );
      }
      return BoxDecoration(
        color: t.cellRevealed,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: t.cellRevealedBorder, width: 0.5),
      );
    }
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [t.cellHidden1, t.cellHidden2],
      ),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: t.cellHiddenBorder.withValues(alpha: 0.5), width: 1),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 2, offset: const Offset(1, 1)),
      ],
    );
  }

  Widget? _cellContent(Cell cell, double s) {
    final fontSize = s * 0.5;
    final numberColors = GameTheme.numberColors(widget.gameTheme.type);

    if (cell.state == CellState.flagged) {
      return Text('🚩', style: TextStyle(fontSize: fontSize * 0.9));
    }
    if (cell.state == CellState.hidden) return null;

    if (cell.isMine) {
      return Text('💣', style: TextStyle(fontSize: fontSize * 0.9));
    }
    if (cell.adjacentMines == 0) return null;
    final color = numberColors[cell.adjacentMines];
    return Text(
      '${cell.adjacentMines}',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: color,
        shadows: [Shadow(color: color.withValues(alpha: 0.5), blurRadius: 6)],
      ),
    );
  }
}