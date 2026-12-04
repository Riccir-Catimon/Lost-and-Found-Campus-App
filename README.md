# Campus Lost & Found

A Flutter mobile application for reporting, browsing, and claiming items lost and found on campus. Built with Material 3 and offline-first local persistence using Hive.

## Features

- **Browse & Search Found Items** — Filter items in real time by keyword, category, campus location, and date range.
- **Log Found Items** — Report found items with validation for item name, category, location, date, description, and optional photo attachment (via `file_picker`).
- **Claim & Verification Workflow** — Students can view item details and submit a claim with their student ID and supporting proof; claimed items transition to `Pending Claim`.
- **Staff Review Portal** — Staff login (`staff@campus.edu` / PIN `campus2024` for demo use) to approve or reject pending claims, delete mistaken entries, and reset demo data.
- **Offline Persistence** — All items and claims are stored locally on-device with Hive (`hive` / `hive_flutter`), seeded with sample campus items on first launch.

## Screenshots

| Home | Browse Found Items | Log Item |
| :---: | :---: | :---: |
| ![Home](docs/screenshots/02_home.png) | ![Browse Found Items](docs/screenshots/01_browse_found_items.png) | ![Log Item Form](docs/screenshots/03_log_item_form.png) |

| Item Details | Staff Portal |
| :---: | :---: |
| ![Item Details](docs/screenshots/05_item_details.png) | ![Staff Login](docs/screenshots/06_staff_login.png) |

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.14.0`)
- **UI:** Material 3 (`material_ui`)
- **Local Storage:** `hive`, `hive_flutter`
- **File / Photo Picker:** `file_picker`
- **Testing:** `flutter_test` (unit & widget tests)

## Project Structure

- `lib/` — Application source (`main.dart`, `home_screen.dart`, `browse_screen.dart`, `report_screen.dart`, `detail_screen.dart`, `staff_screen.dart`, `item_card.dart`, `models.dart`, `store.dart`)
- `test/` — Automated unit and widget tests (`widget_test.dart`)
- `docs/` — [User Manual](docs/USER_MANUAL.md), PDF manual, and app screenshots
- `release/` — Prebuilt installable Android APK (`campus_lost_and_found.apk`)

## Getting Started

```bash
flutter pub get
flutter run                   # run on a connected device or emulator
flutter test                  # run automated unit & widget tests
flutter build apk --release   # build a release Android APK
```

For end-user instructions, see the [User Manual](docs/USER_MANUAL.md). To try the app immediately on Android, install `release/campus_lost_and_found.apk` directly on a device.
