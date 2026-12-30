import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/recurrence_interval.dart';
import '../utils/reminder_notifications.dart';
import 'firestore_sync_status.dart';
import '../models/journal_preparation.dart';

enum JournalEntryType {
  waterChange,
  filter,
  trimming,
  medication,
  cleaning,
  fertilizing,
  biological,
  waterTreatment,
  waterTest,
  ai,
}

extension JournalEntryTypeLabel on JournalEntryType {
  String get label {
    switch (this) {
      case JournalEntryType.waterChange:
        return 'Podmiana wody';
      case JournalEntryType.filter:
        return 'Filtr';
      case JournalEntryType.trimming:
        return 'Przycinanie';
      case JournalEntryType.medication:
        return 'Leki';
      case JournalEntryType.cleaning:
        return 'Czyszczenie';
      case JournalEntryType.fertilizing:
        return 'Nawozy';
      case JournalEntryType.biological:
        return 'Bakterie / preparaty biologiczne';
      case JournalEntryType.waterTreatment:
        return 'Uzdatniacze / kondycjonery wody';
      case JournalEntryType.waterTest:
        return 'Test wody';
      case JournalEntryType.ai:
        return 'AI';
    }
  }
}

class JournalEntryModel {
  const JournalEntryModel({
    required this.id,
    required this.aquariumId,
    required this.timestamp,
    required this.entryType,
    required this.title,
    required this.notes,
    this.percentageWaterChanged,
    this.attachedWaterParameters,
    this.tags = const [],
    this.category,
    this.fertilizerName,
    this.fertilizerDose,
    this.fertilizerUnit,
    this.biologicalProductName,
    this.biologicalDose,
    this.biologicalUnit,
    this.isLocalOnly = false,
    this.preparations = const [],
    this.taskCompleted = false,
    this.scheduledDate,
    this.nextScheduledDate,
  });

  final String id;
  final String aquariumId;
  final DateTime timestamp;
  final JournalEntryType entryType;
  final String title;
  final String notes;
  final double? percentageWaterChanged;
  final Map<String, double>? attachedWaterParameters;
  final List<String> tags;
  final String? category;
  final String? fertilizerName;
  final double? fertilizerDose;
  final String? fertilizerUnit;
  final String? biologicalProductName;
  final double? biologicalDose;
  final String? biologicalUnit;
  final bool isLocalOnly;
  final List<JournalPreparation> preparations;
  final bool taskCompleted;
  final DateTime? scheduledDate;
  final DateTime? nextScheduledDate;

  List<JournalPreparation> get effectivePreparations {
    if (preparations.isNotEmpty) return preparations;
    if (biologicalProductName?.trim().isNotEmpty == true) {
      return [
        JournalPreparation(
          name: biologicalProductName!,
          dose: biologicalDose,
          unit: biologicalUnit ?? 'ml',
        ),
      ];
    }
    if (fertilizerName?.trim().isNotEmpty == true) {
      return [
        JournalPreparation(
          name: fertilizerName!,
          dose: fertilizerDose,
          unit: fertilizerUnit ?? 'ml',
        ),
      ];
    }
    return const [];
  }

