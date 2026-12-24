import 'package:cloud_firestore/cloud_firestore.dart';

/// Global PRO promotion stored in `app_config/promo`.
///
/// It only unlocks PRO features while it lasts; user documents and real
/// Google Play subscriptions are never modified.
class GlobalPromoConfig {
  const GlobalPromoConfig({
    this.enabled = false,
    this.startDate,
    this.endDate,
    this.bannerText = '',
  });

  static const disabled = GlobalPromoConfig();
  static const maxBannerLength = 120;

  final bool enabled;
  final DateTime? startDate;
  final DateTime? endDate;
  final String bannerText;

  bool get hasValidRange =>
      startDate != null && endDate != null && endDate!.isAfter(startDate!);

  /// True when [enabled] and [now] lies between [startDate] and [endDate]
  /// (both inclusive).
  bool isActiveAt(DateTime now) =>
      enabled &&
      hasValidRange &&
      !now.isBefore(startDate!) &&
      !now.isAfter(endDate!);

  /// Next moment when [isActiveAt] may flip, or null when it never will.
  DateTime? nextTransitionAfter(DateTime now) {
    if (!enabled || !hasValidRange) return null;
    if (now.isBefore(startDate!)) return startDate;
    if (!now.isAfter(endDate!)) {
      return endDate!.add(const Duration(milliseconds: 1));
    }
    return null;
  }

  GlobalPromoConfig copyWith({
    bool? enabled,
    DateTime? startDate,
    DateTime? endDate,
    String? bannerText,
  }) => GlobalPromoConfig(
    enabled: enabled ?? this.enabled,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    bannerText: bannerText ?? this.bannerText,
  );

  Map<String, dynamic> toMap() => {
    'enabled': enabled,
    'startDate': Timestamp.fromDate(startDate!),
    'endDate': Timestamp.fromDate(endDate!),
    'bannerText': bannerText.trim(),
  };

  /// Never throws: a missing or damaged document means "no promotion".
  factory GlobalPromoConfig.fromMap(Map<String, dynamic>? data) {
    if (data == null) return disabled;
    final banner = data['bannerText'];
    return GlobalPromoConfig(
      enabled: data['enabled'] == true,
      startDate: _date(data['startDate']),
      endDate: _date(data['endDate']),
      bannerText: banner is String ? banner.trim() : '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlobalPromoConfig &&
      other.enabled == enabled &&
      other.startDate == startDate &&
      other.endDate == endDate &&
      other.bannerText == bannerText;

  @override
  int get hashCode => Object.hash(enabled, startDate, endDate, bannerText);
}

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  return null;
}
