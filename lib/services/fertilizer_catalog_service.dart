import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fertilizer_item.dart';
import 'pro_access_service.dart';

abstract interface class FertilizerCatalogStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class PreferencesFertilizerCatalogStore implements FertilizerCatalogStore {
  @override
  Future<String?> read(String key) async =>
      (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> write(String key, String value) async {
    final saved = await (await SharedPreferences.getInstance()).setString(key, value);
    if (!saved) throw StateError('Fertilizer catalog local write failed.');
  }
}

class FertilizerCatalogSnapshot {
  const FertilizerCatalogSnapshot(this.items, {required this.isAuthoritative});
  final List<FertilizerItem> items;
  final bool isAuthoritative;
}

abstract interface class FertilizerCatalogRemote {
  Stream<FertilizerCatalogSnapshot> watch();
  Future<void> put(FertilizerItem item);
  Future<void> delete(String id);
}

class FirestoreFertilizerCatalogRemote implements FertilizerCatalogRemote {
  FirestoreFertilizerCatalogRemote({
    required String userId,
    FirebaseFirestore? firestore,
  }) {
    _requireId(userId);
    _collection = (firestore ?? FirebaseFirestore.instance)
        .collection('users').doc(userId).collection('fertilizers');
  }

  late final CollectionReference<Map<String, dynamic>> _collection;

  @override
  Stream<FertilizerCatalogSnapshot> watch() =>
      _collection.snapshots(includeMetadataChanges: true).map(
        (snapshot) => FertilizerCatalogSnapshot(
          snapshot.docs.map((doc) =>
            FertilizerItem.fromMap(doc.data(), documentId: doc.id)).toList(),
          isAuthoritative: !snapshot.metadata.isFromCache &&
              !snapshot.metadata.hasPendingWrites,
        ),
      );

  @override
  Future<void> put(FertilizerItem item) {
    _requireId(item.id);
    return _collection.doc(item.id).set(item.toFirestore(), SetOptions(merge: true));
  }

  @override
  Future<void> delete(String id) {
    _requireId(id);
    return _collection.doc(id).delete();
  }
}

class FertilizerLimitException implements Exception {
  const FertilizerLimitException();
}

/// Local writes and their outbox entries are persisted in one envelope.
/// A successful mutation means "saved locally", not "acknowledged by Firestore".
class FertilizerCatalogService extends ChangeNotifier {
  FertilizerCatalogService({
    required this.userId,
    required this.isPro,
    FertilizerCatalogStore? store,
    this.remote,
  }) : _store = store ?? PreferencesFertilizerCatalogStore();

  final String? userId;
  final FertilizerCatalogRemote? remote;
  final bool Function() isPro;
  final FertilizerCatalogStore _store;
  String get storageKey => 'fertilizer_catalog.v1.${userId == null ? 'guest' : 'user.$userId'}';
  Map<String, FertilizerItem> _items = {};
  Map<String, FertilizerItem?> _pending = {};
  Future<void> _queue = Future<void>.value();
  Future<void>? _initialization;
  StreamSubscription<FertilizerCatalogSnapshot>? _subscription;
  Timer? _retry;
  bool _disposed = false;
  bool _syncing = false;
  bool ready = false;
  Object? _error;
  Object? _streamError;
  Object? get error => _error ?? _streamError;

  List<FertilizerItem> get items {
    final result = _items.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return List.unmodifiable(result);
  }
  int get activeCount => _items.values.where((item) => !item.isArchived).length;
  bool get canAddActive => isPro() || activeCount < ProAccessService.freeFertilizerLimit;
  bool get hasPendingWrites => _pending.isNotEmpty;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    try {
      final raw = await _store.read(storageKey);
      if (_disposed) return;
      if (raw != null) {
        final data = jsonDecode(raw);
        if (data is! Map<String, dynamic> ||
            data['items'] is! Map<String, dynamic> ||
            data['pending'] is! Map<String, dynamic>) {
          throw const FormatException('Invalid fertilizer catalog envelope.');
        }
        _items = _decodeItems(data['items'] as Map<String, dynamic>);
        _pending = (data['pending'] as Map<String, dynamic>).map((id, value) {
          _requireId(id);
          if (value == null) return MapEntry(id, null);
          if (value is! Map<String, dynamic>) {
            throw const FormatException('Invalid fertilizer outbox entry.');
          }
          return MapEntry(id, FertilizerItem.fromMap(value, documentId: id));
        });
      }
      ready = true;
      _error = null;
      _listen();
      _notify();
      unawaited(sync());
    } on Object catch (failure, stack) {
      _report(failure, stack);
      rethrow;
    }
  }

