# CollegeNotesApp

CollegeNotesApp is a Flutter 3.10+ application that uses Firebase Authentication, Cloud Firestore, and Firebase Storage to allow college students to share notes (PDF, DOC/DOCX, images).

## Features

- Email/Password sign up + login
- Upload note files to Firebase Storage
- Save note metadata in Firestore
- List shared notes with real-time updates
- Search by note title
- Filter by uploader email
- Cursor-based pagination for large note lists
- View note detail + download/open file
- Delete note (only by uploader)
- Profile screen with user info + logout
- Light/Dark theme switch with Provider state management

## Project structure

```text
CollegeNotesApp/
├── android/
│   ├── app/
│   │   ├── build.gradle
│   │   └── google-services.json  (add your file)
│   └── build.gradle
├── ios/
│   └── Runner/
│       ├── GoogleService-Info.plist (add your file)
│       └── Info.plist
├── lib/
│   ├── models/
│   │   └── note_model.dart
│   ├── providers/
│   │   ├── note_query_provider.dart
│   │   └── theme_provider.dart
│   ├── screens/
│   │   ├── auth_gate.dart
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── note_detail_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── signup_screen.dart
│   │   └── upload_note_screen.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── file_service.dart
│   │   ├── note_service.dart
│   │   └── storage_service.dart
│   ├── widgets/
│   │   ├── note_card.dart
│   │   └── note_filters.dart
│   ├── firebase_options.dart
│   └── main.dart
├── pubspec.yaml
└── README.md
```

## Firebase setup instructions

1. Create a Firebase project at [https://console.firebase.google.com](https://console.firebase.google.com).
2. Add Android app:
   - package id example: `com.example.college_notes_app`
   - download `google-services.json` and place it in `android/app/`.
3. Add iOS app:
   - bundle id example: `com.example.collegeNotesApp`
   - download `GoogleService-Info.plist` and place it in `ios/Runner/`.
4. Enable **Authentication**:
   - Firebase Console → Authentication → Sign-in method → Enable **Email/Password**.
5. Enable **Cloud Firestore**:
   - Create database (start in test mode for development).
6. Enable **Firebase Storage**:
   - Create default bucket.
7. Install FlutterFire CLI and generate platform config:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Replace `lib/firebase_options.dart` with generated output if needed.

## Firestore structure

Collection: `notes`

Each document contains:

```json
{
  "title": "Operating Systems Unit 1",
  "description": "Important scheduling algorithms notes",
  "uploaderId": "firebase-auth-uid",
  "uploaderEmail": "student@example.com",
  "fileUrl": "https://firebasestorage.googleapis.com/...",
  "fileName": "os_unit_1.pdf",
  "storagePath": "notes/<uid>/<timestamp>_os_unit_1.pdf",
  "createdAt": "Timestamp"
}
```

## Firebase Storage structure

Folder format:

- `notes/<uploaderUid>/<timestamp>_<originalFileName>`

This keeps files organized per user and allows safe deletion by using `storagePath`.

## Recommended Firebase Security Rules

### Firestore rules

```txt
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /notes/{noteId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow delete: if request.auth != null &&
                    request.auth.uid == resource.data.uploaderId;
      allow update: if false;
    }
  }
}
```

### Storage rules

```txt
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /notes/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write, delete: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Run instructions

```bash
cd CollegeNotesApp
flutter pub get
flutter run
```

If running first time on iOS:

```bash
cd ios
pod install
cd ..
flutter run
```

## Notes

- This repository includes a placeholder `firebase_options.dart` for all supported platforms.
- Replace placeholder IDs with your real Firebase app IDs and API keys.
