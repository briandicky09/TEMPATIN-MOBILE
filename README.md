<div align="center">
  <img src="assets/images/logo.png" alt="TEMPATIN Mobile Logo" width="190" />
  <h1>TEMPATIN Mobile</h1>
  <p><strong>Dual-Mode Cross-Platform Flutter App for Boarding House Booking &amp; Property Management</strong></p>
  <p>
    <a href="#project-overview">Overview</a> ·
    <a href="#features">Features</a> ·
    <a href="#tech-stack">Tech Stack</a> ·
    <a href="#installation">Installation</a> ·
    <a href="#environment-configuration">Environment</a> ·
    <a href="#testing">Testing</a>
  </p>
</div>

---

## Project Overview

**TEMPATIN Mobile** is a cross-platform mobile application (**Android & iOS**) built with **Flutter** and **Riverpod** that operates in **Dual-Mode**:
1. **Offline-First Demo Mode (Default):** Runs locally without an external server using persistent SQLite (`sqflite`), `OfflineDemoInterceptor` for `/api/v1/*` endpoints, bundled property photos (`assets/images/kos/`), offline PDF invoice & contract generation (`pdf`), and a built-in Mode Switcher / Demo Data Reset under Settings.
2. **Connected Live API Mode:** Connects directly to the **TEMPATIN Laravel 12 + Sanctum REST API (`/api/v1`)** with Midtrans Snap WebView checkout and interactive OpenStreetMap views (`--dart-define=OFFLINE_DEMO=false` or via the in-app mode toggle).

---

## Features

- **Discovery & Property Detail:** Keyword search, city filter, property type (*Putra / Putri / Campur / Eksklusif*), price range, facilities, sorting, full-screen gallery, OpenStreetMap + Nominatim/Google Maps launcher, and verified reviews.
- **Owner-Approval-First Booking Flow:** Room selection, 1–12 month duration breakdown, pending cancellation, owner approval/rejection with room allocation, and tenant check-in/check-out lifecycle.
- **Midtrans Snap & Offline Documents:** In-app WebView Snap checkout with idempotent server synchronization, downloadable PDF payment receipts, digital rental contracts with electronic signing, survey requests, maintenance reports, and internal chat.
- **Owner Management Console:** Real-time portfolio summary, multi-photo property & room inventory CRUD, OSM pin-drop location picker, 6-month revenue charts (`fl_chart`), and review replies.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Framework & Language** | Flutter `3.50.0` · Dart `^3.14.0` |
| **State Management** | `flutter_riverpod` (`^3.5.0`) |
| **Navigation** | `go_router` (`^18.1.4`) with `StatefulShellRoute` & role guards |
| **Networking & Models** | `dio` (`^5.11.1`) · `freezed` · `json_serializable` |
| **Storage & Security** | `sqflite` (`^2.4.1`) · `flutter_secure_storage` · `shared_preferences` |
| **Maps, Payments & PDF** | `flutter_map` + `latlong2` · `webview_flutter` · `pdf` · `printing` · `share_plus` |
| **UI & Charts** | `google_fonts` · `lucide_icons_flutter` · `fl_chart` · `image_picker` |
| **Backend Integration** | Laravel 12 · Laravel Sanctum (`/api/v1`) |

---

## Screenshots

TEMPATIN Mobile targets native **Android** and **iOS** devices (no Flutter Web target). Bundled visual identity and property media live in [`assets/branding/`](assets/branding/) and [`assets/images/`](assets/images/); live device screenshots can be captured from an Android emulator or physical USB device via `flutter run`.

---

## Installation

### Prerequisites

- Flutter SDK (`3.50.0+`, Dart `^3.14.0`)
- Android Studio / Android SDK (or Xcode on macOS for iOS)
- Optional for Live API Mode: a running [TEMPATIN](https://github.com/briandicky09/TEMPATIN) Laravel backend

### 1. Offline Demo Mode (Standalone)

```powershell
git clone https://github.com/briandicky09/TEMPATIN-MOBILE.git
cd TEMPATIN-MOBILE
flutter pub get
flutter run
```

### 2. Connected Live API Mode (Physical Android Device via USB)

```powershell
# Terminal 1 — TEMPATIN Laravel backend
cd path/to/TEMPATIN
php artisan serve --host=127.0.0.1 --port=8000

# Terminal 2 — TEMPATIN Mobile
cd path/to/TEMPATIN-MOBILE
flutter pub get
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=OFFLINE_DEMO=false --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

### 3. Release Builds

```powershell
flutter build apk --release
flutter build appbundle --release
```

---

## Environment Configuration

Compile-time configuration is defined in [`lib/core/config/env.dart`](lib/core/config/env.dart) via `--dart-define`:

| Flag (`--dart-define`) | Default Value | Description |
| :--- | :--- | :--- |
| `ENV` | `'dev'` | Environment identifier (`dev` / `prod`) |
| `OFFLINE_DEMO` | `true` | Enables standalone SQLite + `OfflineDemoInterceptor` mode (`false` for live API) |
| `API_BASE_URL` | `'http://127.0.0.1:8000/api/v1'` | Laravel Sanctum REST API base URL when `OFFLINE_DEMO=false` |

---

## Usage

- **Offline Demo Mode:** Launch the app and use the 1-tap demo credentials filler on the Login screen, or switch between **Offline Demo** and **Live API** modes in Profile / App Mode Settings.
- **Seeded Test Accounts (Backend Seeder):**
  - **Customer:** `dewi@email.com` / `password123`
  - **Owner:** `owner@tempatin.id` / `password123`

---

## Testing

```powershell
flutter analyze lib test
flutter test
```

**Verified Locally in Audit Session:**
- `flutter analyze lib test`: `No issues found!` (`0` errors/warnings in active `lib/` and `test/` sources)
- `flutter test`: `26 / 26 passed` (`offline_demo_polish_test`, `widget_test`, `phase5_customer_test`, `phase7_transaction_test`, `phase8_9_owner_chat_test`)

*(Note: Running `flutter analyze` without path arguments also scans the legacy `mobile/` prototype subfolder, which reports stale generated Drift issues.)*

---

## Project Structure

```text
TEMPATIN-MOBILE/
├── android/ & ios/             # Native platform runners
├── assets/
│   ├── branding/               # App icons & splash assets
│   └── images/                 # Logos, onboarding & bundled kos photos
├── docs/                       # API_CONTRACT.md, MOBILE_ARCHITECTURE.md, DESIGN_SYSTEM.md, QA checklist
├── lib/
│   ├── app/                    # Router, MainShell & app theme
│   ├── core/                   # env.dart, Dio client, offline SQLite/interceptor & secure storage
│   ├── features/               # auth, home, kos, booking, payment, contracts, surveys, chat, owner
│   └── shared/                 # Freezed models & reusable widgets
├── test/                       # 26 unit & widget tests
├── PROJECT_CONTEXT.md
└── pubspec.yaml
```

---

## Author

**Brian Dicky** — Informatics Student at UPN "Veteran" Jawa Timur  
- GitHub: [github.com/briandicky09](https://github.com/briandicky09)  
- LinkedIn: [linkedin.com/in/briandicky](https://www.linkedin.com/in/briandicky/)
