# 💣 Minesweeper

A modern, feature-rich Minesweeper built with Flutter. Runs on Android, iOS, and Web.

## Features

- 🎮 **Three difficulty levels** — Easy (9×9), Medium (16×16), Hard (16×30)
- 🎨 **Three themes** — Dark, Light, and Matrix
- 👆 **Reveal / Flag toggle** — Pill-shaped mode switcher for fast one-handed play; long press always performs the opposite action
- 🔍 **Zoom slider** — Resize the board to your preference without affecting UI elements
- 👆 **Swipe to change difficulty** — Swipe or tap arrows on the home screen carousel
- 🏆 **Best time tracking** — Stores your fastest time per difficulty with the date achieved
- 🗑️ **Clear records** — Wipe saved times from the home screen
- 💥 **Shake on game over** — Board shakes when you hit a mine
- 🛡️ **Safe first click** — Mines are placed after your first tap, so you never lose immediately

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0 or higher)
- Dart 3.0+
- Android Studio or VS Code with Flutter extension

### Installation
```bash
git clone https://github.com/YOUR_USERNAME/minesweeper.git
cd minesweeper
flutter pub get
flutter run
```

### Running on specific platforms
```bash
flutter run -d chrome       # Web
flutter run -d android      # Android
flutter run -d ios          # iOS
```

## Project Structure
```
lib/
├── models/
│   ├── game_model.dart       # Game logic, cell states, flood fill
│   └── theme_model.dart      # Theme definitions (Dark, Light, Matrix)
├── db/
│   └── scores_db.dart        # Best time persistence via shared_preferences
├── screens/
│   ├── difficulty_screen.dart # Home screen with carousel + leaderboard
│   └── game_screen.dart       # Main game screen
├── widgets/
│   └── cell_widget.dart       # Individual cell rendering + tap animation
└── main.dart                  # App entry point + theme state
```

## Dependencies
```yaml
shared_preferences: ^2.3.0   # Cross-platform local storage for best times
```

## How to Play

1. Select a difficulty on the home screen
2. Tap any cell to reveal it — the first click is always safe
3. Numbers show how many mines are in the 8 surrounding cells
4. Use the **Flag** mode (or long press) to mark suspected mines
5. Reveal all non-mine cells to win

## License

MIT License — feel free to use, modify, and distribute.