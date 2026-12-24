import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/global_promo_config.dart';

/// Reads and (for admins) writes `app_config/promo`.
class GlobalPromoService {
  GlobalPromoService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore,
      _auth = auth;

  static const collection = 'app_config';
  static const documentId = 'promo';

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  DocumentReference<Map<String, dynamic>> get _reference =>
      (_firestore ?? FirebaseFirestore.instance)
          .collection(collection)
          .doc(documentId);

  /// Errors (offline without cache, rules not deployed yet) degrade to
  /// [GlobalPromoConfig.disabled] so they never affect the app.
  Stream<GlobalPromoConfig> watch() => _reference
      .snapshots()
      .map((snapshot) => GlobalPromoConfig.fromMap(snapshot.data()))
      .handleError((Object error) {
        debugPrint('Global promo listener failed: $error');
      });

  Future<GlobalPromoConfig> load() async {
    final snapshot = await _reference.get();
    return GlobalPromoConfig.fromMap(snapshot.data());
  }

  Future<void> save(GlobalPromoConfig config) async {
    if (!config.hasValidRange) {
      throw ArgumentError('Promo end date must be after its start date.');
    }
    final uid = (_auth ?? FirebaseAuth.instance).currentUser?.uid;
    await _reference.set({
      ...config.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (uid != null) 'updatedBy': uid,
    });
  }
}
