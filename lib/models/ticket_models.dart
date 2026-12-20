import 'package:cloud_firestore/cloud_firestore.dart';

enum TicketCategory {
  bug,
  feature,
  subscription,
  business,
  other;

  String get firestoreValue => name;

  String get emoji {
    switch (this) {
      case TicketCategory.bug:
        return '🐛';
      case TicketCategory.feature:
        return '💡';
      case TicketCategory.subscription:
        return '💳';
      case TicketCategory.business:
        return '🤝';
      case TicketCategory.other:
        return '❓';
    }
  }

  static TicketCategory fromValue(String? value) {
    return TicketCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => TicketCategory.other,
    );
  }
}

enum TicketStatus {
  open,
  inProgress,
  resolved,
  closed;

  String get firestoreValue {
    switch (this) {
      case TicketStatus.open:
        return 'OPEN';
      case TicketStatus.inProgress:
        return 'IN_PROGRESS';
      case TicketStatus.resolved:
        return 'RESOLVED';
      case TicketStatus.closed:
        return 'CLOSED';
    }
  }

  static TicketStatus fromValue(String? value) {
    switch (value) {
      case 'IN_PROGRESS':
        return TicketStatus.inProgress;
      case 'RESOLVED':
        return TicketStatus.resolved;
      case 'CLOSED':
        return TicketStatus.closed;
      default:
        return TicketStatus.open;
    }
  }
}

class TicketModel {
  const TicketModel({
    required this.ticketId,
    required this.userId,
    required this.userEmail,
    required this.category,
    required this.subject,
    required this.description,
    required this.status,
    required this.deviceInfo,
    required this.createdAt,
    required this.updatedAt,
    this.adminResponse,
    this.imageUrl,
    this.repliedAt,
    this.responseReadAt,
    this.updatedAtKnown = true,
  });

  final String ticketId;
  final String userId;
  final String userEmail;
  final TicketCategory category;
  final String subject;
  final String description;
  final TicketStatus status;
  final Map<String, String> deviceInfo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? adminResponse;
  final String? imageUrl;

  /// When the support reply was last sent. Missing on older tickets.
  final DateTime? repliedAt;

  /// When the user opened the reply in the app. Missing on older tickets.
  final DateTime? responseReadAt;

  /// False when the document had no `updatedAt` and [updatedAt] is a fallback.
  final bool updatedAtKnown;

  bool get hasResponse => (adminResponse ?? '').trim().isNotEmpty;

  bool get hasUnreadResponse {
    if (!hasResponse) return false;
    final readAt = responseReadAt;
    if (readAt == null) return true;
    final sentAt = repliedAt;
    return sentAt != null && readAt.isBefore(sentAt);
  }

  TicketModel copyWith({
    TicketStatus? status,
    String? adminResponse,
    DateTime? updatedAt,
    DateTime? repliedAt,
    bool clearRepliedAt = false,
    DateTime? responseReadAt,
    bool clearResponseReadAt = false,
  }) {
    return TicketModel(
      ticketId: ticketId,
      userId: userId,
      userEmail: userEmail,
      category: category,
      subject: subject,
      description: description,
      status: status ?? this.status,
      deviceInfo: deviceInfo,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedAtKnown: updatedAt != null || updatedAtKnown,
      adminResponse: adminResponse ?? this.adminResponse,
      imageUrl: imageUrl,
      repliedAt: clearRepliedAt ? null : (repliedAt ?? this.repliedAt),
      responseReadAt: clearResponseReadAt
          ? null
          : (responseReadAt ?? this.responseReadAt),
    );
  }

  factory TicketModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    return TicketModel.fromMap(
      document.id,
      document.data() ?? const <String, dynamic>{},
    );
  }

  factory TicketModel.fromMap(String id, Map<String, dynamic> data) {
    final rawDeviceInfo = data['deviceInfo'];
    final updatedAt = _dateFromValue(data['updatedAt']);
    return TicketModel(
      ticketId: data['ticketId'] as String? ?? id,
      userId: data['userId'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      category: TicketCategory.fromValue(data['category'] as String?),
      subject: data['subject'] as String? ?? '',
      description: data['description'] as String? ?? '',
      status: TicketStatus.fromValue(data['status'] as String?),
      deviceInfo: rawDeviceInfo is Map
          ? rawDeviceInfo.map(
              (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
            )
          : const <String, String>{},
      createdAt: _dateFromValue(data['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
      updatedAtKnown: updatedAt != null,
      adminResponse: data['adminResponse'] as String?,
      imageUrl: data['imageUrl'] as String?,
      repliedAt: _dateFromValue(data['repliedAt']),
      responseReadAt: _dateFromValue(data['responseReadAt']),
    );
  }
}

DateTime? _dateFromValue(dynamic value) {
  if (value is Timestamp) return value.toDate().toLocal();
  if (value is DateTime) return value.toLocal();
  return null;
}
