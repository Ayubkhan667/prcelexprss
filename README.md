# PE Attendance — Parcel Express Smart Attendance HR

A production-grade, multi-role HR & attendance management system built with **Flutter** (frontend) and **Laravel** (backend API). Designed for logistics/delivery companies with geofence-based attendance, biometric authentication, KPI tracking, and full HR self-service.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Screens by Role](#screens-by-role)
- [Attendance System](#attendance-system)
- [KPI System](#kpi-system)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Setup & Installation](#setup--installation)
- [Environment Configuration](#environment-configuration)
- [Demo Login](#demo-login)
- [API Reference](#api-reference)
- [Testing & CI](#testing--ci)
- [Security](#security)
- [Contributing](#contributing)

---

## Overview

**PE Attendance** is a comprehensive HR platform that handles:

- Real-time attendance tracking with anti-fraud safeguards (selfie, GPS geofence, WiFi check, fake GPS detection, device binding)
- Multi-role access control: **Admin**, **Supervisor**, **Staff**
- Full HR operations: payroll, leave management, loans, expense claims
- Task assignment and completion tracking contributing to KPI scores
- Shift management, holiday calendar, and roster planning
- Push notifications via Firebase, offline attendance queue, and data export (PDF/Excel)
- English & Arabic bilingual support with RTL layout

---

## Features

### Core Attendance
| Feature | Description |
|---|---|
| Selfie Capture | Camera capture at check-in/out for identity verification |
| Geofence Validation | GPS-based radius check — blocked if outside assigned range |
| WiFi Verification | Validates connection to designated office SSID |
| Fake GPS Detection | Detects and blocks mock/spoofed location signals |
| Device Binding | Attendance restricted to admin-assigned device |
| Outside Range Mode | Visit & Break actions only; normal Check In/Out blocked |
| Offline Queue | Attendance submissions queued locally and synced on reconnect |
| Break Tracking | Daily break limit per staff, configured by admin |
| Overtime Tracking | Auto-calculated with configurable rate multiplier |

### HR Operations
| Feature | Description |
|---|---|
| Leave Management | Submit, approve/reject requests with Oman Labour Law leave types |
| Salary & Payslips | Monthly salary records, deductions, PDF export |
| Loan Management | Request, track, and repay staff loans |
| Expense Claims | Submit expenses, admin/supervisor approval workflow |
| Overtime Approval | Request and approve overtime hours |
| Shift Management | Define shifts, assign to staff, manage rosters |
| Shift Swap Requests | Staff can request to swap shifts with peers |
| Document Alerts | Expiry alerts for civil ID, passport, and HR documents |
| Announcements | Admin-broadcast messages to all or selected staff |
| Helpdesk Tickets | Submit and track internal support requests |

### Admin & Analytics
| Feature | Description |
|---|---|
| KPI Dashboard | Multi-component performance scoring per staff member |
| Task Cards | Create tasks, assign to individual or all staff, daily termination |
| Attendance Reports | Filterable daily/monthly reports with status breakdown |
| Audit Logs | Full system action trail for security and compliance |
| Backup & Export | Export staff, attendance, salary data as PDF or Excel |
| Branch Management | Create and manage office branches with geofence config |
| Holiday Calendar | Set public holidays affecting leave and attendance |

### Security & Authentication
| Feature | Description |
|---|---|
| Biometric Login | Fingerprint / Face ID after initial password login |
| Token-Based Auth | Laravel Sanctum with secure token storage |
| Session Management | Logout all devices, change password with re-enrollment |
| Role-Based Routes | Admin, Supervisor, Staff — each with scoped access |
| Encrypted Storage | flutter_secure_storage for tokens and biometric keys |

---

## Architecture

```
Flutter App (Dart)
│
├── Presentation Layer
│   ├── Screens (GoRouter navigation)
│   └── Widgets (reusable components)
│
├── State Layer
│   └── Riverpod Providers (AsyncNotifiers, StateNotifiers)
│
├── Data Layer
│   ├── Repositories (abstraction interface)
│   ├── Remote Data Sources (Dio HTTP client → Laravel API)
│   ├── Local Data Sources (SharedPreferences, SecureStorage)
│   └── Services (business logic: GPS, biometric, export, notifications)
│
└── Core
    ├── Routes (GoRouter with role-based redirects)
    ├── Theme (Material 3, Poppins, custom colors)
    ├── Localization (EN / AR with RTL)
    └── Constants (roles, status enums, KPI weights)
```

**Backend:** Laravel 11 REST API with Sanctum authentication, role-scoped routes, SQLite (dev) / MySQL+Redis (prod).

---

## Screens by Role

### Admin (27 screens)
- Dashboard — KPI overview, pending approvals, today's attendance summary
- Staff List / Detail / Add-Edit — full employee directory with profile management
- Attendance Reports — daily/monthly grid, missing checkouts, edit log
- Today's Attendance — live list of who is in/out
- Task Management — create, assign, track tasks with KPI weighting
- KPI Dashboard — per-staff scoring with drill-down components
- Leave Approvals — review and approve/reject leave requests
- Overtime Approvals — review overtime claims
- Salary Management — monthly payslip management, bulk export
- Loan Screen — loan requests and repayment tracking
- Expense Approvals — review and approve expense claims
- Shift Management — shifts, rosters, swap request approvals
- Branch Management — locations with geofence configuration
- Holiday Calendar — define public holidays
- Announcement Management — broadcast notices
- Document Alerts — expiry warnings for staff documents
- Backup & Export — data export to PDF/Excel
- Audit Log — full action history
- Settings — API configuration, language, preferences
- Notifications — push and in-app notification history

### Supervisor (5 screens)
- Dashboard — team KPI trends and overview
- Staff — view team members and profiles
- Attendance — team attendance reports
- Leave Approvals — approve/reject team leave requests
- Notifications — receive team alerts

### Staff (12 screens)
- Home — quick stats, leave balance, pending tasks
- Check In / Out — attendance with selfie, GPS, WiFi verification
- Attendance History — personal daily records with status
- Leave Requests — submit and track leave applications
- Salary — view payslips and payment history
- Loans — request loans and track balance
- Expenses — submit expense claims and track approval
- KPI — personal performance dashboard with score breakdown
- Tasks — view and complete assigned tasks
- Attendance Correction — request fix for incorrect or missing entries
- Shift Roster — view assigned shifts
- Notifications — personal alerts and announcements

### Shared (All Roles)
- Notifications — unified notification center
- Shift Roster — view shift assignments
- Helpdesk — submit and track support tickets
- Legal — Privacy Policy and Terms of Service

---

## Attendance System

### Check-In Flow

```
1. Staff opens Check In/Out screen
2. Location permission granted → GPS coordinates fetched
3. Geofence check:
   - Inside range  → full actions available (Check In / Out, Break, Duty Pause, Visit)
   - Outside range → only Visit and Break allowed
4. Fake GPS detection → if spoofed, action blocked
5. WiFi check → verifies SSID matches assigned office network
6. Selfie capture → image_picker (camera only)
7. Device binding check → ensures correct device
8. Submit to API → attendance record created
9. If offline → queued in local SQLite storage, synced on reconnect
```

### Attendance Statuses
`Present` · `Absent` · `Late` · `On Leave` · `Early Out` · `Missing Checkout` · `Overtime` · `Duty Paused` · `Visit`

### Break & Overtime
- Per-staff daily break limit set by admin
- Overtime hours auto-calculated; subject to approval workflow
- Working hours = checkout time − checkin time − approved breaks

---

## KPI System

### Score Weights

| Component | Weight |
|---|---|
| Tasks | 35% |
| Attendance | 25% |
| Punctuality | 15% |
| Overtime | 10% |
| Location Validity | 10% |
| Discipline | 5% |

### Rating Scale

| Score | Rating |
|---|---|
| 90 – 100 | Excellent |
| 80 – 89 | Very Good |
| 70 – 79 | Good |
| 60 – 69 | Needs Improvement |
| < 60 | Poor |

### Tracked Metrics
- Attendance rate & absence count
- Late arrivals & early checkouts
- Total working hours & overtime hours
- Task assigned / completed / completion rate
- Location validity events (valid, invalid, fake GPS)
- Leave count and type

---

## Tech Stack

### Flutter Frontend
| Package | Version | Purpose |
|---|---|---|
| flutter_riverpod | 2.4.9 | State management |
| go_router | 13.2.0 | Navigation & deep links |
| dio | 5.4.1 | HTTP client |
| geolocator | 11.0.0 | GPS location |
| local_auth | 2.3.0 | Biometric authentication |
| flutter_secure_storage | 10.3.0 | Encrypted token storage |
| image_picker | 1.0.7 | Camera & gallery |
| firebase_messaging | 16.2.2 | Push notifications |
| fl_chart | 0.67.0 | Charts & graphs |
| pdf | 3.10.8 | PDF export |
| excel | 4.0.2 | Excel export |
| connectivity_plus | 6.1.5 | Network status |
| permission_handler | 11.3.0 | Runtime permissions |
| cached_network_image | 3.3.1 | Image caching |
| shared_preferences | 2.2.2 | Local key-value storage |
| audioplayers | 6.0.0 | UI sound effects |

### Backend
- **Framework:** Laravel 11
- **Auth:** Laravel Sanctum (token-based)
- **Database:** SQLite (dev) / MySQL (prod)
- **Cache:** Redis (prod)
- **Queue:** Laravel Queue for async jobs
- **Storage:** Local disk / S3-compatible

---

## Project Structure

```
smart_attendance_hr_app/
├── lib/
│   ├── main.dart                          # Entry point
│   ├── app.dart                           # Root app widget (theme, router, locale)
│   ├── core/
│   │   ├── constants/app_constants.dart   # Routes, roles, enums, KPI weights
│   │   ├── routes/app_router.dart         # GoRouter with role-based redirects
│   │   ├── theme/                         # Material 3 theme & color palette
│   │   ├── l10n/app_localizations.dart    # EN & AR translations
│   │   └── utils/
│   ├── data/
│   │   ├── models/                        # 25+ data models
│   │   ├── dto/                           # API request/response DTOs
│   │   ├── providers/                     # Riverpod providers (auth, settings, data)
│   │   ├── repositories/                  # Data abstraction layer
│   │   ├── remote/                        # Dio API clients & data sources
│   │   ├── local/                         # Local storage (tokens, offline queue)
│   │   └── services/                      # Business logic services
│   └── presentation/
│       ├── screens/
│       │   ├── auth/                      # Login screen
│       │   ├── admin/                     # 27 admin screens
│       │   ├── staff/                     # 12 staff screens
│       │   ├── supervisor/                # 5 supervisor screens
│       │   └── shared/                    # Cross-role screens
│       └── widgets/
│           ├── attendance/                # Attendance-specific widgets
│           ├── auth/                      # Login form widgets
│           ├── charts/                    # Chart components
│           └── common/                    # Shared UI components
├── backend/                               # Laravel API
├── docs/                                  # Additional documentation
├── assets/                                # Images, fonts, icons
└── test/                                  # Flutter unit & widget tests
```

### Key Data Models

| Model | Description |
|---|---|
| UserModel | Core user: id, name, email, role, status |
| StaffModel | Extended profile: salary, shift, documents, KPI, contacts |
| AttendanceModel | Daily record: timestamps, location, WiFi, selfie, hours |
| TaskModel | Assigned tasks: title, staff, status, completion |
| KpiModel | Monthly KPI: scores, ratings, component breakdown |
| LeaveModel | Leave requests: type, dates, approval status |
| LoanModel | Loan tracking: amount, repayment schedule, balance |
| SalaryModel | Monthly salary: basic, allowances, deductions, net |
| ExpenseModel | Expense claims: type, amount, approval status |
| ShiftModel | Work shift: start/end time, break duration |
| BranchModel | Office locations with geofence coordinates |
| HelpdeskTicketModel | Support tickets: subject, status, priority |
| AuditLogModel | System action audit trail |
| OfflineAttendanceQueueItem | Queued offline attendance submissions |

---

## Setup & Installation

### Requirements

- Flutter stable SDK (Dart 3.0+)
- Android Studio / Xcode
- PHP 8.3+
- Composer
- Node.js 22+

### Flutter Setup

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run tests
flutter test

# Start app (mock data mode — no backend needed)
flutter run

# Start app with local Laravel backend
flutter run \
  --dart-define=USE_REMOTE_DATA=true \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000/api

# Android emulator with local backend
flutter run \
  --dart-define=USE_REMOTE_DATA=true \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api

# Release APK build
flutter build apk --release
```

For production APK signing see [docs/APK_SIGNING.md](docs/APK_SIGNING.md).

### Backend Setup

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate

# SQLite for local dev
mkdir -p database
touch database/database.sqlite

# Run migrations and seed demo data
php artisan migrate:fresh --seed
php artisan storage:link

# Start API server
php artisan serve --host=127.0.0.1 --port=8000
```

Build frontend assets (admin panel if applicable):

```bash
cd backend
npm install --ignore-scripts
npm run build
```

Run backend quality checks:

```bash
cd backend
composer test
./vendor/bin/pint --test
```

---

## Environment Configuration

### Flutter (Dart Defines)

| Define | Default | Description |
|---|---|---|
| `USE_REMOTE_DATA` | `false` | `true` = call real API, `false` = use mock data |
| `API_BASE_URL` | `http://10.0.2.2:8000/api` | Backend API base URL |

The API URL can also be changed at runtime through the in-app Settings screen without rebuilding.

### Laravel (`backend/.env`)

Copy `backend/.env.example` to `backend/.env` and configure:

```env
APP_NAME="PE Attendance"
APP_ENV=production
APP_URL=https://your-domain.example

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_DATABASE=pe_attendance
DB_USERNAME=your_db_user
DB_PASSWORD=your_db_password

SANCTUM_STATEFUL_DOMAINS=your-domain.example

FIREBASE_PROJECT_ID=your-firebase-project
```

**Never commit `.env` files with real credentials.**

Production deployment guides:
- [VPS Deployment](backend/DEPLOY_VPS.md)
- [Temporary Online Setup](backend/TEMP_ONLINE_WITHOUT_DOMAIN.md)

---

## Demo Login

> **Local seeded data only.** Change all credentials before production use.

| Role | Email | Password |
|---|---|---|
| Admin | admin@smarthr.com | password123 |
| Supervisor | supervisor@smarthr.com | password123 |
| Staff | staff@smarthr.com | password123 |

---

## API Reference

Full endpoint documentation: [docs/API.md](docs/API.md)

### Auth Endpoints
```
POST   /api/login               # Email + password login
POST   /api/logout              # Revoke current token
POST   /api/logout-all          # Revoke all tokens
POST   /api/change-password     # Change password
POST   /api/register-push-token # Register Firebase push token
```

### Attendance Endpoints
```
GET    /api/attendance          # List attendance records
POST   /api/attendance/checkin  # Submit check-in
POST   /api/attendance/checkout # Submit check-out
POST   /api/attendance/break    # Start/end break
GET    /api/attendance/today    # Today's attendance list (admin)
```

### HR Endpoints
```
GET    /api/staff               # Staff directory
GET    /api/leaves              # Leave requests
POST   /api/leaves              # Submit leave request
PATCH  /api/leaves/{id}/approve # Approve leave (admin/supervisor)
GET    /api/salary              # Salary records
GET    /api/loans               # Loan records
GET    /api/tasks               # Task list
POST   /api/tasks               # Create task (admin)
GET    /api/kpi                 # KPI scores
GET    /api/notifications       # Notification list
```

---

## Testing & CI

### Local Commands

```bash
# Flutter
dart format lib test tool
flutter analyze
flutter test

# Laravel
cd backend
composer test
./vendor/bin/pint --test
```

### GitHub Actions Pipelines

| Pipeline | Trigger | Steps |
|---|---|---|
| Flutter CI | Push / PR | deps install → format check → analyze → tests |
| Laravel CI | Push / PR | composer install → .env setup → migrate → phpunit → pint |
| Android Release | Manual / Tag | flutter build apk --release → artifact upload |
| Dependabot | Weekly | Flutter, Composer, npm, GitHub Actions updates |

---

## Security

- Store all secrets (API keys, DB passwords, signing keys, Firebase credentials) in environment variables or GitHub Actions secrets — **never in source code**.
- Keep Flutter, Composer, and npm dependencies updated — Dependabot PRs should be reviewed weekly.
- Rotate Laravel `APP_KEY` and API tokens in production periodically.
- Enable HTTPS for all production API traffic.
- Review [SECURITY.md](SECURITY.md) before reporting vulnerabilities.

---

## Localization

The app supports **English** and **Arabic** with full RTL layout for Arabic.

- Translation keys live in `lib/core/l10n/app_localizations.dart`
- Usage in widgets: `context.tr('key')`
- Language toggle available in Settings screen (persisted via SharedPreferences)

To add a new translation key:
1. Add the key-value pair to the `en` map in `app_localizations.dart`
2. Add the Arabic translation to the `ar` map
3. Use `context.tr('new_key')` in your widget

---

## Push Notifications

Firebase Cloud Messaging integration:
- Client setup: [docs/PUSH_NOTIFICATIONS.md](docs/PUSH_NOTIFICATIONS.md)
- Token registered to backend on login via `POST /api/register-push-token`
- Notification types: leave approval, task assignment, salary posted, announcements

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development workflow, coding standards, branch naming, and module ownership.

---

## Screenshots

| Screen | Preview |
|---|---|
| Admin Dashboard | `docs/screenshots/admin-dashboard.png` |
| Task Cards | `docs/screenshots/task-cards.png` |
| Backup & Export | `docs/screenshots/backup-export.png` |
| Settings | `docs/screenshots/settings.png` |

App demo flow walkthrough: [docs/APP_DEMO.md](docs/APP_DEMO.md)
