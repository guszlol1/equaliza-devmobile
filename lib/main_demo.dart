import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/progress_repository.dart';
import 'providers/settings_provider.dart';

// modo demonstração: roda sem firebase, com login e dados em memória
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final auth = DemoAuthService();
  final repository = MemoryProgressRepository();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseEnabledProvider.overrideWithValue(false),
        authServiceProvider.overrideWithValue(auth),
        progressRepositoryProvider.overrideWith(
          (ref) => ref.watch(currentUserProvider) == null ? null : repository,
        ),
      ],
      child: const EqualizaApp(),
    ),
  );
}
