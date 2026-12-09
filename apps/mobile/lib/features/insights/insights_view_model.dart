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
    try {
      final tokens = await dependencies.tokenStore.readTokens();
      if (tokens != null && !tokens.accessToken.startsWith('local_')) {
        final remoteSuggestions = await dependencies.remoteCloudClient
            .fetchCoachingSuggestions();
        for (final item in remoteSuggestions) {
          await dependencies.coachingRepository.seedSuggestion(
            id: item.id,
            userId: userId,
            periodStart: item.periodStart,
            periodEnd: item.periodEnd,
            suggestionType: item.suggestionType,
            title: item.title,
            description: item.description,
            rationaleMetrics: item.rationaleMetrics,
            recommendedAction: item.recommendedAction,
            status: item.status,
          );
        }
      }
    } catch (_) {
      // Offline-safe: continue with local Drift data.
    }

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
    try {
      await dependencies.remoteCloudClient.sendCoachingDecision(
        suggestionId: suggestion.id,
        decision: 'applied',
      );
    } catch (_) {
      // Best-effort remote sync; local state & block rule are already applied.
    }
    dependencies.syncLifecycleCoordinator.scheduleSync();
    _statusMessage = 'Applied "${suggestion.title}".';
    await load();
  }

  Future<void> dismissSuggestion(String suggestionId) async {
    await dependencies.coachingRepository.dismissSuggestion(suggestionId);
    try {
      await dependencies.remoteCloudClient.sendCoachingDecision(
        suggestionId: suggestionId,
        decision: 'dismissed',
      );
    } catch (_) {
      // Best-effort remote sync.
    }
    dependencies.syncLifecycleCoordinator.scheduleSync();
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
