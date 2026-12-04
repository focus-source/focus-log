import 'dart:math';

class LocalCalendarConflict {
  const LocalCalendarConflict({
    required this.title,
    required this.startsAt,
    required this.endsAt,
  });

  final String title;
  final String startsAt;
  final String endsAt;
}

class LocalRhythmContext {
  const LocalRhythmContext({
    this.recentAvgFocusSecForLoad,
    this.recentCompletionRate,
    this.typicalDrainForLoad,
  });

  final int? recentAvgFocusSecForLoad;
  final double? recentCompletionRate;
  final String? typicalDrainForLoad;
}

class LocalFocusWindowProposal {
  const LocalFocusWindowProposal({
    required this.sessionObjective,
    required this.cognitiveLoad,
    required this.suggestedFocusSec,
    required this.suggestedBreakSec,
    required this.rationale,
    required this.conflictWarning,
  });

  final String sessionObjective;
  final String cognitiveLoad;
  final int suggestedFocusSec;
  final int suggestedBreakSec;
  final String rationale;
  final String? conflictWarning;
}

class LocalResetPrompt {
  const LocalResetPrompt({
    required this.label,
    required this.durationSec,
    required this.type,
  });

  final String label;
  final int durationSec;
  final String type;
}

class LocalRestorativeBreakPlan {
  const LocalRestorativeBreakPlan({
    required this.breakSec,
    required this.resetPrompts,
    required this.antiScrollNudge,
    required this.recommendLongerRecovery,
  });

  final int breakSec;
  final List<LocalResetPrompt> resetPrompts;
  final String antiScrollNudge;
  final bool recommendLongerRecovery;
}

class LocalExtractedTodo {
  const LocalExtractedTodo({
    required this.title,
    required this.dueHint,
  });

  final String title;
  final String? dueHint;

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'due_hint': dueHint,
  };
}

class LocalInterruptionParse {
  const LocalInterruptionParse({
    required this.aiCategory,
    required this.aiSummary,
    required this.aiExtractedTodos,
    required this.aiReentryBrief,
  });

  final String aiCategory;
  final String aiSummary;
  final List<LocalExtractedTodo> aiExtractedTodos;
  final String aiReentryBrief;
}

/// Deterministic offline parity heuristics matching `apps/api/src/services/heuristics.ts`.
final class LocalHeuristics {
  LocalHeuristics._();

  static const Map<String, int> _loadBaseFocusSec = <String, int>{
    'deep_creative': 2700,
    'analytical': 2400,
    'routine_admin': 1500,
  };

  static const Map<String, double> _energyScale = <String, double>{
    'low': 0.75,
    'medium': 1.0,
    'high': 1.15,
  };

  static final RegExp _deepCreativePattern = RegExp(
    r'\b(write|draft|design|spec|architect|create|brainstorm|essay|prototype|compose|roadmap)\b',
  );
  static final RegExp _analyticalPattern = RegExp(
    r'\b(debug|review|analyze|benchmark|query|audit|model|refactor|research|math|test|investigate)\b',
  );

  static final RegExp _callPattern = RegExp(
    r'\b(call|called|phone|zoom|meet|meeting|huddle|sync)\b',
  );
  static final RegExp _messagePattern = RegExp(
    r'\b(slack|teams|email|mail|text|dm|message|ping|discord)\b',
  );
  static final RegExp _personPattern = RegExp(
    r'\b(walked|desk|stopped by|colleague|person|door|tap|asked me)\b',
  );
  static final RegExp _internalPattern = RegExp(
    r'\b(thought|remembered|urge|check|idea|distracted|myself)\b',
  );
  static final RegExp _actionPattern = RegExp(
    r'(?:need to|have to|should|todo|follow up(?: to)?|send|reply to|check)\s+([^.;!\n]+)',
    caseSensitive: false,
  );
  static final RegExp _dueTodayPattern = RegExp(
    r'\b(today|later|eod)\b',
    caseSensitive: false,
  );

  static int _clampInt(num val, int minVal, int maxVal) {
    return max(minVal, min(maxVal, val.round()));
  }

  static int _roundToFiveMinutes(double sec) {
    return (sec / 300.0).round() * 300;
  }

  static String inferCognitiveLoad(String rawTask) {
    final lower = rawTask.toLowerCase();
    if (_deepCreativePattern.hasMatch(lower)) {
      return 'deep_creative';
    }
    if (_analyticalPattern.hasMatch(lower)) {
      return 'analytical';
    }
    return 'routine_admin';
  }

