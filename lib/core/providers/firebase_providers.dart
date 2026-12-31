import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/prefs_service.dart';

/// Must be overridden in [ProviderScope] after `SharedPreferences.getInstance()`.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden during app bootstrap.',
  );
});

final prefsServiceProvider = Provider<PrefsService>((ref) {
  return PrefsService(ref.watch(sharedPreferencesProvider));
});

/// Real default [FirebaseApp] initialized in `main.dart`.
final firebaseAppProvider = Provider<FirebaseApp>((ref) {
  return Firebase.app();
});

/// Real [FirebaseAppCheck] singleton activated during bootstrap.
final firebaseAppCheckProvider = Provider<FirebaseAppCheck>((ref) {
  return FirebaseAppCheck.instance;
});

/// Real [FirebaseAuth] singleton scoped to [firebaseAppProvider].
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instanceFor(app: ref.watch(firebaseAppProvider));
});

/// Real [FirebaseFirestore] singleton with offline persistence enabled in `main.dart`.
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instanceFor(app: ref.watch(firebaseAppProvider));
});

/// Real [GoogleSignIn] v7 singleton.
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn.instance;
});

/// Real Firebase AI Logic client targeting the Gemini Developer API.
final firebaseAiProvider = Provider<FirebaseAI>((ref) {
  return FirebaseAI.googleAI(app: ref.watch(firebaseAppProvider));
});
