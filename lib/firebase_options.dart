// File generated for DevOpsFlow Firebase configuration template.
// Replace placeholder values with your Firebase Project credentials if configuring via FlutterFire CLI.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC6HE1XpTMsy4ObvjGWd0cbEKfBSbUQk9w',
    appId: '1:579867162184:web:dcefdfb67541ccf2e18a7d',
    messagingSenderId: '579867162184',
    projectId: 'devopsflow-9ab3d',
    authDomain: 'devopsflow-9ab3d.firebaseapp.com',
    storageBucket: 'devopsflow-9ab3d.firebasestorage.app',
    measurementId: 'G-W1E4L6HX68',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAKXDGYyzPSmLXrbgnTiJYHt6MHLZFmd-4',
    appId: '1:579867162184:android:42a7681dddfe53f1e18a7d',
    messagingSenderId: '579867162184',
    projectId: 'devopsflow-9ab3d',
    storageBucket: 'devopsflow-9ab3d.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBI_hb7wHjV0cFLSkTeJv7gVC38g6b0si8',
    appId: '1:579867162184:ios:512d0f01cd9ba7e8e18a7d',
    messagingSenderId: '579867162184',
    projectId: 'devopsflow-9ab3d',
    storageBucket: 'devopsflow-9ab3d.firebasestorage.app',
    iosBundleId: 'com.example.devopsflow',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBI_hb7wHjV0cFLSkTeJv7gVC38g6b0si8',
    appId: '1:579867162184:ios:512d0f01cd9ba7e8e18a7d',
    messagingSenderId: '579867162184',
    projectId: 'devopsflow-9ab3d',
    storageBucket: 'devopsflow-9ab3d.firebasestorage.app',
    iosBundleId: 'com.example.devopsflow',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC6HE1XpTMsy4ObvjGWd0cbEKfBSbUQk9w',
    appId: '1:579867162184:web:44d4ca427681506ae18a7d',
    messagingSenderId: '579867162184',
    projectId: 'devopsflow-9ab3d',
    authDomain: 'devopsflow-9ab3d.firebaseapp.com',
    storageBucket: 'devopsflow-9ab3d.firebasestorage.app',
    measurementId: 'G-4QHDWR12E0',
  );
}
