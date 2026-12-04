import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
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
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (BuildContext context, _) {
            return switch (_vm.stage) {
              InterruptionStage.capturing => _buildCapturing(context),
              InterruptionStage.micDeniedFallback => _buildMicDeniedFallback(
                context,
              ),
              InterruptionStage.parsedBrief => _buildParsedBrief(context),
            };
          },
        ),
      ),
    );
  }

  Widget _buildCapturing(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Focus Paused · Interruption Timer: ${_formatClock(_vm.interruptionElapsedSec)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        const Text('Listening... say what broke focus & any next step'),
        const SizedBox(height: 12),
        TextField(
          key: const Key('interruption_transcript_field'),
          controller: _noteController,
          onChanged: _vm.setTranscriptInput,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Voice transcript / quick note',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('stop_interruption_capture_btn'),
          onPressed: () => _vm.finishCaptureAndParse(),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Focus Paused · Interruption Timer: ${_formatClock(_vm.interruptionElapsedSec)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Microphone permission is off. Log via text or category tap, or enable mic access in OS Settings.',
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('interruption_fallback_text_field'),
          controller: _noteController,
          onChanged: _vm.setTranscriptInput,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'What interrupted focus?',
            border: OutlineInputBorder(),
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
                  onSelected: (_) => _vm.setSelectedCategory(item.$1),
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
                onPressed: () => _vm.finishCaptureAndParse(),
                child: const Text('Log Interruption'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildParsedBrief(BuildContext context) {
    final recorded = _vm.recorded!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Interruption Logged (${_formatClock(_vm.interruptionElapsedSec)})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text('Category: ${_categoryLabel(_vm.selectedCategory)}'),
        const SizedBox(height: 4),
        Text('Summary: "${recorded.interruptionLog.aiSummary ?? ''}"'),
        if (recorded.createdOpenLoops.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'Saved to Open Loops:',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          for (final OpenLoop loop in recorded.createdOpenLoops)
            Text('• ${loop.title}'),
        ],
        const SizedBox(height: 12),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Re-Entry Brief',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(recorded.reentryBrief),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                key: const Key('end_take_break_btn'),
                onPressed: () => Navigator.of(
                  context,
                ).pop(InterruptionOutcome.endTakeBreak),
                child: const Text('End / Take Break'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('resume_focus_btn'),
                onPressed: () => Navigator.of(
                  context,
                ).pop(InterruptionOutcome.resumeFocus),
                child: const Text('Resume Focus'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
