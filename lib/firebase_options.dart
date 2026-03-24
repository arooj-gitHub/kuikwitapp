import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web not configured');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS not configured');
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAwiWIfN_wxBxF0OvflT_cIElm8AYDl0pg',
    appId: '1:129277113909:android:7e5caa5df00911697da37c',
    messagingSenderId: '129277113909',
    projectId: 'kuikwit-app',
    storageBucket: 'kuikwit-app.firebasestorage.app',
  );
}