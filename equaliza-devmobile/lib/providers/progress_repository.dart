import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/level.dart';
import 'auth_provider.dart';
import 'settings_provider.dart';

class UserProgress {
  const UserProgress({this.score = 0, this.solved = const {}});

  final int score;
  final Map<Level, Set<String>> solved;

  Set<String> solvedIn(Level level) => solved[level] ?? const {};

  int get totalSolved =>
      solved.values.fold(0, (total, numbers) => total + numbers.length);

  UserProgress withSolved(Level level, String number) => UserProgress(
        score: score + level.points,
        solved: {
          ...solved,
          level: {...solvedIn(level), number},
        },
      );
}

class RankEntry {
  const RankEntry({required this.uid, required this.name, required this.score});

  final String uid;
  final String name;
  final int score;
}

abstract class ProgressRepository {
  Future<UserProgress> load();
  Future<void> markSolved(Level level, String number);
  Future<List<RankEntry>> topPlayers({int limit = 10});
}

// firestore: users/{uid} = { name, score, solved: { easy: [...], ... }, updatedAt }
class FirestoreProgressRepository implements ProgressRepository {
  FirestoreProgressRepository(this._db, this._user);

  final FirebaseFirestore _db;
  final AppUser _user;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('users').doc(_user.uid);

  @override
  Future<UserProgress> load() async {
    final data = (await _doc.get()).data();
    if (data == null) return const UserProgress();
    final rawSolved = data['solved'] as Map<String, dynamic>? ?? const {};
    return UserProgress(
      score: (data['score'] as num?)?.toInt() ?? 0,
      solved: {
        for (final level in Level.values)
          level: {
            for (final n in rawSolved[level.name] as List? ?? const [])
              n.toString(),
          },
      },
    );
  }

  @override
  Future<void> markSolved(Level level, String number) => _doc.set({
        'name': _user.name,
        'score': FieldValue.increment(level.points),
        'solved': {
          level.name: FieldValue.arrayUnion([number]),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  @override
  Future<List<RankEntry>> topPlayers({int limit = 10}) async {
    final snap = await _db
        .collection('users')
        .orderBy('score', descending: true)
        .limit(limit)
        .get();
    return [
      for (final doc in snap.docs)
        RankEntry(
          uid: doc.id,
          name: doc.data()['name'] as String? ?? '—',
          score: (doc.data()['score'] as num?)?.toInt() ?? 0,
        ),
    ];
  }
}

// repositório em memória para o modo demonstração e os testes
class MemoryProgressRepository implements ProgressRepository {
  MemoryProgressRepository([this._progress = const UserProgress()]);

  UserProgress _progress;

  @override
  Future<UserProgress> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _progress;
  }

  @override
  Future<void> markSolved(Level level, String number) async {
    _progress = _progress.withSolved(level, number);
  }

  @override
  Future<List<RankEntry>> topPlayers({int limit = 10}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final entries = [
      const RankEntry(uid: 'a', name: 'Ada', score: 42),
      RankEntry(uid: 'demo', name: 'Demo', score: _progress.score),
      const RankEntry(uid: 'b', name: 'Euler', score: 17),
    ]..sort((a, b) => b.score.compareTo(a.score));
    return entries.take(limit).toList();
  }
}

// progresso do visitante: fica só neste aparelho (SharedPreferences)
class LocalProgressRepository implements ProgressRepository {
  LocalProgressRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'guest.progress';

  @override
  Future<UserProgress> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return const UserProgress();
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final solved = data['solved'] as Map<String, dynamic>? ?? const {};
      return UserProgress(
        score: (data['score'] as num?)?.toInt() ?? 0,
        solved: {
          for (final level in Level.values)
            level: {
              for (final n in solved[level.name] as List? ?? const [])
                n.toString(),
            },
        },
      );
    } catch (_) {
      return const UserProgress();
    }
  }

  @override
  Future<void> markSolved(Level level, String number) async {
    final next = (await load()).withSolved(level, number);
    await _prefs.setString(
      _key,
      jsonEncode({
        'score': next.score,
        'solved': {
          for (final entry in next.solved.entries)
            entry.key.name: entry.value.toList(),
        },
      }),
    );
  }

  // o ranking é da nuvem; visitante não aparece nele
  @override
  Future<List<RankEntry>> topPlayers({int limit = 10}) async => const [];
}

final progressRepositoryProvider = Provider<ProgressRepository?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user != null) {
    return FirestoreProgressRepository(FirebaseFirestore.instance, user);
  }
  if (ref.watch(guestProvider)) {
    return LocalProgressRepository(ref.read(sharedPreferencesProvider));
  }
  return null;
});
