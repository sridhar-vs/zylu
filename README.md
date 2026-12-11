# Zylu People — Employee Management

A full-stack employee management demo: a **PHP 8 REST API** backed by **MySQL**, consumed by a **Flutter** app for Android and iOS.

The directory highlights **active employees with more than five years of service in green** so long-tenured people stand out immediately.

## Features

- Secure login (bcrypt passwords, hashed bearer tokens, 7-day expiry)
- Employee directory with search, department / status / veteran filters, sorting and pagination
- **Green highlight rule:** status is `active` **and** tenure is strictly greater than 5 years
- Create, edit and delete employees with mirrored client/server validation
- Profile photo upload (gallery or camera, JPG/PNG/WebP, max 2 MB)
- Dashboard with headcount, active / inactive / on-leave, veteran count, average tenure and per-department breakdown
- Dark mode with a green palette tuned for both themes
- Pull-to-refresh, infinite scroll, empty / error / loading states, responsive layout
- Automatic offline detection: a full-screen no-network page with a **Refresh** button that recovers as soon as connectivity returns
- Friendly network handling on every request: timeouts, unreachable server, expired session, validation fields and generic server errors all map to clear messages
- Android and iOS targets from one codebase

### Who gets highlighted?

| Employee | Status | Tenure | Highlighted |
|---|---|---|---|
| Arjun Mehta | active | 9y | ✅ |
| Rahul Verma | active | exactly 5y | ❌ (rule is *more than* 5) |
| Manish Agarwal | inactive | 10y | ❌ |
| Nikhil Jain | on_leave | 7y | ❌ |

The API computes `is_highlighted`, `tenure_months`, `tenure_years` and `tenure_label` in SQL, so the rule lives in one place. Flutter also recomputes it locally as a fallback.

## Screenshots

| Login | Directory (light) | Directory (dark) |
|---|---|---|
| ![Login](docs/01-login.png) | ![Directory light](docs/02-employees.png) | ![Directory dark](docs/20-dark-list.png) |

| Dashboard (dark) | Exactly 5 years — not highlighted | Card actions |
|---|---|---|
| ![Dashboard](docs/21-dark-dashboard.png) | ![Rahul Verma, 5y, not green](docs/37-rahul-exactly-five.png) | ![Delete confirmation](docs/40-delete-confirm.png) |

More: [employee profile](docs/04-detail.png), [create/edit form with photo](docs/08-form-photo.png), [sort by tenure](docs/30-sort-tenure.png), [veteran filter](docs/31-filter-veterans.png), [light dashboard](docs/03-dashboard.png).

| No network — tap to refresh | iOS — sign in | iOS — directory |
|---|---|---|
| ![Offline page with refresh](docs/22-no-network.png) | ![Sign in on the iOS simulator](docs/05-ios-login.png) | ![Employee directory on iOS](docs/06-ios-directory.png) |

| iOS — profile | iOS — dashboard | iOS — dark mode |
|---|---|---|
| ![Employee profile on iOS](docs/07-ios-profile.png) | ![Dashboard on iOS](docs/08-ios-dashboard.png) | ![Dark dashboard on iOS](docs/09-ios-dashboard-dark.png) |

Also: [iOS add employee form](docs/11-ios-add-employee.png), [iOS dark directory](docs/10-ios-directory-dark.png).

### iOS simulator flow

The full flow was run end-to-end on an **iPhone 17 simulator (iOS 26.5)**
against the live PHP API. It is automated in
`integration_test/ios_flows_test.dart`; every step writes a screenshot to
`frontend/screenshots/`.

1. **Sign in** — `admin@zylu.local` / `Admin@123` is typed into both fields and posted to `/api/auth/login`.
2. **Directory** — the first page loads 24 employees from `/api/employees`; active employees with more than five years render with green cards and a `5+ yrs` badge.
3. **Profile** — tapping **Ananya Rao** opens her profile with the veteran banner, contact details and employment history.
4. **Dashboard** — the **Dashboard** tab refreshes `/api/stats` and shows headcount, active/inactive/on-leave, veterans, average tenure and the per-department breakdown.
5. **Dark mode** — the moon/sun button swaps the palette instantly; the directory and dashboard were both checked.
6. **Add employee** — the create form opens with the photo picker (gallery/camera), personal details and employment sections.

Reproduce it with the API running:

```bash
cd frontend
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/ios_flows_test.dart \
  -d "iPhone 17"
```

## Stack

