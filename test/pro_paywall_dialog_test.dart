import 'package:akwarium/models/paywall_telemetry_models.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/widgets/pro_paywall_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('opens PRO safely when no store plugin is registered', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      final proAccess = ProAccessService();
      addTearDown(proAccess.dispose);
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProAccessService>.value(
          value: proAccess,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('pl'),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => ProPaywallDialog.show(
                    context,
                    source: PaywallSource.other,
                  ),
                  child: const Text('Otwórz PRO'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Otwórz PRO'));
      await tester.pumpAndSettle();

      expect(find.byType(ProPaywallDialog), findsOneWidget);
      expect(find.text('Miesięczny'), findsOneWidget);
      expect(find.text('Roczny'), findsWidgets);
      expect(find.text('Na zawsze'), findsOneWidget);
      expect(find.text('16,99 zł'), findsOneWidget);
      expect(find.text('149,99 zł'), findsOneWidget);
      expect(
        find.text('Jednorazowy zakup bez odnawiania subskrypcji.'),
        findsOneWidget,
      );
      expect(find.text('249,99 zł'), findsOneWidget);
      expect(
        find.text('Sklep jest niedostępny. Spróbuj ponownie później.'),
        findsOneWidget,
      );
      final restore = find.byKey(const Key('proRestoreButton'));
      await tester.ensureVisible(restore);
      expect(tester.widget<ButtonStyleButton>(restore).onPressed, isNull);
      expect(
        find.byKey(const Key('proRestoreUnavailableHint')),
        findsOneWidget,
      );
      final disclosure = find.byKey(const Key('proAutoRenewDisclosure'));
      await tester.ensureVisible(disclosure);
      expect(
        tester.widget<Text>(disclosure).data,
        contains('odnawiane automatycznie'),
      );
      expect(find.byKey(const Key('legalPrivacyPolicyLink')), findsOneWidget);
      expect(find.byKey(const Key('legalTermsOfUseLink')), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
