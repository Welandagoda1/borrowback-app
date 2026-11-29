import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for BorrowBack (project: borrowback-135).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyChJ2i73i4htt_qyzVtzEU7wXyhvZ8QFwg',
    appId: '1:966648308769:web:92766a4af898d714c02f60',
    messagingSenderId: '966648308769',
    projectId: 'borrowback-135',
    authDomain: 'borrowback-135.firebaseapp.com',
    storageBucket: 'borrowback-135.firebasestorage.app',
    measurementId: 'G-NC2CYT2PQ3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBxIoPOp8bMlhHpY3kSTXCebfZApEQdJKo',
    appId: '1:966648308769:android:52a1c2d6507df223c02f60',
    messagingSenderId: '966648308769',
    projectId: 'borrowback-135',
    storageBucket: 'borrowback-135.firebasestorage.app',
  );
}
