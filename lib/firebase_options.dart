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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyDhQkCxjK1p2mN8vL5qR7sT9uW0xY1zAbC',
    appId: '1:645003697537:web:a1b2c3d4e5f6g7h8i9j0k1',
    messagingSenderId: '645003697537',
    projectId: 'find-app-bd8a8',
    authDomain: 'find-app-bd8a8.firebaseapp.com',
    storageBucket: 'find-app-bd8a8.appspot.com',
    measurementId: 'G-ABCDEFGHIJ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAXK4_Xq3GbXpd-7x68DSEKKCvM6RrubeQ',
    appId: '1:645003697537:android:a81c691a26a7788cd55c80',
    messagingSenderId: '645003697537',
    projectId: 'find-app-bd8a8',
    storageBucket: 'find-app-bd8a8.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDhQkCxjK1p2mN8vL5qR7sT9uW0xY1zAbC',
    appId: '1:645003697537:ios:a1b2c3d4e5f6g7h8i9j0k1',
    messagingSenderId: '645003697537',
    projectId: 'find-app-bd8a8',
    storageBucket: 'find-app-bd8a8.appspot.com',
    iosBundleId: 'com.example.findApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDhQkCxjK1p2mN8vL5qR7sT9uW0xY1zAbC',
    appId: '1:645003697537:macos:a1b2c3d4e5f6g7h8i9j0k1',
    messagingSenderId: '645003697537',
    projectId: 'find-app-bd8a8',
    storageBucket: 'find-app-bd8a8.appspot.com',
    iosBundleId: 'com.example.findApp',
  );
}
