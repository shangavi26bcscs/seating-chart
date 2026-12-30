# ClassSeat — Development Plan

## 1. Overview
**ClassSeat** is a clean, offline-first **Classroom Seating Chart** Flutter application with **exactly four pages**, minimal external dependencies, and Android APK release readiness.

## 2. Requirements Coverage Matrix

| # | Requirement | Implementation |
|---|-------------|----------------|
| 1 | Development plan (4 pages) | This document |
| 2 | Project named `ClassSeat` with clean structure | `ClassSeat/` (`models`, `services`, `theme`, `utils`, `widgets`, `pages`) |
| 3 | Minimal external dependencies | `flutter` SDK + `shared_preferences` (only added runtime dependency) |
| 4 | Simple & attractive Home page | `HomePage` with branding, live summary stats, navigation options |
| 5 | Classroom creation page (enter name) | `CreateClassroomPage` with validated classroom name field |
| 6 | Options for rows & columns | Stepper controls + sliders (1–12 rows, 1–12 columns) |
| 7 | Auto-generate seats | `Classroom.generate()` automatically creates `rows × columns` numbered seats |
| 8 | Seating chart page with clear grid | `SeatingChartPage` with teacher desk header and scrollable 2D seat grid |
| 9 | Display seat numbers | Each seat shows its sequential seat number (`1..N`) and row/column code (`R1C1`) |
| 10 | Enter student names | Tap any empty seat to open in-page modal editor and save name |
| 11 | Edit existing student names | Tap any occupied seat to edit and update the student name |
| 12 | Clear student names from selected seats | Clear inside editor sheet + multi-select mode with bulk "Clear Selected" action |
| 13 | Distinct occupied vs empty styles | Occupied seats: teal-tinted card, solid border, icon & bold name. Empty seats: crisp white surface, muted border & add icon |
| 14 | Save arrangement option | AppBar Save/Update button + bottom save bar with unsaved-changes guard |
| 15 | Offline local storage | `StorageService` persisting JSON via `shared_preferences` |
| 16 | Saved charts page | `SavedChartsPage` listing saved classrooms with occupancy metrics |
| 17 | Open previously saved arrangements | Tap any saved classroom card or "Open" button |
| 18 | Update existing arrangements | Save action overwrites existing record by ID and refreshes `updatedAt` |
| 19 | Delete with confirmation | Delete icon button triggers confirmation `AlertDialog` |
| 20 | Proper navigation & back buttons | Named/typed routes across all 4 pages with explicit AppBar back buttons |
| 21 | Consistent colors, buttons & typography | Material 3 theme (`AppTheme`) with Slate/Indigo/Teal palette |
| 22 | Test features & fix errors | `flutter analyze` + unit & widget tests in `test/` |
| 23 | Prepare Android release & verify APK | Configure app label/permissions + `flutter build apk --release` |
| 24 | Professional GitHub README | `ClassSeat/README.md` |
| 25 | Ready for GitHub & APK generation | Clean `.gitignore`, source code, verified release APK |

## 3. Exactly Four Pages Architecture

```mermaid
flowchart LR
    Home["1. HomePage"] --> Create["2. CreateClassroomPage"]
    Home --> Saved["4. SavedChartsPage"]
    Create -->|"Generate Grid"| Chart["3. SeatingChartPage"]
    Saved -->|"Open / Edit"| Chart
    Chart -->|"Back"| Home
    Chart -->|"Back"| Saved
```

1. **HomePage** (`lib/pages/home_page.dart`) — App title, branding, offline summary stats (saved classrooms, occupied/total seats), quick access to the most recent chart, and primary buttons to create a classroom or view saved charts.
2. **CreateClassroomPage** (`lib/pages/create_classroom_page.dart`) — Classroom name input, row & column selectors (1–12), live seat grid preview with total count, and "Generate Seating Chart" button.
3. **SeatingChartPage** (`lib/pages/seating_chart_page.dart`) — Teacher's desk banner, occupancy chips, legend, clear 2D scrollable seat grid with individual seat numbers, tap-to-assign/edit/clear modal sheet, multi-select bulk clear mode, and Save/Update offline storage with unsaved-changes confirmation.
4. **SavedChartsPage** (`lib/pages/saved_charts_page.dart`) — Searchable list of locally saved classrooms showing name, dimensions, occupancy progress bar, last updated timestamp, Open action, and Delete action with confirmation dialog.

> Note: Student name entry, edit, and delete confirmations use in-page dialogs/bottom sheets so the application strictly contains **exactly four pages**.

## 4. Folder Structure

```text
ClassSeat/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/
│   │   ├── seat.dart
│   │   └── classroom.dart
│   ├── services/
│   │   └── storage_service.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── utils/
│   │   └── date_formatter.dart
│   ├── widgets/
│   │   ├── classroom_card.dart
│   │   ├── seat_editor_dialog.dart
│   │   └── seat_tile.dart
│   └── pages/
│       ├── home_page.dart
│       ├── create_classroom_page.dart
│       ├── seating_chart_page.dart
│       └── saved_charts_page.dart
├── test/
│   ├── classroom_model_test.dart
│   └── widget_test.dart
├── pubspec.yaml
└── README.md
```

## 5. Offline Data Model (JSON via `shared_preferences`)

```json
{
  "id": "1735536987123456-1",
  "name": "Room 101 - Science",
  "rows": 4,
  "columns": 5,
  "createdAt": "2026-12-30T11:10:00.000",
  "updatedAt": "2026-12-30T11:15:00.000",
  "seats": [
    { "seatNumber": 1, "row": 0, "column": 0, "studentName": "Aarav Patel" },
    { "seatNumber": 2, "row": 0, "column": 1, "studentName": null }
  ]
}
```