  JournalEntryModel copyWith({
    String? id,
    String? aquariumId,
    DateTime? timestamp,
    JournalEntryType? entryType,
    String? title,
    String? notes,
    double? percentageWaterChanged,
    Map<String, double>? attachedWaterParameters,
    List<String>? tags,
    String? category,
    String? fertilizerName,
    double? fertilizerDose,
    String? fertilizerUnit,
    String? biologicalProductName,
    double? biologicalDose,
    String? biologicalUnit,
    bool? isLocalOnly,
    List<JournalPreparation>? preparations,
    bool? taskCompleted,
    DateTime? scheduledDate,
    DateTime? nextScheduledDate,
  }) => JournalEntryModel(
    id: id ?? this.id,
    aquariumId: aquariumId ?? this.aquariumId,
    timestamp: timestamp ?? this.timestamp,
    entryType: entryType ?? this.entryType,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    percentageWaterChanged:
        percentageWaterChanged ?? this.percentageWaterChanged,
    attachedWaterParameters:
        attachedWaterParameters ?? this.attachedWaterParameters,
    tags: tags ?? this.tags,
    category: category ?? this.category,
    fertilizerName: fertilizerName ?? this.fertilizerName,
    fertilizerDose: fertilizerDose ?? this.fertilizerDose,
    fertilizerUnit: fertilizerUnit ?? this.fertilizerUnit,
    biologicalProductName:
        biologicalProductName ?? this.biologicalProductName,
    biologicalDose: biologicalDose ?? this.biologicalDose,
    biologicalUnit: biologicalUnit ?? this.biologicalUnit,
    isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    preparations: preparations ?? this.preparations,
    taskCompleted: taskCompleted ?? this.taskCompleted,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    nextScheduledDate: nextScheduledDate ?? this.nextScheduledDate,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'aquariumId': aquariumId,
    'timestamp': Timestamp.fromDate(timestamp),
    'entryType': entryType.name,
    'title': title,
    'notes': notes,
    'percentageWaterChanged': percentageWaterChanged,
    'attachedWaterParameters': attachedWaterParameters,
    'tags': tags,
    if (category != null) 'category': category,
    if (fertilizerName != null) 'fertilizerName': fertilizerName,
    if (fertilizerDose != null) 'fertilizerDose': fertilizerDose,
    if (fertilizerUnit != null) 'fertilizerUnit': fertilizerUnit,
    if (biologicalProductName != null)
      'biologicalProductName': biologicalProductName,
    if (biologicalDose != null) 'biologicalDose': biologicalDose,
    if (biologicalUnit != null) 'biologicalUnit': biologicalUnit,
    if (preparations.isNotEmpty)
      'preparations': preparations
          .map((item) => item.toMap())
          .toList(growable: false),
    if (taskCompleted) 'taskCompleted': true,
    if (scheduledDate != null)
      'scheduledDate': Timestamp.fromDate(scheduledDate!),
    if (nextScheduledDate != null)
      'nextDueDate': Timestamp.fromDate(nextScheduledDate!),
  };

