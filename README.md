# FinPulse - Personal Finance Tracker

A production-grade Flutter iOS personal finance tracker app with beautiful UI, smooth animations, and persistent local storage.

## Features

- **Dashboard**: Total balance with animated counters, income/expense summary, spending charts, recent transactions
- **Add Transaction**: Beautiful bottom sheet with amount input, category selection, date picker
- **Transactions List**: Full transaction history with swipe-to-delete functionality
- **Analytics**: Income vs expenses comparison, category breakdown with progress bars
- **Persistent Storage**: All data saved locally using Hive and persists after app restart
- **Smooth Animations**: Animated counters, button presses, list transitions, bottom sheets
- **Premium UI**: Custom color scheme, card-based layout, proper spacing and typography

## Tech Stack

- Flutter (stable)
- Provider (state management)
- Hive (local database)
- go_router (navigation)
- fl_chart (charts)

## Setup Instructions

1. **Install Flutter** (if not already installed):
   ```bash
   # Visit https://flutter.dev/docs/get-started/install
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run on iOS Simulator**:
   ```bash
   # Open iOS Simulator
   open -a Simulator
   
   # Run the app
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp configuration
├── core/
│   ├── constants/           # App constants and categories
│   ├── router/              # go_router configuration
│   ├── theme/               # App theme and colors
│   └── utils/               # Utility functions
├── data/
│   ├── models/              # Transaction model with Hive
│   ├── repositories/        # Data repositories
│   └── local/               # Hive service
├── providers/               # Provider state management
└── presentation/
    ├── screens/             # All app screens
    └── widgets/             # Reusable widgets
```

## Key Features Implementation

### Animated Counter
Numbers animate smoothly when values change using custom `AnimatedCounter` widget.

### Swipe to Delete
Transactions can be swiped left to delete with confirmation dialog.

### Bottom Sheet
Add transaction sheet slides up smoothly with drag handle and keyboard-aware scrolling.

### Category Selection
Visual category chips with icons and colors for easy selection.

### Charts
Interactive pie chart for spending breakdown and bar chart for income vs expenses.

### Data Persistence
All transactions saved to Hive database and restored on app restart.

## Customization

- **Colors**: Edit `lib/core/theme/app_theme.dart`
- **Categories**: Edit `lib/core/constants/app_constants.dart`
- **Add Features**: Follow existing patterns in `providers/` and `presentation/screens/`

## License

MIT License - feel free to use this project for learning or commercial purposes.