| Layer | Technology |
|---|---|
| API | PHP 8.6, PDO (no framework), REST + JSON |
| Database | MySQL 26 (`employee_mgmt`) |
| App | Flutter 3.50 / Dart 3.14, Material 3, `flutter_bloc` |
| App architecture | Clean Architecture (feature-first), BLoC + `fpdart` |
| App networking | `dio` + `connectivity_plus` |
| App packages | `flutter_bloc`, `equatable`, `fpdart`, `dio`, `connectivity_plus`, `shared_preferences`, `intl`, `image_picker` |
| Demo targets | Android emulator (`Medium_Phone_API_36.1`), iOS simulator (`iPhone 17`) |

## Project structure

```
zylu/
├── backend/
│   ├── public/index.php          # router, CORS, global error handling
│   ├── public/uploads/           # employee photos (served statically)
│   ├── src/
│   │   ├── Database.php          # lazy PDO connection
│   │   ├── Auth.php              # token issue / verify / revoke
│   │   ├── Router.php            # tiny regex router with auth middleware
│   │   ├── Response.php
│   │   └── controllers/
│   │       ├── AuthController.php
│   │       ├── EmployeeController.php
│   │       ├── StatsController.php
│   │       └── DepartmentController.php
│   ├── sql/schema.sql
│   ├── sql/seed.sql
│   └── config.php                # DB creds from environment (defaults for local)
└── frontend/
    ├── android/                    # Android host project
    ├── ios/                        # iOS host project (Info.plist ATS + permissions)
    ├── test/                       # API client, network cubit and highlight-rule tests
    ├── integration_test/           # end-to-end sign-in → directory smoke test
    └── lib/
        ├── core/
        │   ├── config/api_config.dart
        │   ├── error/              # Failure types + exception mapper
        │   ├── network/
        │   │   ├── api_client.dart         # dio transport
        │   │   └── connectivity_service.dart
        │   ├── theme/app_theme.dart
        │   ├── usecase/usecase.dart
        │   ├── formatters/
        │   └── widget/empty_state.dart
        ├── features/
        │   ├── auth/
        │   │   ├── data/           # datasource, model, repository
        │   │   ├── domain/         # entity, repository, usecase
        │   │   └── presentation/   # bloc, view
        │   ├── employees/          # list, detail, form + shared widgets
        │   ├── departments/
        │   ├── dashboard/
        │   ├── home/               # app shell / bottom navigation
        │   ├── network/            # offline page, connection cubit
        │   └── theme/              # light-dark preference
        ├── injection.dart          # composition root (DI)
        ├── app.dart                # MaterialApp + auth routing
        └── main.dart               # bootstrap + root providers
```

### Flutter architecture

The app uses a feature-first **Clean Architecture** split, with presentation
state managed by **BLoC** and fallible operations expressed with **fpdart**'s
`Either<Failure, T>`.

- `presentation/` — `view` (screens), `widget` (reusable UI), `bloc`
  (events, states, blocs/cubits)
- `domain/` — `entity` (pure business objects), `repository` (abstract
  contracts), `usecase` (one action each)
- `data/` — `datasource` (HTTP or local storage), `model` (JSON ↔ entity),
  `repository` (implements the domain contract and maps exceptions to
  `Failure`)

Repositories never throw across layers: they return `Left(Failure)` or
`Right(value)`, and blocs `fold` that result into immutable UI state.
`lib/injection.dart` wires the whole graph once; views receive blocs through
`BlocProvider` and never construct data sources directly.

### Networking, errors and offline handling

All HTTP traffic goes through `core/network/api_client.dart`, a thin **dio**
wrapper that:

- injects the bearer token and clears it on logout,
- decodes JSON envelopes and maps non-2xx responses to `ApiException`
  (`error`, optional `fields`, status code),
- distinguishes **timeout**, **unreachable server / connection error**,
  **cancelled** and **server** failures, and
- raises `onUnauthorized` so an expired token returns the user to sign-in.

Repositories translate those exceptions into domain failures with
`mapException`: network problems become `NetworkFailure`, API responses become
`ServerFailure` (status code + field errors), and anything unexpected becomes
`UnexpectedFailure`. Form blocs use `ServerFailure.fields` to show per-input
validation messages; list and dashboard views show an inline retry state with
the same message.

`connectivity_plus` feeds `NetworkCubit`, and `NetworkGate` renders a dedicated
**no-network page** over the app whenever the device is offline. The page has a
**Refresh** button and disappears automatically when connectivity returns, so
in-flight navigation and unsaved form state are preserved.

## Getting started

### 1. Prerequisites

```bash
brew install php mysql
brew services start mysql
```

Flutter 3.50+ and an Android emulator or iOS simulator (or a device) are required for the app. For iOS, install Xcode and CocoaPods:

