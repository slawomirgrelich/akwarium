import 'dart:async';
import 'dart:convert';

import 'package:akwarium/aquarium_calculators_service.dart';
import 'package:akwarium/models/fertilizer_item.dart';
import 'package:akwarium/services/fertilizer_catalog_service.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

FertilizerItem item(String name, {String id = ''}) => FertilizerItem(
  id: id,
  name: name,
  createdAt: DateTime.utc(2026, 1, 2),
  updatedAt: DateTime.utc(2026, 1, 3),
);

class MemoryStore implements FertilizerCatalogStore {
  final values = <String, String>{};
  bool failWrites = false;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('disk unavailable');
    values[key] = value;
  }
}

class Remote implements FertilizerCatalogRemote {
  final changes = StreamController<FertilizerCatalogSnapshot>.broadcast();
  final data = <String, FertilizerItem>{};
  bool offline = false;
  Completer<void>? gate;
  @override
  Stream<FertilizerCatalogSnapshot> watch() => changes.stream;
  @override
  Future<void> put(FertilizerItem item) async {
    if (offline) throw StateError('offline');
    await gate?.future;
    data[item.id] = item;
  }
  @override
  Future<void> delete(String id) async {
    if (offline) throw StateError('offline');
    data.remove(id);
  }
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('solution keeps inputs and normalizes per ml independently of tank size', () {
    final solution = FertilizerSolution.fromCalculator(
      recipe: saltRecipes.first,
      solutionMl: 500,
      saltGrams: 50,
      aquariumLiters: 240,
      targetPpm: 10,
    );
    expect(solution.elementMgPerMl, closeTo(61.3, 1e-10));
    expect(solution.ppmPerMlAt100L, closeTo(0.613, 1e-10));
    final original = item('KNO3').copyWith(
      category: FertilizerCategory.macro,
      mode: FertilizerMode.solution,
      solution: solution,
      note: 'After water change',
      isArchived: true,
    );
    for (final map in [
      original.toFirestore(),
      jsonDecode(jsonEncode(original.toMap())) as Map<String, dynamic>,
    ]) {
      final restored = FertilizerItem.fromMap(map, documentId: 'document-id');
      expect(restored.id, 'document-id');
      expect(restored.name, original.name);
      expect(restored.category, FertilizerCategory.macro);
      expect(restored.mode, FertilizerMode.solution);
      expect(restored.unit, 'ml');
      expect(restored.note, original.note);
      expect(restored.isArchived, isTrue);
      expect(restored.createdAt.isAtSameMomentAs(original.createdAt), isTrue);
      expect(restored.updatedAt.isAtSameMomentAs(original.updatedAt), isTrue);
      expect(restored.solution!.toMap(), solution.toMap());
    }
    expect(original.toFirestore()['createdAt'], isA<Timestamp>());
  });

