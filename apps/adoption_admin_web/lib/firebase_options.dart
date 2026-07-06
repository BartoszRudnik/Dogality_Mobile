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
    apiKey: 'AIzaSyC61AyBlQ8O6UPvY67S5SMkQLWp0NBRBNE',
    appId: '1:418419444490:web:4fcf85b99e4c946efa08f3',
    messagingSenderId: '418419444490',
    projectId: 'dogality-2c71d',
    authDomain: 'dogality-2c71d.firebaseapp.com',
    storageBucket: 'dogality-2c71d.firebasestorage.app',
    measurementId: 'G-916YTEGCBR',
  );
}
