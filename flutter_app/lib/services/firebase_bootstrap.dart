import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseBootstrap {
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: kIsWeb
          ? const FirebaseOptions(
              apiKey: 'REEMPLAZAR',
              appId: 'REEMPLAZAR',
              messagingSenderId: 'REEMPLAZAR',
              projectId: 'REEMPLAZAR',
            )
          : null,
    );
  }
}