  factory JournalEntryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) => JournalEntryModel.fromMap(
    snapshot.data(),
    idFallback: snapshot.id,
  );

  factory JournalEntryModel.fromMap(
    Map<String, dynamic>? map, {
    String idFallback = '',
  }) {
    final data = map ?? const <String, dynamic>{};
    return JournalEntryModel(
      id: _string(data['id'], idFallback),
      aquariumId: _string(data['aquariumId']),
      timestamp: _date(data['timestamp']) ?? DateTime.now(),
      entryType: _entryType(data['entryType']),
      title: _string(data['title'], 'Wpis dziennika'),
      notes: _string(data['notes']),
      percentageWaterChanged: _doubleOrNull(data['percentageWaterChanged']),
      attachedWaterParameters: (data['attachedWaterParameters'] as Map?)?.map(
        (key, value) => MapEntry(key.toString(), (value as num).toDouble()),
      ),
      tags: List<String>.from(data['tags'] as List? ?? const []),
      category: data['category'] as String?,
      fertilizerName: data['fertilizerName'] as String?,
      fertilizerDose: _doubleOrNull(data['fertilizerDose']),
      fertilizerUnit: data['fertilizerUnit'] as String?,
      biologicalProductName: data['biologicalProductName'] as String?,
      biologicalDose: _doubleOrNull(data['biologicalDose']),
      biologicalUnit: data['biologicalUnit'] as String?,
      preparations: (data['preparations'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                JournalPreparation.fromMap(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
      taskCompleted:
          data['taskCompleted'] == true ||
          _string(data['notes']) == 'Przypomnienie wykonane' ||
          _string(data['notes']) == 'Zadanie wykonane',
      scheduledDate: _date(data['scheduledDate']),
      nextScheduledDate: _date(data['nextDueDate']),
    );
  }
}

class ReminderModel {
  const ReminderModel({
    required this.id,
    required this.aquariumId,
    required this.title,
    required this.intervalDays,
    required this.nextDueDate,
    required this.isRecurring,
    required this.isCompleted,
    required this.isProFeature,
    this.intervalCount,
    this.intervalUnit = RecurrenceUnit.days,
    this.taskType = 'custom',
    this.isEnabled = true,
  });

  final String id;
  final String aquariumId;
  final String title;
  final int intervalDays;
  final DateTime nextDueDate;
  final bool isRecurring;
  final bool isCompleted;
  final bool isProFeature;
  final int? intervalCount;
  final RecurrenceUnit intervalUnit;
  final String taskType;
  final bool isEnabled;

  int get repeatCount => intervalCount ?? intervalDays;

  ReminderModel copyWith({
    String? id,
    String? aquariumId,
    String? title,
    int? intervalDays,
    DateTime? nextDueDate,
    bool? isRecurring,
    bool? isCompleted,
    bool? isProFeature,
    int? intervalCount,
    RecurrenceUnit? intervalUnit,
    String? taskType,
    bool? isEnabled,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      aquariumId: aquariumId ?? this.aquariumId,
      title: title ?? this.title,
      intervalDays: intervalDays ?? this.intervalDays,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      isRecurring: isRecurring ?? this.isRecurring,
      isCompleted: isCompleted ?? this.isCompleted,
      isProFeature: isProFeature ?? this.isProFeature,
      intervalCount: intervalCount ?? this.intervalCount,
      intervalUnit: intervalUnit ?? this.intervalUnit,
      taskType: taskType ?? this.taskType,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'aquariumId': aquariumId,
    'title': title,
    'intervalDays': intervalDays,
    'repeatIntervalDays': isRecurring
        ? recurrenceIntervalDays(repeatCount, intervalUnit)
        : null,
    'intervalCount': repeatCount,
    'intervalUnit': intervalUnit.name,
    'nextDueDate': Timestamp.fromDate(nextDueDate),
    'dueDate': Timestamp.fromDate(nextDueDate),
    'tankId': aquariumId,
    'isRecurring': isRecurring,
    'isCompleted': isCompleted,
    'isProFeature': isProFeature,
    'isEnabled': isEnabled,
    'taskType': taskType,
  };

  factory ReminderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) => ReminderModel.fromMap(snapshot.data(), idFallback: snapshot.id);

  factory ReminderModel.fromMap(
    Map<String, dynamic>? map, {
    String idFallback = '',
  }) {
    final data = map ?? const <String, dynamic>{};
    final legacyDays =
        (data['intervalDays'] as num?)?.toInt() ??
        (data['repeatIntervalDays'] as num?)?.toInt() ??
        1;
    final legacyInterval = recurrenceFromLegacyDays(legacyDays);
    return ReminderModel(
      id: _string(data['id'], idFallback),
      aquariumId: _string(data['aquariumId'], _string(data['tankId'])),
      title: _string(data['title'], 'Przypomnienie'),
      intervalDays: legacyDays,
      intervalCount:
          (data['intervalCount'] as num?)?.toInt() ?? legacyInterval.count,
      intervalUnit: data['intervalUnit'] == null
          ? legacyInterval.unit
          : recurrenceUnitFromName(data['intervalUnit']),
      nextDueDate:
          _date(data['nextDueDate']) ??
          _date(data['dueDate']) ??
          DateTime.now(),
      isRecurring:
          data['isRecurring'] == true || data['repeatIntervalDays'] != null,
      isCompleted: data['isCompleted'] as bool? ?? false,
      isProFeature: data['isProFeature'] as bool? ?? false,
      taskType: _string(data['taskType'], 'custom'),
      isEnabled: data['isEnabled'] as bool? ?? true,
    );
  }

  ReminderModel completed(DateTime completedAt) {
    if (isCompleted) return this;
    return copyWith(
      nextDueDate: isRecurring
          ? nextRecurrenceAfterCompletion(
              completedAt,
              nextDueDate,
              repeatCount,
              intervalUnit,
            )
          : nextDueDate,
      isCompleted: !isRecurring,
    );
  }

  int notificationId() =>
      stableNotificationId('aquarium-reminder', '$aquariumId:$id');
}

class MaintenanceTaskModel {
  const MaintenanceTaskModel({
    required this.id,
    required this.aquariumId,
    required this.taskType,
    required this.title,
    required this.repeatFrequencyDays,
    required this.lastPerformedDate,
    required this.nextDueDate,
    this.intervalCount,
    this.intervalUnit = RecurrenceUnit.days,
  });

  final String id;
  final String aquariumId;
  final String taskType;
  final String title;
  final int repeatFrequencyDays;
  final DateTime lastPerformedDate;
  final DateTime nextDueDate;
  final int? intervalCount;
  final RecurrenceUnit intervalUnit;

  int get repeatCount => intervalCount ?? repeatFrequencyDays;

  Map<String, dynamic> toMap() => {
    'id': id,
    'aquariumId': aquariumId,
    'taskType': taskType,
    'title': title,
    'repeatFrequencyDays': repeatFrequencyDays,
    'intervalCount': repeatCount,
    'intervalUnit': intervalUnit.name,
    'lastPerformedDate': Timestamp.fromDate(lastPerformedDate),
    'nextDueDate': Timestamp.fromDate(nextDueDate),
  };

  factory MaintenanceTaskModel.fromMap(
    Map<String, dynamic> data, {
    String idFallback = '',
  }) {
    final lastPerformed = _date(data['lastPerformedDate']) ?? DateTime.now();
    final legacyDays = (data['repeatFrequencyDays'] as num?)?.toInt() ?? 7;
    final legacyInterval = recurrenceFromLegacyDays(legacyDays);
    return MaintenanceTaskModel(
      id: _string(data['id'], idFallback),
      aquariumId: _string(data['aquariumId']),
      taskType: _string(data['taskType'], 'custom'),
      title: _string(data['title'], 'Zadanie konserwacyjne'),
      repeatFrequencyDays: legacyDays,
      intervalCount:
          (data['intervalCount'] as num?)?.toInt() ?? legacyInterval.count,
      intervalUnit: data['intervalUnit'] == null
          ? legacyInterval.unit
          : recurrenceUnitFromName(data['intervalUnit']),
      lastPerformedDate: lastPerformed,
      nextDueDate: _date(data['nextDueDate']) ?? lastPerformed,
    );
  }

  factory MaintenanceTaskModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    return MaintenanceTaskModel.fromMap(
      snapshot.data() ?? const <String, dynamic>{},
      idFallback: snapshot.id,
    );
  }

  MaintenanceTaskModel completed(DateTime performedAt) {
    if (repeatFrequencyDays < 1) {
      throw ArgumentError.value(
        repeatFrequencyDays,
        'repeatFrequencyDays',
        'Must be positive.',
      );
    }
    return MaintenanceTaskModel(
      id: id,
      aquariumId: aquariumId,
      taskType: taskType,
      title: title,
      repeatFrequencyDays: repeatFrequencyDays,
      lastPerformedDate: performedAt,
      nextDueDate: nextRecurrenceDate(
        performedAt,
        nextDueDate,
        repeatCount,
        intervalUnit,
      ),
      intervalCount: repeatCount,
      intervalUnit: intervalUnit,
    );
  }
}

class AquariumJournalServiceException implements Exception {
  const AquariumJournalServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AquariumJournalService {
  AquariumJournalService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _collection(
    String userId,
    String aquariumId,
    String collection,
  ) {
    _requirePathId(userId, 'userId');
    _requirePathId(aquariumId, 'aquariumId');
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('aquariums')
        .doc(aquariumId)
        .collection(collection);
  }

  String _userId() {
    final userId = _auth.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      throw const AquariumJournalServiceException(
        'Zaloguj się, aby korzystać z dziennika i przypomnień.',
      );
    }
    return userId;
  }

  Stream<List<JournalEntryModel>> getJournalEntries(String aquariumId) {
    return _stream(
      _collection(_userId(), aquariumId, 'journal')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map(
            (snapshot) =>
                snapshot.docs.map(JournalEntryModel.fromFirestore).toList(),
          ),
    );
  }

  Stream<List<ReminderModel>> getReminders(String aquariumId) {
    return _stream(
      _collection(_userId(), aquariumId, 'reminders').snapshots().map(
        (snapshot) => snapshot.docs.map(ReminderModel.fromFirestore).toList()
          ..sort(
            (first, second) => first.nextDueDate.compareTo(second.nextDueDate),
          ),
      ),
    );
  }

  Stream<List<MaintenanceTaskModel>> getMaintenanceTasks(String aquariumId) {
    return _stream(
      _collection(_userId(), aquariumId, 'maintenance_tasks')
          .orderBy('nextDueDate')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(MaintenanceTaskModel.fromFirestore)
                .toList(growable: false),
          ),
    );
  }

  Future<void> addMaintenanceTask(MaintenanceTaskModel task) async {
    await _write(
      _collection(_userId(), task.aquariumId, 'maintenance_tasks'),
      task.id,
      task.toMap(),
    );
  }

  Future<MaintenanceTaskModel> saveMaintenanceTask(
    MaintenanceTaskModel task,
  ) async {
    try {
      final collection = _collection(
        _userId(),
        task.aquariumId,
        'maintenance_tasks',
      );
      final reference = task.id.isEmpty
          ? collection.doc()
          : collection.doc(task.id);
      final saved = MaintenanceTaskModel(
        id: reference.id,
        aquariumId: task.aquariumId,
        taskType: task.taskType,
        title: task.title,
        repeatFrequencyDays: task.repeatFrequencyDays,
        lastPerformedDate: task.lastPerformedDate,
        nextDueDate: task.nextDueDate,
        intervalCount: task.repeatCount,
        intervalUnit: task.intervalUnit,
      );
      await reference.set(saved.toMap());
      await FirestoreSyncStatus.recordSuccessfulSync();
      return saved;
    } catch (error) {
      throw AquariumJournalServiceException(_message(error));
    }
  }

  Future<MaintenanceTaskModel> completeMaintenanceTask(
    MaintenanceTaskModel task, {
    DateTime? completedAt,
  }) async {
    final performedAt = completedAt ?? DateTime.now();
    final updated = task.completed(performedAt);
    final completionId = reminderCompletionId(task.id, task.nextDueDate);
    final batch = _firestore.batch();
    batch.set(
      _collection(_userId(), task.aquariumId, 'maintenance_tasks').doc(task.id),
      updated.toMap(),
    );
    batch.set(
      _collection(_userId(), task.aquariumId, 'journal').doc(completionId),
      {
        'id': completionId,
        'aquariumId': task.aquariumId,
        'timestamp': Timestamp.fromDate(performedAt),
        'entryType': _journalEntryTypeForTask(task.taskType),
        'title': task.title,
        'notes': 'Zadanie wykonane',
        'tags': const ['zadanie'],
        'taskCompleted': true,
        'scheduledDate': Timestamp.fromDate(task.nextDueDate),
        'nextDueDate': Timestamp.fromDate(updated.nextDueDate),
      },
    );
    await batch.commit();
    await FirestoreSyncStatus.recordSuccessfulSync();
    return updated;
  }

  Future<void> deleteMaintenanceTask(MaintenanceTaskModel task) async {
    try {
      _requirePathId(task.id, 'maintenanceTaskId');
      await _collection(
        _userId(),
        task.aquariumId,
        'maintenance_tasks',
      ).doc(task.id).delete();
      await FirestoreSyncStatus.recordSuccessfulSync();
    } catch (error) {
      throw AquariumJournalServiceException(_message(error));
    }
  }

  Future<void> addJournalEntry(JournalEntryModel entry) async {
    await _write(
      _collection(_userId(), entry.aquariumId, 'journal'),
      entry.id,
      entry.toMap(),
    );
  }

  Future<JournalEntryModel?> getLastFertilizingEntry(String aquariumId) async {
    try {
      final snapshot = await _collection(
        _userId(),
        aquariumId,
        'journal',
      ).orderBy('timestamp', descending: true).get();
      return latestFertilizingEntry(
        snapshot.docs.map(JournalEntryModel.fromFirestore),
        aquariumId,
      );
    } catch (error) {
      throw AquariumJournalServiceException(_message(error));
    }
  }

  Future<void> updateJournalEntry(JournalEntryModel entry) async {
    _requirePathId(entry.id, 'journalEntryId');
    await _write(
      _collection(_userId(), entry.aquariumId, 'journal'),
      entry.id,
      entry.toMap(),
    );
  }

  Future<void> deleteJournalEntry(JournalEntryModel entry) async {
    try {
      _requirePathId(entry.id, 'journalEntryId');
      await _collection(
        _userId(),
        entry.aquariumId,
        'journal',
      ).doc(entry.id).delete();
      await FirestoreSyncStatus.recordSuccessfulSync();
    } catch (error) {
      throw AquariumJournalServiceException(_message(error));
    }
  }

  Future<void> addReminder(ReminderModel reminder) async {
    await _write(
      _collection(_userId(), reminder.aquariumId, 'reminders'),
      reminder.id,
      reminder.toMap(),
    );
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await _write(
      _collection(_userId(), reminder.aquariumId, 'reminders'),
      reminder.id,
      reminder.toMap(),
    );
  }

  Future<ReminderModel> markReminderCompleted(
    ReminderModel reminder, {
    DateTime? completedAt,
  }) async {
    final performedAt = completedAt ?? DateTime.now();
    final updated = reminder.completed(performedAt);
    if (updated == reminder) return reminder;
    final completionId = reminderCompletionId(
      reminder.id,
      reminder.nextDueDate,
    );
    final batch = _firestore.batch();
    final reminderReference = _collection(
      _userId(),
      reminder.aquariumId,
      'reminders',
    ).doc(reminder.id);
    batch.set(reminderReference, updated.toMap());
    final journalReference = _collection(
      _userId(),
      reminder.aquariumId,
      'journal',
    ).doc(completionId);
    batch.set(journalReference, {
      'id': completionId,
      'aquariumId': reminder.aquariumId,
      'timestamp': Timestamp.fromDate(performedAt),
      'entryType': _journalEntryTypeForTask(reminder.taskType),
      'title': reminder.title,
      'notes': 'Zadanie wykonane',
      'tags': const ['zadanie'],
      'taskCompleted': true,
      'scheduledDate': Timestamp.fromDate(reminder.nextDueDate),
      if (updated.isRecurring)
        'nextDueDate': Timestamp.fromDate(updated.nextDueDate),
    });
    await batch.commit();
    await FirestoreSyncStatus.recordSuccessfulSync();
    return updated;
  }

  Future<void> deleteReminder(ReminderModel reminder) async {
    try {
      _requirePathId(reminder.id, 'reminderId');
      await _collection(
        _userId(),
        reminder.aquariumId,
        'reminders',
      ).doc(reminder.id).delete();
      await FirestoreSyncStatus.recordSuccessfulSync();
    } catch (error) {
      throw AquariumJournalServiceException(_message(error));
    }
  }

  Future<void> _write(
    CollectionReference<Map<String, dynamic>> collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final reference = id.isEmpty ? collection.doc() : collection.doc(id);
      await reference.set({...data, 'id': reference.id});
      await FirestoreSyncStatus.recordSuccessfulSync();
    } catch (error) {
      throw AquariumJournalServiceException(_message(error));
    }
  }

  Stream<List<T>> _stream<T>(Stream<List<T>> stream) {
    return stream.handleError((Object error) {
      throw AquariumJournalServiceException(_message(error));
    });
  }

  void _requirePathId(String value, String name) {
    if (value.trim().isEmpty) {
      throw AquariumJournalServiceException(
        'Nie można wykonać operacji bez poprawnego identyfikatora $name.',
      );
    }
  }

  String _message(Object error) {
    if (error is AquariumJournalServiceException) return error.message;
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Brak uprawnień do danych dziennika.';
        case 'unavailable':
          return 'Baza danych jest chwilowo niedostępna.';
        case 'failed-precondition':
          return 'Operacja wymaga dodatkowej konfiguracji Firebase.';
      }
    }
    return 'Nie udało się zapisać danych dziennika.';
  }
}

