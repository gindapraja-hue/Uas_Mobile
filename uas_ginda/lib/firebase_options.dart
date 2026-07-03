// File ini berisi konfigurasi Firebase untuk project "uas-ginda".
// Diisi manual dari Firebase Console > Project Settings > Your apps > Web app.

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions belum dikonfigurasi untuk platform ini.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBvZL0tA7LQxL4FHXqE6wXtQaMUHAp02Ho',
    appId: '1:197527192519:web:9c1eaf5943b1e532e5cfe2',
    messagingSenderId: '197527192519',
    projectId: 'uas-ginda',
    authDomain: 'uas-ginda.firebaseapp.com',
    storageBucket: 'uas-ginda.firebasestorage.app',
    measurementId: 'G-BY6F7SRECR',
  );

  // ⚠️ Belum diisi - hanya perlu jika nanti pindah ke Android/iOS.
  // Generate via: flutterfire configure (centang android/ios) atau
  // ambil dari Firebase Console > Add app > Android/iOS.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'GANTI_DENGAN_API_KEY_ANDROID_ANDA',
    appId: 'GANTI_DENGAN_APP_ID_ANDROID_ANDA',
    messagingSenderId: '197527192519',
    projectId: 'uas-ginda',
    storageBucket: 'uas-ginda.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'GANTI_DENGAN_API_KEY_IOS_ANDA',
    appId: 'GANTI_DENGAN_APP_ID_IOS_ANDA',
    messagingSenderId: '197527192519',
    projectId: 'uas-ginda',
    storageBucket: 'uas-ginda.firebasestorage.app',
    iosBundleId: 'com.example.utsGinda',
  );
}