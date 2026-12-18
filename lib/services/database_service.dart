import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/aquarium_model.dart' show waterChangeForReminder;
import '../models/tank_firestore_models.dart';
import '../models/aquarium_reminder.dart';
import '../models/species_models.dart';
import '../models/tank_photo.dart';
import '../utils/reminder_notifications.dart';
import 'firestore_sync_status.dart';
import 'tank_photo_upload_io.dart'
    if (dart.library.html) 'tank_photo_upload_web.dart'
    as photo_uploader;

class DatabaseService {
  DatabaseService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _tanks(String userId) {
    _requirePathId(userId, 'userId');
    return _firestore.collection('users').doc(userId).collection('aquariums');
  }

  CollectionReference<Map<String, dynamic>> _waterParameters(
    String userId,
    String tankId,
  ) {
    _requirePathId(tankId, 'tankId');
    return _tanks(userId).doc(tankId).collection('water_parameters');
  }

  CollectionReference<Map<String, dynamic>> _journalLogs(
    String userId,
    String tankId,
  ) {
    _requirePathId(tankId, 'tankId');
    return _tanks(userId).doc(tankId).collection('journal');
  }

  CollectionReference<Map<String, dynamic>> _reminders(
    String userId,
    String tankId,
  ) {
    _requirePathId(tankId, 'tankId');
    return _tanks(userId).doc(tankId).collection('reminders');
  }

  CollectionReference<Map<String, dynamic>> _aquariumWaterChanges(
    String userId,
    String aquariumId,
  ) => _firestore
      .collection('users')
      .doc(userId)
      .collection('aquariums')
      .doc(aquariumId)
      .collection('water_changes');

  CollectionReference<Map<String, dynamic>> _stocking(
    String userId,
    String tankId,
  ) {
    _requirePathId(tankId, 'tankId');
    return _tanks(userId).doc(tankId).collection('stocking');
  }

  CollectionReference<Map<String, dynamic>> _photos(
    String userId,
    String tankId,
  ) {
    _requirePathId(tankId, 'tankId');
    return _tanks(userId).doc(tankId).collection('photos');
  }

  Stream<List<Tank>> getTanksStream(String userId) =>
      _tanks(userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs.map(Tank.fromFirestore).toList());

