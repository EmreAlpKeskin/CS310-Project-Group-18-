import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_stats.dart';

// StatsService: reads and saves the study numbers in users/{userId}.
class StatsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // READ: a stream of the user's stats. A new user has no document yet,
  // so we use empty stats then.
  Stream<UserStats> watchStats(String userId) {
    return _db.collection('users').doc(userId).snapshots().map(
          (doc) => UserStats.fromMap(doc.data() ?? {}),
        );
  }

  // UPDATE: save the new stats. update() only changes these fields,
  // the email and createdAt saved at Sign Up stay.
  Future<void> saveStats(String userId, UserStats stats) async {
    await _db.collection('users').doc(userId).update(stats.toMap());
  }
}
