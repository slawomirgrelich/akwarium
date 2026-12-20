import 'package:flutter/foundation.dart';

enum NotificationDeepLinkKind { fertilizerSchedule, fertilizingToday, waterChange }

/// Target opened after tapping a local notification. Encoded in the
/// notification payload; unknown or legacy payloads parse to `null`.
@immutable
class NotificationDeepLink {
  const NotificationDeepLink(this.kind, [this.tankId = '']);

  const NotificationDeepLink.fertilizerSchedule(String tankId)
    : this(NotificationDeepLinkKind.fertilizerSchedule, tankId);

  const NotificationDeepLink.fertilizingToday()
    : this(NotificationDeepLinkKind.fertilizingToday);

  const NotificationDeepLink.waterChange(String tankId)
    : this(NotificationDeepLinkKind.waterChange, tankId);

  static const _scheme = 'akwarium:';
  static const _paths = {
    NotificationDeepLinkKind.fertilizerSchedule: 'fertilizer-schedule',
    NotificationDeepLinkKind.fertilizingToday: 'fertilizing-today',
    NotificationDeepLinkKind.waterChange: 'water-change',
  };

  final NotificationDeepLinkKind kind;
  final String tankId;

  String encode() {
    final path = _paths[kind]!;
    return tankId.isEmpty
        ? '$_scheme$path'
        : '$_scheme$path/${Uri.encodeComponent(tankId)}';
  }

  static NotificationDeepLink? parse(String? payload) {
    final value = payload?.trim() ?? '';
    if (!value.startsWith(_scheme)) return null;
    final rest = value.substring(_scheme.length);
    final slash = rest.indexOf('/');
    final path = slash < 0 ? rest : rest.substring(0, slash);
    String tankId;
    try {
      tankId = slash < 0 ? '' : Uri.decodeComponent(rest.substring(slash + 1));
    } on ArgumentError {
      return null;
    }
    for (final MapEntry(:key, :value) in _paths.entries) {
      if (value != path) continue;
      if (key != NotificationDeepLinkKind.fertilizingToday && tankId.isEmpty) {
        // A tank-specific link without a tank still leads somewhere useful.
        return key == NotificationDeepLinkKind.fertilizerSchedule
            ? const NotificationDeepLink.fertilizingToday()
            : null;
      }
      return NotificationDeepLink(key, tankId);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationDeepLink &&
      other.kind == kind &&
      other.tankId == tankId;

  @override
  int get hashCode => Object.hash(kind, tankId);

  @override
  String toString() => encode();
}

/// Bridges notification taps (which may arrive before the UI exists, e.g.
/// on a cold start) to the navigator. The UI consumes [pending] when ready.
class NotificationDeepLinkController {
  NotificationDeepLinkController();

  static final instance = NotificationDeepLinkController();

  final pending = ValueNotifier<NotificationDeepLink?>(null);

  void openPayload(String? payload) {
    final link = NotificationDeepLink.parse(payload);
    if (link != null) pending.value = link;
  }

  NotificationDeepLink? take() {
    final link = pending.value;
    pending.value = null;
    return link;
  }
}