  static LocalFocusWindowProposal proposeWindowLocal({
    required String rawTaskInput,
    required String energyLevel,
    int? availableWindowSec,
    List<LocalCalendarConflict> upcomingCalendarConflicts = const [],
    LocalRhythmContext? rhythmContext,
  }) {
    final load = inferCognitiveLoad(rawTaskInput);
    final baseSec = rhythmContext?.recentAvgFocusSecForLoad ?? _loadBaseFocusSec[load] ?? 1500;
    final scale = _energyScale[energyLevel] ?? 1.0;

    var focusSec = _roundToFiveMinutes(baseSec * scale);
    final completionRate = rhythmContext?.recentCompletionRate;
    if (completionRate != null && completionRate < 0.6) {
      focusSec = _roundToFiveMinutes(focusSec * 0.85);
    }

    if (availableWindowSec != null && availableWindowSec >= 300) {
      focusSec = min(focusSec, availableWindowSec);
    }
    focusSec = _clampInt(focusSec, 300, 7200);

    var breakSec = focusSec >= 2700 ? 600 : (focusSec >= 1800 ? 420 : 300);
    if (energyLevel == 'low' || rhythmContext?.typicalDrainForLoad == 'high') {
      breakSec = min(1800, breakSec + 180);
    }
    breakSec = _clampInt(breakSec, 180, 1800);

    final trimmed = rawTaskInput.trim().replaceAll(RegExp(r'\s+'), ' ');
    final objective = trimmed.length > 136 ? '${trimmed.substring(0, 133)}...' : trimmed;

    final firstConflict =
        upcomingCalendarConflicts.isNotEmpty ? upcomingCalendarConflicts.first : null;
    final conflictWarning = firstConflict != null
        ? 'Overlaps with "${firstConflict.title}" starting at ${firstConflict.startsAt}.'
        : null;

    final loadLabel = switch (load) {
      'deep_creative' => 'Deep / Creative',
      'analytical' => 'Analytical',
      _ => 'Routine / Admin',
    };

    return LocalFocusWindowProposal(
      sessionObjective: objective.length >= 3 ? objective : 'Complete focused work block',
      cognitiveLoad: load,
      suggestedFocusSec: focusSec,
      suggestedBreakSec: breakSec,
      rationale:
          'Sized as a ${(focusSec / 60).round()}m $loadLabel experiment with ${(breakSec / 60).round()}m recovery based on $energyLevel energy.',
      conflictWarning: conflictWarning,
    );
  }

  static LocalRestorativeBreakPlan buildBreakPlanLocal({
    required String cognitiveLoad,
    required int actualFocusSec,
    String? drainRating,
    required int interruptionCount,
    required int proposedBreakSec,
    required bool keepBlocklistActiveOnBreak,
  }) {
    final highLoadOrDrain = drainRating == 'high' ||
        (cognitiveLoad == 'deep_creative' && actualFocusSec >= 2400) ||
        interruptionCount >= 3;

    final baseBreak = _clampInt(proposedBreakSec, 180, 1800);
    final breakSec = highLoadOrDrain ? _clampInt(max(baseBreak, 600), 180, 1800) : baseBreak;

    final prompts = <LocalResetPrompt>[
      LocalResetPrompt(
        label: 'Step outside or look 20+ feet out a window to rest your eyes',
        durationSec: _clampInt((breakSec * 0.4).round(), 60, 1200),
        type: 'outdoor_or_view',
      ),
      LocalResetPrompt(
        label: 'Drink a full glass of water and stretch neck and shoulders',
        durationSec: _clampInt((breakSec * 0.35).round(), 60, 1200),
        type: 'hydration_or_nutrition',
      ),
      LocalResetPrompt(
        label: 'Slow physiological sigh breathing away from screens',
        durationSec: _clampInt((breakSec * 0.25).round(), 60, 1200),
        type: 'breathing_or_rest',
      ),
    ];

    final nudge = keepBlocklistActiveOnBreak
        ? 'Feed apps stay shielded so your directed attention can genuinely recover.'
        : 'Shields lifted for your break — avoid feed scrolling ("hard fascination") so attention actually restores.';

    return LocalRestorativeBreakPlan(
      breakSec: breakSec,
      resetPrompts: prompts,
      antiScrollNudge: nudge,
      recommendLongerRecovery: highLoadOrDrain,
    );
  }

  static LocalInterruptionParse parseInterruptionLocal({
    required String transcript,
    required String taskTitle,
    String? sessionObjective,
    required int remainingFocusSec,
    required int interruptionElapsedSec,
  }) {
    final text = transcript.trim().replaceAll(RegExp(r'\s+'), ' ');
    final lower = text.toLowerCase();

    var category = 'other';
    if (_callPattern.hasMatch(lower)) {
      category = 'call_meeting';
    } else if (_messagePattern.hasMatch(lower)) {
      category = 'message_email';
    } else if (_personPattern.hasMatch(lower)) {
      category = 'person_walkup';
    } else if (_internalPattern.hasMatch(lower)) {
      category = 'internal_urge';
    }

    final todos = <LocalExtractedTodo>[];
    final match = _actionPattern.firstMatch(text);
    final matched = match?.group(0);
    if (matched != null && matched.trim().isNotEmpty) {
      final rawTodo = matched.trim();
      final cleaned = rawTodo[0].toUpperCase() + rawTodo.substring(1);
      todos.add(
        LocalExtractedTodo(
          title: cleaned.length > 136 ? '${cleaned.substring(0, 133)}...' : cleaned,
          dueHint: _dueTodayPattern.hasMatch(text) ? 'later today' : null,
        ),
      );
    }

    final summary = text.isEmpty
        ? 'Logged interruption'
        : (text.length > 236 ? '${text.substring(0, 233)}...' : text);
    final remMin = max(1, (remainingFocusSec / 60).round());
    final goal = (sessionObjective != null && sessionObjective.isNotEmpty)
        ? sessionObjective
        : taskTitle;
    final trimmedGoal = goal.length > 90 ? '${goal.substring(0, 87)}...' : goal;
    final todoNote = todos.isNotEmpty ? ' Saved follow-up: "${todos.first.title}".' : '';
    final rawBrief = 'Resume "$trimmedGoal" (${remMin}m left).$todoNote';
    final reentryBrief = rawBrief.length > 280 ? rawBrief.substring(0, 280) : rawBrief;

    return LocalInterruptionParse(
      aiCategory: category,
      aiSummary: summary.length >= 3 ? summary : 'Interruption recorded',
      aiExtractedTodos: todos,
      aiReentryBrief: reentryBrief,
    );
  }
}
