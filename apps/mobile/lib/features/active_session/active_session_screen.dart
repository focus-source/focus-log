import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/services/soundscape_service.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/active_session/active_session_view_model.dart';
import 'package:focus_log/features/break_coach/break_coach_screen.dart';
import 'package:focus_log/features/interruption/interruption_sheet.dart';

class ActiveSessionScreen extends StatefulWidget {
  const ActiveSessionScreen({
    super.key,
    required this.dependencies,
    required this.window,
    required this.keepBlocklistOnBreak,
  });

  final AppDependencies dependencies;
  final FocusWindow window;
  final bool keepBlocklistOnBreak;

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen> {
  late final ActiveSessionViewModel _vm;
  StreamSubscription<String>? _lockScreenSub;
  bool _interruptionSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _vm = ActiveSessionViewModel(
      dependencies: widget.dependencies,
      window: widget.window,
      keepBlocklistOnBreak: widget.keepBlocklistOnBreak,
    )..startTimer();

    final voiceService = widget.dependencies.voiceCaptureService;
    if (voiceService is PigeonVoiceCaptureService) {
      _lockScreenSub = voiceService.lockScreenInterruptions.listen((
        String windowId,
      ) {
        if (!mounted || _interruptionSheetOpen) {
          return;
        }
        if (windowId.isEmpty || windowId == widget.window.id) {
          unawaited(_handleInterrupted());
        }
      });
    }
  }

  @override
  void dispose() {
    unawaited(_lockScreenSub?.cancel());
    _vm.dispose();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _openSoundscapeSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        final p = FocusLogPalette.of(sheetContext);
        return ListenableBuilder(
          listenable: widget.dependencies.soundscapeService,
          builder: (BuildContext context, _) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: p.borderStrong,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const ListTile(
                      title: Text('Ambient Focus Soundscape'),
                      subtitle: Text(
                        'Optional low-distraction audio for deep blocks',
                      ),
                    ),
                    for (final AmbientSoundscape option
                        in AmbientSoundscape.values)
                      ListTile(
                        leading: Icon(
                          _vm.activeSoundscape == option
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: _vm.activeSoundscape == option
                              ? p.moss
                              : p.inkMuted,
                        ),
                        title: Text(option.label),
                        subtitle: Text(option.subtitle),
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          await _vm.selectSoundscape(option);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleInterrupted() async {
    if (_interruptionSheetOpen) {
      return;
    }
    _interruptionSheetOpen = true;
    HapticFeedback.mediumImpact();
    _vm.pauseForInterruption();
    InterruptionOutcome? outcome;
    try {
      outcome = await showModalBottomSheet<InterruptionOutcome>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (BuildContext sheetContext) {
          return InterruptionSheet(
            dependencies: widget.dependencies,
            window: widget.window,
            remainingFocusSec: _vm.remainingSec,
          );
        },
      );
    } finally {
      _interruptionSheetOpen = false;
    }

    if (!mounted) {
      return;
    }

    if (outcome == InterruptionOutcome.endTakeBreak) {
      final finished = await _vm.finishWindow(status: 'ended_early');
      if (!mounted) {
        return;
      }
      await Navigator.of(context).pushReplacement(
        earthPageRoute<void>(
          (_) => BreakCoachScreen(
            dependencies: widget.dependencies,
            window: finished,
            interruptionCount: _vm.interruptionCount + 1,
            keepBlocklistOnBreak: false,
          ),
        ),
      );
      return;
    }

    _vm.resumeAfterInterruption(
      loggedInterruption: outcome == InterruptionOutcome.resumeFocus,
    );
  }

  Future<void> _handleComplete() async {
    HapticFeedback.lightImpact();
    final finished = await _vm.finishWindow(status: 'completed');
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      earthPageRoute<void>(
        (_) => BreakCoachScreen(
          dependencies: widget.dependencies,
          window: finished,
          interruptionCount: _vm.interruptionCount,
          keepBlocklistOnBreak: widget.keepBlocklistOnBreak,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    final plannedTotal = widget.window.suggestedFocusSec > 0
        ? widget.window.suggestedFocusSec
        : 1;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Minimize',
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: ListenableBuilder(
          listenable: _vm,
          builder: (BuildContext context, _) {
            final shieldText = widget.window.blocklistEnabled
                ? 'Shield Active'
                : 'Shields Off';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: p.mossContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${_vm.loadBadge} · $shieldText',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: p.mossOnContainer,
                ),
              ),
            );
          },
        ),
        centerTitle: true,
        actions: <Widget>[
          ListenableBuilder(
            listenable: _vm,
            builder: (BuildContext context, _) {
              return TextButton.icon(
                key: const Key('soundscape_button'),
                onPressed: _openSoundscapeSheet,
                icon: Icon(
                  _vm.activeSoundscape == AmbientSoundscape.off
                      ? Icons.volume_off_outlined
                      : Icons.graphic_eq,
                ),
                label: Text(
                  _vm.activeSoundscape == AmbientSoundscape.off
                      ? 'Audio'
                      : _vm.activeSoundscape.label,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (BuildContext context, _) {
            final progress = (_vm.remainingSec / plannedTotal).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      const EarthSectionLabel('Active Objective'),
                      const SizedBox(height: 8),
                      Text(
                        widget.window.aiSuggestedObjective ??
                            widget.window.taskTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),

                  // Breathing Focus Ring Hero
                  Column(
                    children: <Widget>[
                      Semantics(
                        liveRegion: true,
                        label:
                            '${_formatClock(_vm.remainingSec)} ${_vm.isPaused ? 'paused' : 'remaining'}',
                        child: BreathingFocusRing(
                          progress: progress,
                          paused: _vm.isPaused,
                          accentColor: _vm.isPaused ? p.terracotta : p.moss,
                          haloColor: _vm.isPaused
                              ? p.terracottaContainer
                              : p.mossContainer,
                          centerChild: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                _formatClock(_vm.remainingSec),
                                key: const Key('active_timer_clock'),
                                style: Theme.of(context).textTheme.displayLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _vm.isPaused ? 'paused' : 'remaining',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: p.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: p.recessed,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.borderHairline),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              widget.window.blocklistEnabled
                                  ? Icons.shield
                                  : Icons.shield_outlined,
                              size: 15,
                              color: widget.window.blocklistEnabled
                                  ? p.moss
                                  : p.inkMuted,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.window.blocklistEnabled
                                  ? (widget.keepBlocklistOnBreak
                                        ? 'Shielded · Stays active on break'
                                        : 'Shielded · Auto-lifts at break')
                                  : 'No app shields active',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Terracotta <300 ms voice capture CTA + non-punitive exit
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      FilledButton.icon(
                        key: const Key('got_interrupted_btn'),
                        style: FilledButton.styleFrom(
                          backgroundColor: p.terracotta,
                          foregroundColor: p.terracottaOn,
                          minimumSize: const Size(48, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _handleInterrupted,
                        icon: const Icon(Icons.mic),
                        label: const Text('I Got Interrupted'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('end_complete_btn'),
                        onPressed: _handleComplete,
                        child: const Text('End / Complete'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
