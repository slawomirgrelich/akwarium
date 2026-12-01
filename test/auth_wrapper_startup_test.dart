import 'dart:async';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/screens/auth_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('auth wrapper does not block on a silent auth stream', (
    tester,
  ) async {
    final authController = StreamController<User?>();
    addTearDown(authController.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AuthWrapper(
          authStateChanges: authController.stream,
          initialUser: null,
          authenticatedScreen: const Scaffold(body: Text('authenticated')),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('authenticated'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Form), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
