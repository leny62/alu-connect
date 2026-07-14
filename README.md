# ALU Connect

A mobile app that connects ALU students with verified student-led startups on campus.
Students discover and apply to internship-style opportunities. Startups post roles and
manage applicants through a simple pipeline. An admin verifies that a startup is a real
ALU venture before it can post.

Built with Flutter and Firebase, with Riverpod for state management.

## Features

- Email and password authentication with role-based onboarding (student or startup)
- Startup profiles with an admin verification step before posting is unlocked
- Opportunity posting, editing, and closing
- Discovery with live search and category filters
- Applications with an optional cover note and duplicate protection
- Application tracking with a live status pipeline (applied, under review, interview,
  shortlisted, accepted)
- Bookmarks for saving opportunities
- Profile editing with avatar upload
- Real-time updates across the app, backed by Firestore snapshots

## Tech stack

- Flutter (Dart)
- Riverpod for state management
- go_router for navigation
- Firebase Authentication, Cloud Firestore, and Cloud Storage

## Getting started

Prerequisites: Flutter 3.44+, an Android emulator or device, and a Firebase project.

1. Install dependencies:
   ```
   flutter pub get
   ```
2. Configure Firebase (creates `lib/firebase_options.dart`):
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   In the Firebase console, enable Email/Password auth, Cloud Firestore, and Storage.
3. Deploy the security rules:
   ```
   firebase deploy --only firestore:rules,storage
   ```
4. Run the app:
   ```
   flutter run
   ```

To use the admin verification queue, sign up an account, then set its `role` field to
`admin` in the Firestore console.

## Project structure

```
lib/
  models/       domain models and enums
  services/     repositories over Firebase
  providers/    Riverpod providers (session, data streams, ui state)
  router/       go_router configuration
  theme/        colors, spacing, and app theme
  widgets/      shared widgets
  features/     auth, home, opportunities, applications, organizations, profile, admin
```

## Testing

```
flutter analyze
flutter test
```

## Data model

Four Firestore collections: `users`, `organizations`, `opportunities`, and
`applications`. Enums are stored as strings and parsed with a safe fallback. List views
read denormalized fields (org name, logo) so a card renders from a single document.
Security rules in `firestore.rules` enforce ownership and the verification gate.
