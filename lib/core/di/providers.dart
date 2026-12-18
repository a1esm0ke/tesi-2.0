import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tesi_fitness/core/models/app_models.dart';
import 'package:tesi_fitness/features/auth/providers/auth_provider.dart';

import '../config/app_config.dart';
import '../services/cloudinary_service.dart';
import '../services/firestore_service.dart';
import '../services/score_engine.dart';
import '../services/storage_service.dart';

final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((ProviderRef<SharedPreferences> ref) {
  throw UnimplementedError('Initialize SharedPreferences in main()');
});

final Provider<StorageService> storageServiceProvider =
    Provider<StorageService>((ProviderRef<StorageService> ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

final Provider<AppConfig> appConfigProvider =
    Provider<AppConfig>((ProviderRef<AppConfig> ref) => const AppConfig());

final Provider<Dio> dioProvider =
    Provider<Dio>((ProviderRef<Dio> ref) => Dio());

final Provider<CloudinaryService> cloudinaryServiceProvider =
    Provider<CloudinaryService>((ProviderRef<CloudinaryService> ref) {
  return CloudinaryService(ref.watch(appConfigProvider));
});

final Provider<FirestoreService> firestoreServiceProvider =
    Provider<FirestoreService>((ProviderRef<FirestoreService> ref) {
  return FirestoreService();
});

final Provider<ScoreEngine> scoreEngineProvider =
    Provider<ScoreEngine>((ProviderRef<ScoreEngine> ref) => ScoreEngine());

final FutureProvider<void> appBootstrapperProvider =
    FutureProvider<void>((FutureProviderRef<void> ref) async {
  final StorageService storage = ref.watch(storageServiceProvider);
  final AuthService authService = ref.watch(authServiceProvider);
  final FirestoreService firestore = ref.watch(firestoreServiceProvider);

  // Attende l'esito del login anonimo (con fallback locale)
  await ref.watch(authStateNotifierProvider.future);

  // Ensure user document exists (best effort: offline mode still works)
  if (authService.currentUser != null) {
    try {
      await firestore.ensureUserDoc();
    } catch (_) {
      // Firestore non raggiungibile: il profilo locale resta valido
    }
  }

  // Load local profile
  final UserProfile profile = await storage.loadProfile();
  if (profile.userId.isEmpty && authService.currentUserId != null) {
    final UserProfile updated =
        profile.copyWith(userId: authService.currentUserId!);
    await storage.saveProfile(updated);
  }
});
