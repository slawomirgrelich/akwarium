import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/paywall_telemetry_models.dart';
import 'package:akwarium/models/ticket_models.dart';
import 'package:akwarium/screens/admin_dashboard_screen.dart';
import 'package:akwarium/services/admin_service.dart';

class _FakeAdminService extends Fake implements AdminService {
  _FakeAdminService({this.owner, this.users = const []});

  final AdminUserRecord? owner;
  final List<AdminUserRecord> users;
  final ticketUpdates = StreamController<TicketModel?>.broadcast();
  final List<Map<String, Object?>> savedTickets = [];
  List<TicketModel> tickets = const [];
  final List<String> deletedTickets = [];
  bool failDelete = false;

  @override
  Stream<List<TicketModel>> watchTickets() => Stream.value(tickets);

  @override
  Future<void> deleteTicket(String ticketId) async {
    if (failDelete) throw StateError('permission-denied');
    deletedTickets.add(ticketId);
  }

  @override
  Stream<TicketModel?> watchTicket(String ticketId) => ticketUpdates.stream;

  @override
  Future<AdminUserRecord?> loadUserRecord(String userId) async => owner;

  @override
  Future<void> updateTicket({
    required String ticketId,
    required TicketStatus status,
    required String adminResponse,
    String? previousResponse,
  }) async {
    savedTickets.add({
      'status': status,
      'adminResponse': adminResponse,
      'previousResponse': previousResponse,
    });
  }

  @override
  Future<List<AdminUserRecord>> loadUsers({
    AdminUserSort sort = AdminUserSort.lastActive,
  }) async => sortAdminUsers(users, sort);

  Map<String, Map<String, dynamic>> paywallDocs = const {};
  bool failPaywall = false;
  final List<int> paywallRequests = [];

  @override
  Future<PaywallStatsSummary> loadPaywallStats({
    required int days,
    DateTime? now,
  }) async {
    paywallRequests.add(days);
    if (failPaywall) throw StateError('permission-denied: secret');
    return PaywallStatsSummary.fromDailyDocuments(
      paywallDocs,
      days: days,
      now: now ?? DateTime.utc(2026, 1, 10, 12),
    );
  }
}

final _l10n = lookupAppLocalizations(const Locale('pl'));

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('pl'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData.dark(),
  home: child,
);

TicketModel _ticket({
  String id = 't1',
  String? adminResponse,
  TicketStatus status = TicketStatus.open,
  DateTime? repliedAt,
  DateTime? responseReadAt,
  bool updatedAtKnown = true,
}) => TicketModel(
  ticketId: id,
  userId: 'u1',
  userEmail: 'user@example.com',
  category: TicketCategory.bug,
  subject: 'Aplikacja się zamyka',
  description: 'Po otwarciu kalkulatora aplikacja się zamyka.',
  status: status,
  deviceInfo: const {
    'os': 'Android 14',
    'model': 'Pixel 8',
    'appVersion': 'v1.0.3+39',
  },
  createdAt: DateTime(2026, 3, 10, 9),
  updatedAt: DateTime(2026, 3, 12, 9),
  updatedAtKnown: updatedAtKnown,
  adminResponse: adminResponse,
  repliedAt: repliedAt,
  responseReadAt: responseReadAt,
);

AdminUserRecord _user(
  String id, {
  DateTime? createdAt,
  DateTime? lastActiveAt,
  int? activeDaysCount,
  bool isPro = false,
  int? tanksCount,
}) => AdminUserRecord(
  id: id,
  email: '$id@example.com',
  displayName: id,
  isPro: isPro,
  subscriptionPlan: '',
  proExpiryDate: null,
  successfulReferralsCount: 0,
  adminGrantedPro: false,
  createdAt: createdAt,
  lastActiveAt: lastActiveAt,
  authProviders: const [],
  activeDaysCount: activeDaysCount,
  appVersion: '1.0.3+39',
  platform: 'android',
  tanksCount: tanksCount,
);

FilledButton _saveButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.byKey(const Key('adminTicketSaveButton')),
);

