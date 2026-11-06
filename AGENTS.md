# DevLife Project Rules & MCP Server Bindings

## 1. Project Overview & Architecture
- **App Name**: `devlife`
- **Path**: `e:\Dev Life`
- **Framework**: Flutter (Dart ^3.13.4)
- **Targets**: Android, iOS, Web, Windows, macOS, Linux
- **Architecture**:
  - `lib/models/`: Domain models (`User`, `Project`, `Task`, `Deployment`, `Goal`, `Note`, `ActivityLog`, `DevKit`).
  - `lib/screens/`: High-level views (`Home`, `DevHub`, `Projects`, `Tasks`, `Deployments`, `Workspace`, `GoogleLogin`).
  - `lib/services/`: Core logic (`AuthService` for Google Sign-In, `AppState` for reactive state & `SharedPreferences`).
  - `lib/widgets/`: Reusable components (`GoogleLogo`, `PriorityBadge`, `StatusBadge`, `CustomCard`, `SmoothPillBar`, `ProgressBar`).
  - `lib/theme/`: M3 theme definitions (`AppTheme`).

---

## 2. Dedicated MCP Server Bindings for DevLife

### A. Flutter UI, Custom Widgets & Themes
- **Primary Tool**: **`needmcp`**
  - Always invoke `needmcp` tools (`discover-ui`, `fetch-ui`, `design-craft`, `agents-builder`) when designing, building, or modifying any Flutter screen, custom widget, navigation bar, or theme.
  - Do NOT use web-centric UI tools (`better-design`, `magicuidesign-mcp`) for Flutter code.
- **Visual Design Specs**: **`StitchMCP`**
  - Use `apply_design_system`, `generate_screen_from_text`, and `generate_variants` for high-fidelity token and layout alignment.

### B. Dart Code Intelligence & Diagnostics
- **Primary Tool**: **`dart-mcp-server`**
  - Before concluding any code edits, run `analyze_files` to verify 0 static analysis errors or warnings.
  - When debugging crashes or runtime errors, inspect stack traces via `get_runtime_errors`.
  - Use `pub` / `pub_dev_search` for managing dependencies in `pubspec.yaml`.
  - Use `hot_reload` and `hot_restart` when testing live Flutter sessions.

### C. Authentication & Backend Data
- **Google Sign-In & Firebase**: **`firebase-mcp-server`**
  - Inspect auth records and configuration via `auth_get_users`, `firebase_get_sdk_config`.
  - Manage Firestore schemas, collection indexes, and security rules via `firestore_create_database`, `firestore_get_indexes`, and `firebase_get_security_rules`.
- **Relational Data & SQL Persistence**: **`mcp-server-neon`**
  - When relational storage or complex query analysis is required, use `run_sql`, `describe_table_schema`, and `create_branch`.

### D. Testing & Quality Assurance
- **Mobile Target (Android & Emulator)**: **`artemis`**
  - Always run `mobile_diagnose` first if device connection issues arise.
  - Execute automated UI exploration and verify gestures/flows via `mobile_run_task`.
  - Use dynamic locators first with coordinate fallbacks for maximum resilience.
- **Web Target**: **`playwright`**
  - Use for end-to-end browser testing and screenshot regression checks on Flutter Web builds.
- **Unit & Component Testing**:
  - Author tests under `test/` using `flutter_test` and validate with `dart-mcp-server`.

### E. Visualizations & Metrics
- **Data Charts**: **`visualization`**
  - Use `render_chart` to render SVG charts (ECharts v5) for task progress, burndown charts, and activity metrics.
---

## 3. Dedicated Skill Bindings for DevLife

### A. Flutter UI & Layout Skills
- **`flutter-apply-architecture-best-practices`**: Mandatory when adding screens or refactoring UI, Logic, and Data separation in `lib/`.
- **`flutter-build-responsive-layout`**: Mandatory when implementing responsive layouts across mobile, tablet, and desktop (`LayoutBuilder`, `MediaQuery`, `Expanded`).
- **`flutter-fix-layout-issues`**: Mandatory when resolving `RenderFlex overflowed`, unbounded height/width, or clipping errors.
- **`flutter-setup-declarative-routing`**: Use when modifying routes, deep links, or `go_router` configs.
- **`flutter-implement-json-serialization`**: Use when implementing `fromJson` and `toJson` for models in `lib/models/`.
- **`flutter-use-http-package`**: Use when adding REST endpoints or HTTP clients in `lib/services/`.
- **`flutter-setup-localization`**: Use when configuring `l10n.yaml` and `package:intl`.
- **`flutter-add-widget-preview`**: Use when creating component catalogs in `previews.dart`.

### B. Dart 3 Language & Modernization Skills
- **`dart-use-pattern-matching`**: Mandatory for switch expressions, record destructuring, and pattern matching.
- **`dart-use-primary-constructors`**: Use when declaring modern, concise constructors in Dart 3.
- **`dart-write-documentation`**: Enforce Effective Dart `///` doc comment standards across all public classes and methods.
- **`dart-resolve-package-conflicts`**: Use when resolving `pub get` dependency version mismatches.
- **`dart-fix-runtime-errors`**: Use when analyzing stack traces and applying hot reload verification.
- **`dart-run-static-analysis`**: Always run `dart analyze` and `dart fix --apply` before completing code changes.

### C. Testing & Verification Skills
- **`dart-add-unit-test`**: Mandatory for business logic, services, and models under `test/`.
- **`flutter-add-widget-test`**: Mandatory for UI widget interaction tests (`WidgetTester`) in `test/widgets/`.
- **`flutter-add-integration-test`**: Mandatory for end-to-end device/emulator test suites (`integration_test`).
- **`dart-generate-test-mocks`**: Use when generating mocks with `mockito` and `build_runner`.
- **`dart-collect-coverage`**: Use when generating LCOV coverage metrics.

### D. Mobile Native & Android Tooling
- **`android-cli`**: Mandatory for Android SDK, Gradle tasks, AndroidManifest.xml, and AVD environment diagnostics.
- **`agency-mobile-app-builder`**: Native mobile OS integration, platform channels, and mobile app lifecycle.

### E. Visual Design & Mobile Art Direction
- **`imagegen-frontend-mobile`**: Mandatory for generating mobile UI design references and screen flows (rendered inside a phone mockup).
- **`stitch-design-taste`**: Semantic design system enforcement (`DESIGN.md`) and calibrated Material 3 tokens.
- **`minimalist-ui`**: Clean, editorial-style layout rules for productivity interfaces.

### F. Strict Isolation & Prohibitions for DevLife
- **PROHIBITED on DevLife**: Web frontend skills (`modern-web-guidance`, `chrome-extensions`, `gsap-*`, `design-taste-frontend`, `industrial-brutalist-ui`) must NEVER be used on Flutter or Dart code.
- **Ponytail Discipline**: Write the smallest complete diff. Reuse existing models and widgets. Conclude responses with skipped items and risks.
