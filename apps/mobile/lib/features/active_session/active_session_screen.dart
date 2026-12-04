import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/services/soundscape_service.dart';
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
        return ListenableBuilder(
          listenable: widget.dependencies.soundscapeService,
          builder: (BuildContext context, _) {
            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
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
                      ),
                      title: Text(option.label),
                      subtitle: Text(option.subtitle),
                      onTap: () async {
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
        MaterialPageRoute<void>(
          builder: (_) => BreakCoachScreen(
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
    final finished = await _vm.finishWindow(status: 'completed');
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => BreakCoachScreen(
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
            return Text('${_vm.loadBadge} · $shieldText');
          },
        ),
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
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    widget.window.aiSuggestedObjective ??
                        widget.window.taskTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Column(
                    children: <Widget>[
                      Text(
                        _formatClock(_vm.remainingSec),
                        key: const Key('active_timer_clock'),
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _vm.isPaused ? 'paused' : 'remaining',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      FilledButton.icon(
                        key: const Key('got_interrupted_btn'),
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
