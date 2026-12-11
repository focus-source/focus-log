import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/focus_setup/focus_setup_view_model.dart';

class FocusSetupScreen extends StatefulWidget {
  const FocusSetupScreen({
    super.key,
    required this.viewModel,
    required this.onStartWindow,
  });

  final FocusSetupViewModel viewModel;
  final Future<void> Function(FocusWindow window, bool keepBlocklistOnBreak)
  onStartWindow;

  @override
  State<FocusSetupScreen> createState() => _FocusSetupScreenState();
}

class _FocusSetupScreenState extends State<FocusSetupScreen> {
  late final TextEditingController _taskController;

  @override
  void initState() {
    super.initState();
    _taskController = TextEditingController(text: widget.viewModel.taskInput);
    widget.viewModel.addListener(_syncControllerFromVm);
  }

  void _syncControllerFromVm() {
    if (_taskController.text != widget.viewModel.taskInput) {
      _taskController.value = TextEditingValue(
        text: widget.viewModel.taskInput,
        selection: TextSelection.collapsed(
          offset: widget.viewModel.taskInput.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncControllerFromVm);
    _taskController.dispose();
    super.dispose();
  }

  String _formatTodayDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${mins}m';
    }
    return '${mins}m';
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final p = FocusLogPalette.of(context);

    return ListenableBuilder(
      listenable: vm,
      builder: (BuildContext context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: <Widget>[
            // Editorial daily rhythm summary pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: p.recessed,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.borderHairline),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.wb_twilight_outlined, size: 17, color: p.moss),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Today: ${_formatTodayDuration(vm.todayFocusedMinutes)} focused · ${vm.openLoopsCount} open loops',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: p.inkPrimary,
                        fontFeatures: FocusLogTheme.tabularFigures,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Task composer card
            EarthCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    key: const Key('task_input_field'),
                    controller: _taskController,
                    onChanged: vm.setTaskInput,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'What are you focusing on?',
                      hintText: 'Write Q1 product spec & review open PRs',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'Energy:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: p.inkSecondary,
                        ),
                      ),
                      for (final (String slug, String label) in const [
                        ('low', 'Low'),
                        ('medium', 'Medium'),
                        ('high', 'High'),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: vm.energyLevel == slug,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            vm.setEnergyLevel(slug);
                          },
                        ),
                      const SizedBox(width: 4),
                      FilledButton.tonal(
                        key: const Key('propose_plan_btn'),
                        onPressed: vm.isProposing ? null : vm.proposePlan,
                        child: vm.isProposing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Propose Plan'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (vm.conflictWarning != null) ...<Widget>[
              const SizedBox(height: 12),
              EarthCard(
                key: const Key('calendar_conflict_banner'),
                backgroundColor: p.terracottaContainer,
                borderColor: p.terracotta.withValues(alpha: 0.35),
                leftAccentColor: p.terracotta,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.event_busy_outlined,
                      color: p.terracottaOnContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        vm.conflictWarning!,
                        style: TextStyle(
                          color: p.terracottaOnContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // AI Suggested Plan card
            EarthCard(
              padding: const EdgeInsets.all(14),
              leftAccentColor: p.moss,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  EarthSectionLabel(
                    'AI Suggested Plan (tap any pill to adjust)',
                    color: p.mossOnContainer,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Objective: ${vm.sessionObjective}',
                    key: const Key('suggested_objective_text'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vm.rationale,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final (String slug, String label) in const [
                        ('deep_creative', 'Deep / Creative'),
                        ('analytical', 'Analytical'),
                        ('routine_admin', 'Routine / Admin'),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: vm.cognitiveLoad == slug,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            vm.setCognitiveLoad(slug);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.recessed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Split: ${vm.focusSec ~/ 60}m Focus · ${vm.breakSec ~/ 60}m Break',
                            key: const Key('focus_split_label'),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontFeatures: FocusLogTheme.tabularFigures,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          key: const Key('focus_minus_5m'),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            vm.adjustFocusMinutes(-5);
                          },
                          child: const Text('-5m'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          key: const Key('focus_plus_5m'),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            vm.adjustFocusMinutes(5);
                          },
                          child: const Text('+5m'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilterChip(
                        avatar: Icon(
                          vm.blocklistEnabled
                              ? Icons.shield
                              : Icons.shield_outlined,
                          size: 16,
                        ),
                        label: Text(
                          vm.blocklistEnabled
                              ? 'Blocklist: On'
                              : 'Blocklist: Off',
                        ),
                        selected: vm.blocklistEnabled,
                        onSelected: (bool v) {
                          HapticFeedback.selectionClick();
                          vm.toggleBlocklistEnabled(v);
                        },
                      ),
                      FilterChip(
                        label: Text(
                          vm.keepBlocklistOnBreak
                              ? 'Break: Keep Blocked'
                              : 'Break: Lift',
                        ),
                        selected: vm.keepBlocklistOnBreak,
                        onSelected: (bool v) {
                          HapticFeedback.selectionClick();
                          vm.toggleKeepBlocklistOnBreak(v);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Primary Deep Forest Moss CTA
            FilledButton.icon(
              key: const Key('start_focus_window_btn'),
              onPressed: () async {
                HapticFeedback.mediumImpact();
                final window = await vm.startWindow();
                await widget.onStartWindow(window, vm.keepBlocklistOnBreak);
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Focus Window'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('block_social_90m_btn'),
              onPressed: () {
                HapticFeedback.selectionClick();
                vm.blockSocial90m();
              },
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Block Social for 90m'),
            ),
          ],
        );
      },
    );
  }
}
