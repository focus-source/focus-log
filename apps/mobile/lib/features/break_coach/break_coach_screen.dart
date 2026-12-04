import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/break_coach/break_coach_view_model.dart';

class BreakCoachScreen extends StatefulWidget {
  const BreakCoachScreen({
    super.key,
    required this.dependencies,
    required this.window,
    required this.interruptionCount,
    required this.keepBlocklistOnBreak,
  });

  final AppDependencies dependencies;
  final FocusWindow window;
  final int interruptionCount;
  final bool keepBlocklistOnBreak;

  @override
  State<BreakCoachScreen> createState() => _BreakCoachScreenState();
}

class _BreakCoachScreenState extends State<BreakCoachScreen> {
  late final BreakCoachViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = BreakCoachViewModel(
      dependencies: widget.dependencies,
      window: widget.window,
      interruptionCount: widget.interruptionCount,
      keepBlocklistOnBreak: widget.keepBlocklistOnBreak,
    )..initialize();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final shieldStatus = widget.keepBlocklistOnBreak
        ? 'Shields Active'
        : 'Shields Lifted';

    return Scaffold(
      appBar: AppBar(
        title: Text('Restorative Break · $shieldStatus'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (BuildContext context, _) {
            final plan = _vm.plan;
            if (plan == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                Center(
                  child: Text(
                    _formatClock(_vm.remainingSec),
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      plan.antiScrollNudge,
                      key: const Key('anti_scroll_nudge'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Suggested Non-Screen Resets',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < plan.resetPrompts.length; i += 1)
                  _buildPromptTile(plan.resetPrompts[i], i),
                const SizedBox(height: 20),
                Text(
                  'Window Wrapped Up · ${widget.window.actualFocusSec ~/ 60}m focused (${widget.interruptionCount} interruption${widget.interruptionCount == 1 ? '' : 's'})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                const Text('How draining was this block?'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (final (String slug, String label) in const [
                      ('low', 'Low'),
                      ('medium', 'Medium'),
                      ('high', 'High'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _vm.drainRating == slug,
                        onSelected: (_) => _vm.setDrainRating(slug),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('finish_for_now_btn'),
                        onPressed: () async {
                          await _vm.finishBreak(completed: true);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Finish for Now'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('start_next_window_btn'),
                        onPressed: () async {
                          await _vm.finishBreak(completed: true);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Start Next Window'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPromptTile(LocalResetPrompt prompt, int index) {
    final mins = (prompt.durationSec / 60).round();
    return CheckboxListTile(
      value: _vm.checkedPromptIndices.contains(index),
      onChanged: (_) => _vm.togglePrompt(index),
      title: Text('${prompt.label} (${mins}m)'),
    );
  }
}
