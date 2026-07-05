import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb) {
      throw UnsupportedError('This admin app is configured only for web.');
    }

    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'PUT_WEB_API_KEY_HERE',
    appId: 'PUT_WEB_APP_ID_HERE',
    messagingSenderId: '418419444490',
    projectId: 'dogality-2c71d',
    authDomain: 'dogality-2c71d.firebaseapp.com',
    storageBucket: 'dogality-2c71d.firebasestorage.app',
  );
}