Finder _inStatus(String text) => find.descendant(
  of: find.byKey(const Key('adminTicketReplyStatus')),
  matching: find.textContaining(text),
);

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(900, 2400);
    binding.platformDispatcher.views.first.devicePixelRatio = 1;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  group('admin ticket detail', () {
    testWidgets('saved state, unsaved changes and staying on screen after save', (
      tester,
    ) async {
      final service = _FakeAdminService(
        owner: _user(
          'u1',
          createdAt: DateTime(2025, 1, 1),
          lastActiveAt: DateTime.now(),
          activeDaysCount: 20,
          isPro: true,
          tanksCount: 3,
        ),
      );
      await tester.pumpWidget(
        _app(AdminTicketDetailScreen(service: service, ticket: _ticket())),
      );
      await tester.pumpAndSettle();

      expect(_inStatus(_l10n.adminReplyNotSent), findsOneWidget);
      expect(find.text(_l10n.adminTicketSavedState), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNull);

      expect(
        find.text('${_l10n.adminAppVersion}: v1.0.3+39'),
        findsOneWidget,
      );
      expect(find.textContaining('Android 14'), findsOneWidget);
      expect(find.textContaining(_l10n.adminTanksCount(3)), findsOneWidget);
      expect(find.textContaining(_l10n.adminProPlan), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('adminTicketReplyField')),
        'Poprawka jest już w wersji 1.0.4.',
      );
      await tester.pump();
      expect(_inStatus(_l10n.adminReplyUnsaved), findsOneWidget);
      expect(find.text(_l10n.adminSaveTicket), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNotNull);

      await tester.tap(find.byKey(const Key('adminTicketSaveButton')));
      await tester.pumpAndSettle();

      expect(service.savedTickets, hasLength(1));
      expect(service.savedTickets.single['previousResponse'], isNull);
      expect(find.byType(AdminTicketDetailScreen), findsOneWidget);
      expect(find.text(_l10n.adminTicketSaved), findsOneWidget);
      expect(_inStatus(_l10n.adminReplySentAt('').trim()), findsOneWidget);
      expect(find.text(_l10n.adminTicketSavedState), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNull);
    });

    testWidgets('changing only the status marks the ticket as unsaved', (
      tester,
    ) async {
      final service = _FakeAdminService();
      await tester.pumpWidget(
        _app(
          AdminTicketDetailScreen(
            service: service,
            ticket: _ticket(
              adminResponse: 'Dziękujemy',
              repliedAt: DateTime(2026, 3, 12, 9),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_saveButton(tester).onPressed, isNull);

      await tester.tap(find.byType(DropdownButtonFormField<TicketStatus>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.adminStatusResolved).last);
      await tester.pumpAndSettle();

      expect(_inStatus(_l10n.adminReplyUnsaved), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('legacy reply shows approximate date and live read receipt', (
      tester,
    ) async {
      final service = _FakeAdminService();
      final ticket = _ticket(adminResponse: 'Dziękujemy');
      await tester.pumpWidget(
        _app(AdminTicketDetailScreen(service: service, ticket: ticket)),
      );
      await tester.pumpAndSettle();

      final approxPrefix = _l10n.adminReplySentApprox('').trim();
      expect(_inStatus(approxPrefix), findsOneWidget);
      expect(find.byKey(const Key('adminTicketReadBadge')), findsNothing);
      expect(_inStatus(_l10n.adminReplyReadUnknown), findsOneWidget);
      expect(find.byKey(const Key('adminTicketUnread')), findsNothing);

      service.ticketUpdates.add(
        ticket.copyWith(responseReadAt: DateTime(2026, 3, 13, 8)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adminTicketReadBadge')), findsOneWidget);
    });

    testWidgets('status-only save keeps the read receipt', (tester) async {
      final service = _FakeAdminService();
      final replied = DateTime(2026, 3, 12, 9);
      final ticket = _ticket(
        adminResponse: 'Dziękujemy',
        repliedAt: replied,
        responseReadAt: replied.add(const Duration(hours: 2)),
      );
      await tester.pumpWidget(
        _app(AdminTicketDetailScreen(service: service, ticket: ticket)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adminTicketReadBadge')), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<TicketStatus>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.adminStatusResolved).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adminTicketSaveButton')));
      await tester.pumpAndSettle();

      expect(service.savedTickets.single['status'], TicketStatus.resolved);
      expect(find.byKey(const Key('adminTicketReadBadge')), findsOneWidget);
    });

    testWidgets('a new reply is unread even before the server timestamp', (
      tester,
    ) async {
      final service = _FakeAdminService();
      final replied = DateTime(2026, 3, 12, 9);
      // Read receipt far in the future so only clearing it can hide it.
      final ticket = _ticket(
        adminResponse: 'Stara odpowiedź',
        repliedAt: replied,
        responseReadAt: DateTime(2100),
      );
      await tester.pumpWidget(
        _app(AdminTicketDetailScreen(service: service, ticket: ticket)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adminTicketReadBadge')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('adminTicketReplyField')),
        'Nowa odpowiedź',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('adminTicketSaveButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adminTicketReadBadge')), findsNothing);
      expect(find.byKey(const Key('adminTicketUnread')), findsOneWidget);

      // Pending local write: server timestamps are still null while the old
      // read receipt is reported back.
      service.ticketUpdates.add(
        TicketModel(
          ticketId: ticket.ticketId,
          userId: ticket.userId,
          userEmail: ticket.userEmail,
          category: ticket.category,
          subject: ticket.subject,
          description: ticket.description,
          status: ticket.status,
          deviceInfo: ticket.deviceInfo,
          createdAt: ticket.createdAt,
          updatedAt: ticket.updatedAt,
          adminResponse: 'Nowa odpowiedź',
          responseReadAt: DateTime(2100),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adminTicketReadBadge')), findsNothing);
      expect(find.byKey(const Key('adminTicketUnread')), findsOneWidget);
    });

    testWidgets('missing user document shows a safe fallback', (tester) async {
      await tester.pumpWidget(
        _app(
          AdminTicketDetailScreen(
            service: _FakeAdminService(),
            ticket: _ticket(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.adminTicketUserUnavailable), findsOneWidget);
    });
  });

  group('admin ticket list and deletion', () {
    testWidgets('resolved and closed have separate filters, cards show state', (
      tester,
    ) async {
      final service = _FakeAdminService()
        ..tickets = [
          _ticket(id: 'new'),
          _ticket(
            id: 'resolved',
            status: TicketStatus.resolved,
            adminResponse: 'Naprawione',
            repliedAt: DateTime(2026, 3, 11),
          ),
          _ticket(
            id: 'closed',
            status: TicketStatus.closed,
            adminResponse: 'Zamykam',
            repliedAt: DateTime(2026, 3, 11),
            responseReadAt: DateTime(2026, 3, 12),
          ),
        ];
      await tester.pumpWidget(
        _app(Scaffold(body: AdminTicketsTab(service: service))),
      );
      await tester.pumpAndSettle();

      expect(find.text(_l10n.adminTicketNoReply), findsOneWidget);
      expect(find.text(_l10n.adminTicketReplied), findsOneWidget);
      expect(find.text(_l10n.adminTicketReplyRead), findsOneWidget);
      expect(
        find.textContaining(_l10n.adminTicketCreated('').trim()),
        findsNWidgets(3),
      );

      for (final (label, id) in [
        (_l10n.adminFilterResolved, 'resolved'),
        (_l10n.adminFilterClosed, 'closed'),
      ]) {
        await tester.tap(find.widgetWithText(ChoiceChip, label));
        await tester.pumpAndSettle();
        expect(find.byType(ListTile), findsOneWidget);
        expect(find.byKey(Key('adminTicketTile-$id')), findsOneWidget);
      }
    });

    testWidgets('list delete asks for confirmation first', (tester) async {
      final service = _FakeAdminService()..tickets = [_ticket()];
      await tester.pumpWidget(
        _app(Scaffold(body: AdminTicketsTab(service: service))),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(_l10n.adminDeleteTicket));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.adminCancel));
      await tester.pumpAndSettle();
      expect(service.deletedTickets, isEmpty);

      await tester.tap(find.byTooltip(_l10n.adminDeleteTicket));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adminTicketDeleteConfirm')));
      await tester.pumpAndSettle();
      expect(service.deletedTickets, ['t1']);
      expect(find.text(_l10n.adminTicketDeleted), findsOneWidget);
    });

    testWidgets('detail closes after delete and stays open on failure', (
      tester,
    ) async {
      final service = _FakeAdminService()
        ..tickets = [_ticket()]
        ..failDelete = true;
      await tester.pumpWidget(
        _app(Scaffold(body: AdminTicketsTab(service: service))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adminTicketTile-t1')));
      await tester.pumpAndSettle();

      Future<void> delete() async {
        await tester.tap(find.byKey(const Key('adminTicketDeleteButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('adminTicketDeleteConfirm')));
        await tester.pumpAndSettle();
      }

      await delete();
      expect(find.byType(AdminTicketDetailScreen), findsOneWidget);
      expect(find.textContaining('permission-denied'), findsOneWidget);

      service.failDelete = false;
      await delete();
      expect(find.byType(AdminTicketDetailScreen), findsNothing);
      expect(service.deletedTickets, ['t1']);
    });
  });

  group('admin users tab', () {
    testWidgets('summary bar counts segments and filters the list', (
      tester,
    ) async {
      final now = DateTime.now();
      final service = _FakeAdminService(
        users: [
          _user(
            'regularUser',
            createdAt: now.subtract(const Duration(days: 90)),
            lastActiveAt: now.subtract(const Duration(days: 1)),
            activeDaysCount: 25,
            tanksCount: 2,
          ),
          _user(
            'occasionalUser',
            createdAt: now.subtract(const Duration(days: 90)),
            lastActiveAt: now.subtract(const Duration(days: 40)),
          ),
          _user(
            'oneTimeUser',
            createdAt: DateTime(2025, 1, 1, 10),
            lastActiveAt: DateTime(2025, 1, 1, 11),
          ),
          _user(
            'newUser',
            createdAt: now.subtract(const Duration(days: 1)),
            lastActiveAt: now,
          ),
        ],
      );
      await tester.pumpWidget(
        _app(Scaffold(body: AdminUsersTab(service: service))),
      );
      await tester.pumpAndSettle();

      Finder stat(String segment, String text) => find.descendant(
        of: find.byKey(Key('adminSegmentFilter-$segment')),
        matching: find.text(text),
      );
      expect(stat('all', '4'), findsOneWidget);
      expect(stat('regular', '1'), findsOneWidget);
      expect(stat('occasional', '1'), findsOneWidget);
      expect(stat('oneTime', '1'), findsOneWidget);
      expect(stat('newUser', '1'), findsOneWidget);
      expect(find.byKey(const Key('adminSegmentFilter-unknown')), findsNothing);
      expect(find.textContaining(_l10n.adminTanksCount(2)), findsOneWidget);

      await tester.tap(find.byKey(const Key('adminSegmentFilter-regular')));
      await tester.pumpAndSettle();
      expect(find.text('regularUser'), findsOneWidget);
      expect(find.text('occasionalUser'), findsNothing);
      expect(find.text('newUser'), findsNothing);

      await tester.tap(find.byKey(const Key('adminSegmentFilter-all')));
      await tester.pumpAndSettle();
      expect(find.text('occasionalUser'), findsOneWidget);
    });

    testWidgets('four headline counters fit a 360dp screen', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: AdminUsersTab(
              service: _FakeAdminService(
                users: [_user('a', createdAt: DateTime(2025, 1, 1))],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final labels = {
        'all': _l10n.adminSummaryAll,
        'regular': _l10n.adminSummaryRegular,
        'occasional': _l10n.adminSummaryOccasional,
        'oneTime': _l10n.adminSummaryOneTime,
      };
      for (final MapEntry(key: segment, value: label) in labels.entries) {
        final tile = tester.getRect(
          find.byKey(Key('adminSegmentFilter-$segment')),
        );
        expect(tile.left, greaterThanOrEqualTo(0));
        expect(tile.right, lessThanOrEqualTo(360));
        final text = tester.getRect(
          find.descendant(
            of: find.byKey(Key('adminSegmentFilter-$segment')),
            matching: find.text(label),
          ),
        );
        expect(text.left, greaterThanOrEqualTo(tile.left));
        expect(text.right, lessThanOrEqualTo(tile.right));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('admin paywall stats', () {
    final now = DateTime.utc(2026, 1, 10, 12);

    testWidgets('shows per-source opens, clicks and CTR for 7/30 days', (
      tester,
    ) async {
      final service = _FakeAdminService()
        ..paywallDocs = {
          '2026-01-10': {
            'totalViews': 4,
            'totalClicks': 1,
            'bySource': {
              'ai_scanner': {'views': 4, 'clicks': 1},
            },
          },
          '2026-01-01': {
            'totalViews': 2,
            'bySource': {
              'profile_banner': {'views': 2},
            },
          },
        };
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SingleChildScrollView(
              child: AdminPaywallStatsCard(service: service, now: now),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.adminPaywallSourceAiScanner), findsOneWidget);
      expect(find.text(_l10n.adminPaywallSourceProfileBanner), findsNothing);
      expect(find.text('25.0%'), findsNWidgets(2));

      await tester.tap(find.text(_l10n.adminPaywallRangeDays(30)));
      await tester.pumpAndSettle();
      expect(service.paywallRequests, [7, 30]);
      expect(find.text(_l10n.adminPaywallSourceProfileBanner), findsOneWidget);
      expect(find.text('0.0%'), findsOneWidget);
      expect(find.text('16.7%'), findsOneWidget);
    });

    testWidgets('empty and error states never leak details', (tester) async {
      final service = _FakeAdminService();
      await tester.pumpWidget(
        _app(Scaffold(body: AdminPaywallStatsCard(service: service, now: now))),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.adminPaywallEmpty), findsOneWidget);

      service.failPaywall = true;
      await tester.tap(find.text(_l10n.adminPaywallRangeDays(30)));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.adminPaywallLoadError), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);

      service.failPaywall = false;
      await tester.tap(find.text(_l10n.adminRetry));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.adminPaywallEmpty), findsOneWidget);
    });
  });
}
