import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Boots Firebase when the current platform supports it.
///
/// Platforms without a Firebase implementation (Windows/Linux desktop) or
/// any initialization failure fall back gracefully: [isInitialized] stays
/// `false` and the app keeps running on the built-in demo data.
class FirebaseService {
  static bool _isInitialized = false;
  static bool get isInitialized => _isInitialized;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
      debugPrint(
        '[FirebaseService] Firebase initialized '
        '(project: ${DefaultFirebaseOptions.currentPlatform.projectId})',
      );
    } catch (e) {
      _isInitialized = false;
      debugPrint(
        '[FirebaseService] Firebase unavailable on this platform ($e). '
        'Falling back to local demo data.',
      );
    }
  }
}
