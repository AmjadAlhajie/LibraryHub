
📚 LibraryHub – Flutter Customer Application

-- Onboarding Screen

<img width="1080" height="2340" alt="onboarding" src="https://github.com/user-attachments/assets/8ed4712f-5b35-4b4f-9537-1d999f9c05a6" />


-- Sign in Screen 

<img width="1080" height="2340" alt="sign_in" src="https://github.com/user-attachments/assets/b4155980-a209-42b1-862b-4c63c7a080c4" />



-- sign Up Screen

<img width="1080" height="2340" alt="sign_up" src="https://github.com/user-attachments/assets/55a41290-2ba7-4ad4-9e7d-9912a48600f5" />


-- Home Page Screen

<img width="1080" height="2340" alt="home_page" src="https://github.com/user-attachments/assets/f64dcd26-2e1d-457e-b7ae-8031900a6bd0" />


-- Book Details Screen

<img width="1080" height="2340" alt="book_details" src="https://github.com/user-attachments/assets/eb179140-0b27-4156-9d1b-a1e421296d65" />


-- About LibraryHub Screen

<img width="1080" height="2340" alt="about_library" src="https://github.com/user-attachments/assets/0fa148c8-32d7-4388-ad8e-b8e9f9d93880" />


-- Favorit Books Screen


<img width="1080" height="2340" alt="Favorits_book" src="https://github.com/user-attachments/assets/91163077-a12b-4d80-aca3-d460e55a5024" />





<p align="center">
  <strong>A Modern Digital Library & Book Borrowing Platform</strong>
</p><p align="center">
  A Flutter-based mobile application that allows users to explore books, manage their favorites, submit borrowing requests, track orders, and receive in-app notifications through a Laravel REST API backend.
</p>---

📖 About The Project

LibraryHub is a digital library management platform developed as a university project.

The platform provides customers with a convenient mobile experience for discovering books, managing borrowing requests, tracking their borrowing history, and interacting with library services.

The system follows a client-server architecture, where the Flutter mobile application communicates with a Laravel backend through RESTful APIs.

The project is organized into two independent components:

1. Flutter Frontend: Customer mobile application.
2. Laravel Backend: REST API, database management, and Admin Dashboard.

---

🎯 Project Objectives

- Provide a modern and user-friendly digital library experience.
- Allow users to browse and search for available books.
- Simplify the book borrowing process.
- Manage customer accounts and authentication.
- Track borrowing requests and order statuses.
- Provide personalized favorites and notifications.
- Support Arabic and English languages.
- Maintain a clear separation between frontend and backend.

---

✨ Main Features

1. Authentication & Account Management

- Splash Screen.
- Onboarding Screens.
- User Registration.
- Login using phone number.
- Email OTP verification.
- User profile management.
- Logout functionality.

2. Book Discovery & Browsing

- Home Screen.
- Dynamic book catalogue loaded from Laravel APIs.
- Book categories.
- Book details.
- Search by:
  - Book title.
  - Author.
  - Category.
  - Book ID.
- Add books to cart.

3. Borrowing & Orders Management

- Shopping cart management.
- Delivery location selection.
- Return date selection.
- Submit borrowing requests.
- My Orders.
- Borrowing History.
- Track borrowing and order statuses.

4. Favorites & Notifications

- Add and remove favorite books.
- View favorite books.
- In-App Notifications.
- Unread notification badge.
- Notification data integrated with the backend.

5. User Profile & Settings

- User profile.
- Language settings.
- Arabic and English localization.
- RTL and LTR layout support.
- Light and Dark themes.
- About Library screen.

6. Wallet Integration

- Wallet balance API integration.
- Wallet transaction API integration.

Note: Wallet functionality is integrated at the API/repository level. This does not imply that a payment gateway or a dedicated payment screen is implemented.

---

🛠️ Technologies & Tools

Technology| Purpose
Flutter| Cross-platform mobile development
Dart| Application programming language
Laravel| Backend REST API
PHP| Backend programming language
RESTful APIs| Frontend-backend communication
Dio| HTTP networking and API requests
State Management| Application state handling
SQL Database| Persistent application data
Git & GitHub| Version control and source code management
Android SDK| Android application development
ADB| Android device debugging and connectivity

Additional packages and implementation details can be found in "pubspec.yaml" and the application's source code.

---

🏗️ Application Architecture

LibraryHub uses a separated frontend/backend architecture.

                 LibraryHub Platform
                         |
             -------------------------
             |                       |
       Flutter Frontend         Laravel Backend
             |                       |
       Presentation Layer      API Controllers
             |                       |
       State Management        Business Logic
             |                       |
       Repositories            Models & Services
             |                       |
       API / Dio Client        Database
             |                       |
             -------- REST API -------

Flutter Frontend

Amjad, [12/29/2026 11:40 PM]
The Flutter application is responsible for:

- Rendering the user interface.
- Managing application states.
- Validating user input.
- Sending HTTP requests.
- Processing API responses.
- Displaying application data.
- Handling navigation and localization.

Laravel Backend

The Laravel backend is responsible for:

- Managing application data.
- Processing API requests.
- User authentication and authorization.
- Book management.
- Borrowing and order operations.
- Favorites management.
- Notifications.
- Admin operations.
- Database interactions.

---

🔌 API Integration

The Flutter application communicates with the Laravel backend using RESTful APIs.

API Configuration

The API configuration is located at:

lib/core/network/api_constants.dart

The API base URL can be configured at runtime using:

--dart-define=API_BASE_URL=YOUR_API_URL

This allows the API address to change between development environments without hardcoding machine-specific addresses.

Supported Development Environments

1. Android Emulator

When Laravel is running on the development computer:

flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api

2. Physical Android Device – USB

First, enable USB debugging and connect the device.

Run:

adb reverse tcp:8000 tcp:8000

Then:

flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api

3. Physical Android Device – Wi-Fi

Use the computer's reachable local network IP address:

flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:8000/api

Laravel must listen on the network interface:

php artisan serve --host=0.0.0.0 --port=8000

The computer firewall must allow the required connection.

Important: The exact URL format must match the configuration in "api_constants.dart" and the Dio client. Avoid duplicating "/api" if the networking layer already appends it.

API Communication

The application uses API integration for:

- Authentication.
- User profile.
- Books and categories.
- Search.
- Favorites.
- Cart and borrowing.
- Orders and borrowing history.
- Notifications.
- Wallet information and transactions.

The application retrieves its book catalogue dynamically from the backend rather than relying on a hardcoded book catalogue.

---

📂 Project Structure

Main Flutter project structure:

libraryhub_project/
│
├── android/
│
├── assets/
│ ├── images/
│ │ ├── onboarding_images/
│ │ └── books/
│ │
│ ├── icons/
│ └── translations/
│
├── lib/
│ ├── core/
│ │ └── network/
│ │ └── api_constants.dart
│ │
│ ├── features/
│ │
│ ├── main.dart
│ │
│ └── ...
│
├── test/
│
├── pubspec.yaml
├── pubspec.lock
└── README.md

The structure above highlights the main project locations. Refer to the actual source tree for the complete implementation.

---

🖼️ Assets

The application assets are declared in "pubspec.yaml".

Onboarding Images

Located in:

assets/images/onboarding_images/

The existing onboarding images and navigation remain unchanged.

Book Covers

Located in:

assets/images/books/

Available supplied covers:

- "programming_dart.jpg"
- "design_of_everyday_things.jpg"
- "atomic_habits.jpg"
- "deep_work.jpg"
- "seven_habits.jpg"

Home screen book covers and book information are loaded dynamically from Laravel.

---

⚙️ Requirements

Before running the project, make sure the following tools are installed:

- Flutter SDK compatible with the project's "pubspec.yaml".
- Dart SDK included with Flutter.
- Android Studio or Android SDK.
- VS Code (recommended).
- Git.
- A running LibraryHub Laravel backend.
- Android emulator or physical Android device.

---

🚀 Installation & Setup

1. Clone the Repository

git clone YOUR_GITHUB_REPOSITORY_URL

2. Navigate to the Project

cd libraryhub_project

3. Install Dependencies

flutter pub get

4. Run Static Analysis

flutter analyze

5. Run Tests

flutter test

6. Run the Application

flutter run

Make sure the Laravel API is running and the API base URL is correctly configured before testing backend-dependent functionality.

---

🧪 Testing & Quality Assurance

Amjad, [12/29/2026 11:40 PM]
The project has undergone Flutter static analysis and automated testing.

Check| Result
Flutter Analyze| Passed
Flutter Tests| 19 tests passed
In-App Notifications| Covered by automated tests
Android APK Build| Successfully built
Android Installation| Successfully installed
Physical Device Execution| Successfully launched

These results represent the recorded development verification status. They do not imply that every possible end-to-end scenario has been tested.

Run Tests Locally

flutter analyze
flutter test

---

📱 Platform Information

The application has been tested on:

- Device: Samsung Galaxy A15
- Operating System: Android 14
- Development Environment: Windows
- Backend Development Port: 8000

Android Debug and Profile configurations support local HTTP development. Production deployments should use HTTPS.

---

🔐 Security Considerations

- Do not commit ".env" files or backend credentials.
- Do not expose API secrets in Flutter source code.
- Use HTTPS for deployed environments.
- Keep authentication tokens protected.
- Configure backend environment variables separately for each deployment.
- Avoid committing database credentials or private configuration files.

---

👨‍💻 Development Notes

- The Flutter application and Laravel backend are separate projects.
- Frontend/backend communication is performed through REST APIs.
- Book catalogue information is retrieved dynamically from the backend.
- Arabic and English language support is available.
- RTL and LTR layout directions are supported.
- Firebase Cloud Messaging (FCM) and the Payment Screen are not part of the current application implementation.
- Wallet balance and transaction APIs remain integrated at the repository/API level.
- Existing onboarding assets and navigation have been preserved.

---

🔮 Future Improvements

Potential improvements for future development include:

- Enhanced book recommendation functionality.
- Advanced search and filtering.
- Expanded notification management.
- Improved user profile customization.
- Additional analytics for library administration.
- Production deployment and API security enhancements.

---

🎓 Project Information

Project Name: LibraryHub

Project Type: University Project

Frontend: Flutter & Dart

Backend: Laravel & PHP

Architecture: Client-Server Architecture using RESTful APIs

Database: SQL-based relational database

Repository: Flutter Customer Application

---

<p align="center">
  <strong>LibraryHub – Making Digital Library Services More Accessible.</strong>
</p>
<img width="1080" height="2340" alt="onboarding" src="https://github.com/user-attachments/assets/2932ab8c-4e68-4002-954f-08c8e54b46d9" />
<img width="1080" height="2340" alt="onboarding" src="https://github.com/user-attachments/assets/d58963a0-7cdb-4e09-8880-770dd5f3ee46" />