  Future<void> addTank(String userId, Tank tank) async {
    final reference = tank.id.isEmpty
        ? _tanks(userId).doc()
        : _tanks(userId).doc(tank.id);
    await reference.set(tank.copyWithId(reference.id).toFirestore());
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> updateTank(String userId, Tank tank) async {
    if (tank.id.isEmpty) throw ArgumentError('Tank id cannot be empty.');
    await _tanks(userId)
        .doc(tank.id)
        .set(tank.toFirestore(), SetOptions(merge: true));
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> deleteTank(String userId, String tankId) async {
    _requirePathId(tankId, 'tankId');
    await _tanks(userId).doc(tankId).delete();
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> addWaterParameter(
    String userId,
    String tankId,
    WaterParameter param,
  ) async {
    final reference = param.id.isEmpty
        ? _waterParameters(userId, tankId).doc()
        : _waterParameters(userId, tankId).doc(param.id);
    await reference.set(param.copyWithId(reference.id).toFirestore());
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Stream<List<WaterParameter>> getWaterParametersStream(
    String userId,
    String tankId,
  ) => _waterParameters(userId, tankId).snapshots().map((snapshot) {
    final parameters = snapshot.docs.map(WaterParameter.fromFirestore).toList();
    parameters.sort(
      (first, second) => second.timestamp.compareTo(first.timestamp),
    );
    return List<WaterParameter>.unmodifiable(parameters);
  });

  Future<void> addJournalLog(
    String userId,
    String tankId,
    JournalLog log,
  ) async {
    final reference = log.id.isEmpty
        ? _journalLogs(userId, tankId).doc()
        : _journalLogs(userId, tankId).doc(log.id);
    await reference.set(log.copyWithId(reference.id).toFirestore());
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Stream<List<JournalLog>> getJournalLogsStream(String userId, String tankId) =>
      _journalLogs(userId, tankId)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs.map(JournalLog.fromFirestore).toList(),
          );

  Stream<List<AquariumReminder>> getRemindersStream(
    String userId,
    String tankId,
  ) => _reminders(userId, tankId).snapshots().map(
    (snapshot) => snapshot.docs
        .map(AquariumReminder.fromFirestore)
        .toList()
      ..sort((first, second) => first.dueDate.compareTo(second.dueDate)),
  );

  Future<AquariumReminder> addReminder(
    String userId,
    String tankId,
    AquariumReminder reminder,
  ) async {
    final reference = reminder.id.isEmpty
        ? _reminders(userId, tankId).doc()
        : _reminders(userId, tankId).doc(reminder.id);
    final savedReminder = reminder.copyWith(id: reference.id, tankId: tankId);
    await reference.set(savedReminder.toFirestore());
    await FirestoreSyncStatus.recordSuccessfulSync();
    return savedReminder;
  }

  Future<void> updateReminder(
    String userId,
    String tankId,
    AquariumReminder reminder,
  ) async {
    if (reminder.id.isEmpty) {
      throw ArgumentError('Reminder id cannot be empty.');
    }
    _requirePathId(reminder.id, 'reminderId');
    await _reminders(userId, tankId)
        .doc(reminder.id)
        .set(
          reminder.copyWith(tankId: tankId).toFirestore(),
          SetOptions(merge: true),
        );
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> deleteReminder(
    String userId,
    String tankId,
    String reminderId,
  ) async {
    _requirePathId(reminderId, 'reminderId');
    await _reminders(userId, tankId).doc(reminderId).delete();
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<AquariumReminder> completeReminder(
    String userId,
    String tankId,
    AquariumReminder reminder, {
    DateTime? completedAt,
  }) async {
    _requirePathId(reminder.id, 'reminderId');
    final performedAt = completedAt ?? DateTime.now();
    final completionId = reminderCompletionId(
      reminder.id,
      reminder.dueDate,
    );
    final updated = reminder
        .copyWith(tankId: tankId)
        .completed(performedAt);
    final batch = _firestore.batch();
    batch.set(
      _reminders(userId, tankId).doc(reminder.id),
      updated.toFirestore(),
    );
    final journalReference = _journalLogs(userId, tankId).doc(completionId);
    batch.set(
      journalReference,
      JournalLog(
        id: completionId,
        timestamp: performedAt,
        activityType: reminder.taskType.name,
        title: reminder.title,
        note: 'Zadanie wykonane',
      ).toFirestore()..addAll({
        'aquariumId': tankId,
        'entryType': switch (reminder.taskType) {
          ReminderTaskType.filterClean => 'filter',
          ReminderTaskType.fertilizer => 'fertilizing',
          _ => reminder.taskType.name,
        },
        'notes': 'Zadanie wykonane',
        'taskCompleted': true,
        'scheduledDate': Timestamp.fromDate(reminder.dueDate),
        if (updated.isRecurring)
          'nextDueDate': Timestamp.fromDate(updated.dueDate),
      }),
    );
    if (reminder.taskType == ReminderTaskType.waterChange) {
      final waterChange = waterChangeForReminder(
        reminderId: reminder.id,
        aquariumId: tankId,
        title: reminder.title,
        completedAt: performedAt,
      );
      final waterChangeData = Map<String, dynamic>.from(waterChange.toMap())
        ..['id'] = completionId
        ..['date'] = Timestamp.fromDate(performedAt);
      batch.set(
        _aquariumWaterChanges(userId, tankId).doc(completionId),
        waterChangeData,
      );
    }
    await batch.commit();
    await FirestoreSyncStatus.recordSuccessfulSync();
    return updated;
  }

  Stream<List<TankStockItem>> getTankStockingStream(
    String userId,
    String tankId,
  ) => _stocking(userId, tankId)
      .orderBy('addedDate')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.map(TankStockItem.fromFirestore).toList(),
      );

  Future<void> addStockItem(
    String userId,
    String tankId,
    TankStockItem item,
  ) async {
    final reference = item.id.isEmpty
        ? _stocking(userId, tankId).doc()
        : _stocking(userId, tankId).doc(item.id);
    await reference.set(
      item.copyWith(id: reference.id, tankId: tankId).toFirestore(),
    );
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> updateStockItem(
    String userId,
    String tankId,
    TankStockItem item,
  ) async {
    if (item.id.isEmpty) throw ArgumentError('Stock item id cannot be empty.');
    await _stocking(userId, tankId)
        .doc(item.id)
        .set(
          item.copyWith(tankId: tankId).toFirestore(),
          SetOptions(merge: true),
        );
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> deleteStockItem(
    String userId,
    String tankId,
    String itemId,
  ) async {
    _requirePathId(itemId, 'itemId');
    await _stocking(userId, tankId).doc(itemId).delete();
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<TankPhoto> uploadTankPhoto(
    String userId,
    String tankId,
    Uint8List imageBytes,
    String caption,
  ) async {
    await _ensurePhotoOwnerAccess(userId, tankId);
    final document = _photos(userId, tankId).doc();
    final storagePath =
        'users/$userId/aquariums/$tankId/photos/${document.id}.jpg';
    final storageReference = _storage.ref(storagePath);
    late TankPhoto photo;
    try {
      await photo_uploader.uploadTankPhotoBytes(
        reference: storageReference,
        bytes: imageBytes,
        metadata: SettableMetadata(contentType: 'image/jpeg'),
      );
      photo = TankPhoto(
        id: document.id,
        tankId: tankId,
        photoUrl: await storageReference.getDownloadURL(),
        storagePath: storagePath,
        caption: caption,
        createdAt: DateTime.now(),
      );
      await document.set(photo.toFirestore());
    } on Object catch (error, stackTrace) {
      try {
        await storageReference.delete();
      } on FirebaseException catch (cleanupError) {
        if (cleanupError.code != 'object-not-found') {
          debugPrint(
            'Nie udało się usunąć niedokończonego uploadu zdjęcia: '
            '$cleanupError\n$stackTrace',
          );
        }
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
    await FirestoreSyncStatus.recordSuccessfulSync();
    return photo;
  }

  Stream<List<TankPhoto>> getTankPhotosStream(String userId, String tankId) =>
      _photos(userId, tankId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs.map(TankPhoto.fromFirestore).toList(),
          );

  Future<void> deleteTankPhoto(
    String userId,
    String tankId,
    TankPhoto photo,
  ) async {
    await _ensurePhotoOwnerAccess(userId, tankId);
    _requirePathId(photo.id, 'photoId');
    await _photos(userId, tankId).doc(photo.id).delete();
    await FirestoreSyncStatus.recordSuccessfulSync();
    if (photo.storagePath.isNotEmpty) {
      await _storage.ref(photo.storagePath).delete();
    }
  }

  Future<void> setCoverPhoto(
    String userId,
    String tankId,
    TankPhoto photo,
  ) async {
    await _ensurePhotoOwnerAccess(userId, tankId);
    final snapshot = await _photos(userId, tankId).get();
    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.update(document.reference, {
        'isCoverPhoto': document.id == photo.id,
      });
    }
    batch.update(_tanks(userId).doc(tankId), {
      'imageUrl': photo.photoUrl,
      'coverPhotoUrl': photo.photoUrl,
      'coverImagePath': photo.storagePath,
    });
    await batch.commit();
    await FirestoreSyncStatus.recordSuccessfulSync();
  }

  Future<void> _ensurePhotoOwnerAccess(String userId, String tankId) async {
    _requirePathId(userId, 'userId');
    _requirePathId(tankId, 'tankId');
    final user = _auth.currentUser;
    if (user == null) {
      throw const PhotoUploadAccessException(
        'Zaloguj się ponownie, aby dodać zdjęcie.',
      );
    }
    if (user.uid != userId) {
      throw const PhotoUploadAccessException(
        'Sesja użytkownika nie odpowiada wybranemu akwarium. Zaloguj się ponownie.',
      );
    }
    try {
      await user.getIdToken(true);
    } on FirebaseAuthException catch (error) {
      throw PhotoUploadAccessException(
        error.code == 'network-request-failed'
            ? 'Nie można odświeżyć sesji. Sprawdź połączenie z internetem.'
            : 'Sesja wygasła. Zaloguj się ponownie i spróbuj jeszcze raz.',
      );
    }
  }

  String _requirePathId(String value, String name) {
    if (value.trim().isEmpty) {
      throw ArgumentError('$name cannot be empty.');
    }
    return value;
  }
}

class PhotoUploadAccessException implements Exception {
  const PhotoUploadAccessException(this.message);

  final String message;

  @override
  String toString() => message;
}

extension on Tank {
  Tank copyWithId(String id) => Tank(
    id: id,
    name: name,
    capacityLiters: capacityLiters,
    dimensions: dimensions,
    createdAt: createdAt,
    imageUrl: imageUrl,
    coverPhotoUrl: coverPhotoUrl,
    coverImagePath: coverImagePath,
  );
}

extension on WaterParameter {
  WaterParameter copyWithId(String id) => WaterParameter(
    id: id,
    timestamp: timestamp,
    pH: pH,
    kh: kh,
    gh: gh,
    no3: no3,
    po4: po4,
    fe: fe,
    k: k,
    mg: mg,
    temp: temp,
    note: note,
    no2: no2,
    co2: co2,
    nh3Nh4: nh3Nh4,
    tds: tds,
  );
}

extension on JournalLog {
  JournalLog copyWithId(String id) => JournalLog(
    id: id,
    timestamp: timestamp,
    activityType: activityType,
    title: title,
    waterReplacedLiters: waterReplacedLiters,
    note: note,
  );
}
