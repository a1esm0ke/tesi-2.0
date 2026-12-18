import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_models.dart';
import 'storage_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  // ───── Profile ─────
  Future<void> ensureUserDoc() async {
    if (_uid.isEmpty) return;
    final DocumentReference<Map<String, dynamic>> doc =
        _db.collection('users').doc(_uid);
    final DocumentSnapshot<Map<String, dynamic>> snap = await doc.get();
    if (!snap.exists) {
      await doc.set(<String, dynamic>{
        'name': 'Nuovo Utente',
        'profileImageUrl': '',
        'totalScore': 0,
        'statsScore': 0,
        'weeklyQuestScore': 0,
      });
    }
  }

  Future<void> updateProfile(UserProfile p) async {
    if (_uid.isEmpty) return;
    await _db.collection('users').doc(_uid).update(<Object, Object?>{
      'name': p.playerName,
      'profileImageUrl': p.profileImageUrl,
      'totalScore': p.totalScore,
      'statsScore': p.statsScore,
      'weeklyQuestScore': p.weeklyQuestScore,
    });
  }

  Future<UserProfile?> fetchProfile() async {
    if (_uid.isEmpty) return null;
    final DocumentSnapshot<Map<String, dynamic>> snap =
        await _db.collection('users').doc(_uid).get();
    if (!snap.exists) return null;
    final Map<String, dynamic> d = snap.data()!;
    return UserProfile(
      userId: _uid,
      playerName: d['name'] ?? '',
      profileImageUrl: d['profileImageUrl'] ?? '',
      totalScore: (d['totalScore'] ?? 0) as int,
      statsScore: (d['statsScore'] ?? 0) as int,
      weeklyQuestScore: (d['weeklyQuestScore'] ?? 0) as int,
    );
  }

  Future<void> pullProfileFromFirebase(StorageService storage) async {
    final UserProfile? profile = await fetchProfile();
    if (profile != null) {
      await storage.saveProfile(profile);
    }
  }

  // ───── Quest Video ─────
  Future<void> saveVideoUrl(String exerciseKey, String url) async {
    if (_uid.isEmpty) return;
    await _db
        .collection('users')
        .doc(_uid)
        .update(<Object, Object?>{exerciseKey: url});
  }

  Future<Map<String, dynamic>?> getEnemyQuestVideos(String enemyId) async {
    if (_uid.isEmpty) return null;
    final DocumentSnapshot<Map<String, dynamic>> snap =
        await _db.collection('users').doc(enemyId).get();
    return snap.data();
  }

  // ───── Checkmarks ─────
  Future<void> approveCheckmark(int index, String enemyId) async {
    if (_uid.isEmpty) return;
    final String key = 'checkmark_${index + 1}_$_uid';
    await _db
        .collection('users')
        .doc(enemyId)
        .update(<Object, Object?>{key: true});
  }

  Future<UserProfile> pullCheckmarks(String enemyId, UserProfile local) async {
    if (_uid.isEmpty) return local;
    final DocumentSnapshot<Map<String, dynamic>> snap =
        await _db.collection('users').doc(_uid).get();
    if (!snap.exists) return local;
    final Map<String, dynamic> d = snap.data()!;
    final Map<String, bool> newCheckmarks = <String, bool>{};
    int approved = 0;
    d.forEach((String k, v) {
      if (k.startsWith('checkmark_') && v == true) {
        newCheckmarks[k] = true;
        approved++;
      }
    });
    return local.copyWith(
      checkmarks: newCheckmarks,
      weeklyQuestScore: approved,
    );
  }

  Future<void> weeklyRollup() async {
    if (_uid.isEmpty) return;
    await _db.runTransaction((Transaction txn) async {
      final DocumentReference<Map<String, dynamic>> uref =
          _db.collection('users').doc(_uid);
      final DocumentSnapshot<Map<String, dynamic>> snap = await txn.get(uref);
      int current = snap.exists ? (snap.get('totalScore') ?? 0) : 0;
      int checkmarks = 0;
      snap.data()?.forEach((String k, v) {
        if (k.startsWith('checkmark_') && v == true) checkmarks++;
      });
      txn.update(uref, <String, dynamic>{
        'totalScore': current + checkmarks,
        'weeklyQuestScore': 0
      });
    });
  }

  Future<void> resetEnemyCheckmarks(String enemyId) async {
    if (_uid.isEmpty) return;
    final DocumentSnapshot<Map<String, dynamic>> snap =
        await _db.collection('users').doc(enemyId).get();
    if (!snap.exists) return;
    final Map<String, dynamic> updates = <String, dynamic>{};
    snap.data()!.forEach((String k, v) {
      if (k.startsWith('checkmark_')) updates[k] = false;
    });
    if (updates.isNotEmpty) {
      await _db.collection('users').doc(enemyId).update(updates);
    }
  }

  // ───── Competitors ─────
  Future<List<Competitor>> getScannedCompetitors(List<String> ids) async {
    if (_uid.isEmpty) return <Competitor>[];
    final List<Competitor> list = <Competitor>[];
    for (final String id in ids) {
      final DocumentSnapshot<Map<String, dynamic>> snap =
          await _db.collection('users').doc(id).get();
      if (snap.exists) {
        final Map<String, dynamic> d = snap.data()!;
        list.add(Competitor(
          competitorId: id,
          name: d['name'] ?? 'Sconosciuto',
          profileImageUrl: d['profileImageUrl'] ?? '',
          totalScore: (d['totalScore'] ?? 0) as int,
        ));
      }
    }
    return list;
  }
}
