# ClassSeat — Classroom Seating Chart Manager

**ClassSeat** is a clean, offline-first **Flutter** application designed for teachers and educators to create, organize, edit, and save classroom seating charts effortlessly on Android devices — with **zero third-party runtime dependencies** and **exactly four focused pages**.

---

## Screenshot

![ClassSeat Home Page](docs/classseat_emulator_home.png)

## Additional Docs

- [PROMPTS.md](PROMPTS.md) — Full list of requirements and prompts used to build this app
- [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md) — Architecture, requirements coverage matrix, and data model
- [docs/classseat_preview.html](docs/classseat_preview.html) — Standalone interactive 4-page preview

---

## Features

- **Exactly Four Clear Pages**
  1. **Home Page** — ClassSeat branding, offline storage status badge, live summary stats (saved charts, occupied seats, total seats), quick access to the most recently updated classroom, and navigation buttons.
  2. **Create Classroom Page** — Enter a classroom name (validated), select **Rows (1–12)** and **Columns (1–12)** with steppers and sliders, preview the live numbered grid, and generate the full seating chart automatically.
  3. **Seating Chart Page** — Organized, scrollable 2D seat grid with a Teacher's Desk header, individual seat numbers (`1..N`) and row/column codes (`R1C1`), distinct visual styles for **Occupied** (teal) and **Empty** (white/slate) seats, tap-to-assign/edit/clear modal dialog, multi-select mode to clear multiple seats at once, and **Save / Update** offline with unsaved-changes confirmation.
  4. **Saved Charts Page** — Searchable list of locally saved classrooms displaying dimensions, occupancy progress bar, last-updated timestamp, **Open & Edit** option, and **Delete** with a confirmation dialog.
- **100% Offline Local Storage** — Arrangements are saved atomically as JSON in the app's private Android storage (`filesDir/classseat_charts.json`) via a lightweight native `MethodChannel`, requiring no internet connection and no extra storage permissions.
- **Consistent Material 3 Design** — Clean Academic Indigo, Classroom Teal, and Cool Slate color palette with readable typography, clear buttons, and smooth navigation with back buttons across all pages.
- **Minimal External Dependencies** — Uses only the Flutter SDK (`flutter` + `material_ui`) and default project lints/icons.

---

## Technologies Used

- **Flutter** (`3.50.x` stable)
- **Dart** (`3.14.x`)
- **Material 3** (`package:material_ui/material_ui.dart`)
- **Kotlin / Android MethodChannel** (for zero-dependency atomic local JSON storage)
- **Flutter Test** (unit and widget tests)

---

## Project Structure

```text
ClassSeat/
├── android/
│   └── app/src/main/kotlin/com/classseat/class_seat/
│       └── MainActivity.kt         # Native offline JSON storage channel
├── lib/
│   ├── main.dart                   # Application entry point
│   ├── app.dart                    # Root MaterialApp & theme configuration
│   ├── models/
│   │   ├── seat.dart               # Seat data model & JSON serialization
│   │   └── classroom.dart          # Classroom model & auto-generation logic
│   ├── services/
│   │   └── storage_service.dart    # Offline CRUD storage service
│   ├── theme/
│   │   └── app_theme.dart          # Material 3 colors & component styles
│   ├── utils/
│   │   └── date_formatter.dart     # Lightweight timestamp formatter
│   ├── widgets/
│   │   ├── seat_tile.dart          # Occupied / empty / selected seat card
│   │   ├── seat_editor_dialog.dart # Assign, edit, or clear student dialog
│   │   └── classroom_card.dart     # Saved chart list card
│   └── pages/
│       ├── home_page.dart          # Page 1: Home
│       ├── create_classroom_page.dart # Page 2: Create Classroom
│       ├── seating_chart_page.dart # Page 3: Seating Chart Grid
│       └── saved_charts_page.dart  # Page 4: Saved Charts
├── test/
│   ├── classroom_model_test.dart   # Unit tests for models & storage
│   └── widget_test.dart            # End-to-end 4-page widget flow test
├── pubspec.yaml
└── README.md
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`3.50+` recommended)
- Android Studio / Android SDK (for running on Android or building an APK)
- Java JDK 17+ (bundled with Android Studio)

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/shangavi26bcscs/seating-chart.git
cd seating-chart

# 2. Fetch dependencies
flutter pub get

# 3. Run static analysis
flutter analyze

# 4. Run unit and widget tests
flutter test

# 5. Run on a connected Android device or emulator
flutter run
```

### Build Android Release APK

```bash
flutter build apk --release
```

The generated APK will be located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Offline Storage Details

ClassSeat stores all saved classroom arrangements locally using `MethodChannel('com.classseat/storage')`:

- **Android location:** `<app-private-filesDir>/classseat_charts.json`
- **Safe writes:** Writes to a temporary file first and renames into place to avoid corrupted files.
- **No permissions required:** Uses app-private internal storage only.
- **Desktop/Test fallback:** Uses the system temp directory if the native channel is unavailable, and supports dependency injection for unit/widget testing.

---

## License

This project is open source and ready for educational or personal use. You may add your preferred license file (e.g., MIT) before publishing.
