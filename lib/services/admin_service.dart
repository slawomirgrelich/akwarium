import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../models/admin_insights.dart';
import '../models/global_promo_config.dart';
import '../models/partner_model.dart';
import '../models/paywall_telemetry_models.dart';
import '../models/ticket_models.dart';
import 'global_promo_service.dart';

class AdminService {
  AdminService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  GlobalPromoService get _promo =>
      GlobalPromoService(firestore: _firestore, auth: _auth);

  Future<GlobalPromoConfig> loadGlobalPromo() => _promo.load();

  /// Writes only `app_config/promo`; user documents stay untouched.
  Future<void> saveGlobalPromo(GlobalPromoConfig config) =>
      _promo.save(config);

  Stream<bool> watchAdminAccess(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .snapshots()
      .map((snapshot) => _isAdmin(snapshot.data()));

  Future<bool> isCurrentUserAdmin() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return false;
    try {
      final document = await _firestore.collection('users').doc(userId).get();
      return _isAdmin(document.data());
    } on Object catch (error) {
      debugPrint('Admin access check failed: $error');
      return false;
    }
  }

  Future<AdminOverview> loadOverview() async {
    await _requireAdmin();
    final results = await Future.wait([
      _firestore.collection('users').get(),
      _firestore.collection('tickets').count().get(),
      _firestore
          .collection('tickets')
          .where('status', whereIn: ['OPEN', 'IN_PROGRESS'])
          .count()
          .get(),
      _firestore
          .collection('referrals')
          .where('status', isEqualTo: 'completed')
          .count()
          .get(),
    ]);
    final users = results[0] as QuerySnapshot<Map<String, dynamic>>;
    final totalTickets = results[1] as AggregateQuerySnapshot;
    final openTickets = results[2] as AggregateQuerySnapshot;
    final successfulReferrals = results[3] as AggregateQuerySnapshot;

    return AdminOverview.fromUsers(
      users.docs.map(AdminUserRecord.fromDocument),
      now: DateTime.now(),
      totalTickets: totalTickets.count ?? 0,
      openTickets: openTickets.count ?? 0,
      successfulReferrals: successfulReferrals.count ?? 0,
    );
  }

