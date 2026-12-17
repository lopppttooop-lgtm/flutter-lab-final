# Lab Final — PC Build Tracker (Flutter)

- **Student Name:** Saeed abdullh Al-Sleam
- **University ID:** 445100116

## App Description
**PC Build Tracker** is a Material 3 Flutter application for managing a custom desktop PC hardware list (`CPU`, `GPU`, `RAM`, `Motherboard`, and `Storage`). It separates networking into a dedicated repository layer, synchronizes all screens in real time using `ChangeNotifier` + `ListenableBuilder`, and persists user preferences locally across app restarts with `shared_preferences`.

## Data Layer Option Chosen
- **Option A: REST API** using the `http` package and `Uri.parse(...)` against `https://jsonplaceholder.typicode.com/posts`.
- **Implemented CRUD Operations (in `lib/services/component_repository.dart`):**
  - **Read (GET list):** `GET /posts?_limit=15`
  - **Read (GET one):** `GET /posts/{id}`
  - **Create (POST):** `POST /posts`
  - **Update (PUT):** `PUT /posts/{id}`
  - **Delete (DELETE):** `DELETE /posts/{id}`
- **Model Layer (`lib/models/pc_component.dart`):** Uses `PcComponent.fromJson(...)` and `toJson()` so no raw `Map<String, dynamic>` is ever passed through UI widgets.

## How to Run the App
```bash
flutter pub get
flutter run -d chrome
```
*(You can also run on any connected Android/iOS emulator with `flutter run`.)*

## How to Run Tests & Static Analysis
```bash
flutter analyze
flutter test
```
The test suite uses `http/testing.dart` (`MockClient`) and `SharedPreferences.setMockInitialValues(...)` to verify JSON serialization, local persistence, all REST API CRUD calls, form validation, error/retry recovery, delete confirmation, and empty states without needing live network access.

## Screenshots

| List Screen | Create / Edit Form | Detail Screen |
| :---: | :---: | :---: |
| ![List Screen](screenshots/list_screen.png) | ![Form Screen](screenshots/form_screen.png) | ![Detail Screen](screenshots/detail_screen.png) |

| Error State (with Retry) | Empty State |
| :---: | :---: |
| ![Error State](screenshots/error_state.png) | ![Empty State](screenshots/empty_state.png) |

## Short Reflection
- **What was hardest:** Coordinating `FutureBuilder` for initial asynchronous loading with `ChangeNotifier` (`ListenableBuilder`) for instant CRUD updates across screens, while handling the quirks of a stateless test API (such as JSONPlaceholder returning HTTP 500 when updating newly created IDs above 100 and returning the same ID `101` for repeated POST requests).
- **What I would improve:** Connect the repository to a persistent backend (or local SQLite/Drift cache) to store real component prices, compatibility checks (CPU socket / DDR5 RAM timings), and total build wattage and budget calculations.