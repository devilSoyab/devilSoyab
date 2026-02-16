/// CollegeNotesApp entrypoint.
///
/// How this app works:
/// 1) Firebase initializes from `firebase_options.dart`.
/// 2) `AuthGate` listens to FirebaseAuth user stream and routes to Login/Home.
/// 3) `NoteService` talks to Firestore for note metadata.
/// 4) `StorageService` uploads/deletes note files in Firebase Storage.
/// 5) `FileService` downloads a file locally and opens it with native apps.
/// 6) `ThemeProvider` manages dark/light mode toggle for the whole app.
///
/// Data model overview:
/// - Firestore collection: `notes`
/// - Storage path pattern: `notes/<uid>/<timestamp>_<filename>`
/// - Only uploader can delete a note and its file.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/theme_provider.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CollegeNotesApp());
}

class CollegeNotesApp extends StatelessWidget {
  const CollegeNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (_, themeProvider, __) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'College Notes App',
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.light,
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.dark,
              useMaterial3: true,
            ),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
