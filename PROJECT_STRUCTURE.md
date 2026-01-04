# Healthzy - Project Structure

## Overview
Modular Flutter application for health coaching platform. Built with clean architecture principles for easy debugging and maintenance.

## Project Structure

```
lib/
├── core/                          # Core functionality
│   ├── constants/                 # App-wide constants
│   │   └── app_constants.dart
│   ├── database/                  # Database layer
│   │   └── database_helper.dart   # SQLite helper
│   ├── models/                    # Data models
│   │   ├── user_model.dart
│   │   ├── daily_log_model.dart
│   │   └── plan_model.dart
│   └── theme/                     # UI theme
│       └── app_theme.dart
│
├── features/                       # Feature modules
│   ├── auth/                      # Authentication
│   │   ├── screens/
│   │   │   └── login_screen.dart
│   │   └── services/
│   │       └── auth_service.dart
│   │
│   ├── onboarding/                # Onboarding flow
│   │   ├── screens/
│   │   │   ├── payment_screen.dart
│   │   │   └── anamnesis_screen.dart
│   │   └── services/
│   │       └── onboarding_service.dart
│   │
│   ├── dashboard/                 # Main dashboard
│   │   ├── screens/
│   │   │   └── dashboard_screen.dart
│   │   └── services/
│   │       └── dashboard_service.dart
│   │
│   ├── logging/                   # Food & exercise logging
│   │   ├── screens/
│   │   │   ├── food_log_screen.dart
│   │   │   └── exercise_log_screen.dart
│   │   └── services/
│   │       └── logging_service.dart
│   │
│   └── chat/                      # Chat with coach
│       ├── screens/
│       │   └── chat_screen.dart
│       └── services/
│           └── chat_service.dart
│
└── main.dart                      # App entry point

test/
└── features/                      # Test cases
    ├── auth/
    │   └── auth_service_test.dart
    ├── onboarding/
    │   └── onboarding_service_test.dart
    ├── logging/
    │   └── logging_service_test.dart
    └── dashboard/
        └── dashboard_service_test.dart
```

## Module Descriptions

### 1. Authentication Module (`features/auth/`)
**Purpose:** Handle user login with OTP verification

**Components:**
- `login_screen.dart`: OTP login UI
- `auth_service.dart`: OTP generation, verification, session management

**Test Cases:**
1. Generate and verify OTP successfully
2. Verify OTP fails with wrong code
3. Create user and retrieve session

### 2. Onboarding Module (`features/onboarding/`)
**Purpose:** Payment gate and health intake form

**Components:**
- `payment_screen.dart`: ₹50 commitment fee payment
- `anamnesis_screen.dart`: Health information form
- `onboarding_service.dart`: Payment and anamnesis data handling

**Test Cases:**
1. Mark payment as complete
2. Save anamnesis data successfully
3. Save anamnesis with minimal data

### 3. Dashboard Module (`features/dashboard/`)
**Purpose:** Main user dashboard with daily tasks and adherence score

**Components:**
- `dashboard_screen.dart`: Today's tasks and adherence score display
- `dashboard_service.dart`: Fetch and calculate today's data

**Test Cases:**
1. Get today data returns valid structure
2. Adherence score is between 0 and 100
3. Tasks list is not null

### 4. Logging Module (`features/logging/`)
**Purpose:** Log meals and exercises

**Components:**
- `food_log_screen.dart`: Meal photo capture and logging
- `exercise_log_screen.dart`: Exercise completion logging
- `logging_service.dart`: Save logs to local database

**Test Cases:**
1. Log meal successfully
2. Log exercise successfully
3. Multiple meal logs update same day log

### 5. Chat Module (`features/chat/`)
**Purpose:** 1-on-1 chat with assigned coach

**Components:**
- `chat_screen.dart`: Chat interface
- `chat_service.dart`: Message sending and retrieval

## Core Components

### Database (`core/database/`)
- **SQLite** for local storage
- Tables: users, daily_logs, plans, chat_messages, sync_status
- Offline-first approach

### Models (`core/models/`)
- `UserModel`: User profile data
- `DailyLogModel`: Daily activity logs
- `PlanModel`: Weekly meal and exercise plans

### Theme (`core/theme/`)
- Material Design 3
- Green color scheme (health-focused)
- Consistent UI components

## Data Flow

1. **User Action** → Screen
2. **Screen** → Service
3. **Service** → Local Database (SQLite)
4. **Service** → Google Sheets (background sync)

## Key Design Principles

1. **Modularity**: Each feature is self-contained
2. **Simplicity**: Easy to understand and debug
3. **Offline-First**: Works without internet
4. **Testability**: Each module has test cases
5. **Maintainability**: Clear separation of concerns

## Running the App

```bash
# Install dependencies
flutter pub get

# Run on device
flutter run

# Run tests
flutter test
```

## Next Steps (Future Enhancements)

1. Google Sheets sync service implementation
2. Google Drive image upload
3. Health data integration (Google Fit/HealthKit)
4. Push notifications
5. Payment gateway integration (Razorpay)

