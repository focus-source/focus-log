import 'package:material_ui/material_ui.dart';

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
    return ListenableBuilder(
      listenable: vm,
      builder: (BuildContext context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(
              'Today: ${_formatTodayDuration(vm.todayFocusedMinutes)} focused · ${vm.openLoopsCount} open loops',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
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
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        const Text('Energy:'),
                        for (final (String slug, String label) in const [
                          ('low', 'Low'),
                          ('medium', 'Medium'),
                          ('high', 'High'),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: vm.energyLevel == slug,
                            onSelected: (_) => vm.setEnergyLevel(slug),
                          ),
                        const SizedBox(width: 8),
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
            ),
            if (vm.conflictWarning != null) ...<Widget>[
              const SizedBox(height: 12),
              Card(
                key: const Key('calendar_conflict_banner'),
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.event_busy_outlined),
                      const SizedBox(width: 10),
                      Expanded(child: Text(vm.conflictWarning!)),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'AI Suggested Plan (tap any pill to adjust)',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Objective: ${vm.sessionObjective}',
                      key: const Key('suggested_objective_text'),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vm.rationale,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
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
                            onSelected: (_) => vm.setCognitiveLoad(slug),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Split: ${vm.focusSec ~/ 60}m Focus · ${vm.breakSec ~/ 60}m Break',
                            key: const Key('focus_split_label'),
                          ),
                        ),
                        OutlinedButton(
                          key: const Key('focus_minus_5m'),
                          onPressed: () => vm.adjustFocusMinutes(-5),
                          child: const Text('-5m'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          key: const Key('focus_plus_5m'),
                          onPressed: () => vm.adjustFocusMinutes(5),
                          child: const Text('+5m'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilterChip(
                          label: Text(
                            vm.blocklistEnabled
                                ? 'Blocklist: On'
                                : 'Blocklist: Off',
                          ),
                          selected: vm.blocklistEnabled,
                          onSelected: vm.toggleBlocklistEnabled,
                        ),
                        FilterChip(
                          label: Text(
                            vm.keepBlocklistOnBreak
                                ? 'Break: Keep Blocked'
                                : 'Break: Lift',
                          ),
                          selected: vm.keepBlocklistOnBreak,
                          onSelected: vm.toggleKeepBlocklistOnBreak,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('start_focus_window_btn'),
              onPressed: () async {
                final window = await vm.startWindow();
                await widget.onStartWindow(window, vm.keepBlocklistOnBreak);
              },
              child: const Text('Start Focus Window'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('block_social_90m_btn'),
              onPressed: vm.blockSocial90m,
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Block Social for 90m'),
            ),
          ],
        );
      },
    );
  }
}
