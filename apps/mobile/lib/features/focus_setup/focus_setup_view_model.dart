import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';

class FocusSetupViewModel extends ChangeNotifier {
  FocusSetupViewModel({required this.dependencies});

  final AppDependencies dependencies;

  String _taskInput = '';
  String get taskInput => _taskInput;

  String _energyLevel = 'medium';
  String get energyLevel => _energyLevel;

  String _sessionObjective = 'Complete focused work block';
  String get sessionObjective => _sessionObjective;

  String _cognitiveLoad = 'deep_creative';
  String get cognitiveLoad => _cognitiveLoad;

  int _focusSec = 2700;
  int get focusSec => _focusSec;

  int _breakSec = 600;
  int get breakSec => _breakSec;

  String? _aiSuggestedObjective;
  int? _aiSuggestedFocusSec;
  int? _aiSuggestedBreakSec;

  String _rationale =
      'Sized as a 45m Deep / Creative experiment with 10m recovery based on medium energy.';
  String get rationale => _rationale;

  String? _conflictWarning;
  String? get conflictWarning => _conflictWarning;

  bool _blocklistEnabled = false;
  bool get blocklistEnabled => _blocklistEnabled;

  bool _keepBlocklistOnBreak = false;
  bool get keepBlocklistOnBreak => _keepBlocklistOnBreak;

  List<AppBlockRule> _activeRules = const <AppBlockRule>[];
  List<AppBlockRule> get activeRules => _activeRules;

  int _todayFocusedMinutes = 0;
  int get todayFocusedMinutes => _todayFocusedMinutes;

  int _openLoopsCount = 0;
  int get openLoopsCount => _openLoopsCount;

  bool _hasProposal = false;
  bool get hasProposal => _hasProposal;

  bool _isProposing = false;
  bool get isProposing => _isProposing;

  bool get shieldsActive => _activeRules.isNotEmpty && _blocklistEnabled;

  Future<void> loadSummary() async {
    final userId = dependencies.currentUserId;
    final rules = await dependencies.blockRuleRepository.listActiveRules(userId);
    final summary = await dependencies.coachingRepository.computeLocalSummary(
      userId,
      days: 1,
    );
    final openLoops = await dependencies.openLoopRepository.listOpenLoops(
      userId,
      status: 'open',
    );
    _activeRules = rules;
    if (rules.isNotEmpty && !_hasProposal) {
      _blocklistEnabled = true;
      _keepBlocklistOnBreak = rules.first.keepActiveOnBreak;
    }
    _todayFocusedMinutes = summary.actualFocusMinutes;
    _openLoopsCount = openLoops.length;
    notifyListeners();
  }

  void setTaskInput(String value) {
    _taskInput = value;
    notifyListeners();
  }

  void setEnergyLevel(String level) {
    _energyLevel = level;
    notifyListeners();
  }

  void setCognitiveLoad(String load) {
    _cognitiveLoad = load;
    notifyListeners();
  }

  void setObjective(String objective) {
    _sessionObjective = objective;
    notifyListeners();
  }

  void adjustFocusMinutes(int deltaMinutes) {
    final nextSec = (_focusSec + deltaMinutes * 60).clamp(300, 7200);
    _focusSec = nextSec;
    notifyListeners();
  }

  void adjustBreakMinutes(int deltaMinutes) {
    final nextSec = (_breakSec + deltaMinutes * 60).clamp(180, 1800);
    _breakSec = nextSec;
    notifyListeners();
  }

  void toggleBlocklistEnabled(bool enabled) {
    _blocklistEnabled = enabled;
    notifyListeners();
  }

  void toggleKeepBlocklistOnBreak(bool keep) {
    _keepBlocklistOnBreak = keep;
    notifyListeners();
  }

  Future<void> proposePlan() async {
    final raw = _taskInput.trim();
    if (raw.isEmpty) {
      return;
    }

    _isProposing = true;
    notifyListeners();
    try {
      final userId = dependencies.currentUserId;
      final privacyMode = await dependencies.profileRepository.getPrivacyMode(
        userId,
      );
      final calendarEnabled =
          await dependencies.profileRepository.isCalendarEnabled();

      var conflicts = const <LocalCalendarConflict>[];
      if (calendarEnabled) {
        conflicts = await dependencies.calendarService.fetchUpcomingConflicts(
          start: DateTime.now().toUtc(),
          window: Duration(seconds: _focusSec),
        );
      }

      final proposal = await dependencies.focusWindowRepository.proposeWindow(
        privacyMode: privacyMode,
        rawTaskInput: raw,
        energyLevel: _energyLevel,
        upcomingCalendarConflicts: conflicts,
      );

      _sessionObjective = proposal.sessionObjective;
      _cognitiveLoad = proposal.cognitiveLoad;
      _focusSec = proposal.suggestedFocusSec;
      _breakSec = proposal.suggestedBreakSec;
      _aiSuggestedObjective = proposal.sessionObjective;
      _aiSuggestedFocusSec = proposal.suggestedFocusSec;
      _aiSuggestedBreakSec = proposal.suggestedBreakSec;
      _rationale = proposal.rationale;
      _conflictWarning = proposal.conflictWarning;
      _hasProposal = true;
    } finally {
      _isProposing = false;
      notifyListeners();
    }
  }

  Future<FocusWindow> startWindow() async {
    final title = _taskInput.trim().isNotEmpty
        ? _taskInput.trim()
        : _sessionObjective;
    final objective = _sessionObjective.trim().isNotEmpty
        ? _sessionObjective.trim()
        : title;
    final selectedIds = _blocklistEnabled
        ? _activeRules.map((AppBlockRule r) => r.id).toList()
        : const <String>[];

    final window = await dependencies.focusWindowRepository.startFocusWindow(
      userId: dependencies.currentUserId,
      taskTitle: title,
      reentryAnchor: objective,
      cognitiveLoad: _cognitiveLoad,
      energyLevel: _energyLevel,
      suggestedFocusSec: _focusSec,
      suggestedBreakSec: _breakSec,
      blocklistEnabled: _blocklistEnabled,
      selectedAppRuleIds: selectedIds,
      aiSuggestedObjective: _aiSuggestedObjective,
      aiSuggestedFocusSec: _aiSuggestedFocusSec,
      aiSuggestedBreakSec: _aiSuggestedBreakSec,
      conflictWarningShown: _conflictWarning != null,
    );
    return window;
  }

  Future<void> blockSocial90m() async {
    final start = DateTime.now().toUtc();
    final end = start.add(const Duration(minutes: 90));
    const tokens = <String>['Instagram', 'X', 'YouTube'];
    final rule = await dependencies.blockRuleRepository.upsertRule(
      userId: dependencies.currentUserId,
      label: 'Block Social (90m)',
      platform: 'all',
      platformAppTokens: tokens,
      mode: 'scheduled_interval',
      startsAt: start.toIso8601String(),
      endsAt: end.toIso8601String(),
      keepActiveOnBreak: false,
    );
    await dependencies.appShieldBridge.applyShieldRules(<ShieldRulePayload>[
      ShieldRulePayload(
        ruleId: rule.id,
        label: rule.label,
        packageTokens: tokens,
        mode: rule.mode,
        keepActiveOnBreak: rule.keepActiveOnBreak,
        endsAtEpochMs: end.millisecondsSinceEpoch,
      ),
    ]);
    _blocklistEnabled = true;
    await loadSummary();
  }

  Future<LocalPrivacyMode> currentPrivacyMode() {
    return dependencies.profileRepository.getPrivacyMode(
      dependencies.currentUserId,
    );
  }
}
