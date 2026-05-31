# Architecture — PE Attendance HR App

This document describes the technical architecture of the Flutter frontend. For backend architecture see `backend/README.md`.

---

## Layer Overview

```
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                     │
│   Screens (GoRouter) + Widgets + UI State               │
└────────────────────────┬────────────────────────────────┘
                         │ watch / read providers
┌────────────────────────▼────────────────────────────────┐
│                   State Layer (Riverpod)                  │
│   AsyncNotifiers · StateNotifiers · Providers            │
└────────────────────────┬────────────────────────────────┘
                         │ call repositories / services
┌────────────────────────▼────────────────────────────────┐
│                   Data Layer                             │
│   Repositories → Remote Data Sources (Dio)              │
│              → Local Data Sources (SharedPrefs)         │
│              → Services (GPS, Biometric, Export…)        │
└─────────────────────────────────────────────────────────┘
                         │ HTTP
┌─────────────────────────────────────────────────────────┐
│               Laravel 11 REST API (Backend)              │
│   Sanctum Auth · Role-scoped Routes · MySQL/SQLite       │
└─────────────────────────────────────────────────────────┘
```

---

## Presentation Layer

### Navigation — GoRouter

`lib/core/routes/app_router.dart`

- URL-based routing with `go_router`
- **Role-based redirects**: on every navigation event, the router checks `authProvider` and redirects to the correct home screen based on role (`admin` → `/admin`, `supervisor` → `/supervisor`, `staff` → `/staff`)
- Unauthenticated users are always redirected to `/login`
- Named routes defined in `AppConstants.routes`

### Screen Organization

```
lib/presentation/screens/
├── splash/          # Initializes auth state before routing
├── auth/            # Login (email+password, biometric)
├── admin/           # 27 screens for admin role
├── staff/           # 12 screens for staff role
├── supervisor/      # 5 screens for supervisor role
└── shared/          # Cross-role screens (notifications, helpdesk, legal)
```

### Widget Library

```
lib/presentation/widgets/
├── attendance/      # ClockCard, AttendanceActionButton, VerificationStatusCard, etc.
├── auth/            # StyledTextField, LoginApiUrlSheet
├── charts/          # AttendancePieChart (fl_chart wrapper)
└── common/          # AppButton, CustomTextField, StatusBadge, StatCard
```

---

## State Layer — Riverpod

All state is managed with `flutter_riverpod`. The app uses `AsyncNotifier` for async operations and `StateNotifier` for synchronous state.

### Core Providers

| Provider | File | Purpose |
|---|---|---|
| `authProvider` | `auth_provider.dart` | Current user, token, login state |
| `authControllerProvider` | `auth_provider.dart` | Login, logout, biometric enrollment |
| `routerProvider` | `app_router.dart` | GoRouter instance with auth listener |
| `apiConfigProvider` | `api_config_provider.dart` | Configured API base URL |
| `localeProvider` | `locale_provider.dart` | Selected language (en/ar) |
| `hrSettingsProvider` | `settings_provider.dart` | Sound, preferences |

### Repository Providers

| Provider | Repository |
|---|---|
| `staffRepositoryProvider` | `StaffRepository` |
| `attendanceRepositoryProvider` | `AttendanceRepository` |
| `hrOperationsRepositoryProvider` | `HrOperationsRepository` |
| `branchRepositoryProvider` | `BranchRepository` |
| `shiftRepositoryProvider` | `ShiftRepository` |

### Data Providers (50+)

Each screen has its own `FutureProvider` or `AsyncNotifierProvider` that reads from a repository. Examples:

```dart
// Staff list with optional filter
final staffListProvider = FutureProvider.family<List<StaffModel>, StaffFilter?>(...);

// Attendance for a given date
final attendanceProvider = FutureProvider.family<List<AttendanceModel>, DateTime>(...);

// KPI scores for current user
final kpiProvider = FutureProvider<KpiModel>(...);
```

---

## Data Layer

### Repositories

Repositories define the interface between state providers and data sources. Each repository has:
- A real implementation calling the remote API
- A mock implementation using `MockDataService` for development/demo

```
lib/data/repositories/
├── auth_repository.dart
├── attendance_repository.dart
├── hr_operations_repository.dart
├── staff_repository.dart
├── branch_repository.dart
└── shift_repository.dart
```

The active implementation is toggled by the `USE_REMOTE_DATA` dart-define and whether an API URL is configured.

### Remote Data Sources

Built on `Dio` with a shared `ApiClient`:

```
lib/data/remote/
├── api_client.dart                      # Dio instance, interceptors, auth header
├── auth_remote_data_source.dart
├── attendance_remote_data_source.dart
├── hr_operations_remote_data_source.dart
├── staff_remote_data_source.dart
├── shift_remote_data_source.dart
└── branch_remote_data_source.dart
```

**ApiClient features:**
- Injects `Authorization: Bearer <token>` on every request
- Handles 401 → triggers auth logout + redirect to login
- Configurable base URL (Dart define or runtime SharedPreferences)

### Local Data Sources

```
lib/data/local/
├── auth_local_data_source.dart          # Token read/write (SecureStorage)
├── api_config_storage.dart              # Persisted API URL
├── offline_attendance_queue_storage.dart # SQLite queue for offline submissions
├── hr_settings_storage.dart             # User preferences
└── audit_log_storage.dart               # Local audit trail
```