String _journalEntryTypeForTask(String taskType) => switch (taskType) {
  'waterChange' => JournalEntryType.waterChange.name,
  'filterClean' || 'filter' => JournalEntryType.filter.name,
  'fertilizer' || 'fertilizing' => JournalEntryType.fertilizing.name,
  'bacteria' || 'biological' || 'bio' =>
    JournalEntryType.biological.name,
  'conditioner' || 'waterTreatment' || 'water_treatment' =>
    JournalEntryType.waterTreatment.name,
  'waterTest' => JournalEntryType.waterTest.name,
  _ => JournalEntryType.cleaning.name,
};

String _string(Object? value, [String fallback = '']) {
  return value is String && value.trim().isNotEmpty ? value : fallback;
}

double? _doubleOrNull(Object? value) =>
    value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

JournalEntryType _entryType(Object? value) {
  return JournalEntryType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => JournalEntryType.cleaning,
  );
}

JournalEntryModel? latestFertilizingEntry(
  Iterable<JournalEntryModel> entries,
  String aquariumId,
) {
  JournalEntryModel? latest;
  for (final entry in entries) {
    if (entry.aquariumId != aquariumId ||
        entry.entryType != JournalEntryType.fertilizing) {
      continue;
    }
    if (latest == null || entry.timestamp.isAfter(latest.timestamp)) {
      latest = entry;
    }
  }
  return latest;
}
