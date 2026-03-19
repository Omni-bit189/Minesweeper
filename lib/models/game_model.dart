import 'dart:math';

enum CellState { hidden, revealed, flagged }
enum GameStatus { idle, playing, won, lost }

class Cell {
  bool isMine;
  CellState state;
  int adjacentMines;

  Cell({
    this.isMine = false,
    this.state = CellState.hidden,
    this.adjacentMines = 0,
  });
}

class Difficulty {
  final String name;
  final int rows;
  final int cols;
  final int mines;
  final String emoji;

  const Difficulty({
    required this.name,
    required this.rows,
    required this.cols,
    required this.mines,
    required this.emoji,
  });

  static const easy = Difficulty(name: 'Easy', rows: 9, cols: 9, mines: 10, emoji: '😊');
  static const medium = Difficulty(name: 'Medium', rows: 16, cols: 16, mines: 40, emoji: '😐');
  static const hard = Difficulty(name: 'Hard', rows: 16, cols: 30, mines: 99, emoji: '😰');
}

class GameModel {
  final Difficulty difficulty;
  late List<List<Cell>> grid;
  GameStatus status = GameStatus.idle;
  int flagsPlaced = 0;
  bool _firstClick = true;

  GameModel(this.difficulty) {
    _initGrid();
  }

  void _initGrid() {
    grid = List.generate(
      difficulty.rows,
      (_) => List.generate(difficulty.cols, (_) => Cell()),
    );
    flagsPlaced = 0;
    status = GameStatus.idle;
    _firstClick = true;
  }

  void _placeMines(int safeRow, int safeCol) {
    final rand = Random();
    int placed = 0;
    while (placed < difficulty.mines) {
      int r = rand.nextInt(difficulty.rows);
      int c = rand.nextInt(difficulty.cols);
      if (!grid[r][c].isMine && !(r == safeRow && c == safeCol)) {
        grid[r][c].isMine = true;
        placed++;
      }
    }
    _calculateAdjacent();
  }

  void _calculateAdjacent() {
    for (int r = 0; r < difficulty.rows; r++) {
      for (int c = 0; c < difficulty.cols; c++) {
        if (!grid[r][c].isMine) {
          grid[r][c].adjacentMines = _countAdjacentMines(r, c);
        }
      }
    }
  }

  int _countAdjacentMines(int row, int col) {
    int count = 0;
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        int nr = row + dr, nc = col + dc;
        if (nr >= 0 && nr < difficulty.rows && nc >= 0 && nc < difficulty.cols) {
          if (grid[nr][nc].isMine) count++;
        }
      }
    }
    return count;
  }

  /// Returns true if game state changed
  bool reveal(int row, int col) {
    if (status == GameStatus.won || status == GameStatus.lost) return false;
    final cell = grid[row][col];
    if (cell.state != CellState.hidden) return false;

    if (_firstClick) {
      _firstClick = false;
      status = GameStatus.playing;
      _placeMines(row, col);
    }

    if (cell.isMine) {
      cell.state = CellState.revealed;
      status = GameStatus.lost;
      _revealAllMines();
      return true;
    }

    _floodReveal(row, col);
    _checkWin();
    return true;
  }

  void _floodReveal(int row, int col) {
    if (row < 0 || row >= difficulty.rows || col < 0 || col >= difficulty.cols) return;
    final cell = grid[row][col];
    if (cell.state != CellState.hidden || cell.isMine) return;
    cell.state = CellState.revealed;
    if (cell.adjacentMines == 0) {
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          _floodReveal(row + dr, col + dc);
        }
      }
    }
  }

  void toggleFlag(int row, int col) {
    if (status == GameStatus.won || status == GameStatus.lost) return;
    if (status == GameStatus.idle) return;
    final cell = grid[row][col];
    if (cell.state == CellState.revealed) return;
    if (cell.state == CellState.hidden) {
      if (flagsPlaced < difficulty.mines) {
        cell.state = CellState.flagged;
        flagsPlaced++;
      }
    } else {
      cell.state = CellState.hidden;
      flagsPlaced--;
    }
    _checkWin();
  }

  void _revealAllMines() {
    for (int r = 0; r < difficulty.rows; r++) {
      for (int c = 0; c < difficulty.cols; c++) {
        if (grid[r][c].isMine) grid[r][c].state = CellState.revealed;
      }
    }
  }

  void _checkWin() {
    int hidden = 0;
    for (int r = 0; r < difficulty.rows; r++) {
      for (int c = 0; c < difficulty.cols; c++) {
        final cell = grid[r][c];
        if (!cell.isMine && cell.state != CellState.revealed) hidden++;
      }
    }
    if (hidden == 0) status = GameStatus.won;
  }

  int get remainingMines => difficulty.mines - flagsPlaced;

  void reset() => _initGrid();
}
