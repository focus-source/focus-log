import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/repositories/coaching_repository.dart';

class InsightsViewModel extends ChangeNotifier {
  InsightsViewModel({required this.dependencies});

  final AppDependencies dependencies;

  int _rangeDays = 7;
  int get rangeDays => _rangeDays;

  LocalReportSummary? _summary;
  LocalReportSummary? get summary => _summary;

  List<CoachingSuggestion> _suggestions = const <CoachingSuggestion>[];
  List<CoachingSuggestion> get suggestions => _suggestions;

  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  Future<void> load() async {
    final userId = dependencies.currentUserId;
    _summary = await dependencies.coachingRepository.computeLocalSummary(
      userId,
      days: _rangeDays,
    );
    _suggestions = await dependencies.coachingRepository.listSuggestions(
      userId,
    );
    notifyListeners();
  }

  Future<void> setRangeDays(int days) async {
    _rangeDays = days;
    await load();
  }

  Future<void> applySuggestion(CoachingSuggestion suggestion) async {
    await dependencies.coachingRepository.applySuggestion(suggestion);
    _statusMessage = 'Applied "${suggestion.title}".';
    await load();
  }

  Future<void> dismissSuggestion(String suggestionId) async {
    await dependencies.coachingRepository.dismissSuggestion(suggestionId);
    _statusMessage = 'Suggestion dismissed.';
    await load();
  }

  Future<String> buildCsvExport() {
    return dependencies.coachingRepository.exportReportCsv(
      dependencies.currentUserId,
    );
  }

  Future<String> buildJsonExport() {
    return dependencies.coachingRepository.exportReportJson(
      dependencies.currentUserId,
    );
  }

  Map<String, Object?> parseMetrics(CoachingSuggestion suggestion) {
    final decoded = jsonDecode(suggestion.rationaleMetricsJson);
    if (decoded is Map<String, Object?>) {
      return decoded;
    }
    return const <String, Object?>{};
  }
}
