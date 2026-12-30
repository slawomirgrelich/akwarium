import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/screens/login_screen.dart';
import 'package:akwarium/services/auth_service.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/services/pro_store_gateway.dart';
import 'package:akwarium/utils/legal_links.dart';
import 'package:akwarium/widgets/account_legal_section.dart';

Widget _app(Widget home, {Map<String, WidgetBuilder> routes = const {}}) =>
    MaterialApp(
      locale: const Locale('pl'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routes: routes,
      home: home,
    );

void main() {
  group('App Store platform setup', () {
    test('iOS Google Sign-In falls back to the GoogleService-Info client', () {
      final googleSignIn = AuthService.googleSignInForPlatform(
        TargetPlatform.iOS,
      );
      expect(googleSignIn.clientId, AuthService.defaultGoogleIosClientId);
      expect(
        AuthService.googleSignInForPlatform(TargetPlatform.android).clientId,
        isNull,
      );
    });

    test('Sign in with Apple and store purchases cover iOS and Android', () {
      expect(
        AuthService.isAppleSignInAvailable(platform: TargetPlatform.iOS),
        isTrue,
      );
      expect(
        AuthService.isAppleSignInAvailable(platform: TargetPlatform.android),
        isFalse,
      );
      for (final (platform, supported) in [
        (TargetPlatform.android, true),
        (TargetPlatform.iOS, true),
        (TargetPlatform.windows, false),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        try {
          expect(isProStorePlatformSupported(), supported, reason: '$platform');
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      }
    });

    test('App Store verification rejects missing transaction data', () {
      final service = ProAccessService();
      addTearDown(service.dispose);
      expect(
        () => service.verifyAppStorePurchase(
          productId: 'akwarysta_pro_monthly',
          transactionId: 'not-a-number',
          signedTransaction: 'receipt-data',
        ),
        throwsA(anyOf(isA<StateError>(), isA<ArgumentError>())),
      );
    });
  });

  testWidgets('Apple button is shown on iOS only', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const LoginScreen()));
    await tester.pumpAndSettle();
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    expect(
      find.byKey(const Key('appleSignInButton')),
      isIOS ? findsOneWidget : findsNothing,
    );
    if (isIOS) expect(find.text('Zaloguj się przez Apple'), findsOneWidget);
    expect(find.text('Zaloguj się przez Google'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Apple button is hidden on Android', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appleSignInButton')), findsNothing);
    expect(find.text('Zaloguj się przez Google'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  group('AccountLegalSection', () {
    late List<Uri> opened;

    setUp(() {
      opened = [];
      LegalLinks.launcherOverride = (uri) async {
        opened.add(uri);
        return true;
      };
    });
    tearDown(() => LegalLinks.launcherOverride = null);

    Future<void> pump(
      WidgetTester tester,
      Future<void> Function() deleteAccount,
    ) async {
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SingleChildScrollView(
              child: AccountLegalSection(deleteAccount: deleteAccount),
            ),
          ),
          routes: {'/login': (_) => const Scaffold(body: Text('login-route'))},
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens privacy policy, EULA and support links', (tester) async {
      await pump(tester, () async {});
      expect(
        LegalLinks.privacyPolicy.toString(),
        'https://slawomirgrelich.github.io/akwarium1/',
      );
      expect(
        LegalLinks.termsOfUse.toString(),
        'https://slawomirgrelich.github.io/akwarium1/#eula',
      );
      expect(
        LegalLinks.support.toString(),
        'https://slawomirgrelich.github.io/akwarium1/#support',
      );
      await tester.tap(find.byKey(const Key('profilePrivacyPolicyTile')));
      await tester.tap(find.byKey(const Key('profileTermsOfUseTile')));
      await tester.tap(find.byKey(const Key('profileSupportFaqTile')));
      await tester.pump();
      expect(opened, [
        LegalLinks.privacyPolicy,
        LegalLinks.termsOfUse,
        LegalLinks.support,
      ]);
    });

    testWidgets('cancelling the dialog keeps the account', (tester) async {
      var calls = 0;
      await pump(tester, () async => calls++);
      await tester.tap(find.byKey(const Key('profileDeleteAccountTile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('deleteAccountDialog')), findsOneWidget);
      expect(find.textContaining('nie anuluje subskrypcji'), findsOneWidget);

      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(find.text('login-route'), findsNothing);
    });

    testWidgets('confirmed deletion signs out to the login screen', (
      tester,
    ) async {
      var calls = 0;
      await pump(tester, () async => calls++);
      await tester.tap(find.byKey(const Key('profileDeleteAccountTile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deleteAccountConfirmButton')));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('login-route'), findsOneWidget);
    });

    testWidgets('failed deletion stays on screen and shows an error', (
      tester,
    ) async {
      await pump(tester, () async => throw StateError('offline'));
      await tester.tap(find.byKey(const Key('profileDeleteAccountTile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deleteAccountConfirmButton')));
      await tester.pumpAndSettle();
      expect(find.text('login-route'), findsNothing);
      expect(
        find.text('Nie udało się usunąć konta. Spróbuj ponownie później.'),
        findsOneWidget,
      );
      expect(
        find.text('Trwale usuń konto i wszystkie zapisane dane'),
        findsOneWidget,
      );
    });
  });
}
