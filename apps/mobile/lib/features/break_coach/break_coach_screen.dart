import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/ui/earth_components.dart';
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
    final p = FocusLogPalette.of(context);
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
            final totalSec = widget.window.suggestedBreakSec > 0
                ? widget.window.suggestedBreakSec
                : (_vm.remainingSec > 0 ? _vm.remainingSec : 1);
            final progress = (_vm.remainingSec / totalSec).clamp(0.0, 1.0);

            return ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                Center(
                  child: BreathingFocusRing(
                    progress: progress,
                    size: 196,
                    accentColor: p.olive,
                    haloColor: p.oliveContainer,
                    centerChild: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          _formatClock(_vm.remainingSec),
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'restorative reset',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                EarthCard(
                  backgroundColor: p.oliveContainer,
                  borderColor: p.olive.withValues(alpha: 0.3),
                  leftAccentColor: p.olive,
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    plan.antiScrollNudge,
                    key: const Key('anti_scroll_nudge'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: p.oliveOnContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Suggested Non-Screen Resets',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                EarthCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < plan.resetPrompts.length; i += 1)
                        _buildPromptTile(context, plan.resetPrompts[i], i),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                EarthCard(
                  backgroundColor: p.recessed,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Window Wrapped Up · ${widget.window.actualFocusSec ~/ 60}m focused (${widget.interruptionCount} interruption${widget.interruptionCount == 1 ? '' : 's'})',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontFeatures: FocusLogTheme.tabularFigures,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text('How draining was this block?'),
                      const SizedBox(height: 10),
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
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                _vm.setDrainRating(slug);
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('finish_for_now_btn'),
                        onPressed: () async {
                          HapticFeedback.lightImpact();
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
                          HapticFeedback.mediumImpact();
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

  Widget _buildPromptTile(
    BuildContext context,
    LocalResetPrompt prompt,
    int index,
  ) {
    final p = FocusLogPalette.of(context);
    final mins = (prompt.durationSec / 60).round();
    final checked = _vm.checkedPromptIndices.contains(index);
    return CheckboxListTile(
      value: checked,
      activeColor: p.olive,
      checkColor: p.oliveOn,
      onChanged: (_) {
        HapticFeedback.selectionClick();
        _vm.togglePrompt(index);
      },
      title: Text(
        '${prompt.label} (${mins}m)',
        style: TextStyle(
          decoration: checked ? TextDecoration.lineThrough : null,
          color: checked ? p.inkMuted : p.inkPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
