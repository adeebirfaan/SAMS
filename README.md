# SAMS: Student Academic Management System

A mobile app prototype for UMPSA that brings registration, subjects, attendance, co-curricular activities and tuition fees into one place, with a separate view for each kind of user. Built with Flutter and Firebase for the SAMS software design (SDD/SRS) project.

## Modules

| Module | What it covers |
|---|---|
| **User access** | Sign up, log in, profile, and dashboards for students, lecturers, the faculty registrar, Pusat Adab and the treasury |
| **Registration** | Open registration, choose subjects, and approve or reject pending registrations |
| **Subjects** | Academic progress, co-curricular progress and editing subject records |
| **Attendance** | Lecturers generate a session code, and students check in with GPS location checks |
| **Co-curricular activities** | Join activities, claim activity hours, and have Pusat Adab review the claims |
| **Tuition fees** | Fee dashboard, payment form, payment history and payment notifications |
| **Academic access** | Blocks academic features from week 5 of the semester for students whose tuition fees are unpaid |

## Built with

- Flutter (Dart 3) for Android
- Firebase Authentication, Cloud Firestore and Firebase Cloud Messaging
- Geolocator and flutter_map for location checks
- go_router for navigation

## Run it

See [HOW_TO_RUN.md](HOW_TO_RUN.md) for the full setup steps. In short:

```bash
flutter pub get
flutter run
```
