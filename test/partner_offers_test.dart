import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/partner_offer.dart';
import 'package:akwarium/models/user_data_model.dart';
import 'package:akwarium/screens/admin_partner_offers_screen.dart';
import 'package:akwarium/services/partner_offers_service.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/widgets/recommended_products_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

PartnerOffer _offer(
  String id, {
  String locale = 'pl',
  List<String> tags = const ['micro_fertilizer'],
  int priority = 10,
  bool active = true,
  String? code,
  String url = 'https://shop.example/item',
}) => PartnerOffer(
  id: id,
  title: 'Offer $id',
  partnerName: 'Shop $id',
  url: url,
  locale: locale,
  tags: tags,
  priority: priority,
  active: active,
  proCouponCode: code,
);

Widget _app(Widget child, {bool pro = false}) =>
    ChangeNotifierProvider<ProAccessService>(
      create: (_) => pro
          ? ProAccessService(user: UserDataModel(uid: 'pro', isProUser: true))
          : ProAccessService(),
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

void main() {
  group('PartnerOffer.fromMap', () {
    test('falls back safely for incomplete or mistyped documents', () {
      final offer = PartnerOffer.fromMap('a', {
        'title': '  Mikro  ',
        'partnerName': 'Sklep',
        'url': 'https://shop.example',
        'locale': 'fr',
        'tags': ['micro_fertilizer', 'unknown', 42, 'micro_fertilizer'],
        'proCouponCode': ' akwa10 ',
        'priority': 'high',
        'active': 'yes',
      });
      expect(offer.title, 'Mikro');
      expect(offer.locale, 'pl');
      expect(offer.tags, ['micro_fertilizer']);
      expect(offer.proCouponCode, 'AKWA10');
      expect(offer.priority, kDefaultPartnerOfferPriority);
      expect(offer.active, isTrue);
      expect(offer.isDisplayable, isTrue);
    });

    test('null data produces a non-displayable offer instead of throwing', () {
      final offer = PartnerOffer.fromMap('empty', null);
      expect(offer.isDisplayable, isFalse);
      expect(offer.hasProCoupon, isFalse);
    });

    test('rejects non-https links', () {
      expect(isValidPartnerOfferUrl('http://shop.example'), isFalse);
      expect(isValidPartnerOfferUrl('https://shop example'), isFalse);
      expect(isValidPartnerOfferUrl('https://shop.example/x'), isTrue);
    });
  });

  group('PartnerOffersService selection', () {
    test('matches tags and locale, sorts by priority and limits to 2', () {
      final offers = [
        _offer('low', priority: 1),
        _offer('high', priority: 50),
        _offer('mid', priority: 20),
        _offer('en', locale: 'en', priority: 99),
        _offer('other', tags: const ['water_tests'], priority: 99),
        _offer('inactive', active: false, priority: 99),
        _offer('badUrl', url: 'http://x', priority: 99),
      ];
      final selected = PartnerOffersService.selectMatchingOffers(
        offers,
        tags: const ['micro_fertilizer'],
        locale: 'pl_PL',
      );
      expect(selected.map((offer) => offer.id), ['high', 'mid']);
    });

    test('no tags means no offers', () {
      expect(
        PartnerOffersService.selectMatchingOffers(
          [_offer('a')],
          tags: const [],
          locale: 'pl',
        ),
        isEmpty,
      );
    });

    test('other languages fall back to English, Polish does not', () {
      final offers = [_offer('en', locale: 'en')];
      expect(
        PartnerOffersService.selectMatchingOffers(
          offers,
          tags: const ['micro_fertilizer'],
          locale: 'de',
        ).map((offer) => offer.id),
        ['en'],
      );
      expect(
        PartnerOffersService.selectMatchingOffers(
          offers,
          tags: const ['micro_fertilizer'],
          locale: 'pl',
        ),
        isEmpty,
      );
    });

    test('analytics parameters use numbers for is_pro', () {
      final params = PartnerOfferAnalytics.clickParameters(
        offer: _offer('a'),
        tag: 'micro_fertilizer',
        source: PartnerOfferSource.waterAdvisor,
        isPro: true,
      );
      expect(params, {
        'offer_id': 'a',
        'partner_name': 'Shop a',
        'tag': 'micro_fertilizer',
        'source': 'water_advisor',
        'is_pro': 1,
      });
    });
  });

  group('RecommendedProductsSection', () {
    final logged = <Map<String, Object>>[];
    final launched = <Uri>[];
    final clipboard = <String>[];

    setUp(() {
      logged.clear();
      launched.clear();
      clipboard.clear();
      PartnerOfferAnalytics.logger = (params) async => logged.add(params);
      TestWidgetsFlutterBinding.ensureInitialized()
          .defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboard.add((call.arguments as Map)['text'] as String);
            }
            return null;
          });
    });

    tearDown(() {
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    Future<bool> launcher(Uri uri) async {
      launched.add(uri);
      return true;
    }

    testWidgets('renders nothing without tags or matching offers', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              RecommendedProductsSection(
                tags: const [],
                source: PartnerOfferSource.aiScanner,
                service: PartnerOffersService.fixed([_offer('a')]),
              ),
              RecommendedProductsSection(
                tags: const ['water_tests'],
                source: PartnerOfferSource.aiScanner,
                service: PartnerOffersService.fixed([_offer('a')]),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('recommendedProductsSection')), findsNothing);
      expect(find.byKey(const Key('partnerOffersDisclosure')), findsNothing);
    });

    testWidgets('PRO copies the code, then opens the shop', (tester) async {
      await tester.pumpWidget(
        _app(
          RecommendedProductsSection(
            tags: const ['micro_fertilizer'],
            source: PartnerOfferSource.waterAdvisor,
            service: PartnerOffersService.fixed([
              _offer('a', code: 'AKWA10', priority: 5),
              _offer('b', priority: 4),
              _offer('c', priority: 3),
            ]),
            launcher: launcher,
          ),
          pro: true,
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('partnerOffer_a')), findsOneWidget);
      expect(find.byKey(const Key('partnerOffer_b')), findsOneWidget);
      expect(find.byKey(const Key('partnerOffer_c')), findsNothing);
      expect(find.byKey(const Key('partnerOffersDisclosure')), findsOneWidget);
      expect(find.text('Kod PRO: AKWA10'), findsOneWidget);
      expect(find.byKey(const Key('partnerOfferProHook')), findsNothing);

      await tester.tap(find.byKey(const Key('partnerOfferCopyAndOpen')));
      await tester.pump();

      expect(clipboard, ['AKWA10']);
      expect(launched.single.toString(), 'https://shop.example/item');
      expect(find.textContaining('AKWA10'), findsWidgets);
      expect(logged.single['is_pro'], 1);
      expect(logged.single['source'], 'water_advisor');
    });

    testWidgets('Free opens the link without the code and sees the PRO hook', (
      tester,
    ) async {
      var upgradeTaps = 0;
      await tester.pumpWidget(
        _app(
          RecommendedProductsSection(
            tags: const ['micro_fertilizer'],
            source: PartnerOfferSource.aiScanner,
            service: PartnerOffersService.fixed([_offer('a', code: 'AKWA10')]),
            launcher: launcher,
            onUnlockPro: () => upgradeTaps++,
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('AKWA10'), findsNothing);
      expect(find.byKey(const Key('partnerOfferProHook')), findsOneWidget);

      await tester.tap(find.byKey(const Key('partnerOfferOpen')));
      await tester.pump();
      expect(clipboard, isEmpty);
      expect(launched, hasLength(1));
      expect(logged.single['is_pro'], 0);

      await tester.tap(find.byKey(const Key('partnerOfferProHook')));
      expect(upgradeTaps, 1);
    });
  });

  testWidgets('admin form validates fields and previews Free and PRO cards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<ProAccessService>(
        create: (_) => ProAccessService(),
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdminPartnerOfferFormScreen(
            service: PartnerOffersService.fixed(const []),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('adminPartnerOfferUrl')),
      'http://shop',
    );
    await tester.tap(find.byKey(const Key('adminPartnerOfferSave')));
    await tester.pump();
    expect(find.text('Pole wymagane.'), findsNWidgets(2));
    expect(find.textContaining('https://'), findsWidgets);
    expect(find.byKey(const Key('adminPartnerOfferTagsError')), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('adminPartnerOfferTag_water_tests')),
    );
    await tester.enterText(
      find.byKey(const Key('adminPartnerOfferCoupon')),
      ' akwa5 ',
    );
    await tester.pump();
    expect(find.byKey(const Key('adminPartnerOfferTagsError')), findsNothing);
    expect(find.text('Kod PRO: AKWA5'), findsOneWidget);
    expect(find.byKey(const Key('partnerOfferProHook')), findsOneWidget);
  });
}
