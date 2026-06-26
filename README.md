# PDAM Mobile App — UKL RPL 2025/2026

Flutter application for PDAM billing management with role-based access (ADMIN & CUSTOMER).

## Tech Stack
- **Framework:** Flutter (Dart)
- **State Management:** Provider (ChangeNotifier)
- **Auth:** JWT Bearer Token + shared_preferences
- **Charts:** fl_chart
- **Image Upload:** image_picker + MultipartRequest
- **API:** REST (https://learn.smktelkom-mlg.sch.id/pdam)

## Setup

### 1. Register your App Owner Token
Before running the app, register as an App Owner via Postman:
```
POST https://learn.smktelkom-mlg.sch.id/pdam/owners
Body: { "name": "your_name", "email": "your_email" }
```
Copy the returned `token` value.

### 2. Set your Owner Token
Open `lib/services/url.dart` and replace the placeholder:
```dart
const String OWNER_TOKEN = 'YOUR_OWNER_TOKEN'; // ← paste here
```

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Run the app
```bash
# Android
flutter run

# iOS
flutter run -d ios

# Release APK
flutter build apk --release
```

## Folder Structure
```
lib/
├── controllers/          # ChangeNotifier providers
│   ├── dashboard_provider.dart
│   ├── service_provider.dart
│   ├── customer_provider.dart
│   └── bill_provider.dart
├── models/               # Dart data classes
│   ├── user_login.dart
│   ├── response_data_map.dart
│   ├── response_data_list.dart
│   ├── admin_model.dart
│   ├── customer_model.dart
│   ├── service_model.dart
│   ├── bill_model.dart
│   └── payment_model.dart
├── services/             # HTTP service layer
│   ├── url.dart
│   ├── user.dart
│   ├── service.dart
│   ├── customer.dart
│   ├── bill.dart
│   └── payment.dart
├── views/                # UI screens
│   ├── register_view.dart
│   ├── login_view.dart
│   ├── dashboard_admin.dart
│   ├── dashboard_customer.dart
│   ├── profile_view.dart
│   ├── service_view.dart
│   ├── customer_view.dart
│   ├── bill_view.dart
│   └── payment_view.dart
└── widgets/              # Shared widgets
    ├── bottom_nav.dart
    └── alert.dart
```

## Architecture
```
View → Service → API → Model → View
```

## API Endpoints Implemented
| Method | Endpoint | Feature | Role |
|--------|----------|---------|------|
| POST | /admins | Register Admin | Public |
| POST | /auth | Login | Public |
| GET | /admins/me | Admin profile | ADMIN |
| GET | /customers/me | Customer profile | CUSTOMER |
| GET/POST/PATCH/DELETE | /services | Manage services | ADMIN |
| GET/POST/PATCH/DELETE | /customers | Manage customers | ADMIN |
| GET/POST/PATCH/DELETE | /bills | Manage bills | ADMIN |
| GET | /payments/me | My payments | CUSTOMER |
| POST | /payments | Submit payment | CUSTOMER |
| PATCH | /payments/{id} | Accept payment | ADMIN |
| DELETE | /payments/{id} | Reject payment | ADMIN |

## Notes
- Do **not** use GetX, Bloc, Riverpod, or Clean Architecture patterns
- `Navigator.pushReplacementNamed()` is used for all route transitions
- All DELETE actions require confirmation dialog
- All async operations show `CircularProgressIndicator`
- All API errors surface via `AlertMessage().showAlert()`
