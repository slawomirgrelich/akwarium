import 'package:cloud_firestore/cloud_firestore.dart';

import '../l10n/app_localizations.dart';

/// Closed list of offer categories. Must stay identical to
/// `PARTNER_OFFER_TAGS` in functions/src/index.ts and the tag list in
/// firestore.rules (`partner_offers`).
const List<String> kPartnerOfferTags = [
  'root_tabs',
  'micro_fertilizer',
  'macro_fertilizer',
  'water_tests',
  'algae_control',
  'co2_accessories',
  'bacteria_starter',
  'water_conditioner',
];

const List<String> kPartnerOfferLocales = ['pl', 'en', 'de'];

const int kDefaultPartnerOfferPriority = 10;

/// Where a recommendation is shown (Analytics `source` parameter).
enum PartnerOfferSource {
  waterAdvisor('water_advisor'),
  aiScanner('ai_scanner'),
  fertilizerCalc('fertilizer_calc'),
  proBenefits('pro_benefits');

  const PartnerOfferSource(this.wireName);

  final String wireName;
}

String partnerOfferTagLabel(AppLocalizations l10n, String tag) =>
    switch (tag) {
      'root_tabs' => l10n.partnerTagRootTabs,
      'micro_fertilizer' => l10n.partnerTagMicroFertilizer,
      'macro_fertilizer' => l10n.partnerTagMacroFertilizer,
      'water_tests' => l10n.partnerTagWaterTests,
      'algae_control' => l10n.partnerTagAlgaeControl,
      'co2_accessories' => l10n.partnerTagCo2Accessories,
      'bacteria_starter' => l10n.partnerTagBacteriaStarter,
      'water_conditioner' => l10n.partnerTagWaterConditioner,
      _ => tag,
    };

/// Keeps at most [limit] unique tags from [kPartnerOfferTags] (mirrors the
/// backend `sanitizeRecommendedTags`).
List<String> sanitizePartnerOfferTags(Object? raw, {int limit = 2}) {
  if (raw is! List) return const [];
  final tags = <String>[];
  for (final item in raw) {
    if (item is! String) continue;
    final tag = item.trim().toLowerCase();
    if (!kPartnerOfferTags.contains(tag) || tags.contains(tag)) continue;
    tags.add(tag);
    if (tags.length >= limit) break;
  }
  return List.unmodifiable(tags);
}

/// Only `https://` links with a host are accepted (same as firestore.rules).
bool isValidPartnerOfferUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.contains(RegExp(r'\s'))) return false;
  final uri = Uri.tryParse(trimmed);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}

String normalizePartnerCouponCode(String value) => value.trim().toUpperCase();

/// One document of `partner_offers/{id}`: an affiliate link to physical
/// aquarium goods, optionally with a discount code for PRO users.
class PartnerOffer {
  const PartnerOffer({
    required this.id,
    required this.title,
    required this.partnerName,
    required this.url,
    required this.locale,
    required this.tags,
    this.subtitle,
    this.ctaLabel,
    this.proCouponCode,
    this.proDiscountLabel,
    this.priority = kDefaultPartnerOfferPriority,
    this.active = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String partnerName;
  final String url;
  final String? ctaLabel;
  final String locale;
  final List<String> tags;
  final String? proCouponCode;
  final String? proDiscountLabel;
  final int priority;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasProCoupon => proCouponCode != null;

  /// Usable in the app: complete, https link and at least one known tag.
  bool get isDisplayable =>
      title.isNotEmpty &&
      partnerName.isNotEmpty &&
      isValidPartnerOfferUrl(url) &&
      tags.isNotEmpty;

  factory PartnerOffer.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) => PartnerOffer.fromMap(snapshot.id, snapshot.data());

  /// Tolerates missing or mistyped fields (older or hand-edited documents).
  factory PartnerOffer.fromMap(String id, Map<String, dynamic>? data) {
    final map = data ?? const <String, dynamic>{};
    final locale = _text(map['locale'])?.toLowerCase();
    final coupon = _text(map['proCouponCode']);
    final priority = map['priority'];
    return PartnerOffer(
      id: id,
      title: _text(map['title']) ?? '',
      subtitle: _text(map['subtitle']),
      partnerName: _text(map['partnerName']) ?? '',
      url: _text(map['url']) ?? '',
      ctaLabel: _text(map['ctaLabel']),
      locale: kPartnerOfferLocales.contains(locale) ? locale! : 'pl',
      tags: sanitizePartnerOfferTags(
        map['tags'],
        limit: kPartnerOfferTags.length,
      ),
      proCouponCode: coupon == null ? null : normalizePartnerCouponCode(coupon),
      proDiscountLabel: _text(map['proDiscountLabel']),
      priority: priority is num
          ? priority.toInt()
          : kDefaultPartnerOfferPriority,
      active: map['active'] is bool ? map['active'] as bool : true,
      createdAt: _date(map['createdAt']),
      updatedAt: _date(map['updatedAt']),
    );
  }

  /// Fields written by the admin form (timestamps are added by the service).
  Map<String, dynamic> toMap() => {
    'title': title.trim(),
    'subtitle': _text(subtitle),
    'partnerName': partnerName.trim(),
    'url': url.trim(),
    'ctaLabel': _text(ctaLabel),
    'locale': locale,
    'tags': tags,
    'proCouponCode': _text(proCouponCode) == null
        ? null
        : normalizePartnerCouponCode(proCouponCode!),
    'proDiscountLabel': _text(proDiscountLabel),
    'priority': priority,
    'active': active,
  };

  PartnerOffer copyWith({String? id, bool? active}) => PartnerOffer(
    id: id ?? this.id,
    title: title,
    subtitle: subtitle,
    partnerName: partnerName,
    url: url,
    ctaLabel: ctaLabel,
    locale: locale,
    tags: tags,
    proCouponCode: proCouponCode,
    proDiscountLabel: proDiscountLabel,
    priority: priority,
    active: active ?? this.active,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

DateTime? _date(Object? value) => switch (value) {
  Timestamp() => value.toDate(),
  DateTime() => value,
  _ => null,
};
