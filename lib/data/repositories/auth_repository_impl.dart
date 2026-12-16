import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/services/firebase_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/user_model.dart';

/// Authentication repository.
///
/// Delegates to real [fb.FirebaseAuth] whenever Firebase initialized
/// successfully (web + Android). On platforms without Firebase support
/// (Windows desktop) or when initialization failed, it falls back to the
/// built-in demo account so the app stays fully usable offline.
class AuthRepositoryImpl implements AuthRepository {
  final FirestoreDataSource _firestore = FirestoreDataSource();

  // ---------------------------------------------------------------------
  // Demo (offline) fallback state
  // ---------------------------------------------------------------------
  static const _demoEmail = 'alex.chen@devopsflow.io';
  static const _demoPassword = 'Password123';

  final Map<String, String> _localPasswords = {_demoEmail: _demoPassword};
  final Map<String, UserEntity> _localUsers = {
    _demoEmail: UserEntity(
      id: 'usr_devops_alex',
      name: 'Fatma',
      email: _demoEmail,
      photoUrl: null,
      preferredLanguage: 'en',
      preferredTheme: 'dark',
      createdAt: DateTime(2026, 1, 15),
    ),
  };
  UserEntity? _currentLocalUser;

  final StreamController<UserEntity?> _authController =
      StreamController<UserEntity?>.broadcast();

  // ---------------------------------------------------------------------
  // Firebase helpers
  // ---------------------------------------------------------------------
  bool get _useFirebase => FirebaseService.isInitialized;

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  UserEntity? _mapFirebaseUserOrNull(fb.User? user) {
    if (user == null) return null;
    return _mapFirebaseUser(user);
  }

