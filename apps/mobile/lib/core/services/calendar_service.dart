import 'package:focus_log/core/heuristics/local_heuristics.dart';

abstract interface class CalendarService {
  Future<List<LocalCalendarConflict>> fetchUpcomingConflicts({
    required DateTime start,
    required Duration window,
  });
}

/// Local/testable calendar service for QA-06 non-blocking conflict warnings.
class InMemoryCalendarService implements CalendarService {
  InMemoryCalendarService({
    List<LocalCalendarConflict> conflicts = const [],
  }) : _conflicts = List<LocalCalendarConflict>.from(conflicts);

  final List<LocalCalendarConflict> _conflicts;

  void setConflicts(List<LocalCalendarConflict> conflicts) {
    _conflicts
      ..clear()
      ..addAll(conflicts);
  }

  @override
  Future<List<LocalCalendarConflict>> fetchUpcomingConflicts({
    required DateTime start,
    required Duration window,
  }) async {
    final end = start.add(window);
    return _conflicts.where((conflict) {
      final cStart = DateTime.tryParse(conflict.startsAt);
      final cEnd = DateTime.tryParse(conflict.endsAt);
      if (cStart == null || cEnd == null) {
        return true;
      }
      return cStart.isBefore(end) && cEnd.isAfter(start);
    }).toList();
  }
}
