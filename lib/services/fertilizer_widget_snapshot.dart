import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../widgets/fertilizer_schedule_style.dart' show formatScheduleAmount;
import 'care_reminder_sync.dart' show CareTankRef;
import 'fertilizer_schedule_engine.dart';
import 'notification_deep_link.dart';

/// Days rendered ahead, so the native widget can roll over at midnight while
/// the app is closed.
const fertilizerWidgetDays = 14;
const _maxLines = 3;

enum FertilizerWidgetStatus { due, done, skipped, none, noSchedule }

/// `akwarium://widget?homeWidget=1&link=…`; the `homeWidget` parameter is what
/// the plugin requires to recognise widget URLs on iOS.
Uri fertilizerWidgetUri(NotificationDeepLink link) => Uri(
  scheme: 'akwarium',
  host: 'widget',
  queryParameters: {'homeWidget': '1', 'link': link.encode()},
);

NotificationDeepLink? fertilizerWidgetLink(Uri? uri) =>
    uri != null && uri.scheme == 'akwarium' && uri.host == 'widget'
    ? NotificationDeepLink.parse(uri.queryParameters['link'])
    : null;

/// JSON payload read by the home screen widget. Every text is already
/// localized; the native side only picks the entry for today's date.
Map<String, Object?> buildFertilizerWidgetSnapshot({
  required CareTankRef? tank,
  required Iterable<TankFertilizerScheduleEntry> entries,
  required Iterable<DateTime> waterChangeDates,
  required DateTime now,
  required AppLocalizations l10n,
  FertilizerScheduleEngine engine = const FertilizerScheduleEngine(),
}) {
  final texts = <String, Object?>{
    'title': l10n.widgetFertTitle,
    'confirmLabel': l10n.widgetFertConfirm,
    'openLabel': l10n.widgetFertOpen,
    'staleMessage': l10n.widgetFertStale,
  };
  if (tank == null) {
    return {...texts, 'message': l10n.widgetFertNoTank, 'days': const []};
  }

  final own = [
    for (final entry in entries)
      if (entry.tankId == tank.id) entry,
  ];
  final active = [
    for (final entry in FertilizerScheduleEngine.deduplicate(own))
      if (entry.active && entry.hasValidDose) entry,
  ];
  final waterDays = {
    for (final date in waterChangeDates) engine.calendarDay(date),
  };
  final today = engine.calendarDay(now);

  List<String> lines(List<TankFertilizerScheduleEntry> doses) {
    final all = [
      for (final entry in doses)
        '${entry.displayName} — '
            '${formatScheduleAmount(entry.dose)} ${entry.unit}',
    ];
    if (all.length <= _maxLines) return all;
    return [
      ...all.take(_maxLines - 1),
      l10n.widgetFertMore(all.length - _maxLines + 1),
    ];
  }

  Map<String, Object?> buildDay(int offset) {
    final day = today.add(Duration(days: offset));
    // Noon keeps future days on the intended date regardless of DST.
    final instant = offset == 0
        ? now
        : DateTime(day.year, day.month, day.day, 12);
    final group = engine
        .dueToday(
          entries: active,
          now: instant,
          waterChangeDates: {tank.id: waterChangeDates},
        )
        .firstOrNull;
    final due = group?.due ?? const <TankFertilizerScheduleEntry>[];
    final status = due.isNotEmpty
        ? FertilizerWidgetStatus.due
        : active.any((entry) => engine.wasAppliedOn(entry, day))
        ? FertilizerWidgetStatus.done
        : group != null && group.skipped.isNotEmpty
        ? FertilizerWidgetStatus.skipped
        : active.isEmpty
        ? FertilizerWidgetStatus.noSchedule
        : FertilizerWidgetStatus.none;

    String? heading;
    var doses = due;
    if (status != FertilizerWidgetStatus.due &&
        status != FertilizerWidgetStatus.noSchedule) {
      for (var ahead = 1; ahead <= TankFertilizerScheduleEntry.maxIntervalDays;
          ahead++) {
        final next = day.add(Duration(days: ahead));
        final planned = [
          for (final entry in engine.plannedOn(active, next, now: instant))
            if (!entry.skipOnWaterChangeDay || !waterDays.contains(next)) entry,
        ]..sort(FertilizerScheduleEngine.compareEntries);
        if (planned.isEmpty) continue;
        heading = l10n.widgetFertNext(
          ahead == 1
              ? l10n.widgetFertTomorrow
              : DateFormat.MMMEd(l10n.localeName).format(
                  DateTime(next.year, next.month, next.day),
                ),
        );
        doses = planned;
        break;
      }
    }

    return {
      'date': formatScheduleDateKey(day),
      'status': status.name,
      'statusText': switch (status) {
        FertilizerWidgetStatus.due => l10n.fertScheduleTodayDueCount(
          due.length,
        ),
        FertilizerWidgetStatus.done => l10n.widgetFertDone,
        FertilizerWidgetStatus.skipped => l10n.widgetFertSkipped,
        FertilizerWidgetStatus.none => l10n.widgetFertNone,
        FertilizerWidgetStatus.noSchedule => l10n.widgetFertNoSchedule,
      },
      'heading': heading,
      'lines': lines(doses),
    };
  }

  return {
    ...texts,
    'tankName': tank.name,
    'scheduleUri': fertilizerWidgetUri(
      NotificationDeepLink.fertilizerSchedule(tank.id),
    ).toString(),
    'launchUri': fertilizerWidgetUri(
      NotificationDeepLink(NotificationDeepLinkKind.fertilizingToday, tank.id),
    ).toString(),
    'days': [
      for (var offset = 0; offset < fertilizerWidgetDays; offset++)
        buildDay(offset),
    ],
  };
}
