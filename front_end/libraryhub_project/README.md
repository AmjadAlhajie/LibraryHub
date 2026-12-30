# LibraryHub Flutter Customer App

## Requirements

- Flutter SDK matching `pubspec.yaml`
- A running LibraryHub Laravel API
- Android emulator/device or supported desktop target

## Setup

```powershell
cd C:\project_for_college\front_end\libraryhub_project
flutter pub get
flutter analyze
flutter test
flutter run
```

## API base URL

API configuration is in `lib/core/network/api_constants.dart`. Update it only for the local device:

- Android emulator (Laravel running on the same computer):

  ```powershell
  flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
  ```

- Physical Android device over USB (with Laravel listening on port 8000):

  ```powershell
  adb reverse tcp:8000 tcp:8000
  flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
  ```

- Physical device over Wi-Fi: use the computer's reachable LAN address and bind Laravel to `0.0.0.0`; allow port 8000 through the computer firewall. Do not use `127.0.0.1` without USB reverse, because it points to the phone itself.

The Android debug/profile builds allow local HTTP for development. Use HTTPS for any deployed/release API. Do not place secrets in Flutter source files.

## Main features

- Splash, onboarding and authentication
- Email OTP verification
- Home, categories and API-backed books
- Search by title, author, category or book ID
- Book details and add-to-cart
- Cart, delivery location, return dates, and borrowing requests
- My Orders and Borrowing History
- Favorites and notifications
- Profile and language settings
- About Library
- Light and dark themes
- In-app notification unread badge
- Wallet balance and transaction APIs are integrated at repository/API level

Onboarding assets and navigation remain unchanged. Data comes from Laravel APIs; no hardcoded book catalogue is used.

## Assets

Assets are declared under `assets/images/`, `assets/icons/` and `assets/translations/` in `pubspec.yaml`.

- Onboarding images remain under `assets/images/onboarding_images/`; the Onboarding screen was not changed during the final audit.
- The five supplied covers are in `assets/images/books/`: `programming_dart.jpg`, `design_of_everyday_things.jpg`, `atomic_habits.jpg`, `deep_work.jpg`, and `seven_habits.jpg`.
- Home and book covers are loaded dynamically from Laravel; no extra static Home banner is required by the current design.
