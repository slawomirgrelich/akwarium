import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({
    required this.authenticatedScreen,
    this.authStateChanges,
    this.initialUser,
    super.key,
  });

  final Widget authenticatedScreen;
  final Stream<User?>? authStateChanges;
  final User? initialUser;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStateChanges ?? FirebaseAuth.instance.authStateChanges(),
      initialData: authStateChanges == null
          ? initialUser ?? FirebaseAuth.instance.currentUser
          : initialUser,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const LoginScreen();
        }

        if (snapshot.hasData && snapshot.data != null) {
          return authenticatedScreen;
        }

        return const LoginScreen();
      },
    );
  }
}
