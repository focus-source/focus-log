import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/open_loops/open_loops_view_model.dart';

class OpenLoopsScreen extends StatelessWidget {
  const OpenLoopsScreen({
    super.key,
    required this.viewModel,
    required this.onScheduleLoop,
  });

  final OpenLoopsViewModel viewModel;
  final ValueChanged<OpenLoop> onScheduleLoop;

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: <Widget>[
            const EarthSectionLabel('Offloaded Follow-Ups'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final (String? status, String label) in const [
                  ('open', 'Open'),
                  ('scheduled', 'Scheduled'),
                  ('resolved', 'Resolved'),
                  (null, 'All'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: viewModel.statusFilter == status,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      viewModel.setFilter(status);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (viewModel.items.isEmpty)
              EarthCard(
                backgroundColor: p.recessed,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: <Widget>[
                    Icon(Icons.spa_outlined, size: 28, color: p.moss),
                    const SizedBox(height: 10),
                    Text(
                      'No follow-up loops here. Voice interruption follow-ups appear automatically.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              )
            else
              for (final OpenLoop loop in viewModel.items)
                EarthCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  leftAccentColor: loop.status == 'open'
                      ? p.terracotta
                      : p.moss,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        loop.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${loop.status}${loop.dueHint != null ? ' · Due: ${loop.dueHint}' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (loop.status == 'open') ...<Widget>[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            FilledButton.tonal(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                viewModel.resolveLoop(loop.id);
                              },
                              child: const Text('Resolve'),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                HapticFeedback.selectionClick();
                                await viewModel.markScheduled(loop.id);
                                onScheduleLoop(loop);
                              },
                              child: const Text('Schedule'),
                            ),
                            TextButton(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                viewModel.dismissLoop(loop.id);
                              },
                              child: const Text('Dismiss'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}
