// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
//
// This file is a PLACEHOLDER. Run `flutterfire configure` (CLI tool from
// firebase_cli + flutterfire_cli) once you have created a Firebase project to
// replace this file with real options for every platform you build for.
//
// Steps:
//   1) `dart pub global activate flutterfire_cli`
//   2) `firebase login`
//   3) From the project root: `flutterfire configure`
//   4) Select your Firebase project and the platforms (android/ios/web). The
//      tool will overwrite this file with real values.
//
// Until then the app will crash at startup with a clear "options missing"
// error so that nobody accidentally ships these placeholder values.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'firebase_options.dart is a placeholder. Run `flutterfire configure` '
        'and regenerate this file before running the app.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'firebase_options.dart is a placeholder. Run `flutterfire configure` '
          'and regenerate this file before running the app.',
        );
    }
  }
}
