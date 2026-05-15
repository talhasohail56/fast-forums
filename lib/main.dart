// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:forums_repository/forums_repository.dart';

import 'app.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final authRepository = AuthRepository();
  final forumsDbRepository = ForumsDbRepository();
  runApp(
    FastForumsApp(
      authRepository: authRepository,
      forumsDbRepository: forumsDbRepository,
    ),
  );
}
