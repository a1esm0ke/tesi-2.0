import '../models/app_models.dart';

class ScoreEngine {
  static BodyTier getBodyTier(int total) => total <= 100
      ? BodyTier.lean
      : total <= 500
          ? BodyTier.normal
          : BodyTier.heavy;

  static int calcStatsScore(UserProfile p) {
    if (p.height <= 0 || p.weight <= 0) return 0;
    final double bmi = p.weight / ((p.height / 100) * (p.height / 100));
    int score = 0;
    if (bmi < 18.5) {
      score += 20;
    } else if (bmi < 24.9)
      score += 50;
    else if (bmi < 30)
      score += 30;
    else
      score += 10;

    if (p.bodyFatPercentage < 10) {
      score += 30;
    } else if (p.bodyFatPercentage < 20)
      score += 20;
    else if (p.bodyFatPercentage < 30) score += 10;

    score += p.trainingDaysPerWeek * 5;

    if (p.basalMetabolism > 0 && p.basalMetabolism <= 1000) {
      score += 10;
    } else if (p.basalMetabolism <= 2000)
      score += 20;
    else if (p.basalMetabolism > 2000) score += 30;

    if (p.age >= 18 && p.age <= 30) {
      score += 20;
    } else if (p.age > 30 && p.age <= 50)
      score += 10;
    else if (p.age > 50) score += 5;
    return score;
  }

  static int quizIncrement(String difficulty) =>
      <String, int>{'Easy': 1, 'Normal': 2, 'Hard': 3}[difficulty] ?? 0;

  static String currentWeekKey() {
    final DateTime now = DateTime.now().toUtc();
    final int week = _isoWeek(now);
    return '${now.year}-$week';
  }

  static int _isoWeek(DateTime dt) {
    final DateTime jan4 = DateTime(dt.year, 1, 4);
    final int dayOffset = (jan4.weekday - 1) % 7;
    return ((dt.difference(jan4).inDays + dayOffset) / 7).floor() + 1;
  }
}
