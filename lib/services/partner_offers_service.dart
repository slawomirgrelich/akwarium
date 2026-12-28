import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/partner_offer.dart';

/// Reads (all signed-in users) and manages (admins) `partner_offers`.
/// Every read path degrades to an empty list, so a missing collection,
/// undeployed rules or no network simply hide the recommendations.
class PartnerOffersService {
  PartnerOffersService({FirebaseFirestore? firestore})
    : _firestore = firestore,
      _fixedOffers = null;

  /// In-memory catalogue (tests, admin previews).
  PartnerOffersService.fixed(List<PartnerOffer> offers)
    : _firestore = null,
      _fixedOffers = List.unmodifiable(offers);

  static const collection = 'partner_offers';
  static const _readTimeout = Duration(seconds: 8);

  /// Shared default; tests may replace it.
  static PartnerOffersService instance = PartnerOffersService();

  final FirebaseFirestore? _firestore;
  final List<PartnerOffer>? _fixedOffers;

  FirebaseFirestore? _resolveFirestore() {
    final injected = _firestore;
    if (injected != null) return injected;
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseFirestore.instance;
    } on Object {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> _collection(
    FirebaseFirestore firestore,
  ) => firestore.collection(collection);

  Stream<List<PartnerOffer>> _watchActive() {
    final fixed = _fixedOffers;
    if (fixed != null) {
      return Stream.value(fixed.where((offer) => offer.active).toList());
    }
    final firestore = _resolveFirestore();
    if (firestore == null) return Stream.value(const []);
    return _collection(firestore)
        .where('active', isEqualTo: true)
        .limit(200)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(PartnerOffer.fromFirestore)
              .toList(growable: false),
        )
        .handleError((Object error) {
          debugPrint('Partner offers unavailable: ${error.runtimeType}');
        });
  }

  Stream<List<PartnerOffer>> watchActiveOffers({required String locale}) =>
      _watchActive().map((offers) => offersForLocale(offers, locale));

  Stream<List<PartnerOffer>> watchMatchingOffers({
    required List<String> tags,
    required String locale,
    int limit = 2,
  }) {
    if (tags.isEmpty) return Stream.value(const []);
    return _watchActive().map(
      (offers) => selectMatchingOffers(
        offers,
        tags: tags,
        locale: locale,
        limit: limit,
      ),
    );
  }

  Future<List<PartnerOffer>> getMatchingOffers({
    required List<String> tags,
    required String locale,
    int limit = 2,
  }) async {
    try {
      return await watchMatchingOffers(
        tags: tags,
        locale: locale,
        limit: limit,
      ).first.timeout(_readTimeout);
    } on Object {
      return const [];
    }
  }

  /// Active offers with a PRO discount code (PRO benefits section).
  Stream<List<PartnerOffer>> watchActiveProCoupons({required String locale}) =>
      _watchActive().map(
        (offers) => selectProCoupons(offers, locale: locale),
      );

  // --- Admin -------------------------------------------------------------

  Stream<List<PartnerOffer>> watchAllOffers() {
    final fixed = _fixedOffers;
    if (fixed != null) return Stream.value(sortOffers(fixed));
    final firestore = _resolveFirestore();
    if (firestore == null) return Stream.value(const []);
    return _collection(firestore)
        .limit(500)
        .snapshots()
        .map(
          (snapshot) =>
              sortOffers(snapshot.docs.map(PartnerOffer.fromFirestore)),
        );
  }

  /// Creates (empty [PartnerOffer.id]) or updates an offer; returns its id.
  Future<String> saveOffer(PartnerOffer offer) async {
    validateOffer(offer);
    final firestore = _requireFirestore();
    final now = FieldValue.serverTimestamp();
    if (offer.id.isEmpty) {
      final reference = _collection(firestore).doc();
      await reference.set({
        ...offer.toMap(),
        'createdAt': now,
        'updatedAt': now,
      });
      return reference.id;
    }
    await _collection(firestore).doc(offer.id).set({
      ...offer.toMap(),
      'updatedAt': now,
    }, SetOptions(merge: true));
    return offer.id;
  }

