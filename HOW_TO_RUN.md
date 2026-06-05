# SAMS Prototype — How to Run

**UMPSA Student Academic Management System**  
Flutter + Firebase prototype for the SAMS SDD/SRS project.

---

## Prerequisites

| Tool | Version | Download |
|---|---|---|
| Flutter SDK | ≥ 3.0.0 | https://docs.flutter.dev/get-started/install/windows |
| Android Studio | Latest stable | https://developer.android.com/studio |
| Firebase CLI | Latest | `npm install -g firebase-tools` |
| Node.js | ≥ 18 | https://nodejs.org |

> Run `flutter doctor` — all items should be green (Android licenses warning is fixed by running `flutter doctor --android-licenses` and typing `y` for each prompt).

---

## Step 1 — Open the Project

```powershell
cd C:\Projects\SAMs
```

---

## Step 2 — Accept Android Licenses

```powershell
flutter doctor --android-licenses
```

Type `y` and press Enter for every prompt. When done you will see:
```
All SDK package licenses accepted.
```

---

## Step 3 — Create a Firebase Project

1. Go to [https://console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project** → name it `sams-umpsa` → click through the wizard
3. Enable these three services:

   **Authentication**
   - Sidebar → **Authentication** → **Get started**
   - **Sign-in method** tab → enable **Email/Password**

   **Firestore Database**
   - Sidebar → **Firestore Database** → **Create database**
   - Choose **Start in test mode**
   - Region: `asia-southeast1`

   **Cloud Messaging** — enabled automatically when you add the Android app below

4. Add an **Android app** to the project:
   - Click the Android icon on the project overview page
   - Package name: `com.example.sams`
   - Click through — download `google-services.json`
   - Place the file at: `C:\Projects\SAMs\android\app\google-services.json`

5. Add a **Web app** to the project (needed for Chrome target):
   - Click the `</>` (Web) icon on the project overview page
   - Nickname: `sams-web`
   - Click **Register app** — you do not need Firebase Hosting

---

## Step 4 — Connect Firebase to Flutter

### 4a. Log in to Firebase CLI

```powershell
firebase login
```

A browser window opens — sign in with your Google account.

### 4b. Install FlutterFire CLI

```powershell
dart pub global activate flutterfire_cli
```

### 4c. Generate `firebase_options.dart`

Run from inside the project folder:

```powershell
cd C:\Projects\SAMs
flutterfire configure
```

- Select your `sams-umpsa` project
- Select **android** and **web** platforms
- This generates `lib/firebase_options.dart` automatically

> `lib/main.dart` is already updated to call `Firebase.initializeApp()` — no manual edits needed.

---

## Step 5 — Install Flutter Dependencies

```powershell
flutter pub get
```

Expected output ends with:
```
Got dependencies!
```

---

## Step 6 — Seed Firestore Test Data

Run the provided seed script (requires Firebase to be configured first):

```powershell
dart run tools/seed_firestore.dart
```

This creates the following collections and test accounts automatically:

| Collection | Documents created |
|---|---|
| `users` | 5 accounts (Student, Lecturer, Registrar, Treasury, Pusat ADAB) |
| `tuition_fees` | 1 record for the Student (Unpaid, RM 3500) |
| `calendar` | `current_semester` — Week 3, registration open |
| `subjects` | 4 subjects (BIT21203, BIT21303, BIT31403, BIT31503) |
| `curriculum_activities` | 3 activities with varying capacity |

Test accounts created by the script:

| Role | Email | Password |
|---|---|---|
| Student | `ahmad@umpsa.edu.my` | `Test@1234` |
| Lecturer | `siti.aminah@umpsa.edu.my` | `Test@1234` |
| Faculty Registrar | `hafiz.registrar@umpsa.edu.my` | `Test@1234` |
| Treasury | `nora.treasury@umpsa.edu.my` | `Test@1234` |
| Pusat ADAB | `razif.adab@umpsa.edu.my` | `Test@1234` |

> **Important:** The seed script writes to Firestore but does NOT create Firebase Auth accounts. You must use the app's **Sign-Up** page to register each email once before you can log in with it.

---

## Step 7 — Run the App

No Android emulator is required. Chrome or Windows desktop are both available:

```powershell
# Run on Chrome (recommended)
flutter run -d chrome

# Run on Windows desktop
flutter run -d windows
```

First build takes 2–3 minutes. After that, press `r` in the terminal for hot-reload.

---

## Step 8 — Register Test Accounts

Because Firebase Auth and Firestore are separate, you must Sign-Up each account once before logging in:

1. The app opens on **Splash** → redirects to **Login**
2. Tap **Sign-Up**
3. Fill in exactly the details from the table in Step 6 (same email and password)
4. Tap **Sign-Up** → redirected to Login
5. Enter the credentials → tap **Sign-In**
6. You land on the correct dashboard for that role

Repeat for each role you want to test.

---

## Step 9 — Test the Week 5 Access Gate

1. Log in as **Student**
2. In [Firebase Console](https://console.firebase.google.com) → Firestore → `calendar` → `current_semester` → change `currentWeek` to `5`
3. Ensure `tuition_fees` → `1001` → `paymentStatus` is `Unpaid`
4. Tap any module tile on the Student Dashboard
5. The app routes to **Academic Access Restricted**

To restore access: set `currentWeek` back to `3` **or** set `paymentStatus` to `Paid`.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `firebase_options.dart` not found | Run `flutterfire configure` from project root |
| `flutter pub get` fails (network) | Run `$env:PUB_HOSTED_URL="https://pub.flutter-io.cn"` then retry |
| App crashes on launch (Firebase error) | Check `firebase_options.dart` exists; check `google-services.json` is in `android/app/` |
| Login returns "Invalid email or password" | You must **Sign-Up** each account via the app first before logging in |
| Seed script fails | Ensure `flutterfire configure` has been run and `firebase_options.dart` exists |
| Chrome build fails (`web` not supported by package) | Run on Windows desktop: `flutter run -d windows` |
| Firestore permission denied | In Firebase Console → Firestore → Rules → ensure test-mode rules are active |

---

## Firestore Security Rules (Test Mode)

In Firebase Console → Firestore → **Rules** tab, paste:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

Click **Publish**. These rules allow unrestricted access — suitable for prototype only.

---

## What Has Been Done for You

| Step | Status |
|---|---|
| `lib/main.dart` updated with `Firebase.initializeApp()` | Done |
| `flutter pub get` — all dependencies installed | Done |
| `tools/seed_firestore.dart` — seed script created | Done |
| All Phase 1–3 Dart source files implemented | Done |

## What You Still Need to Do

| Step | Action |
|---|---|
| Accept Android licenses | Run `flutter doctor --android-licenses` |
| Create Firebase project | Firebase Console (web) |
| Run `flutterfire configure` | Terminal — generates `firebase_options.dart` |
| Place `google-services.json` | `android/app/google-services.json` |
| Run seed script | `dart run tools/seed_firestore.dart` |
| Sign-Up each test account | Via the app's Register page |

---

## Project Structure Reference

```
lib/
├── main.dart                        ← Firebase.initializeApp() entry point
├── app.dart                         ← MaterialApp.router + AppTheme
├── firebase_options.dart            ← auto-generated by flutterfire configure
├── core/
│   ├── constants/
│   │   ├── app_constants.dart       ← Week 5 threshold, GPS radius, roles
│   │   ├── app_strings.dart         ← UI error/success messages
│   │   └── app_theme.dart           ← colours, text styles, button styles
│   ├── middleware/                  ← Firebase, GPS, Notifications, Payment
│   └── widgets/                    ← LoadingIndicator, ErrorDialog, NavBar
├── models/                          ← User, Registration, Attendance, etc.
├── controllers/                     ← Business logic layer
├── routes/
│   ├── app_router.dart              ← GoRouter config
│   └── route_names.dart             ← route string constants
└── pages/
    ├── manage_user_access/          ← Splash, Login, Register, Profile, Dashboards ✓
    ├── manage_academic_access/      ← Access check, restricted, timeout ✓
    ├── manage_registration/         ← Phase 4 (stubs)
    ├── manage_subjects/             ← Phase 4 (stubs)
    ├── manage_curriculum_activities/← Phase 4 (stubs)
    ├── manage_attendance/           ← Phase 5 (stubs)
    └── manage_tuition_fees/         ← Phase 5 (stubs)
tools/
└── seed_firestore.dart              ← Firestore data seeder
```

---

*Phase 3 complete — Auth, Routing, all Dashboards, Academic Access gate implemented.*
