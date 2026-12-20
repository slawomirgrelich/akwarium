/// Pure helpers for the admin panel: user activity segmentation and the
/// support-reply state of a ticket. Everything here tolerates missing fields
/// from older Firestore documents.
library;

enum UserActivitySegment { regular, occasional, oneTime, newUser, unknown }

/// Accounts younger than this are always classified as [UserActivitySegment.newUser].
const int kActivityNewUserDays = 7;

/// Minimum number of distinct active days for a regular user.
const int kActivityRegularMinDays = 6;

/// A regular user must also have been active within this many days.
const int kActivityRegularRecentDays = 14;

/// Ordering used when sorting by activity (most engaged first).
const List<UserActivitySegment> kActivitySegmentOrder = [
  UserActivitySegment.regular,
  UserActivitySegment.occasional,
  UserActivitySegment.newUser,
  UserActivitySegment.oneTime,
  UserActivitySegment.unknown,
];

String activityDayKey(DateTime date) {
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-$month-$day';
}

/// Number of distinct active days. Older accounts have no counter, so the
/// estimate falls back to the distinct days of `createdAt` and `lastActiveAt`.
int estimateActiveDays({
  DateTime? createdAt,
  DateTime? lastActiveAt,
  int? activeDaysCount,
}) {
  final legacyDays = <String>{
    if (createdAt != null) activityDayKey(createdAt),
    if (lastActiveAt != null) activityDayKey(lastActiveAt),
  }.length;
  if (activeDaysCount == null) return legacyDays;
  return activeDaysCount > legacyDays ? activeDaysCount : legacyDays;
}

UserActivitySegment classifyUserActivity({
  DateTime? createdAt,
  DateTime? lastActiveAt,
  int? activeDaysCount,
  required DateTime now,
}) {
  if (createdAt == null && lastActiveAt == null && activeDaysCount == null) {
    return UserActivitySegment.unknown;
  }
  if (createdAt != null &&
      now.difference(createdAt) < const Duration(days: kActivityNewUserDays)) {
    return UserActivitySegment.newUser;
  }
  final days = estimateActiveDays(
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    activeDaysCount: activeDaysCount,
  );
  if (days <= 1) return UserActivitySegment.oneTime;
  final recentlyActive =
      lastActiveAt != null &&
      now.difference(lastActiveAt) <=
          const Duration(days: kActivityRegularRecentDays);
  if (days >= kActivityRegularMinDays && recentlyActive) {
    return UserActivitySegment.regular;
  }
  return UserActivitySegment.occasional;
}

class AdminActivitySummary {
  const AdminActivitySummary({
    required this.total,
    required this.regular,
    required this.occasional,
    required this.oneTime,
    required this.newUsers,
    required this.unknown,
  });

  factory AdminActivitySummary.fromSegments(
    Iterable<UserActivitySegment> segments,
  ) {
    var total = 0;
    final counts = <UserActivitySegment, int>{};
    for (final segment in segments) {
      total++;
      counts[segment] = (counts[segment] ?? 0) + 1;
    }
    return AdminActivitySummary(
      total: total,
      regular: counts[UserActivitySegment.regular] ?? 0,
      occasional: counts[UserActivitySegment.occasional] ?? 0,
      oneTime: counts[UserActivitySegment.oneTime] ?? 0,
      newUsers: counts[UserActivitySegment.newUser] ?? 0,
      unknown: counts[UserActivitySegment.unknown] ?? 0,
    );
  }

  final int total;
  final int regular;
  final int occasional;
  final int oneTime;
  final int newUsers;
  final int unknown;
}

enum TicketReplyState { notSent, unsavedChanges, sent }

class TicketReplyStatus {
  const TicketReplyStatus({
    required this.state,
    this.sentAt,
    this.sentAtApproximate = false,
    this.readAt,
  });

  final TicketReplyState state;

  /// When the saved reply was sent. Approximate for legacy tickets that have
  /// no `repliedAt` field (falls back to `updatedAt`).
  final DateTime? sentAt;
  final bool sentAtApproximate;
  final DateTime? readAt;

  bool get isDirty => state == TicketReplyState.unsavedChanges;
  bool get isRead => readAt != null;

  /// Legacy tickets (no `repliedAt`) predate read receipts, so a missing
  /// receipt does not prove the reply is still unread.
  bool get readUnknown =>
      state == TicketReplyState.sent && sentAtApproximate && readAt == null;
}

TicketReplyStatus resolveTicketReplyStatus({
  required String? savedResponse,
  required String savedStatus,
  required String draftResponse,
  required String draftStatus,
  DateTime? repliedAt,
  DateTime? updatedAt,
  DateTime? responseReadAt,
}) {
  final saved = (savedResponse ?? '').trim();
  final hasSavedReply = saved.isNotEmpty;
  final readAt =
      hasSavedReply &&
          responseReadAt != null &&
          (repliedAt == null || !responseReadAt.isBefore(repliedAt))
      ? responseReadAt
      : null;
  final dirty = draftResponse.trim() != saved || draftStatus != savedStatus;
  if (dirty) {
    return TicketReplyStatus(
      state: TicketReplyState.unsavedChanges,
      readAt: readAt,
    );
  }
  if (!hasSavedReply) {
    return const TicketReplyStatus(state: TicketReplyState.notSent);
  }
  return TicketReplyStatus(
    state: TicketReplyState.sent,
    sentAt: repliedAt ?? updatedAt,
    sentAtApproximate: repliedAt == null,
    readAt: readAt,
  );
}