  Future<void> toggleActive(String id, bool active) =>
      _collection(_requireFirestore()).doc(id).update({
        'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteOffer(String id) =>
      _collection(_requireFirestore()).doc(id).delete();

  FirebaseFirestore _requireFirestore() {
    final firestore = _resolveFirestore();
    if (firestore == null) {
      throw StateError('Firestore is not available.');
    }
    return firestore;
  }

  // --- Pure selection logic ---------------------------------------------

  static void validateOffer(PartnerOffer offer) {
    if (offer.title.trim().isEmpty || offer.partnerName.trim().isEmpty) {
      throw ArgumentError('Title and partner name are required.');
    }
    if (!isValidPartnerOfferUrl(offer.url)) {
      throw ArgumentError('The offer URL must start with https://.');
    }
    if (!kPartnerOfferLocales.contains(offer.locale)) {
      throw ArgumentError('Unsupported locale: ${offer.locale}.');
    }
    if (offer.tags.isEmpty ||
        offer.tags.any((tag) => !kPartnerOfferTags.contains(tag))) {
      throw ArgumentError('Pick at least one known tag.');
    }
  }

  /// `pl_PL` / `en-US` → `pl` / `en`.
  static String languageOf(String locale) =>
      locale.split(RegExp('[-_]')).first.toLowerCase();

  /// Highest priority first, then alphabetically for a stable order.
  static List<PartnerOffer> sortOffers(Iterable<PartnerOffer> offers) =>
      [...offers]..sort((first, second) {
        final byPriority = second.priority.compareTo(first.priority);
        return byPriority != 0
            ? byPriority
            : first.title.toLowerCase().compareTo(second.title.toLowerCase());
      });

  /// Active, displayable offers in the user's language. Languages other than
  /// Polish fall back to English offers when none exist in that language.
  static List<PartnerOffer> offersForLocale(
    Iterable<PartnerOffer> offers,
    String locale,
  ) => _selectWithFallback(offers, locale, (_) => true);

  static List<PartnerOffer> selectMatchingOffers(
    Iterable<PartnerOffer> offers, {
    required List<String> tags,
    required String locale,
    int limit = 2,
  }) {
    final wanted = tags.toSet();
    if (wanted.isEmpty || limit <= 0) return const [];
    return _selectWithFallback(
      offers,
      locale,
      (offer) => offer.tags.any(wanted.contains),
    ).take(limit).toList(growable: false);
  }

  static List<PartnerOffer> selectProCoupons(
    Iterable<PartnerOffer> offers, {
    required String locale,
  }) => _selectWithFallback(offers, locale, (offer) => offer.hasProCoupon);

  static List<PartnerOffer> _selectWithFallback(
    Iterable<PartnerOffer> offers,
    String locale,
    bool Function(PartnerOffer offer) matches,
  ) {
    final language = languageOf(locale);
    final usable = offers
        .where((offer) => offer.active && offer.isDisplayable && matches(offer))
        .toList(growable: false);
    var selected = usable.where((offer) => offer.locale == language);
    if (selected.isEmpty && language != 'pl' && language != 'en') {
      selected = usable.where((offer) => offer.locale == 'en');
    }
    return sortOffers(selected);
  }

  /// Tag reported for a click: the first requested tag the offer covers.
  static String primaryTag(PartnerOffer offer, List<String> requestedTags) {
    for (final tag in requestedTags) {
      if (offer.tags.contains(tag)) return tag;
    }
    return offer.tags.isEmpty ? '' : offer.tags.first;
  }
}

typedef PartnerOfferClickLogger =
    Future<void> Function(Map<String, Object> parameters);

/// `partner_offer_click` via the already bundled Firebase Analytics.
/// Fire-and-forget: failures are swallowed and never block opening a link.
class PartnerOfferAnalytics {
  PartnerOfferAnalytics._();

  static const eventName = 'partner_offer_click';

  /// Replaceable in tests.
  static PartnerOfferClickLogger logger = _logToFirebase;

  static Map<String, Object> clickParameters({
    required PartnerOffer offer,
    required String tag,
    required PartnerOfferSource source,
    required bool isPro,
  }) => {
    'offer_id': _limit(offer.id),
    'partner_name': _limit(offer.partnerName),
    'tag': _limit(tag),
    'source': source.wireName,
    // Analytics parameters accept strings and numbers only.
    'is_pro': isPro ? 1 : 0,
  };

  static Future<void> logClick({
    required PartnerOffer offer,
    required String tag,
    required PartnerOfferSource source,
    required bool isPro,
  }) async {
    try {
      await logger(
        clickParameters(offer: offer, tag: tag, source: source, isPro: isPro),
      );
    } on Object catch (error) {
      debugPrint('partner_offer_click not logged: ${error.runtimeType}');
    }
  }

  static Future<void> _logToFirebase(Map<String, Object> parameters) async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAnalytics.instance.logEvent(
      name: eventName,
      parameters: parameters,
    );
  }

  static String _limit(String value) =>
      value.length <= 100 ? value : value.substring(0, 100);
}