  test('legacy and malformed fields safely fallback without invented doses', () {
    final fallback = FertilizerItem.fromMap({
      'id': 5,
      'name': ['invalid'],
      'category': 'future-category',
      'mode': 99,
      'unit': ' ',
      'isArchived': 'true',
      'createdAt': 'invalid',
      'updatedAt': false,
      'solution': {
        'solutionMl': '500,5',
        'saltGrams': 'NaN',
        'saltFactor': -1,
        'aquariumLiters': 0,
        'elementMgPerMl': double.infinity,
        'ppmPerMlAt100L': '0,613',
      },
    }, documentId: 'legacy');
    expect(fallback.id, 'legacy');
    expect(fallback.name, '');
    expect(fallback.category, FertilizerCategory.other);
    expect(fallback.unit, 'ml');
    expect(fallback.isArchived, isFalse);
    expect(fallback.createdAt, DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
    expect(fallback.updatedAt, fallback.createdAt);
    expect(fallback.mode, FertilizerMode.solution);
    expect(fallback.solution!.solutionMl, 500.5);
    expect(fallback.solution!.saltGrams, isNull);
    expect(fallback.solution!.saltFactor, isNull);
    expect(fallback.solution!.aquariumLiters, isNull);
    expect(fallback.solution!.elementMgPerMl, isNull);
    expect(fallback.solution!.ppmPerMlAt100L, 0.613);
    expect(FertilizerItem.fromMap({'solution': []}).solution, isNull);
    expect(FertilizerItem.fromMap({}).mode, FertilizerMode.readyMade);
  });

  test('guest catalog survives a preferences reload', () async {
    SharedPreferences.setMockInitialValues({});
    final service = FertilizerCatalogService(userId: null, isPro: () => false);
    await service.initialize();
    final saved = await service.save(item('Macro'));
    service.dispose();
    final restored = FertilizerCatalogService(userId: null, isPro: () => false);
    addTearDown(restored.dispose);
    await restored.initialize();
    expect(restored.items.single.id, saved.id);
    expect(restored.hasPendingWrites, isFalse);
  });

  test('free limit counts active items, gates duplicates and restores, not edits', () async {
    var pro = false;
    final service = FertilizerCatalogService(
      userId: null, isPro: () => pro, store: MemoryStore());
    addTearDown(service.dispose);
    await service.initialize();
    expect(ProAccessService.freeFertilizerLimit, 2);
    final first = await service.save(item('one'));
    await service.save(item('two'));
    await expectLater(service.save(item('three')), throwsA(isA<FertilizerLimitException>()));
    await expectLater(service.duplicate(first, name: 'copy'),
      throwsA(isA<FertilizerLimitException>()));
    await service.save(first.copyWith(note: 'edited at limit'));
    final archived = await service.save(first.copyWith(isArchived: true));
    final fourth = await service.duplicate(archived, name: 'copy');
    expect(fourth.id, isNot(first.id));
    expect(fourth.isArchived, isFalse);
    expect(service.activeCount, 2);
    await expectLater(service.save(archived.copyWith(isArchived: false)),
      throwsA(isA<FertilizerLimitException>()));
    await service.save(archived.copyWith(note: 'archived edit'));
    pro = true;
    final fifth = await service.save(item('five'));
    pro = false;
    // Legacy over-limit state (3 active > 2): existing items stay editable.
    expect(service.activeCount, 3);
    await expectLater(service.save(item('six')), throwsA(isA<FertilizerLimitException>()));
    await service.save(fifth.copyWith(name: 'still editable'));
    await service.save(fifth.copyWith(isArchived: true));
    await expectLater(service.save(item('six')), throwsA(isA<FertilizerLimitException>()));
    await service.delete(fourth.id);
    await service.save(archived.copyWith(isArchived: false));
    expect(service.activeCount, 2);
  });

  test('offline edits and tombstones survive restart and sync only to their owner', () async {
    final store = MemoryStore();
    final remote = Remote()..offline = true;
    addTearDown(remote.changes.close);
    final service = FertilizerCatalogService(
      userId: 'alice', isPro: () => true, store: store, remote: remote);
    await service.initialize();
    final saved = await service.save(item('one'));
    final deleted = await service.save(item('two'));
    await service.delete(deleted.id);
    await settle();
    expect(service.hasPendingWrites, isTrue);
    expect(service.error, isNotNull);
    service.dispose();

    final other = FertilizerCatalogService(
      userId: 'bob', isPro: () => true, store: store);
    addTearDown(other.dispose);
    await other.initialize();
    expect(other.items, isEmpty);

    remote.offline = false;
    remote.data[deleted.id] = deleted;
    final restored = FertilizerCatalogService(
      userId: 'alice', isPro: () => true, store: store, remote: remote);
    addTearDown(restored.dispose);
    await restored.initialize();
    await settle();
    await restored.sync();
    expect(restored.items.single.id, saved.id);
    expect(remote.data.keys, [saved.id]);
    expect(restored.hasPendingWrites, isFalse);
  });

  test('an in-flight write cannot acknowledge a newer edit', () async {
    final remote = Remote()..gate = Completer<void>();
    addTearDown(remote.changes.close);
    final service = FertilizerCatalogService(
      userId: 'alice', isPro: () => true, store: MemoryStore(), remote: remote);
    addTearDown(service.dispose);
    await service.initialize();
    final saved = await service.save(item('first'));
    await settle();
    await service.save(saved.copyWith(name: 'newer'));
    remote.changes.add(FertilizerCatalogSnapshot([saved], isAuthoritative: true));
    await settle();
    expect(service.items.single.name, 'newer');
    remote.gate!.complete();
    await settle();
    await settle();
    expect(remote.data[saved.id]!.name, 'newer');
    expect(service.hasPendingWrites, isFalse);
  });

  test('empty cache does not erase local items; server deletions do', () async {
    final remote = Remote();
    addTearDown(remote.changes.close);
    final service = FertilizerCatalogService(
      userId: 'alice', isPro: () => true, store: MemoryStore(), remote: remote);
    addTearDown(service.dispose);
    await service.initialize();
    await service.save(item('first'));
    await settle();
    remote.changes.add(const FertilizerCatalogSnapshot([], isAuthoritative: false));
    await settle();
    expect(service.items, hasLength(1));
    remote.changes.add(const FertilizerCatalogSnapshot([], isAuthoritative: true));
    await settle();
    expect(service.items, isEmpty);
  });

  test('failed local persistence cannot report a successful save or upload', () async {
    final store = MemoryStore()..failWrites = true;
    final remote = Remote();
    addTearDown(remote.changes.close);
    final service = FertilizerCatalogService(
      userId: 'alice', isPro: () => true, store: store, remote: remote);
    addTearDown(service.dispose);
    await service.initialize();
    await expectLater(service.save(item('lost')), throwsStateError);
    expect(service.items, isEmpty);
    expect(remote.data, isEmpty);
    store.failWrites = false;
    await service.save(item('kept'));
    expect(service.items.single.name, 'kept');
  });

  test('corrupt local envelope is surfaced and never overwritten', () async {
    final store = MemoryStore();
    final service = FertilizerCatalogService(
      userId: null, isPro: () => true, store: store);
    addTearDown(service.dispose);
    store.values[service.storageKey] = '{broken';
    await expectLater(service.initialize(), throwsFormatException);
    expect(service.ready, isFalse);
    expect(service.error, isA<FormatException>());
    await expectLater(service.save(item('new')), throwsStateError);
    expect(store.values[service.storageKey], '{broken');
  });

  test('watch failures remain visible until a successful snapshot', () async {
    final remote = Remote();
    addTearDown(remote.changes.close);
    final service = FertilizerCatalogService(
      userId: 'alice', isPro: () => true, store: MemoryStore(), remote: remote);
    addTearDown(service.dispose);
    await service.initialize();
    remote.changes.addError(StateError('permission-denied'), StackTrace.current);
    await settle();
    await service.sync();
    expect(service.error.toString(), contains('permission-denied'));
    remote.changes.add(const FertilizerCatalogSnapshot([], isAuthoritative: true));
    await settle();
    expect(service.error, isNull);
  });
}
