import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
    
/// Default [FirebaseOptions] for use with your Firebase apps.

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
    apiKey: 'AIzaSyDx37-u2kG2WFdyrDTbVFFJWuja4g0cDuA',
    appId: '1:613541533691:web:97ce8bd12321235936dd5e',
    messagingSenderId: '613541533691',
    projectId: 'asistec2-15596',
    authDomain: 'asistec2-15596.firebaseapp.com',
    storageBucket: 'asistec2-15596.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBmybwUdzSS-VrnQh0ROpQYRyVxBJssc7g',
    appId: '1:613541533691:android:47ca55dcb16afcc036dd5e',
    messagingSenderId: '613541533691',
    projectId: 'asistec2-15596',
    storageBucket: 'asistec2-15596.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAgf0V17yYo0Z4aWi8Ty4VavnW6Lduf2r4',
    appId: '1:613541533691:ios:d71576aaa97ce89636dd5e',
    messagingSenderId: '613541533691',
    projectId: 'asistec2-15596',
    storageBucket: 'asistec2-15596.firebasestorage.app',
    iosBundleId: 'com.example.asistec',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAgf0V17yYo0Z4aWi8Ty4VavnW6Lduf2r4',
    appId: '1:613541533691:ios:d71576aaa97ce89636dd5e',
    messagingSenderId: '613541533691',
    projectId: 'asistec2-15596',
    storageBucket: 'asistec2-15596.firebasestorage.app',
    iosBundleId: 'com.example.asistec',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDx37-u2kG2WFdyrDTbVFFJWuja4g0cDuA',
    appId: '1:613541533691:web:c57dc56a1c9bdf1236dd5e',
    messagingSenderId: '613541533691',
    projectId: 'asistec2-15596',
    authDomain: 'asistec2-15596.firebaseapp.com',
    storageBucket: 'asistec2-15596.firebasestorage.app',
  );

}