```bash
xcode-select --install
sudo gem install cocoapods
```

### 2. Create and seed the database

```bash
mysql -u root < backend/sql/schema.sql
mysql -u root < backend/sql/seed.sql
```

`seed.sql` inserts 6 departments, 2 users and 24 employees with deliberately chosen tenure/status combinations. Login credentials:

| Email | Password | Role |
|---|---|---|
| `admin@zylu.local` | `Admin@123` | admin |
| `hr@zylu.local` | `Hr@12345` | hr |

If your MySQL root account has a password, set `DB_USER` / `DB_PASS` / `DB_HOST` / `DB_NAME` / `DB_PORT` before starting PHP:

```bash
export DB_USER=root DB_PASS=secret
```

### 3. Run the API

```bash
cd backend
php -S 0.0.0.0:8000 -t public
```

Binding to `0.0.0.0` is required so the Android emulator can reach the host. Verify:

```bash
curl http://127.0.0.1:8000/api/health
```

### 4. Run the Flutter app

```bash
cd frontend
flutter run -d emulator-5554
```

The app defaults to `http://10.0.2.2:8000` on Android (the emulator's alias for the host) and `http://127.0.0.1:8000` on iOS, where the simulator shares the host loopback. For a physical device or another port:

```bash
flutter run -d <device> --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

Run on iOS with:

```bash
open -a Simulator
flutter run -d "iPhone 17"
```

The Android manifest allows cleartext HTTP **for development only**, and the iOS `Info.plist` enables App Transport Security exceptions for local development plus camera and photo-library usage strings. Use HTTPS and remove those exceptions for production.

> **Emulator storage tip:** a debug APK can be ~90 MB and may fail with `INSTALL_FAILED_INSUFFICIENT_STORAGE` on a nearly full AVD. Build a smaller release APK instead: `flutter build apk --release --target-platform android-arm64` (about 18 MB), then `adb install -r build/app/outputs/flutter-apk/app-release.apk`. Keep the API reachable at `http://10.0.2.2:8000`.

## API reference

All `/api/employees`, `/api/stats` and `/api/departments` routes require `Authorization: Bearer <token>`.

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Public health check |
| `POST` | `/api/auth/login` | `{email, password}` → `{token, user, expires_at}` |
| `GET` | `/api/auth/me` | Current user |
| `POST` | `/api/auth/logout` | Revoke current token |
| `GET` | `/api/employees` | `search`, `department_id`, `status`, `highlighted=1`, `sort=name\|tenure\|joining\|salary`, `page`, `per_page` |
| `GET` | `/api/employees/{id}` | Single employee |
| `POST` | `/api/employees` | Create |
| `PUT` | `/api/employees/{id}` | Update |
| `DELETE` | `/api/employees/{id}` | Delete |
| `POST` | `/api/employees/{id}/photo` | Multipart upload, field `photo` |
| `GET` | `/api/departments` | Departments with headcount |
| `GET` | `/api/stats` | Dashboard aggregates |

Example:

```bash
TOKEN=$(curl -s -X POST http://127.0.0.1:8000/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@zylu.local","password":"Admin@123"}' \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')

curl -s "http://127.0.0.1:8000/api/employees?highlighted=1&sort=tenure" \
  -H "Authorization: Bearer $TOKEN"
```

## Verification

```bash
cd frontend && flutter analyze && flutter test
```

The test suite covers:

- the highlight rule, including the exactly-five-years edge case, inactive long-tenured employees, and the server flag taking precedence;
- dio error handling: JSON validation fields on 422, `onUnauthorized` on 401, friendly fallbacks for non-JSON server errors, connection and timeout mapping, and successful JSON decoding;
- failure mapping (`NetworkFailure`, `ServerFailure` with fields, `UnexpectedFailure`);
- `NetworkCubit` offline start, connectivity changes and recovery through refresh.

An end-to-end smoke test drives the real app and API on a simulator or device
(sign in → directory loads → veteran badge appears):

```bash
cd frontend
flutter test integration_test -d "iPhone 17"
```

A fuller iOS walkthrough exercises typed login, profile, dashboard, dark mode
and the create form, capturing screenshots at each step:

```bash
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/ios_flows_test.dart \
  -d "iPhone 17"
```

Screenshots land in `frontend/screenshots/` (`ios-01-login.png` … `ios-07-create-form.png`).

The PHP server must be running first. The iOS smoke test and the Android UI
flows below were both run against the local API.

`flutter build ios --simulator --debug` and
`flutter build apk --release --target-platform android-arm64` are both verified
on this project. On Android, the offline page was tested with airplane mode and
the inline retry with the API stopped.
