import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/models/admin_insights.dart';
import 'package:akwarium/models/ticket_models.dart';
import 'package:akwarium/services/admin_service.dart';
import 'package:akwarium/services/user_activity_service.dart';

void main() {
  final now = DateTime(2026, 3, 20, 12);

  group('user activity segmentation', () {
    test('missing dates and counter give unknown segment', () {
      expect(classifyUserActivity(now: now), UserActivitySegment.unknown);
    });

    test('accounts younger than the threshold are new', () {
      expect(
        classifyUserActivity(
          createdAt: now.subtract(const Duration(days: 2)),
          lastActiveAt: now,
          activeDaysCount: 2,
          now: now,
        ),
        UserActivitySegment.newUser,
      );
    });

    test('legacy account active only on the signup day is one-time', () {
      final created = DateTime(2026, 1, 5, 9);
      expect(
        classifyUserActivity(
          createdAt: created,
          lastActiveAt: created.add(const Duration(hours: 2)),
          now: now,
        ),
        UserActivitySegment.oneTime,
      );
    });

    test('legacy account without lastActiveAt falls back to one-time', () {
      expect(
        classifyUserActivity(createdAt: DateTime(2025, 1, 1), now: now),
        UserActivitySegment.oneTime,
      );
    });

    test('legacy account with two distinct days is occasional', () {
      expect(
        classifyUserActivity(
          createdAt: DateTime(2025, 6, 1),
          lastActiveAt: now.subtract(const Duration(days: 1)),
          now: now,
        ),
        UserActivitySegment.occasional,
      );
    });

    test('many active days with recent activity is regular', () {
      expect(
        classifyUserActivity(
          createdAt: DateTime(2025, 6, 1),
          lastActiveAt: now.subtract(const Duration(days: 3)),
          activeDaysCount: kActivityRegularMinDays,
          now: now,
        ),
        UserActivitySegment.regular,
      );
    });

    test('many active days but long inactivity is occasional', () {
      expect(
        classifyUserActivity(
          createdAt: DateTime(2025, 6, 1),
          lastActiveAt: now.subtract(
            const Duration(days: kActivityRegularRecentDays + 1),
          ),
          activeDaysCount: 40,
          now: now,
        ),
        UserActivitySegment.occasional,
      );
    });

    test('counter never reports fewer days than the legacy estimate', () {
      expect(
        estimateActiveDays(
          createdAt: DateTime(2025, 1, 1),
          lastActiveAt: DateTime(2025, 2, 1),
          activeDaysCount: 1,
        ),
        2,
      );
      expect(estimateActiveDays(activeDaysCount: 9), 9);
      expect(activityDayKey(DateTime(2026, 3, 4, 23, 59)), '2026-03-04');
    });

    test('summary counts every segment', () {
      final summary = AdminActivitySummary.fromSegments([
        UserActivitySegment.regular,
        UserActivitySegment.regular,
        UserActivitySegment.occasional,
        UserActivitySegment.oneTime,
        UserActivitySegment.newUser,
        UserActivitySegment.unknown,
      ]);
      expect(summary.total, 6);
      expect(summary.regular, 2);
      expect(summary.occasional, 1);
      expect(summary.oneTime, 1);
      expect(summary.newUsers, 1);
      expect(summary.unknown, 1);
    });
  });

  group('admin user records', () {
    final regular = _user(
      'regular',
      createdAt: DateTime(2025, 1, 1),
      lastActiveAt: now.subtract(const Duration(days: 1)),
      activeDaysCount: 30,
    );
    final occasional = _user(
      'occasional',
      createdAt: DateTime(2025, 1, 1),
      lastActiveAt: DateTime(2025, 9, 1),
    );
    final oneTime = _user(
      'oneTime',
      createdAt: DateTime(2025, 1, 1),
      lastActiveAt: DateTime(2025, 1, 1, 10),
    );
    final fresh = _user(
      'fresh',
      createdAt: now.subtract(const Duration(days: 1)),
      lastActiveAt: now,
    );
    final legacy = _user('legacy');

    test('sorting by activity orders segments by engagement', () {
      final sorted = sortAdminUsers(
        [legacy, oneTime, fresh, occasional, regular],
        AdminUserSort.activity,
        now: now,
      );
      expect(sorted.map((user) => user.id), [
        'regular',
        'occasional',
        'fresh',
        'oneTime',
        'legacy',
      ]);
    });

    test('segment filter keeps only matching users', () {
      final users = [regular, occasional, oneTime, fresh, legacy];
      expect(
        filterAdminUsersBySegment(
          users,
          UserActivitySegment.regular,
          now: now,
        ).map((user) => user.id),
        ['regular'],
      );
      expect(filterAdminUsersBySegment(users, null, now: now), hasLength(5));
    });

    test('fromMap tolerates old documents and invalid new fields', () {
      final legacyRecord = AdminUserRecord.fromMap('u1', {
        'email': 'old@example.com',
        'createdAt': Timestamp.fromDate(DateTime(2024, 5, 1)),
      });
      expect(legacyRecord.activeDaysCount, isNull);
      expect(legacyRecord.hasExactActiveDays, isFalse);
      expect(legacyRecord.appVersion, isEmpty);
      expect(legacyRecord.platform, isEmpty);
      expect(legacyRecord.tanksCount, isNull);
      expect(legacyRecord.activeDaysEstimate, 1);

      final broken = AdminUserRecord.fromMap('u2', {
        'activeDaysCount': 'many',
        'appVersion': 42,
        'tanksCount': -3,
      });
      expect(broken.activeDaysCount, isNull);
      expect(broken.appVersion, isEmpty);
      expect(broken.tanksCount, isNull);
      expect(broken.activitySegmentAt(now), UserActivitySegment.unknown);

      final current = AdminUserRecord.fromMap('u3', {
        'activeDaysCount': 12,
        'appVersion': '1.0.3+39',
        'platform': 'android',
        'tanksCount': 3,
      });
      expect(current.activeDaysCount, 12);
      expect(current.appVersion, '1.0.3+39');
      expect(current.platform, 'android');
      expect(current.tanksCount, 3);
    });
  });

  test('overview counts store lifetime plans and PRO conversion', () {
    AdminUserRecord user(String plan, {bool isPro = true, bool? granted}) =>
        AdminUserRecord.fromMap(plan, {
          'isPro': isPro,
          'subscriptionPlan': plan,
          'adminGrantedPro': ?granted,
        });

    final overview = AdminOverview.fromUsers(
      [
        user('lifetime'),
        user('lifetime', isPro: false),
        user('lifetime', granted: true),
        user('manual'),
        for (var i = 0; i < 4; i++) user('', isPro: false),
      ],
      now: now,
      totalTickets: 0,
      openTickets: 0,
      successfulReferrals: 0,
    );

    expect(overview.lifetimePlans, 1);
    expect(overview.manualGrants, 2);
    expect(overview.proConversion, 3 / 8);
  });

  group('activity tracking update', () {
    test('new document starts with one active day and metadata', () {
      final update = buildUserActivityUpdate(
        null,
        now,
        appVersion: '1.0.3+39',
        platform: 'android',
        tanksCount: 2,
      );
      expect(update, {
        'activeDaysCount': 1,
        'lastActiveDay': '2026-03-20',
        'appVersion': '1.0.3+39',
        'platform': 'android',
        'tanksCount': 2,
      });
    });

    test('legacy document seeds the counter from existing dates', () {
      final update = buildUserActivityUpdate({
        'createdAt': Timestamp.fromDate(DateTime(2025, 1, 1)),
        'lastActiveAt': Timestamp.fromDate(DateTime(2025, 2, 1)),
      }, now);
      expect(update['activeDaysCount'], 3);
      expect(update['lastActiveDay'], '2026-03-20');
    });

    test('same day does not increment and unchanged metadata is skipped', () {
      final update = buildUserActivityUpdate(
        {
          'activeDaysCount': 5,
          'lastActiveDay': '2026-03-20',
          'appVersion': '1.0.3+39',
          'platform': 'android',
          'tanksCount': 2,
        },
        now,
        appVersion: '1.0.3+39',
        platform: 'android',
        tanksCount: 2,
      );
      expect(update, isEmpty);
    });

    test('next day increments by exactly one', () {
      final update = buildUserActivityUpdate(
        {'activeDaysCount': 5, 'lastActiveDay': '2026-03-19'},
        now,
        appVersion: '1.0.4+40',
      );
      expect(update['activeDaysCount'], 6);
      expect(update['lastActiveDay'], '2026-03-20');
      expect(update['appVersion'], '1.0.4+40');
    });

    test('out of range tank counts are not written', () {
      final update = buildUserActivityUpdate(
        {'activeDaysCount': 1, 'lastActiveDay': '2026-03-20'},
        now,
        tanksCount: kActivityMaxTanksCount + 1,
      );
      expect(update.containsKey('tanksCount'), isFalse);
    });
  });

  group('ticket reply state', () {
    final sentAt = DateTime(2026, 3, 18, 10);

    TicketReplyStatus resolve({
      String? saved = 'Dziękujemy',
      String draft = 'Dziękujemy',
      String savedStatus = 'RESOLVED',
      String draftStatus = 'RESOLVED',
      DateTime? repliedAt,
      DateTime? updatedAt,
      DateTime? readAt,
    }) => resolveTicketReplyStatus(
      savedResponse: saved,
      savedStatus: savedStatus,
      draftResponse: draft,
      draftStatus: draftStatus,
      repliedAt: repliedAt,
      updatedAt: updatedAt,
      responseReadAt: readAt,
    );

    test('empty saved reply is not sent', () {
      final status = resolve(saved: null, draft: '  ');
      expect(status.state, TicketReplyState.notSent);
      expect(status.isDirty, isFalse);
    });

    test('changed text or status means unsaved changes', () {
      expect(
        resolve(draft: 'Dziękujemy, poprawione').state,
        TicketReplyState.unsavedChanges,
      );
      expect(
        resolve(draftStatus: 'CLOSED').state,
        TicketReplyState.unsavedChanges,
      );
      expect(resolve(draft: ' Dziękujemy ').isDirty, isFalse);
    });

    test('sent reply uses repliedAt and falls back to updatedAt', () {
      final exact = resolve(
        repliedAt: sentAt,
        updatedAt: DateTime(2026, 3, 19),
      );
      expect(exact.state, TicketReplyState.sent);
      expect(exact.sentAt, sentAt);
      expect(exact.sentAtApproximate, isFalse);

      final legacy = resolve(updatedAt: sentAt);
      expect(legacy.sentAt, sentAt);
      expect(legacy.sentAtApproximate, isTrue);
    });

    test('read receipt counts only when it is newer than the reply', () {
      expect(
        resolve(
          repliedAt: sentAt,
          readAt: sentAt.add(const Duration(hours: 1)),
        ).isRead,
        isTrue,
      );
      expect(
        resolve(
          repliedAt: sentAt,
          readAt: sentAt.subtract(const Duration(hours: 1)),
        ).isRead,
        isFalse,
      );
      expect(resolve(saved: '', draft: '', readAt: sentAt).isRead, isFalse);
    });

    test('ticket update writes repliedAt only for a new reply', () {
      Map<String, Object?> build(String reply, String? previous) =>
          buildTicketUpdate(
            status: TicketStatus.resolved,
            adminResponse: reply,
            previousResponse: previous,
            serverNow: 'now',
            deleteField: 'delete',
          );

      expect(build(' Nowa odpowiedź ', null), {
        'adminResponse': 'Nowa odpowiedź',
        'status': 'RESOLVED',
        'updatedAt': 'now',
        'repliedAt': 'now',
      });
      expect(build('Ta sama', 'Ta sama ').containsKey('repliedAt'), isFalse);
      expect(build('', 'Stara')['repliedAt'], 'delete');
    });
  });

  group('ticket model', () {
    test('old documents parse without the new fields', () {
      final ticket = TicketModel.fromMap('t1', {
        'userId': 'u1',
        'subject': 'Stary',
        'adminResponse': 'Odpowiedź',
        'deviceInfo': 'broken',
      });
      expect(ticket.ticketId, 't1');
      expect(ticket.repliedAt, isNull);
      expect(ticket.responseReadAt, isNull);
      expect(ticket.updatedAtKnown, isFalse);
      expect(ticket.deviceInfo, isEmpty);
      expect(ticket.hasUnreadResponse, isTrue);
    });

    test('new fields are parsed and drive the unread flag', () {
      final replied = DateTime(2026, 3, 18, 10);
      final ticket = TicketModel.fromMap('t2', {
        'adminResponse': 'Odpowiedź',
        'updatedAt': Timestamp.fromDate(replied),
        'repliedAt': Timestamp.fromDate(replied),
        'responseReadAt': Timestamp.fromDate(
          replied.add(const Duration(minutes: 5)),
        ),
        'deviceInfo': {'appVersion': 'v1.0.3+39', 'os': 'Android 14'},
      });
      expect(ticket.updatedAtKnown, isTrue);
      expect(ticket.repliedAt, replied);
      expect(ticket.hasUnreadResponse, isFalse);
      expect(ticket.deviceInfo['appVersion'], 'v1.0.3+39');

      final newerReply = ticket.copyWith(
        repliedAt: replied.add(const Duration(hours: 1)),
      );
      expect(newerReply.hasUnreadResponse, isTrue);
      expect(ticket.copyWith(clearRepliedAt: true).repliedAt, isNull);
    });

    test('tickets without a reply are never unread', () {
      final ticket = TicketModel.fromMap('t3', {'adminResponse': '  '});
      expect(ticket.hasResponse, isFalse);
      expect(ticket.hasUnreadResponse, isFalse);
    });
  });
}

AdminUserRecord _user(
  String id, {
  DateTime? createdAt,
  DateTime? lastActiveAt,
  int? activeDaysCount,
}) => AdminUserRecord(
  id: id,
  email: '$id@example.com',
  displayName: id,
  isPro: false,
  subscriptionPlan: '',
  proExpiryDate: null,
  successfulReferralsCount: 0,
  adminGrantedPro: false,
  createdAt: createdAt,
  lastActiveAt: lastActiveAt,
  authProviders: const [],
  activeDaysCount: activeDaysCount,
);
