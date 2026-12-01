import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../ai_scanner_service.dart';
import '../models/ai_diagnostic_case.dart';
import 'firestore_service.dart' show FirestoreServiceException;
import 'firestore_sync_status.dart';
import 'tank_photo_upload_io.dart'
    if (dart.library.html) 'tank_photo_upload_web.dart'
    as photo_uploader;

class AiDiagnosticCaseSaveResult {
  const AiDiagnosticCaseSaveResult({
    required this.caseItem,
    required this.photoStored,
  });

  final AiDiagnosticCase caseItem;
  final bool photoStored;
}

class AiDiagnosticCaseService {
  AiDiagnosticCaseService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> _cases(
    String userId,
    String aquariumId,
  ) => _firestore
      .collection('users')
      .doc(userId)
      .collection('aquariums')
      .doc(aquariumId)
      .collection('ai_diagnostic_cases');

  Stream<List<AiDiagnosticCase>> watchCases(String aquariumId) {
    try {
      final userId = _requireUserId();
      _requireId(aquariumId, 'aquariumId');
      return _cases(userId, aquariumId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snapshot) =>
                snapshot.docs.map(AiDiagnosticCase.fromFirestore).toList(),
          )
          .handleError((Object error) {
            throw FirestoreServiceException(_message(error));
          });
    } catch (error) {
      return Stream.error(
        error is FirestoreServiceException
            ? error
            : FirestoreServiceException(_message(error)),
      );
    }
  }

  Future<AiDiagnosticCaseSaveResult> saveScan({
    required String aquariumId,
    required AiDiagnosisResult result,
    Uint8List? imageBytes,
    String mimeType = 'image/jpeg',
    DateTime? nextCheckAt,
    String reminderId = '',
  }) async {
    final userId = _requireUserId();
    _requireId(aquariumId, 'aquariumId');
    final reference = _cases(userId, aquariumId).doc();
    final uploaded = await _tryUpload(
      userId: userId,
      aquariumId: aquariumId,
      caseId: reference.id,
      kind: 'initial',
      imageBytes: imageBytes,
      mimeType: mimeType,
    );
    final now = DateTime.now();
    final diagnosticCase = AiDiagnosticCase.fromScan(
      id: reference.id,
      aquariumId: aquariumId,
      result: result,
      createdAt: now,
      initialPhotoUrl: uploaded?.url ?? '',
      initialStoragePath: uploaded?.path ?? '',
      nextCheckAt: nextCheckAt,
      reminderId: reminderId,
    );
    try {
      await reference.set(diagnosticCase.toMap());
      await FirestoreSyncStatus.recordSuccessfulSync();
      return AiDiagnosticCaseSaveResult(
        caseItem: diagnosticCase,
        photoStored: uploaded != null,
      );
    } on FirebaseException catch (error) {
      throw FirestoreServiceException(_message(error));
    } on Object catch (error) {
      throw FirestoreServiceException(_message(error));
    }
  }

  Future<void> updateStatus(
    String aquariumId,
    String caseId,
    AiDiagnosticCaseStatus status,
  ) async {
    final userId = _requireUserId();
    _requireId(aquariumId, 'aquariumId');
    _requireId(caseId, 'caseId');
    try {
      await _cases(userId, aquariumId).doc(caseId).update({
        'status': status.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      await FirestoreSyncStatus.recordSuccessfulSync();
    } on FirebaseException catch (error) {
      throw FirestoreServiceException(_message(error));
    } on Object catch (error) {
      throw FirestoreServiceException(_message(error));
    }
  }

  Future<bool> addFollowUp({
    required String aquariumId,
    required String caseId,
    required String note,
    Uint8List? imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    final userId = _requireUserId();
    _requireId(aquariumId, 'aquariumId');
    _requireId(caseId, 'caseId');
    final safeNote = note.trim();
    if (safeNote.isEmpty && (imageBytes == null || imageBytes.isEmpty)) {
      throw const FirestoreServiceException(
        'Dodaj notatkę albo zdjęcie kontrolne.',
      );
    }
    final followUpId = _firestore.collection('_').doc().id;
    final uploaded = await _tryUpload(
      userId: userId,
      aquariumId: aquariumId,
      caseId: caseId,
      kind: 'followup_$followUpId',
      imageBytes: imageBytes,
      mimeType: mimeType,
    );
    final followUp = AiDiagnosticFollowUp(
      id: followUpId,
      createdAt: DateTime.now(),
      note: safeNote,
      photoUrl: uploaded?.url ?? '',
      storagePath: uploaded?.path ?? '',
    );
    try {
      await _cases(userId, aquariumId).doc(caseId).update({
        'followUps': FieldValue.arrayUnion([followUp.toMap()]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      await FirestoreSyncStatus.recordSuccessfulSync();
      return uploaded != null || imageBytes == null;
    } on FirebaseException catch (error) {
      throw FirestoreServiceException(_message(error));
    } on Object catch (error) {
      throw FirestoreServiceException(_message(error));
    }
  }

  Future<({String path, String url})?> _tryUpload({
    required String userId,
    required String aquariumId,
    required String caseId,
    required String kind,
    required Uint8List? imageBytes,
    required String mimeType,
  }) async {
    if (imageBytes == null || imageBytes.isEmpty) return null;
    final extension = mimeType.contains('png') ? 'png' : 'jpg';
    final path =
        'users/$userId/aquariums/$aquariumId/photos/'
        'ai_case_${caseId}_$kind.$extension';
    final reference = _storage.ref(path);
    try {
      await photo_uploader
          .uploadTankPhotoBytes(
            reference: reference,
            bytes: imageBytes,
            metadata: SettableMetadata(contentType: mimeType),
          )
          .timeout(const Duration(seconds: 12));
      return (path: path, url: await reference.getDownloadURL());
    } on Object catch (error) {
      debugPrint(
        'AI diagnostic photo upload unavailable; saving metadata without '
        'photo: $error',
      );
      try {
        await reference.delete();
      } catch (cleanupError) {
        debugPrint('AI diagnostic photo cleanup failed: $cleanupError');
      }
      return null;
    }
  }

  String _requireUserId() {
    final userId = _auth.currentUser?.uid.trim() ?? '';
    if (userId.isEmpty) {
      throw const FirestoreServiceException(
        'Zaloguj się, aby zapisać historię kontroli AI.',
      );
    }
    return userId;
  }
}

void _requireId(String value, String field) {
  if (value.trim().isEmpty) {
    throw FirestoreServiceException('Brak identyfikatora $field.');
  }
}

String _message(Object error) {
  if (error is FirestoreServiceException) return error.message;
  if (error is FirebaseException) {
    return 'Nie udało się zsynchronizować przypadku AI '
        '(${error.code}). Spróbuj ponownie online.';
  }
  return 'Nie udało się zapisać przypadku AI: $error';
}