  void _listen() {
    if (remote == null || _disposed) return;
    _subscription = remote!.watch().listen((snapshot) {
      unawaited(_enqueue(() async {
        final next = snapshot.isAuthoritative
            ? <String, FertilizerItem>{}
            : Map<String, FertilizerItem>.of(_items);
        for (final item in snapshot.items) {
          next[item.id] = item;
        }
        for (final entry in _pending.entries) {
          if (entry.value case final item?) {
            next[entry.key] = item;
          } else {
            next.remove(entry.key);
          }
        }
        await _persist(next, _pending);
        _streamError = null;
        _notify();
      }).catchError((Object failure, StackTrace stack) => _report(failure, stack, stream: true)));
    }, onError: (Object failure, StackTrace stack) => _report(failure, stack, stream: true));
    _retry = Timer.periodic(const Duration(seconds: 30), (_) => unawaited(sync()));
  }

  Future<FertilizerItem> save(FertilizerItem item) async {
    late FertilizerItem saved;
    await _enqueue(() async {
      _requireReady();
      if (item.name.trim().isEmpty || item.unit.trim().isEmpty) {
        throw ArgumentError('Fertilizer name and unit are required.');
      }
      final existing = _items[item.id];
      if (item.id.isNotEmpty && existing == null) {
        throw StateError('Fertilizer no longer exists.');
      }
      if (!item.isArchived && (existing == null || existing.isArchived) && !canAddActive) {
        throw const FertilizerLimitException();
      }
      final now = DateTime.now();
      saved = item.copyWith(
        id: existing?.id ?? _newId(),
        name: item.name.trim(),
        unit: item.unit.trim(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await _persist(
        {..._items, saved.id: saved},
        remote == null ? _pending : {..._pending, saved.id: saved},
      );
    });
    unawaited(sync());
    return saved;
  }

  Future<FertilizerItem> duplicate(FertilizerItem item, {required String name}) =>
      save(item.copyWith(id: '', name: name, isArchived: false));

  Future<void> delete(String id) async {
    await _enqueue(() async {
      _requireReady();
      _requireId(id);
      final next = Map<String, FertilizerItem>.of(_items)..remove(id);
      await _persist(next, remote == null ? _pending : {..._pending, id: null});
    });
    unawaited(sync());
  }

  Future<void> sync() async {
    if (_disposed || !ready || remote == null || _syncing) return;
    _syncing = true;
    try {
      while (!_disposed && _pending.isNotEmpty) {
        final entry = _pending.entries.first;
        if (entry.value case final item?) {
          await remote!.put(item);
        } else {
          await remote!.delete(entry.key);
        }
        if (_disposed) return;
        await _enqueue(() async {
          // An edit made while this write was in flight must stay in the outbox.
          if (_pending.containsKey(entry.key) &&
              identical(_pending[entry.key], entry.value)) {
            final next = Map<String, FertilizerItem?>.of(_pending)..remove(entry.key);
            await _persist(_items, next);
          }
        });
      }
      _error = null;
      _notify();
    } on Object catch (failure, stack) {
      _report(failure, stack);
    } finally {
      _syncing = false;
    }
  }

  Future<void> retry() async {
    if (!ready) {
      _initialization = null;
      await initialize();
    } else {
      await _subscription?.cancel();
      _retry?.cancel();
      _listen();
      unawaited(sync());
    }
  }

  Future<void> _persist(
    Map<String, FertilizerItem> items,
    Map<String, FertilizerItem?> pending,
  ) async {
    await _store.write(storageKey, jsonEncode({
      'items': items.map((id, item) => MapEntry(id, item.toMap())),
      'pending': pending.map((id, item) => MapEntry(id, item?.toMap())),
    }));
    if (_disposed) return;
    _items = items;
    _pending = pending;
    _notify();
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final operation = _queue.then((_) async {
      if (_disposed) throw StateError('Fertilizer catalog is closed.');
      await action();
    });
    _queue = operation.catchError((Object failure, StackTrace stack) {
      debugPrint('Fertilizer catalog operation failed: $failure\n$stack');
    });
    return operation;
  }

  void _requireReady() {
    if (!ready) throw StateError('Fertilizer catalog is not loaded.');
  }

  void _report(Object failure, StackTrace stack, {bool stream = false}) {
    debugPrint('Fertilizer catalog: $failure\n$stack');
    if (_disposed) return;
    if (stream) {
      _streamError = failure;
    } else {
      _error = failure;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _retry?.cancel();
    super.dispose();
  }
}

Map<String, FertilizerItem> _decodeItems(Map<String, dynamic> map) =>
    map.map((id, value) {
      _requireId(id);
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Invalid fertilizer catalog entry.');
      }
      return MapEntry(id, FertilizerItem.fromMap(value, documentId: id));
    });

void _requireId(String id) {
  if (id.trim().isEmpty || id.contains('/')) {
    throw ArgumentError.value(id, 'id', 'Invalid document ID.');
  }
}

String _newId() {
  final random = Random.secure();
  return List.generate(20, (_) =>
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'[random.nextInt(62)]).join();
}
