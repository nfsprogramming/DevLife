# DevLife

DevLife is a cross-platform developer workspace and personal productivity dashboard built with Flutter. It consolidates daily tasks, active coding projects, multi-cloud deployment statuses, dev notes, goals, and starter toolkits into a single unified dashboard.

Designed with an editorial-inspired aesthetic featuring a signature Lime-and-Ink color palette, DevLife runs smoothly across mobile (Android, iOS), desktop (Windows, macOS, Linux), and web.

---

## Screenshots

| Overview | Deployments Hub | Active Filter |
| :---: | :---: | :---: |
| ![DevLife Overview](screenshots/screenshot.jpg) | ![Deployments Hub](screenshots/screenshot_deployments.jpg) | ![Deployments List](screenshots/screenshot_deployments_list.jpg) |

| Live Deployments | GitHub Filter | Supabase Deployments |
| :---: | :---: | :---: |
| ![Deployments Live](screenshots/screenshot_deployments_live.jpg) | ![GitHub Filter](screenshots/screenshot_github_active.jpg) | ![Supabase Filter](screenshots/screenshot_supabase_active.jpg) |

---

## Features

### 1. Developer Dashboard (Home)
- **Daily Focus Spotlight**: Highlights the top-priority task for immediate action.
- **Project Progress Tracker**: Shows active project status and quick progress adjustment via an interactive slider.
- **Productivity Metrics**: Real-time counter of completed tasks, active builds, and ongoing projects.

### 2. Project Management
- **Project Catalog**: Track projects across different stacks (Mobile, Web, Backend, AI).
- **Status & Progress Tracking**: Update status from *Planned* to *In Progress* or *Completed* with instant visual feedback.
- **Tech Stack Badges**: Categorized metadata and repository links for each project.
- **Detail Modal**: Interactive bottom sheet for modifying progress, description, and status.

### 3. Task Management
- **Prioritized Tasks**: High, Medium, and Low priority task indicators with custom badges.
- **Category Filtering**: Filter tasks by domain (Frontend, Backend, Database, Cloud) using a liquid animated pill bar.
- **Completion & State Persistence**: Toggle tasks with instant checkbox feedback; automatically saved to local storage.

### 4. Deployments Tracker
- **Multi-Cloud Monitoring**: Track deployment health across Vercel, Render, Supabase, and GitHub Pages.
- **Status Indicators**: Real-time visual badges for *Live*, *Building*, *Queued*, and *Failed* states.
- **Direct Service Launch**: Open external deployment URLs directly in the default browser.
- **Platform Filter**: Switch between platforms with smooth liquid tab transitions.

### 5. Developer Workspace
- **Quick Notes**: Capture technical snippets, architectural ideas, and daily scratchpad notes.
- **Milestones & Goals**: Set sprint targets with target completion dates.
- **Activity Log**: Chronological audit trail of task completions, project updates, and commits.
- **Dev Kit Starters**: Preconfigured CLI commands and boilerplate templates (Flutter, React+Vite, Node APIs) with one-tap copy/launch.

### 6. Authentication & Sync
- **Google Sign-In**: Native Google OAuth authentication via `google_sign_in`.
- **Sandbox Dev Mode**: One-tap simulated sign-in for offline development and testing without requiring cloud credentials.
- **State Persistence**: Automatic persistence of user settings, themes, and data via `SharedPreferences`.

### 7. Custom Design System & Theming
- **Dual Themes**: Complete light and dark themes with high-contrast Material 3 semantics.
- **Liquid Pill Bar**: Fluid custom animation for segment selection.
- **Edge-to-Edge System Bars**: Transparent system UI integration on mobile devices.

---

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev) (Dart SDK `^3.13.4`)
- **State Management**: `ChangeNotifier` / `ListenableBuilder` reactive pattern
- **Local Persistence**: [`shared_preferences`](https://pub.dev/packages/shared_preferences)
- **Authentication**: [`google_sign_in`](https://pub.dev/packages/google_sign_in)
- **External Links**: [`url_launcher`](https://pub.dev/packages/url_launcher)
- **Formatting**: [`intl`](https://pub.dev/packages/intl)
- **Icons**: Material Icons & Cupertino Icons
- **Target Platforms**: Android, iOS, Web, Windows, macOS, Linux

---

## Project Structure

```text
lib/
├── main.dart                  # Application entry point & theme initialization
├── models/                    # Data models with JSON serialization
│   ├── activity_log_model.dart
│   ├── deployment_model.dart
│   ├── dev_kit_model.dart
│   ├── goal_model.dart
│   ├── note_model.dart
│   ├── project_model.dart
│   ├── task_model.dart
│   └── user_model.dart
├── screens/                   # Top-level screen views
│   ├── deployments_screen.dart
│   ├── dev_hub_screen.dart
│   ├── google_login_screen.dart
│   ├── home_screen.dart
│   ├── main_screen.dart
│   ├── projects_screen.dart
│   ├── tasks_screen.dart
│   └── workspace_screen.dart
├── services/                  # Core state and authentication logic
│   ├── app_state.dart         # Global reactive state & persistent storage
│   └── auth_service.dart      # Google OAuth & session management
├── theme/
│   └── app_theme.dart         # Material 3 light/dark color schemes & typography
└── widgets/                   # Reusable components
    ├── app_bottom_nav_bar.dart
    ├── bottom_sheet_modal.dart
    ├── custom_card.dart
    ├── custom_chip.dart
    ├── google_logo.dart
    ├── priority_badge.dart
    ├── progress_bar.dart
    ├── smooth_pill_bar.dart
    └── status_badge.dart
```

---

## Prerequisites

- **Flutter SDK**: `>= 3.24.0`
- **Dart SDK**: `>= 3.13.4`
- For Android builds: Android Studio with Android SDK (API 34+) and Java 17+
- For Desktop builds: Platform-specific C++ build tools (Visual Studio 2022 on Windows, Xcode on macOS)

---

## Getting Started

### 1. Clone the Repository
```bash
git clone https://github.com/nfsprogramming/DevLife.git
cd DevLife
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```

### 4. Run Locally
```bash
# Launch on connected mobile device, emulator, or desktop
flutter run

# Launch on Chrome (Web)
flutter run -d chrome
```

---

## Build & Release

### Android APK
```bash
flutter build apk --release
```
The output APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

### Web Build
```bash
flutter build web --release
```
The compiled web assets will be located in `build/web/`.

### Windows Desktop
```bash
flutter build windows --release
```
The output binary will be generated under `build/windows/x64/runner/Release/`.

---

## Known Limitations

- **Google OAuth Production Keys**: Running production Google Sign-In on Android requires generating a keystore SHA-1 fingerprint and registering it in the Google Cloud Console. For local development and evaluation, use the built-in **Sandbox Dev Account** one-tap sign-in.
- **Multi-device Cloud Sync**: Current data persistence uses local device storage via `SharedPreferences`. Direct cloud backend synchronization requires configuring a Firebase or PostgreSQL backend.

---

## Contributing

Contributions are welcome. Please open an issue or submit a pull request:
1. Fork the repository.
2. Create your feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m 'Add amazing feature'`).
4. Push to the branch (`git push origin feature/amazing-feature`).
5. Open a Pull Request.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
