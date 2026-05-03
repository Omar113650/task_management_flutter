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
    apiKey: 'AIzaSyClfK68BglKOqGWnSNjtWo8PQncMI90UI0',
    appId: '1:654585260888:web:2e3c8d3550100e26fb132d',
    messagingSenderId: '654585260888',
    projectId: 'task-managment-a4ed2',
    authDomain: 'task-managment-a4ed2.firebaseapp.com',
    storageBucket: 'task-managment-a4ed2.firebasestorage.app',
    measurementId: 'G-5YJ16YT8HS',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAkUGwKK6T0tH0YPqQMQEbe6TX3z7yA6U0',
    appId: '1:654585260888:android:d77b068f8b3d4d3afb132d',
    messagingSenderId: '654585260888',
    projectId: 'task-managment-a4ed2',
    storageBucket: 'task-managment-a4ed2.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDO4yB3nDRbOvXLcT51IuWKtusJ7el1Z5A',
    appId: '1:654585260888:ios:9edb54687b0c0667fb132d',
    messagingSenderId: '654585260888',
    projectId: 'task-managment-a4ed2',
    storageBucket: 'task-managment-a4ed2.firebasestorage.app',
    iosClientId: '654585260888-mu7hifngceqgpjc5q9aafi3kf3b6qsc7.apps.googleusercontent.com',
    iosBundleId: 'com.example.taskMangement',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDO4yB3nDRbOvXLcT51IuWKtusJ7el1Z5A',
    appId: '1:654585260888:ios:9edb54687b0c0667fb132d',
    messagingSenderId: '654585260888',
    projectId: 'task-managment-a4ed2',
    storageBucket: 'task-managment-a4ed2.firebasestorage.app',
    iosClientId: '654585260888-mu7hifngceqgpjc5q9aafi3kf3b6qsc7.apps.googleusercontent.com',
    iosBundleId: 'com.example.taskMangement',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyClfK68BglKOqGWnSNjtWo8PQncMI90UI0',
    appId: '1:654585260888:web:ed1d50603f56dd46fb132d',
    messagingSenderId: '654585260888',
    projectId: 'task-managment-a4ed2',
    authDomain: 'task-managment-a4ed2.firebaseapp.com',
    storageBucket: 'task-managment-a4ed2.firebasestorage.app',
    measurementId: 'G-XQWFJ5BTQT',
  );
}
