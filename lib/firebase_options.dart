import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for ios.');
      case TargetPlatform.macOS:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for macos.');
      case TargetPlatform.windows:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for windows.');
      case TargetPlatform.linux:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for linux.');
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBGOKXdZEbdmMUg-dcgBBj574LWJBrTUN0',
    appId: '1:452676271764:web:REQUIRED_FOR_WEB',
    messagingSenderId: '452676271764',
    projectId: 'golden-weaves',
    authDomain: 'golden-weaves.firebaseapp.com',
    storageBucket: 'golden-weaves.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBGOKXdZEbdmMUg-dcgBBj574LWJBrTUN0',
    appId: '1:452676271764:android:b1d7df04c66d6ccf12fe81',
    messagingSenderId: '452676271764',
    projectId: 'golden-weaves',
    storageBucket: 'golden-weaves.firebasestorage.app',
  );
}
