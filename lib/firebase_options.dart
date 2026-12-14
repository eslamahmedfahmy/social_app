// Firebase configuration for this app.
//
// The web entry is the "social_app web" app registered in the same Firebase
// project the Android build already uses (social-app-1c9ec, see
// android/app/google-services.json). It exists so the web build can boot and
// so the README screenshots can be taken from a real web build.
//
// The mobile platforms keep using their own config files
// (android/app/google-services.json, ios/Runner/GoogleService-Info.plist), so
// main.dart only passes these options on web.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get web => const FirebaseOptions(
        apiKey: 'AIzaSyAeDY_Nowji2lRjoDHrk_m6rTepKDHkREA',
        appId: '1:198108598939:web:0df39a30a061a7166e2c3e',
        messagingSenderId: '198108598939',
        projectId: 'social-app-1c9ec',
        authDomain: 'social-app-1c9ec.firebaseapp.com',
        storageBucket: 'social-app-1c9ec.firebasestorage.app',
      );
}
