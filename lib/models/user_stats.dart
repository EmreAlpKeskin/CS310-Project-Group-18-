// UserStats: the study numbers of one user.
// Saved in Firestore in the user's own document: users/{userId}.
class UserStats {
  final String name; // name from the Sign Up page
  final int totalReviews; // all cards ever reviewed
  final int correctReviews; // reviews that were not "Again"
  final int streak; // days in a row with at least one review
  final String lastStudyDay; // like "2026-12-07", empty if never studied
  final Map<String, int> dailyCounts; // day -> cards reviewed that day

  UserStats({
    this.name = '',
    this.totalReviews = 0,
    this.correctReviews = 0,
    this.streak = 0,
    this.lastStudyDay = '',
    this.dailyCounts = const {},
  });

  // Accuracy in percent (0 if nothing reviewed yet, so we never divide by 0).
  int get accuracy => totalReviews == 0 ? 0 : (correctReviews * 100 / totalReviews).round();

  // Makes UserStats from a Firestore map. A new user has no fields yet: all defaults.
  factory UserStats.fromMap(Map<String, dynamic> map) {
    // dailyCounts is a map inside the map. Convert each value to int.
    final counts = <String, int>{};
    final raw = map['dailyCounts'];
    if (raw is Map) {
      raw.forEach((day, count) {
        if (count is num) counts[day.toString()] = count.toInt();
      });
    }
    return UserStats(
      name: map['name'] as String? ?? '',
      totalReviews: (map['totalReviews'] as num?)?.toInt() ?? 0,
      correctReviews: (map['correctReviews'] as num?)?.toInt() ?? 0,
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      lastStudyDay: map['lastStudyDay'] as String? ?? '',
      dailyCounts: counts,
    );
  }

  // Turns the stats into a map to save in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'totalReviews': totalReviews,
      'correctReviews': correctReviews,
      'streak': streak,
      'lastStudyDay': lastStudyDay,
      'dailyCounts': dailyCounts,
    };
  }
}
