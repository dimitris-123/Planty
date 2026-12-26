import '../models/care_task.dart';

class CareProgress {
  const CareProgress(this.streak, this.completed, this.total);
  final int streak;
  final int completed;
  final int total;
  double get fraction => total == 0 ? 0 : completed / total;
}

abstract final class ProgressService {
  // Use local calendar components on a uniform day scale across DST changes.
  static DateTime _date(DateTime instant) {
    final local = instant.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  static CareProgress calculate(Iterable<CareTask> tasks, DateTime now) {
    final today = _date(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));
    final activeDays = <DateTime>{};
    var completed = 0;
    var total = 0;
    for (final task in tasks) {
      final at = task.completedAt;
      final done = at != null && !at.isAfter(now);
      if (done) activeDays.add(_date(at));
      final scheduled = _date(task.scheduledAt);
      if (!scheduled.isBefore(monday) && scheduled.isBefore(nextMonday)) {
        total++;
        if (done) completed++;
      }
    }
    const day = Duration(days: 1);
    var cursor = activeDays.contains(today) ? today : today.subtract(day);
    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(day);
    }
    return CareProgress(streak, completed, total);
  }
}
