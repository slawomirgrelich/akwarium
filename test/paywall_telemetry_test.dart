import 'package:akwarium/models/paywall_telemetry_models.dart';
import 'package:akwarium/screens/admin_dashboard_screen.dart';
import 'package:akwarium/services/paywall_telemetry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PaywallSource', () {
    test('keys are stable and round-trip', () {
      expect(PaywallSource.values.map((source) => source.firestoreKey), [
        'ai_scanner',
        'fertilizer_catalog',
        'fertilizer_schedule',
        'water_change_schedule',
        'profile_banner',
        'other',
      ]);
      for (final source in PaywallSource.values) {
        expect(PaywallSource.fromKey(source.firestoreKey), source);
      }
      expect(PaywallSource.fromKey('banner_v0'), isNull);
    });
  });

  group('payloads', () {
    test('day key uses the UTC calendar day', () {
      expect(paywallDayKey(DateTime.utc(2026, 1, 5, 23, 59)), '2026-01-05');
      expect(
        paywallDayKey(DateTime.utc(2026, 1, 5, 23).toLocal()),
        '2026-01-05',
      );
    });

    test('daily payload increments total and per-source counters', () {
      expect(
        buildPaywallDailyPayload(
          source: PaywallSource.aiScanner,
          event: PaywallEvent.view,
          dayKey: '2026-01-05',
          increment: 'inc',
          serverNow: 'now',
        ),
        {
          'date': '2026-01-05',
          'updatedAt': 'now',
          'totalViews': 'inc',
          'bySource': {
            'ai_scanner': {'views': 'inc'},
          },
        },
      );
      final click = buildPaywallDailyPayload(
        source: PaywallSource.profileBanner,
        event: PaywallEvent.click,
        dayKey: '2026-01-05',
        increment: 'inc',
        serverNow: 'now',
      );
      expect(click['totalClicks'], 'inc');
      expect(click.containsKey('totalViews'), isFalse);
      expect(click['bySource'], {
        'profile_banner': {'clicks': 'inc'},
      });
    });

    test('user summary only touches paywallStats', () {
      final view = buildPaywallUserPayload(
        source: PaywallSource.fertilizerCatalog,
        event: PaywallEvent.view,
        increment: 'inc',
        serverNow: 'now',
      );
      expect(view, {
        'paywallStats': {
          'lastSource': 'fertilizer_catalog',
          'lastSeenAt': 'now',
          'viewsCount': 'inc',
        },
      });
      final click = buildPaywallUserPayload(
        source: PaywallSource.fertilizerCatalog,
        event: PaywallEvent.click,
        increment: 'inc',
        serverNow: 'now',
      );
      expect(click['paywallStats'], {
        'lastSource': 'fertilizer_catalog',
        'clicksCount': 'inc',
      });
    });
  });

  test('debouncer drops repeats per source and event', () {
    final debouncer = PaywallEventDebouncer();
    final t0 = DateTime(2026, 1, 5, 12);
    const scanner = PaywallSource.aiScanner;
    expect(debouncer.shouldRecord(scanner, PaywallEvent.view, t0), isTrue);
    expect(
      debouncer.shouldRecord(
        scanner,
        PaywallEvent.view,
        t0.add(const Duration(seconds: 10)),
      ),
      isFalse,
    );
    expect(debouncer.shouldRecord(scanner, PaywallEvent.click, t0), isTrue);
    expect(
      debouncer.shouldRecord(PaywallSource.other, PaywallEvent.view, t0),
      isTrue,
    );
    expect(
      debouncer.shouldRecord(
        scanner,
        PaywallEvent.view,
        t0.add(kPaywallViewDebounce),
      ),
      isTrue,
    );
  });

  group('PaywallStatsSummary', () {
    final now = DateTime.utc(2026, 1, 10, 12);

    test('aggregates only days in range and computes CTR', () {
      final summary = PaywallStatsSummary.fromDailyDocuments(
        {
          '2026-01-10': {
            'totalViews': 6,
            'totalClicks': 2,
            'bySource': {
              'ai_scanner': {'views': 4, 'clicks': 1},
              'profile_banner': {'views': 2, 'clicks': 1},
            },
          },
          '2026-01-04': {
            'totalViews': 4,
            'totalClicks': 0,
            'bySource': {
              'ai_scanner': {'views': 4},
            },
          },
          // Outside the 7-day window.
          '2026-01-03': {
            'totalViews': 100,
            'bySource': {
              'other': {'views': 100},
            },
          },
        },
        days: 7,
        now: now,
      );
      expect(summary.totalViews, 10);
      expect(summary.totalClicks, 2);
      expect(summary.ctr, closeTo(0.2, 1e-9));
      expect(summary.bySource.keys, [
        PaywallSource.aiScanner,
        PaywallSource.profileBanner,
      ]);
      expect(summary.bySource[PaywallSource.aiScanner]!.views, 8);
      expect(summary.bySource[PaywallSource.aiScanner]!.clicks, 1);
      expect(summary.bySource[PaywallSource.profileBanner]!.ctr, 0.5);
    });

    test('tolerates legacy, partial and malformed documents', () {
      final summary = PaywallStatsSummary.fromDailyDocuments(
        {
          // No totals: fall back to per-source sums (incl. unknown sources).
          '2026-01-09': {
            'bySource': {
              'fertilizer_schedule': {'views': 3, 'clicks': 1},
              'legacy_banner': {'views': 2},
            },
          },
          '2026-01-08': {
            'totalViews': 'many',
            'totalClicks': -4,
            'bySource': 'broken',
          },
          '2026-01-07': {
            'bySource': {'water_change_schedule': 7},
          },
          '2026-01-06': <String, dynamic>{},
        },
        days: 30,
        now: now,
      );
      expect(summary.totalViews, 5);
      expect(summary.totalClicks, 1);
      expect(summary.bySource.keys, [PaywallSource.fertilizerSchedule]);
      expect(summary.isEmpty, isFalse);
    });

    test('empty data has no CTR', () {
      final summary = PaywallStatsSummary.fromDailyDocuments(
        const {},
        days: 7,
        now: now,
      );
      expect(summary.isEmpty, isTrue);
      expect(summary.ctr, isNull);
      expect(const PaywallSourceStats(views: 0, clicks: 3).ctr, isNull);
      expect(formatPaywallCtr(null), '–');
      expect(formatPaywallCtr(0.125), '12.5%');
    });
  });

  group('PaywallTelemetry', () {
    test('writes once per debounce window and reports the result', () async {
      final writes = <(PaywallSource, PaywallEvent, DateTime)>[];
      var now = DateTime.utc(2026, 1, 5, 12);
      final telemetry = PaywallTelemetry(
        clock: () => now,
        writer: (source, event, at) async => writes.add((source, event, at)),
      );

      expect(
        await telemetry.record(PaywallSource.aiScanner, PaywallEvent.view),
        isTrue,
      );
      expect(
        await telemetry.record(PaywallSource.aiScanner, PaywallEvent.view),
        isFalse,
      );
      now = now.add(kPaywallViewDebounce);
      expect(
        await telemetry.record(PaywallSource.aiScanner, PaywallEvent.view),
        isTrue,
      );
      expect(writes, hasLength(2));
      expect(writes.last.$3, now);
    });

    test('writer failures are swallowed', () async {
      final telemetry = PaywallTelemetry(
        writer: (_, _, _) async => throw StateError('permission-denied'),
      );
      expect(
        await telemetry.record(PaywallSource.other, PaywallEvent.click),
        isFalse,
      );
      expect(() => telemetry.recordView(PaywallSource.other), returnsNormally);
    });
  });
}
