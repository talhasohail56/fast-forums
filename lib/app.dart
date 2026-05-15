// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forums_repository/forums_repository.dart';

import 'auth/bloc/auth_bloc.dart';
import 'auth/view/auth_gate.dart';

class FastForumsApp extends StatelessWidget {
  const FastForumsApp({
    super.key,
    required this.authRepository,
    required this.forumsDbRepository,
  });

  final AuthRepository authRepository;
  final ForumsDbRepository forumsDbRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<ForumsDbRepository>.value(value: forumsDbRepository),
      ],
      child: BlocProvider(
        create: (_) => AuthBloc(authRepository: authRepository)
          ..add(const AuthSubscriptionRequested()),
        child: MaterialApp(
          title: 'FAST NUCES Forums',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepOrange,
              brightness: Brightness.light,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
              filled: true,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
