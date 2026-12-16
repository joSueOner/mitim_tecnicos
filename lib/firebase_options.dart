// Opciones Firebase del proyecto mitim-p.
// Package/bundle: com.mitim.proveedor (misma app en Play Store / App Store).
// ignore_for_file: lines_longer_than_80_chars

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions no está configurado para web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no soporta esta plataforma.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAPA4HZVRuX1i99JBGKpLYMuvIASleo9-c',
    appId: '1:226037024565:android:557dd3fe798545c7c36e7c',
    messagingSenderId: '226037024565',
    projectId: 'mitim-p',
    databaseURL: 'https://mitim-p-default-rtdb.firebaseio.com',
    storageBucket: 'mitim-p.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDUPzZmI1mxW9F272H0L8NsPwRvLONhDLM',
    appId: '1:226037024565:ios:b54c258d9ca68817c36e7c',
    messagingSenderId: '226037024565',
    projectId: 'mitim-p',
    databaseURL: 'https://mitim-p-default-rtdb.firebaseio.com',
    storageBucket: 'mitim-p.appspot.com',
    androidClientId:
        '226037024565-1gg90iao3mr0l3k1e4981hjkne37opdo.apps.googleusercontent.com',
    iosClientId:
        '226037024565-2sa8gevhpu795uhubd1esjtd8huntau4.apps.googleusercontent.com',
    iosBundleId: 'com.mitim.proveedor',
  );
}
