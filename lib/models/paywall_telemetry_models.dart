/// Pure helpers for lightweight paywall telemetry (no analytics SDK).
/// Daily aggregates live in `telemetry_paywall_daily/{YYYY-MM-DD}` (UTC day).
library;

/// Where the paywall / PRO screen was opened from. [firestoreKey] is stored
/// in Firestore and must stay stable.
enum PaywallSource {
  aiScanner('ai_scanner'),
  fertilizerCatalog('fertilizer_catalog'),
  fertilizerSchedule('fertilizer_schedule'),
  waterChangeSchedule('water_change_schedule'),
  profileBanner('profile_banner'),

  /// Entry points outside the tracked modules (reports, reminders, tanks...).
  other('other');

  const PaywallSource(this.firestoreKey);

  final String firestoreKey;

  static PaywallSource? fromKey(String key) {
    for (final source in values) {
      if (source.firestoreKey == key) return source;
    }
    return null;
  }
}

enum PaywallEvent { view, click }

const String kPaywallDailyCollection = 'telemetry_paywall_daily';

/// Minimum gap between two recorded events of the same kind and source.
const Duration kPaywallViewDebounce = Duration(seconds: 30);
const Duration kPaywallClickDebounce = Duration(seconds: 3);

/// UTC day key, so every client writes the same daily document.
String paywallDayKey(DateTime at) {
  final utc = at.toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}';
}

/// Merge payload for the daily aggregate document.
Map<String, Object> buildPaywallDailyPayload({
  required PaywallSource source,
  required PaywallEvent event,
  required String dayKey,
  required Object increment,
  required Object serverNow,
}) {
  final isView = event == PaywallEvent.view;
  return {
    'date': dayKey,
    'updatedAt': serverNow,
    isView ? 'totalViews' : 'totalClicks': increment,
    'bySource': {
      source.firestoreKey: {isView ? 'views' : 'clicks': increment},
    },
  };
}

/// Merge payload for the optional `paywallStats` summary on `users/{uid}`.
Map<String, Object> buildPaywallUserPayload({
  required PaywallSource source,
  required PaywallEvent event,
  required Object increment,
  required Object serverNow,
}) {
  final isView = event == PaywallEvent.view;
  return {
    'paywallStats': {
      'lastSource': source.firestoreKey,
      if (isView) 'lastSeenAt': serverNow,
      isView ? 'viewsCount' : 'clicksCount': increment,
    },
  };
}

/// Drops repeated events of the same kind and source within a short window
/// (e.g. a dialog rebuilt or a double tap).
class PaywallEventDebouncer {
  PaywallEventDebouncer({
    this.viewWindow = kPaywallViewDebounce,
    this.clickWindow = kPaywallClickDebounce,
  });

  final Duration viewWindow;
  final Duration clickWindow;
  final Map<(PaywallSource, PaywallEvent), DateTime> _last = {};

  bool shouldRecord(PaywallSource source, PaywallEvent event, DateTime now) {
    final key = (source, event);
    final previous = _last[key];
    final window = event == PaywallEvent.view ? viewWindow : clickWindow;
    if (previous != null && now.difference(previous).abs() < window) {
      return false;
    }
    _last[key] = now;
    return true;
  }
}

class PaywallSourceStats {
  const PaywallSourceStats({required this.views, required this.clicks});

  final int views;
  final int clicks;

  /// Click-through rate (0..1), or null when there were no views.
  double? get ctr => views <= 0 ? null : clicks / views;
}

class PaywallStatsSummary {
  const PaywallStatsSummary({
    required this.days,
    required this.totalViews,
    required this.totalClicks,
    required this.bySource,
  });

  /// Aggregates daily documents (keyed by `YYYY-MM-DD`) from the last [days]
  /// UTC days including today. Missing or malformed fields count as zero and
  /// unknown source keys are ignored in the per-source breakdown.
  factory PaywallStatsSummary.fromDailyDocuments(
    Map<String, Map<String, dynamic>> documents, {
    required int days,
    required DateTime now,
  }) {
    final firstKey = paywallDayKey(now.subtract(Duration(days: days - 1)));
    final lastKey = paywallDayKey(now);
    var totalViews = 0;
    var totalClicks = 0;
    final views = <PaywallSource, int>{};
    final clicks = <PaywallSource, int>{};

    for (final MapEntry(key: day, value: data) in documents.entries) {
      if (day.compareTo(firstKey) < 0 || day.compareTo(lastKey) > 0) continue;
      var sourceViews = 0;
      var sourceClicks = 0;
      final rawBySource = data['bySource'];
      if (rawBySource is Map) {
        for (final MapEntry(:key, :value) in rawBySource.entries) {
          if (value is! Map) continue;
          final viewCount = _count(value['views']);
          final clickCount = _count(value['clicks']);
          sourceViews += viewCount;
          sourceClicks += clickCount;
          final source = PaywallSource.fromKey(key.toString());
          if (source == null) continue;
          views[source] = (views[source] ?? 0) + viewCount;
          clicks[source] = (clicks[source] ?? 0) + clickCount;
        }
      }
      totalViews += data.containsKey('totalViews')
          ? _count(data['totalViews'])
          : sourceViews;
      totalClicks += data.containsKey('totalClicks')
          ? _count(data['totalClicks'])
          : sourceClicks;
    }

    return PaywallStatsSummary(
      days: days,
      totalViews: totalViews,
      totalClicks: totalClicks,
      bySource: {
        for (final source in PaywallSource.values)
          if ((views[source] ?? 0) > 0 || (clicks[source] ?? 0) > 0)
            source: PaywallSourceStats(
              views: views[source] ?? 0,
              clicks: clicks[source] ?? 0,
            ),
      },
    );
  }

  final int days;
  final int totalViews;
  final int totalClicks;

  /// Only sources with any activity, in [PaywallSource] declaration order.
  final Map<PaywallSource, PaywallSourceStats> bySource;

  double? get ctr => totalViews <= 0 ? null : totalClicks / totalViews;
  bool get isEmpty => totalViews == 0 && totalClicks == 0;
}

int _count(Object? value) {
  if (value is! num) return 0;
  final result = value.toInt();
  return result < 0 ? 0 : result;
}
