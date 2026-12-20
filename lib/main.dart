import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

// Initializes Firebase and starts BorrowBox with the setup result.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const BorrowBoxApp(firebaseReady: true));
  } on FirebaseException catch (error) {
    runApp(BorrowBoxApp(firebaseReady: false, startupError: error.message));
  } catch (error) {
    runApp(BorrowBoxApp(firebaseReady: false, startupError: error.toString()));
  }
}
