# DeskFit: Healthy Living for Busy Tech People

> A little better, every workday.

DeskFit is an Android wellbeing app for people who work at a desk: software developers, IT support staff and remote workers. It helps with small, realistic habits during the working day: logging water, planning simple meals, doing short beginner-friendly workouts and getting optional work-day nudges.

The app follows a **"small steps"** philosophy. There are no strict targets or scores. Goals are personal and editable, and every reminder can be paused or switched off.

Built with **Flutter** and **Firebase** as coursework for **COM640 Advanced Mobile Development** (Wrexham Glyndŵr University).

---

## Table of contents

- [UI design](#ui-design)
- [App screenshots](#app-screenshots)
- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Project structure](#project-structure)
- [Data model](#data-model)
- [Getting started](#getting-started)
- [Firebase setup](#firebase-setup)
- [Running the tests](#running-the-tests)
- [Building an APK](#building-an-apk)
- [Security and privacy](#security-and-privacy)
- [Project status](#project-status)
- [Troubleshooting](#troubleshooting)
- [Author](#author)

---

## UI design

All 33 screens were designed in Figma first and then built in Flutter. Click an image to view it full size.

### 1. Authentication (9 screens)

Welcome, three onboarding pages, create account, sign in, forgot password, reset password and verify email.

![Authentication designs](docs/01-authentication.png)

### 2. Daily lifestyle (9 screens)

Home, meals, meal details, add to plan, daily planner, workouts, workout details, guided session and session complete.

![Daily lifestyle designs](docs/02-daily-lifestyle.png)

### 3. Tracking (7 screens)

Water log, water history, progress, hydration rhythm, reminder schedule, IT Work Mode and goals.

![Tracking designs](docs/03-tracking.png)

### 4. Profile and settings (8 screens)

Profile, edit profile, notifications, appearance, privacy and data, help and feedback, change password and the sign-out dialog.

![Profile and settings designs](docs/04-profile-settings.png)

Design file: [View in Figma](PASTE-YOUR-FIGMA-LINK-HERE)

### Design system

| Colour     | Hex       | Use                              |
| ---------- | --------- | -------------------------------- |
| Green      | `#1F5C45` | Primary buttons, selected states |
| Dark green | `#16402F` | Welcome screen, summary cards    |
| Soft green | `#DCEFE5` | Icon tiles, info boxes           |
| Cream      | `#FAF6EC` | Screen background                |
| Orange     | `#F4A261` | Accent                           |
| Ink        | `#1B2B24` | Text                             |

Typography is **DM Sans**. The app also has a dark theme, a high-contrast mode and a reduce-motion option.

---

## App screenshots

Screenshots of the running app will be added here.

<!--
Add your emulator or phone screenshots to docs/screenshots/ and remove this
comment marker to show the table.

| Home | Water | Meals | Workout |
|:---:|:---:|:---:|:---:|
| ![Home](docs/screenshots/home.png) | ![Water](docs/screenshots/water.png) | ![Meals](docs/screenshots/meals.png) | ![Workout](docs/screenshots/workout.png) |

| Progress | IT Work Mode | Profile | Dark theme |
|:---:|:---:|:---:|:---:|
| ![Progress](docs/screenshots/progress.png) | ![Work mode](docs/screenshots/work-mode.png) | ![Profile](docs/screenshots/profile.png) | ![Dark](docs/screenshots/dark.png) |
-->

---

## Features

### Accounts and security

- Create an account with name, email and a strong password (12+ characters with a number or symbol)
- Sign in, sign out and reset a forgotten password by email link
- The session is remembered, and signed-out users cannot open private screens
- Change password and change email after confirming the current password
- Delete the account and all data (with re-authentication)

### Home

- Personal greeting and a progress ring for today's habits
- "Today's little wins": meals, desk break, water goal and movement
- One-tap water logging, today's plan and the next work-day nudge

### Water tracking

- Log 150, 250 or 500 ml, or a custom amount with a time
- Edit and delete entries, and browse the history for each day
- Personal daily goal from 500 to 6000 ml
- Seven-day hydration rhythm chart with daily average

### Meals and daily planner

- Search and filter meals (breakfast, lunch, dinner), and save favourites
- Meal details with ingredients and simple steps
- Add a meal to a day, slot and time
- Daily planner with meals, desk breaks and workouts: tick done, add and delete

### Workouts

- Home and Gym workouts for beginners
- Guided session with a timer, pause, skip and adapt
- Records minutes, exercises done and how the session felt

### Progress

- 7-day and 30-day habit totals with a daily chart
- Workouts logged and water-goal days

### IT Work Mode

- Set work hours, workdays and a reminder interval (30 to 120 minutes)
- Choose nudges: stand and move, rest your eyes, hydrate, meal break
- Calculates the next nudge and can pause reminders for an hour

### Profile and settings

- Edit profile, work style and time zone, and email verification
- Notification preferences
- Appearance: light, dark or system theme, higher contrast, reduce motion, follow device text size
- Privacy and data: data-export request and account deletion
- Help centre with searchable FAQs and a feedback form

---

## Tech stack

| Technology                                                       | Purpose                                   |
| ---------------------------------------------------------------- | ----------------------------------------- |
| [Flutter](https://flutter.dev) (Dart 3.13, Material 3)           | UI framework, built as an Android app     |
| [Firebase Authentication](https://firebase.google.com/docs/auth) | Email and password accounts               |
| [Cloud Firestore](https://firebase.google.com/docs/firestore)    | Per-user cloud database with live updates |
| [provider](https://pub.dev/packages/provider)                    | State management (`ChangeNotifier`)       |
| [go_router](https://pub.dev/packages/go_router)                  | Navigation with a sign-in redirect guard  |
| [google_fonts](https://pub.dev/packages/google_fonts)            | DM Sans typography                        |
| [intl](https://pub.dev/packages/intl)                            | Date and number formatting                |
| flutter_launcher_icons, flutter_native_splash                    | App icon and splash screen                |

---

## Architecture

DeskFit uses a layered, feature-based structure:

```
Screens (lib/features)
   │  context.watch / context.read
   ▼
Navigation (go_router + redirect guard)      Shared UI (theme, widgets)
   ▼
State and services
   ├── AuthService  (Firebase Authentication)
   └── AppData      (live Firestore streams, habits, next nudge, actions)
   ▼
Firebase Authentication · Cloud Firestore · static catalog (meals, workouts)
```

- **AuthService** wraps Firebase Authentication and notifies when the user signs in or out. The router listens to it and moves between public and private screens automatically.
- **AppData** opens live Firestore streams for the profile, water logs, plan and workout sessions. Screens update instantly. Computed values such as the daily habits and the next work-day nudge come from these streams.
- **Screens** contain no Firebase code. They only display state and call service methods.
- **Shared UI** (`theme.dart`, `ui.dart`) provides light, dark and high-contrast themes and reusable widgets.

---

## Project structure

```
deskfit/
├── lib/
│   ├── main.dart                 App start-up, providers, themes, accessibility
│   ├── firebase_options.dart     Generated by FlutterFire (not in this repo)
│   ├── core/
│   │   ├── router.dart           Routes and redirect guard
│   │   ├── theme.dart            Colours and light/dark/high-contrast theme
│   │   ├── ui.dart               Reusable widgets (cards, ring, bar chart, ...)
│   │   ├── widgets.dart          Auth widgets (BusyButton, PasswordField)
│   │   └── format.dart           Date, time and unit helpers
│   ├── data/catalog.dart         Static content: 6 meals, 6 workouts
│   ├── models/models.dart        AppSettings, WaterLog, PlanItem, WorkoutSession
│   ├── services/
│   │   ├── auth_service.dart     Authentication logic
│   │   └── app_data.dart         Firestore streams and actions
│   └── features/
│       ├── auth/                 Welcome, onboarding, sign in/up, forgot, reset, verify
│       ├── home/                 Home shell, Home tab
│       ├── water/                Water log, history, goals
│       ├── meals/  planner/      Meals, meal details, add to plan, daily planner
│       ├── workouts/             Workouts, details, guided session, completion
│       ├── progress/             Progress tab, hydration rhythm
│       ├── work_mode/            IT Work Mode, schedule
│       └── profile/              Profile, edit, notifications, appearance,
│                                 privacy, help, change password
├── test/                         Unit tests
├── assets/icon/                  App icon and splash logo
├── docs/                         Figma design images
├── android/                      Android project
├── pubspec.yaml
└── README.md
```

About 8,000 lines of Dart across 43 files and 33 screens.

---

## Data model

All personal data lives under `users/{uid}`.

```
users/{uid}
  name, email, waterGoalMl, workStyle, timezone, favorites[], createdAt
  settings { theme, highContrast, reduceMotion, followTextSize,
             workMode, startWork, finishWork, workdays[], remindEvery,
             movementGoal, mealsPlan, deskBreakGoal, ... }
  ├── waterLogs/{id}   ml, at
  ├── plan/{id}        date, time, type, slot, refId, title, subtitle, done
  └── sessions/{id}    workoutId, title, minutes, exercises, feel, at

feedback/{id}          uid, email, topic, message, at
dataRequests/{id}      uid, email, type, at
```

---

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.13 or newer
- Android Studio with an Android emulator, or a physical Android phone
- A Firebase project (see [Firebase setup](#firebase-setup))
- Windows users: turn on **Developer Mode** (`start ms-settings:developers`) so Flutter can link plugins

### Install and run

```bash
git clone https://github.com/Kchathu99/DeskFit-Healthy-Living-for-Busy-Tech-People.git
cd DeskFit-Healthy-Living-for-Busy-Tech-People
flutter pub get
```

Complete the [Firebase setup](#firebase-setup), then:

```bash
flutter devices
flutter run -d <your-device-id>
```

---

## Firebase setup

The Firebase configuration files are **not** stored in this public repository. Create your own Firebase project and generate them.

1. Go to the [Firebase Console](https://console.firebase.google.com) and create a project.
2. Add an **Android app** with the package name `com.kanchana.deskfit` (or change `applicationId` in `android/app/build.gradle.kts` to your own).
3. Open **Authentication → Sign-in method** and enable **Email/Password**.
4. Open **Firestore Database** and create a database.
5. Install the tools and generate the configuration:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This creates `lib/firebase_options.dart`. Make sure `android/app/google-services.json` is also present.
6. Publish these **Firestore rules**:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{uid}/{document=**} {
         allow read, write: if request.auth != null && request.auth.uid == uid;
       }
       match /feedback/{id} {
         allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
       }
       match /dataRequests/{id} {
         allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
       }
     }
   }
   ```
7. Recommended: in Google Cloud Console → **APIs & Services → Credentials**, restrict the Android API key to your package name and SHA-1 fingerprint.

Get your debug SHA-1 on Windows:

```powershell
keytool -list -v -keystore $env:USERPROFILE\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```

---

## Running the tests

```bash
flutter analyze
flutter test
```

The unit tests cover the date and unit helpers (`format.dart`), the settings model (`models.dart`) and the meal and workout catalog.

---

## Building an APK

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`. For a quick debug build use `flutter build apk --debug`.

Note: the release build uses the debug signing key. Create your own keystore before publishing the app to the Play Store.

---

## Security and privacy

- Firestore rules allow a signed-in user to read and write only their own data.
- Passwords are handled only by Firebase and must have 12+ characters with a number or symbol.
- Changing the email or password and deleting the account require the current password.
- Sign-in and reset messages are generic and do not reveal whether an email is registered.
- The app collects only what it needs and asks for no health or body measurements.
- `firebase_options.dart`, `google-services.json` and `firebase.json` are excluded from this repository through `.gitignore`.

DeskFit offers general wellness guidance only. It does not diagnose, treat or replace medical advice.

---

## Project status

This is a working prototype built for coursework.

**Complete**

- Authentication, session handling and route guarding
- Home, water, meals, planner, workouts, progress and IT Work Mode
- Profile, appearance (light, dark, high contrast, reduce motion), privacy and help
- Live cloud sync with Firestore

**Prototype or planned**

- **Scheduled notifications:** reminder preferences and the next-nudge calculation are in place, but Android local notifications are not scheduled yet. Next step: `flutter_local_notifications` with the `POST_NOTIFICATIONS` permission.
- **Reset password and Verify email screens:** designed with a 6-digit code, but Firebase sends email links. These screens are prototypes. The working flows are _Forgot password_ and _Send verification link_ in Edit profile.
- **Data export:** the request is recorded in Firestore. Processing it needs a back-end function.
- **Content:** a small catalog (6 meals, 6 workouts) without photos.
- **Platforms:** Android only. iOS needs `flutterfire configure` and an Apple developer setup.

---

## Troubleshooting

| Problem                                            | Fix                                                                                      |
| -------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `Building with plugins requires symlink support`   | Turn on Windows Developer Mode, then reopen the terminal                                 |
| Build error about `FlutterFirebaseMultiFactor`     | `flutter clean`, `flutter pub get`, then run again                                       |
| `flutter run` offers only Windows, Chrome and Edge | Start an Android emulator or connect a phone, then use `-d <device-id>`                  |
| Emulator freezes ("DeskFit isn't responding")      | Close it, then in Device Manager choose **Wipe Data** and **Cold Boot Now**              |
| `DefaultFirebaseOptions` error or missing file     | Run `flutterfire configure` to create `lib/firebase_options.dart`                        |
| Release APK cannot reach Firebase                  | Make sure `android.permission.INTERNET` is in `android/app/src/main/AndroidManifest.xml` |
| Feedback or export fails                           | Publish the Firestore rules above                                                        |

---

## Author

**Kanchana** ([@Kchathu99](https://github.com/Kchathu99))
Designs were created in Figma and implemented in Flutter.