### Services

Business logic that doesn't fit repositories:

| Service | Responsibility |
|---|---|
| `AttendanceCaptureService` | Orchestrates selfie + location + WiFi capture |
| `BiometricService` | Fingerprint/Face ID via local_auth |
| `DeviceBindingService` | Enforces device-to-staff binding |
| `FakeGpsService` | Detects mock/spoofed GPS signals |
| `ExportService` | Generates PDF payslips and Excel reports |
| `NotificationService` | Local scheduled notifications |
| `PushNotificationService` | Firebase Messaging token management |
| `OfflineAttendanceQueueService` | Stores and retries queued submissions |
| `AccountDeletionRequestService` | Handles GDPR-style deletion requests |
| `AuditLogService` | Records local audit events |
| `MockDataService` | Generates realistic demo data |

---

## Authentication Flow

```
App Launch
    │
    ▼
SplashScreen
    │
    ├─ authProvider reads stored token
    │
    ├─ Token valid? ──Yes──► Fetch user profile
    │                            │
    │                        Role check ──► Redirect to role home
    │
    └─ No token / expired ──► LoginScreen
                                  │
                         Email + Password
                                  │
                         POST /api/login
                                  │
                         Token stored (SecureStorage)
                                  │
                         Biometric enrollment offered
                                  │
                         Redirect to role home
```

### Biometric Re-login

After initial password login, the user can enable biometric. On subsequent launches:
1. Stored encrypted token detected
2. `local_auth` triggers fingerprint/face prompt
3. If verified → token restored from SecureStorage → user logged in without API call

---

## Attendance Flow

```
Staff taps Check In
        │
        ▼
AttendanceCaptureService
        │
        ├── 1. Request location permission
        ├── 2. Fetch GPS coordinates (geolocator)
        ├── 3. FakeGpsService.detect() → block if spoofed
        ├── 4. Compare to assigned geofence radius
        │       Outside range → allow only Visit/Break
        ├── 5. WiFi SSID check (connectivity_plus)
        ├── 6. DeviceBindingService.verify()
        ├── 7. ImagePicker.getFromCamera() → selfie
        │
        ▼
Submit to API (POST /api/attendance/checkin)
        │
        ├── Online → immediate API call
        └── Offline → OfflineAttendanceQueueStorage.enqueue()
                          │
                      On reconnect → retry queue
```

---

## Offline Support

`OfflineAttendanceQueueService` persists unsubmitted attendance records locally using SQLite via `sqflite`. On app startup and on connectivity restore events, the queue is flushed in order:

```dart
// Triggered when connectivity restored
await offlineQueueService.flushQueue(attendanceRepository);
```

Each queued item stores: action type, timestamp, coordinates, selfie path, WiFi SSID, and retry count.

---

## Localization

`lib/core/l10n/app_localizations.dart` defines a static map of keys → translations for both `en` and `ar`.

```dart
// In any widget:
Text(context.tr('check_in'))
```

RTL layout is automatically applied by Flutter when Arabic is selected. The locale is persisted via `localeProvider` (SharedPreferences) and injected into `MaterialApp.locale`.

---

## Data Export

### PDF (via `pdf` package)
- `ExportService.generatePayslipPdf(salary)` → returns `Uint8List`
- Opened with `open_file` or shared via `share_plus`

### Excel (via `excel` package)
- `ExportService.generateAttendanceExcel(records)` → returns `Uint8List`
- Covers: staff directory, attendance data, salary summaries

---

## Push Notifications

1. Firebase Messaging initializes on app start (`PushNotificationService.init()`)
2. FCM token fetched and sent to backend: `POST /api/register-push-token`
3. Foreground messages handled by `flutter_local_notifications` (displayed as system notification)
4. Background/terminated messages handled by Firebase background handler

Notification types sent by backend:
- Leave approved / rejected
- Task assigned
- Salary payslip ready
- Announcement broadcast
- Document expiry warning

---

## Theme System

`lib/core/theme/`

- Material 3 with `useMaterial3: true`
- Font: **Poppins** (Google Fonts via assets)
- Color seed: brand primary color defined in `AppColors`
- Light theme only (dark mode not implemented)
- Custom component overrides for cards, buttons, input fields

---

## KPI Calculation

KPI scores are calculated server-side by the Laravel backend and returned via `GET /api/kpi`. The Flutter app displays them but does not recalculate. The weights (defined in `AppConstants`) are:

```dart
static const kpiWeights = {
  'tasks': 0.35,
  'attendance': 0.25,
  'punctuality': 0.15,
  'overtime': 0.10,
  'location': 0.10,
  'discipline': 0.05,
};
```

---

## Error Handling

- `AuthFailure` exceptions used throughout for structured error messages
- Repository methods return typed results or throw `AuthFailure`
- UI screens handle `AsyncValue.error` states with user-friendly error widgets
- Network errors surfaced as SnackBar messages, not crashes
- 401 from API → auto-logout + redirect to login

---

## Platform Support

| Platform | Status |
|---|---|
| Android | Primary target (APK + Play Store) |
| iOS | Supported (Xcode build) |
| Web | Supported (hash URL strategy) |
| Windows / Linux / macOS | Generated but not tested |

Portrait orientation only (`portraitUp`, `portraitDown`).
