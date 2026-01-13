// This file needs to be generated using FlutterFire CLI
// Run: flutterfire configure
// 
// For now, this is a placeholder. You MUST run the flutterfire configure command
// to generate the proper configuration for your Firebase project.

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
    apiKey: 'AIzaSyA0paquKJiODVoG9tZ8RVS6vHijdyVN89A',
    appId: '1:1019127438874:android:c479f281348360684cfba3',
    messagingSenderId: '1019127438874',
    projectId: 'quotes-3e72a',
    authDomain: 'quotes-3e72a.firebaseapp.com',
    storageBucket: 'quotes-3e72a.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA0paquKJiODVoG9tZ8RVS6vHijdyVN89A',
    appId: '1:1019127438874:android:c479f281348360684cfba3',
    messagingSenderId: '1019127438874',
    projectId: 'quotes-3e72a',
    storageBucket: 'quotes-3e72a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA0paquKJiODVoG9tZ8RVS6vHijdyVN89A',
    appId: '1:1019127438874:android:c479f281348360684cfba3',
    messagingSenderId: '1019127438874',
    projectId: 'quotes-3e72a',
    storageBucket: 'quotes-3e72a.firebasestorage.app',
    iosBundleId: 'com.quotesapp.quotes_app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA0paquKJiODVoG9tZ8RVS6vHijdyVN89A',
    appId: '1:1019127438874:android:c479f281348360684cfba3',
    messagingSenderId: '1019127438874',
    projectId: 'quotes-3e72a',
    storageBucket: 'quotes-3e72a.firebasestorage.app',
    iosBundleId: 'com.quotesapp.quotes_app',
  );
}
