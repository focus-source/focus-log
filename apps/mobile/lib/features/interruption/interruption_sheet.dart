import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/interruption/interruption_view_model.dart';

enum InterruptionOutcome {
  resumeFocus,
  endTakeBreak,
}

class InterruptionSheet extends StatefulWidget {
  const InterruptionSheet({
    super.key,
    required this.dependencies,
    required this.window,
    required this.remainingFocusSec,
  });

  final AppDependencies dependencies;
  final FocusWindow window;
  final int remainingFocusSec;

  @override
  State<InterruptionSheet> createState() => _InterruptionSheetState();
}

class _InterruptionSheetState extends State<InterruptionSheet> {
  late final InterruptionViewModel _vm;
  late final TextEditingController _noteController;

  static const List<(String, String)> _categories = <(String, String)>[
    ('call_meeting', 'Call / Meeting'),
    ('message_email', 'Message / Email'),
    ('person_walkup', 'Person / Walk-up'),
    ('internal_urge', 'Internal Urge / Thought'),
    ('other', 'Other'),
  ];

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
    _vm = InterruptionViewModel(
      dependencies: widget.dependencies,
      window: widget.window,
      remainingFocusSec: widget.remainingFocusSec,
    )..beginCapture();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _vm.dispose();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _categoryLabel(String slug) {
    for (final (String key, String label) in _categories) {
      if (key == slug) {
        return label;
      }
    }
    return 'Other';
  }

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: p.borderStrong,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            ListenableBuilder(
              listenable: _vm,
              builder: (BuildContext context, _) {
                final child = switch (_vm.stage) {
                  InterruptionStage.capturing => _buildCapturing(context),
                  InterruptionStage.micDeniedFallback =>
                    _buildMicDeniedFallback(context),
                  InterruptionStage.parsedBrief => _buildParsedBrief(context),
                };
                return AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  child: KeyedSubtree(
                    key: ValueKey<InterruptionStage>(_vm.stage),
                    child: child,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCapturing(BuildContext context) {
    final p = FocusLogPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: p.terracottaContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Focus Paused · Interruption Timer: ${_formatClock(_vm.interruptionElapsedSec)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: p.terracottaOnContainer,
                  fontFeatures: FocusLogTheme.tabularFigures,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        EarthCard(
          backgroundColor: p.recessed,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          child: Column(
            children: <Widget>[
              const VoiceWaveformVisualizer(),
              const SizedBox(height: 12),
              Text(
                'Listening... say what broke focus & any next step',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: p.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('interruption_transcript_field'),
          controller: _noteController,
          onChanged: _vm.setTranscriptInput,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Voice transcript / quick note',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('stop_interruption_capture_btn'),
          style: FilledButton.styleFrom(
            backgroundColor: p.terracotta,
            foregroundColor: p.terracottaOn,
          ),
          onPressed: () {
            HapticFeedback.mediumImpact();
            _vm.finishCaptureAndParse();
          },
          icon: const Icon(Icons.stop_circle_outlined),
          label: const Text('Tap to Stop / Done'),
        ),
        const SizedBox(height: 8),
        Text(
          'Auto-stops after brief pause (max 15s)',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildMicDeniedFallback(BuildContext context) {
    final p = FocusLogPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Focus Paused · Interruption Timer: ${_formatClock(_vm.interruptionElapsedSec)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontFeatures: FocusLogTheme.tabularFigures,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Microphone permission is off. Log via text or category tap, or enable mic access in OS Settings.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('interruption_fallback_text_field'),
          controller: _noteController,
          onChanged: _vm.setTranscriptInput,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'What interrupted focus?',
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories
              .map(
                ((String, String) item) => ChoiceChip(
                  label: Text(item.$2),
                  selected: _vm.selectedCategory == item.$1,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    _vm.setSelectedCategory(item.$1);
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: _vm.openOsSettings,
                child: const Text('Open OS Settings'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('log_fallback_interruption_btn'),
                style: FilledButton.styleFrom(
                  backgroundColor: p.moss,
                  foregroundColor: p.mossOn,
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  _vm.finishCaptureAndParse();
                },
                child: const Text('Log Interruption'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildParsedBrief(BuildContext context) {
    final p = FocusLogPalette.of(context);
    final recorded = _vm.recorded!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Interruption Logged (${_formatClock(_vm.interruptionElapsedSec)})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontFeatures: FocusLogTheme.tabularFigures,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: p.terracottaContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _categoryLabel(_vm.selectedCategory),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: p.terracottaOnContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Category: ${_categoryLabel(_vm.selectedCategory)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Summary: "${recorded.interruptionLog.aiSummary ?? ''}"',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (recorded.createdOpenLoops.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          EarthCard(
            backgroundColor: p.recessed,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Saved to Open Loops:',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: p.mossOnContainer,
                  ),
                ),
                const SizedBox(height: 6),
                for (final OpenLoop loop in recorded.createdOpenLoops)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${loop.title}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: p.inkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        EarthCard(
          backgroundColor: p.mossContainer,
          borderColor: p.moss.withValues(alpha: 0.3),
          leftAccentColor: p.moss,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Re-Entry Brief',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: p.mossOnContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                recorded.reentryBrief,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: p.mossOnContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                key: const Key('end_take_break_btn'),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop(InterruptionOutcome.endTakeBreak);
                },
                child: const Text('End / Take Break'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('resume_focus_btn'),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).pop(InterruptionOutcome.resumeFocus);
                },
                child: const Text('Resume Focus'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