  UserEntity _mapFirebaseUser(fb.User user) {
    return UserEntity(
      id: user.uid,
      name: user.displayName ?? _nameFromEmail(user.email),
      email: user.email ?? '',
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  String _nameFromEmail(String? email) {
    if (email == null || email.isEmpty) return 'DevOps Engineer';
    final local = email.split('@').first.replaceAll('.', ' ').replaceAll('-', ' ');
    return local
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  String _friendlyAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Incorrect email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'The password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled yet. '
            'Enable it in Firebase Console → Authentication → Sign-in method.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'requires-recent-login':
        return 'For security reasons, please sign in again before this change.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Sign-in was cancelled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email. '
            'Sign in with the method you originally used.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  /// Persists the auth profile into `users/{uid}` (best effort — never
  /// breaks the sign-in flow if Firestore is unreachable).
  Future<void> _saveUserBestEffort(UserEntity user) async {
    if (!_useFirebase) return;
    try {
      await _firestore.saveUser(UserModel.fromEntity(user));
    } catch (e) {
      debugPrint('[Auth] Could not persist user profile to Firestore: $e');
    }
  }

  // ---------------------------------------------------------------------
  // AuthRepository implementation
  // ---------------------------------------------------------------------
  @override
  Stream<UserEntity?> get authStateChanges {
    if (_useFirebase) {
      return _auth.authStateChanges().map(_mapFirebaseUserOrNull);
    }
    return _authController.stream;
  }

  @override
  UserEntity? get currentUser {
    if (_useFirebase) {
      final user = _auth.currentUser;
      return user == null ? null : _mapFirebaseUser(user);
    }
    return _currentLocalUser;
  }

  @override
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (!_useFirebase) {
      final normalizedEmail = email.trim().toLowerCase();
      final user = _localUsers[normalizedEmail];
      if (user == null || _localPasswords[normalizedEmail] != password) {
        throw Exception('Invalid email or password.');
      }

      _currentLocalUser = user;
      _authController.add(user);
      return user;
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        throw Exception('Sign-in failed. Please try again.');
      }
      final user = _mapFirebaseUser(fbUser);
      await _saveUserBestEffort(user);
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    }
  }

  @override
  Future<UserEntity> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!_useFirebase) {
      final normalizedEmail = email.trim().toLowerCase();
      if (_localUsers.containsKey(normalizedEmail)) {
        throw Exception('An account with this email already exists.');
      }

      final user = UserEntity(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: normalizedEmail,
        createdAt: DateTime.now(),
      );
      _localPasswords[normalizedEmail] = password;
      _localUsers[normalizedEmail] = user;
      _currentLocalUser = user;
      _authController.add(user);
      return user;
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        throw Exception('Registration failed. Please try again.');
      }
      await fbUser.updateDisplayName(name.trim());
      final user = UserEntity(
        id: fbUser.uid,
        name: name.trim(),
        email: fbUser.email ?? email.trim(),
        photoUrl: fbUser.photoURL,
        createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
      );
      await _saveUserBestEffort(user);
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    }
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    if (!_useFirebase) {
      final user = UserEntity(
        id: 'usr_google_devops',
        name: 'Google DevOps Engineer',
        email: 'engineer@google.devopsflow.io',
        photoUrl: null,
        createdAt: DateTime(2026, 3, 1),
      );
      _currentLocalUser = user;
      _authController.add(user);
      return user;
    }

    try {
      final fb.UserCredential credential;
      if (kIsWeb) {
        // On web the Firebase-hosted popup flow is the supported path —
        // no google_sign_in client configuration required.
        credential = await _auth.signInWithPopup(fb.GoogleAuthProvider());
      } else {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) {
          throw Exception('Google sign-in was cancelled.');
        }
        final googleAuth = await googleUser.authentication;
        credential = await _auth.signInWithCredential(
          fb.GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          ),
        );
      }
      final fbUser = credential.user;
      if (fbUser == null) {
        throw Exception('Google sign-in failed. Please try again.');
      }
      final user = _mapFirebaseUser(fbUser);
      await _saveUserBestEffort(user);
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    } on PlatformException catch (e) {
      // google_sign_in native errors (e.g. missing SHA-1 on Android).
      throw Exception(
        'Google sign-in failed (${e.code}). If this is an Android build, '
        'make sure the SHA-1 fingerprint is registered in the '
        'Firebase console.',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (!_useFirebase) {
      // Password reset is intentionally a no-op while using local test data.
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    }
  }

  @override
  Future<void> signOut() async {
    if (_useFirebase) {
      try {
        // Best effort: clears the Google session so the account chooser
        // appears on the next Google sign-in.
        await GoogleSignIn().signOut();
      } catch (e) {
        debugPrint('[Auth] Google sign-out skipped: $e');
      }
      await _auth.signOut();
      return;
    }
    _currentLocalUser = null;
    _authController.add(null);
  }

  @override
  Future<void> updateUserProfile({
    String? name,
    String? photoUrl,
    String? preferredLanguage,
    String? preferredTheme,
  }) async {
    if (!_useFirebase) {
      if (_currentLocalUser != null) {
        _currentLocalUser = _currentLocalUser!.copyWith(
          name: name,
          photoUrl: photoUrl,
          preferredLanguage: preferredLanguage,
          preferredTheme: preferredTheme,
        );
        _localUsers[_currentLocalUser!.email] = _currentLocalUser!;
        _authController.add(_currentLocalUser);
      }
      return;
    }

    final fbUser = _auth.currentUser;
    if (fbUser == null) return;

    try {
      if (name != null && name.trim().isNotEmpty) {
        await fbUser.updateDisplayName(name.trim());
      }
      if (photoUrl != null && photoUrl.isNotEmpty) {
        await fbUser.updatePhotoURL(photoUrl);
      }
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    }

    await _saveUserBestEffort(
      UserEntity(
        id: fbUser.uid,
        name: (name != null && name.trim().isNotEmpty)
            ? name.trim()
            : _mapFirebaseUser(fbUser).name,
        email: fbUser.email ?? '',
        photoUrl: (photoUrl != null && photoUrl.isNotEmpty)
            ? photoUrl
            : fbUser.photoURL,
        preferredLanguage: preferredLanguage ?? 'en',
        preferredTheme: preferredTheme ?? 'dark',
        createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
      ),
    );
  }
}