  Stream<List<TicketModel>> watchTickets() => _firestore
      .collection('tickets')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(TicketModel.fromDocument).toList());

  Stream<TicketModel?> watchTicket(String ticketId) => _firestore
      .collection('tickets')
      .doc(ticketId)
      .snapshots()
      .map(
        (snapshot) => snapshot.exists
            ? TicketModel.fromMap(snapshot.id, snapshot.data() ?? const {})
            : null,
      );

  Future<void> updateTicket({
    required String ticketId,
    required TicketStatus status,
    required String adminResponse,
    String? previousResponse,
  }) async {
    await _requireAdmin();
    await _firestore
        .collection('tickets')
        .doc(ticketId)
        .update(
          buildTicketUpdate(
            status: status,
            adminResponse: adminResponse,
            previousResponse: previousResponse,
            serverNow: FieldValue.serverTimestamp(),
            deleteField: FieldValue.delete(),
          ),
        );
  }

  Future<void> deleteTicket(String ticketId) async {
    await _requireAdmin();
    await _firestore.collection('tickets').doc(ticketId).delete();
  }

  /// Loads a single user document; returns null when it does not exist.
  Future<AdminUserRecord?> loadUserRecord(String userId) async {
    if (userId.trim().isEmpty) return null;
    await _requireAdmin();
    final document = await _firestore.collection('users').doc(userId).get();
    final data = document.data();
    if (!document.exists || data == null) return null;
    return AdminUserRecord.fromMap(document.id, data);
  }

  /// Paywall opens/clicks per source for the last [days] UTC days.
  Future<PaywallStatsSummary> loadPaywallStats({
    required int days,
    DateTime? now,
  }) async {
    await _requireAdmin();
    final reference = now ?? DateTime.now();
    final firstKey = paywallDayKey(
      reference.subtract(Duration(days: days - 1)),
    );
    final snapshot = await _firestore
        .collection(kPaywallDailyCollection)
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: firstKey)
        .get();
    return PaywallStatsSummary.fromDailyDocuments(
      {for (final document in snapshot.docs) document.id: document.data()},
      days: days,
      now: reference,
    );
  }

  Stream<List<Partner>> watchPartners() async* {
    await _requireAdmin();
    yield* _firestore
        .collection('partners')
        .orderBy('order')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(Partner.fromFirestore)
              .toList(growable: false),
        );
  }

  Future<void> savePartner({
    String? partnerId,
    required PartnerDraft partner,
  }) async {
    await _requireAdmin();
    final reference = partnerId == null || partnerId.isEmpty
        ? _firestore.collection('partners').doc()
        : _firestore.collection('partners').doc(partnerId);
    await reference.set(partner.toFirestoreMap());
  }

  Future<void> updatePartnerVisibility({
    required String partnerId,
    required bool isActive,
  }) async {
    await _requireAdmin();
    await _firestore.collection('partners').doc(partnerId).update({
      'isActive': isActive,
    });
  }

  Future<List<AdminUserRecord>> loadUsers({
    AdminUserSort sort = AdminUserSort.lastActive,
  }) async {
    await _requireAdmin();
    final snapshot = await _firestore.collection('users').get();
    final users = snapshot.docs.map(AdminUserRecord.fromDocument).toList();
    return sortAdminUsers(users, sort);
  }

  Future<List<AdminInvitedUser>> loadInvitedUsers(String referrerId) async {
    await _requireAdmin();
    final referrals = await _firestore
        .collection('referrals')
        .where('referrerId', isEqualTo: referrerId)
        .get();
    final invited = await Future.wait(
      referrals.docs.map((referral) async {
        final data = referral.data();
        final userId = data['referredUserId'] as String? ?? '';
        final userDocument = userId.isEmpty
            ? null
            : await _firestore.collection('users').doc(userId).get();
        final userData = userDocument?.data() ?? const <String, dynamic>{};
        return AdminInvitedUser(
          userId: userId,
          email: userData['email'] as String? ?? '',
          displayName:
              userData['displayName'] as String? ??
              userData['name'] as String? ??
              '',
          isCompleted: data['status'] == 'completed',
        );
      }),
    );
    invited.sort((first, second) {
      final firstName = first.displayName.isNotEmpty
          ? first.displayName
          : first.email;
      final secondName = second.displayName.isNotEmpty
          ? second.displayName
          : second.email;
      return firstName.toLowerCase().compareTo(secondName.toLowerCase());
    });
    return invited;
  }

  Future<void> grantPro({
    required String userId,
    required DateTime? expiresAt,
  }) async {
    final adminId = await _requireAdmin();
    await _firestore.collection('users').doc(userId).set({
      'isPro': true,
      'subscriptionStatus': 'pro',
      'subscriptionPlan': 'manual',
      'adminGrantedPro': true,
      'adminGrantedBy': adminId,
      'adminGrantedAt': FieldValue.serverTimestamp(),
      if (expiresAt == null) 'proUntil': FieldValue.delete(),
      if (expiresAt != null) 'proUntil': Timestamp.fromDate(expiresAt),
      'proExpiryDate': FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> revokePro(String userId) async {
    await _requireAdmin();
    await _firestore.collection('users').doc(userId).set({
      'isPro': false,
      'subscriptionStatus': 'free',
      'subscriptionPlan': FieldValue.delete(),
      'proUntil': FieldValue.delete(),
      'proExpiryDate': FieldValue.delete(),
      'adminGrantedPro': FieldValue.delete(),
      'adminGrantedBy': FieldValue.delete(),
      'adminGrantedAt': FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<List<String>> loadAuthProviders(String userId) async {
    await _requireAdmin();
    try {
      final result = await _functions
          .httpsCallable('adminGetUserAuthProviders')
          .call({'userId': userId});
      final raw = result.data;
      if (raw is! Map || raw['providers'] is! List) {
        throw const AdminServiceException('Nieprawidłowa odpowiedź serwera.');
      }
      return (raw['providers'] as List).whereType<String>().toList(
        growable: false,
      );
    } on FirebaseFunctionsException catch (error) {
      throw AdminServiceException(_functionMessage(error));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    await _requireAdmin();
    if (email.trim().isEmpty) {
      throw ArgumentError('Adres e-mail użytkownika jest niedostępny.');
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AdminServiceException(
        error.code == 'user-not-found'
            ? 'Nie znaleziono konta logowania dla tego adresu e-mail.'
            : 'Nie udało się wysłać linku do resetu hasła.',
      );
    }
  }

  Future<void> deleteUserAccount(String userId) async {
    await _requireAdmin();
    try {
      await _functions.httpsCallable('adminDeleteUser').call({
        'userId': userId,
      });
    } on FirebaseFunctionsException catch (error) {
      throw AdminServiceException(_functionMessage(error));
    }
  }

  Future<String> _requireAdmin() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw const AdminAccessException();
    final document = await _firestore.collection('users').doc(userId).get();
    if (!_isAdmin(document.data())) throw const AdminAccessException();
    return userId;
  }

  bool _isAdmin(Map<String, dynamic>? data) =>
      data?['isAdmin'] == true || data?['role'] == 'admin';

  String _functionMessage(FirebaseFunctionsException error) =>
      switch (error.code) {
        'permission-denied' => 'Brak uprawnień administratora.',
        'failed-precondition' =>
          'Nie można usunąć wybranego konta w jego obecnym stanie.',
        'not-found' => 'Wybrane konto logowania już nie istnieje.',
        'invalid-argument' => 'Nieprawidłowy identyfikator użytkownika.',
        _ => 'Nie udało się wykonać operacji administracyjnej.',
      };
}

class AdminAccessException implements Exception {
  const AdminAccessException();
}

class AdminServiceException implements Exception {
  const AdminServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AdminOverview {
  const AdminOverview({
    required this.totalUsers,
    required this.activePro,
    required this.monthlyPlans,
    required this.yearlyPlans,
    required this.lifetimePlans,
    required this.manualGrants,
    required this.totalTickets,
    required this.openTickets,
    required this.successfulReferrals,
  });

  factory AdminOverview.fromUsers(
    Iterable<AdminUserRecord> users, {
    required DateTime now,
    required int totalTickets,
    required int openTickets,
    required int successfulReferrals,
  }) {
    var totalUsers = 0;
    var activePro = 0;
    var monthlyPlans = 0;
    var yearlyPlans = 0;
    var lifetimePlans = 0;
    var manualGrants = 0;

    for (final user in users) {
      totalUsers++;
      if (!user.isProActiveAt(now)) continue;
      activePro++;
      final plan = user.subscriptionPlan.toLowerCase();
      if (user.isManualGrant) {
        manualGrants++;
      } else if (plan.contains('month')) {
        monthlyPlans++;
      } else if (plan.contains('year') || plan.contains('annual')) {
        yearlyPlans++;
      } else if (plan == 'lifetime') {
        // Written only after a store purchase is verified.
        lifetimePlans++;
      }
    }

    return AdminOverview(
      totalUsers: totalUsers,
      activePro: activePro,
      monthlyPlans: monthlyPlans,
      yearlyPlans: yearlyPlans,
      lifetimePlans: lifetimePlans,
      manualGrants: manualGrants,
      totalTickets: totalTickets,
      openTickets: openTickets,
      successfulReferrals: successfulReferrals,
    );
  }

  final int totalUsers;
  final int activePro;
  final int monthlyPlans;
  final int yearlyPlans;
  final int lifetimePlans;
  final int manualGrants;
  final int totalTickets;
  final int openTickets;
  final int successfulReferrals;

  /// Share of registered users with active PRO, from 0 to 1.
  double get proConversion => totalUsers == 0 ? 0 : activePro / totalUsers;
}

enum AdminUserSort { lastActive, newest, alphabetical, activity }

/// Builds the ticket update. `repliedAt` changes only when the reply text
/// actually changes, so status-only edits keep the original send date.
Map<String, Object?> buildTicketUpdate({
  required TicketStatus status,
  required String adminResponse,
  required String? previousResponse,
  required Object serverNow,
  required Object deleteField,
}) {
  final response = adminResponse.trim();
  final previous = (previousResponse ?? '').trim();
  return {
    'adminResponse': response,
    'status': status.firestoreValue,
    'updatedAt': serverNow,
    if (response.isNotEmpty && response != previous) 'repliedAt': serverNow,
    if (response.isEmpty && previous.isNotEmpty) 'repliedAt': deleteField,
  };
}

List<AdminUserRecord> filterAdminUsersBySegment(
  Iterable<AdminUserRecord> users,
  UserActivitySegment? segment, {
  required DateTime now,
}) {
  if (segment == null) return users.toList(growable: false);
  return users
      .where((user) => user.activitySegmentAt(now) == segment)
      .toList(growable: false);
}

enum AdminPaymentState { googlePlay, trial, granted, unsynced, expiredOrUnpaid }

enum AdminSubscriptionPlan { monthly, yearly, other }

enum AdminSubscriptionRetention { all, expiringSoon, canceled }

List<AdminUserRecord> filterAdminSubscriptions(
  Iterable<AdminUserRecord> users, {
  AdminSubscriptionPlan? plan,
  AdminSubscriptionRetention retention =
      AdminSubscriptionRetention.all,
  required DateTime now,
}) {
  return users.where((user) {
    if (plan != null && user.normalizedSubscriptionPlan != plan) return false;
    return switch (retention) {
      AdminSubscriptionRetention.all => true,
      AdminSubscriptionRetention.expiringSoon =>
        user.expiresWithinSevenDays(now),
      AdminSubscriptionRetention.canceled => user.isCanceled,
    };
  }).toList(growable: false);
}

List<AdminUserRecord> sortAdminUsers(
  Iterable<AdminUserRecord> users,
  AdminUserSort sort, {
  DateTime? now,
}) {
  final result = users.toList();
  final reference = now ?? DateTime.now();
  final segmentRank = <String, int>{
    if (sort == AdminUserSort.activity)
      for (final user in result)
        user.id: kActivitySegmentOrder.indexOf(
          user.activitySegmentAt(reference),
        ),
  };
  int compareText(AdminUserRecord first, AdminUserRecord second) {
    String sortName(AdminUserRecord user) =>
        (user.displayName.trim().isEmpty ? user.email : user.displayName)
            .trim()
            .toLowerCase();
    final nameOrder = sortName(first).compareTo(sortName(second));
    return nameOrder == 0
        ? first.email.trim().toLowerCase().compareTo(
            second.email.trim().toLowerCase(),
          )
        : nameOrder;
  }

  int compareNullableDates(
    DateTime? first,
    DateTime? second,
  ) {
    if (first == null) return second == null ? 0 : 1;
    if (second == null) return -1;
    return second.compareTo(first);
  }

  result.sort((first, second) {
    final primary = switch (sort) {
      AdminUserSort.lastActive =>
        compareNullableDates(first.lastActiveAt, second.lastActiveAt),
      AdminUserSort.newest =>
        compareNullableDates(first.createdAt, second.createdAt),
      AdminUserSort.alphabetical => compareText(first, second),
      AdminUserSort.activity => () {
        final rank = segmentRank[first.id]!.compareTo(segmentRank[second.id]!);
        if (rank != 0) return rank;
        final days = second.activeDaysEstimate.compareTo(
          first.activeDaysEstimate,
        );
        if (days != 0) return days;
        return compareNullableDates(first.lastActiveAt, second.lastActiveAt);
      }(),
    };
    return primary == 0 ? compareText(first, second) : primary;
  });
  return result;
}

class AdminUserRecord {
  const AdminUserRecord({
    required this.id,
    required this.email,
    required this.displayName,
    required this.isPro,
    required this.subscriptionPlan,
    this.subscriptionStatus = '',
    required this.proExpiryDate,
    this.purchasedAt,
    this.lastVerifiedAt,
    this.orderId = '',
    this.purchaseToken = '',
    required this.successfulReferralsCount,
    required this.adminGrantedPro,
    required this.createdAt,
    required this.lastActiveAt,
    required this.authProviders,
    this.activeDaysCount,
    this.appVersion = '',
    this.platform = '',
    this.tanksCount,
  });

  final String id;
  final String email;
  final String displayName;
  final bool isPro;
  final String subscriptionPlan;
  final String subscriptionStatus;
  final DateTime? proExpiryDate;
  final DateTime? purchasedAt;
  final DateTime? lastVerifiedAt;
  final String orderId;
  final String purchaseToken;
  final int successfulReferralsCount;
  final bool adminGrantedPro;
  final DateTime? createdAt;
  final DateTime? lastActiveAt;
  final List<String> authProviders;

  /// Distinct active days counted by the app; null for older accounts.
  final int? activeDaysCount;
  final String appVersion;
  final String platform;
  final int? tanksCount;

  bool get hasExactActiveDays => activeDaysCount != null;

  int get activeDaysEstimate => estimateActiveDays(
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    activeDaysCount: activeDaysCount,
  );

  UserActivitySegment activitySegmentAt(DateTime now) => classifyUserActivity(
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    activeDaysCount: activeDaysCount,
    now: now,
  );

  bool get isManualGrant =>
      subscriptionPlan.toLowerCase() == 'manual' ||
      subscriptionPlan.toLowerCase() == 'admin' ||
      adminGrantedPro;

  AdminSubscriptionPlan get normalizedSubscriptionPlan {
    final value = subscriptionPlan.toLowerCase();
    if (value.contains('year') || value.contains('annual') || value.contains('rocz')) {
      return AdminSubscriptionPlan.yearly;
    }
    if (value.contains('month') || value.contains('mies')) {
      return AdminSubscriptionPlan.monthly;
    }
    return AdminSubscriptionPlan.other;
  }

  bool get hasGooglePlayOrder =>
      orderId.trim().isNotEmpty || purchaseToken.trim().isNotEmpty;

  bool get hasPurchasePlan =>
      hasGooglePlayOrder ||
      normalizedSubscriptionPlan != AdminSubscriptionPlan.other;

  String get normalizedSubscriptionStatus =>
      subscriptionStatus.trim().isEmpty
          ? (isPro ? 'UNKNOWN' : 'FREE')
          : subscriptionStatus.toUpperCase();

  bool get isCanceled =>
      const {'CANCELED', 'CANCELLED'}.contains(normalizedSubscriptionStatus);

  bool get hasExpired =>
      proExpiryDate != null && !proExpiryDate!.isAfter(DateTime.now());

  bool expiresWithinSevenDays(DateTime now) {
    final expiry = proExpiryDate;
    return isPro &&
        expiry != null &&
        expiry.isAfter(now) &&
        !expiry.isAfter(now.add(const Duration(days: 7)));
  }

  Duration? remainingProDurationAt(DateTime now) {
    final expiry = proExpiryDate;
    if (!isPro || expiry == null || !expiry.isAfter(now)) return null;
    return expiry.difference(now);
  }

  /// PRO account whose store purchase has not reached the backend yet. The
  /// order fields are written together with the `play_purchases` record.
  bool get isMissingStoreRecord =>
      isPro &&
      subscriptionStatus.trim().toLowerCase() == 'pro' &&
      !hasGooglePlayOrder &&
      !isManualGrant;

  AdminPaymentState paymentStateAt(DateTime now) {
    if (isMissingStoreRecord) return AdminPaymentState.unsynced;
    final expiry = proExpiryDate;
    if ((expiry != null && !expiry.isAfter(now)) ||
        const {'EXPIRED', 'PENDING', 'ON_HOLD'}.contains(
          normalizedSubscriptionStatus,
        )) {
      return AdminPaymentState.expiredOrUnpaid;
    }
    if (hasGooglePlayOrder &&
        const {
          'ACTIVE',
          'IN_GRACE_PERIOD',
          'UNKNOWN',
          'CANCELED',
          'CANCELLED',
        }.contains(
          normalizedSubscriptionStatus,
        )) {
      return isPro
          ? AdminPaymentState.googlePlay
          : AdminPaymentState.expiredOrUnpaid;
    }
    if (normalizedSubscriptionStatus == 'TRIAL' ||
        subscriptionPlan.toLowerCase() == 'trial') {
      return AdminPaymentState.trial;
    }
    return isPro
        ? AdminPaymentState.granted
        : AdminPaymentState.expiredOrUnpaid;
  }

  bool isProActiveAt(DateTime now) =>
      isPro && (proExpiryDate == null || proExpiryDate!.isAfter(now));

  factory AdminUserRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) => AdminUserRecord.fromMap(document.id, document.data());

  factory AdminUserRecord.fromMap(String id, Map<String, dynamic> data) {
    return AdminUserRecord(
      id: id,
      email: data['email'] as String? ?? '',
      displayName:
          data['displayName'] as String? ?? data['name'] as String? ?? '',
      isPro: data['isPro'] == true,
      subscriptionPlan: data['subscriptionPlan'] as String? ?? '',
      subscriptionStatus: data['subscriptionStatus'] as String? ?? '',
      proExpiryDate:
          _dateFromValue(data['proUntil']) ??
          _dateFromValue(data['proExpiryDate']),
      purchasedAt: _dateFromValue(data['purchasedAt']),
      lastVerifiedAt:
          _dateFromValue(data['lastVerifiedAt']) ??
          _dateFromValue(data['purchaseVerifiedAt']),
      orderId: data['orderId'] as String? ?? '',
      purchaseToken: data['purchaseToken'] as String? ?? '',
      successfulReferralsCount:
          (data['successfulReferralsCount'] as num?)?.toInt() ?? 0,
      adminGrantedPro: data['adminGrantedPro'] == true,
      createdAt: _dateFromValue(data['createdAt']),
      lastActiveAt: _dateFromValue(data['lastActiveAt']),
      authProviders: (data['authProviders'] as List? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      activeDaysCount: _nonNegativeInt(data['activeDaysCount']),
      appVersion: _shortString(data['appVersion']),
      platform: _shortString(data['platform']),
      tanksCount: _nonNegativeInt(data['tanksCount']),
    );
  }
}

int? _nonNegativeInt(Object? value) {
  if (value is! num) return null;
  final result = value.toInt();
  return result < 0 ? null : result;
}

String _shortString(Object? value) => value is String ? value.trim() : '';

class AdminInvitedUser {
  const AdminInvitedUser({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.isCompleted,
  });

  final String userId;
  final String email;
  final String displayName;
  final bool isCompleted;
}

DateTime? _dateFromValue(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
