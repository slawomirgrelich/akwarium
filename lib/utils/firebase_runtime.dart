import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

User? safeFirebaseCurrentUser([String? caller]) {
  try {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance.currentUser;
  } on Object catch (error, stackTrace) {
    debugPrint(
      '[Firebase runtime${caller == null ? '' : ':$caller'}] '
      'currentUser unavailable: $error',
    );
    debugPrintStack(stackTrace: stackTrace);
    return null;
  }
}

Stream<User?> safeFirebaseUserChanges([String? caller]) {
  try {
    if (Firebase.apps.isEmpty) return Stream<User?>.value(null);
    return FirebaseAuth.instance.userChanges();
  } on Object catch (error, stackTrace) {
    debugPrint(
      '[Firebase runtime${caller == null ? '' : ':$caller'}] '
      'userChanges unavailable: $error',
    );
    debugPrintStack(stackTrace: stackTrace);
    return Stream<User?>.error(error);
  }
}
