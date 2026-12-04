import 'package:material_ui/material_ui.dart';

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
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Wrap(
              spacing: 8,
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
                    onSelected: (_) => viewModel.setFilter(status),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (viewModel.items.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No follow-up loops here. Voice interruption follow-ups appear automatically.',
                  ),
                ),
              )
            else
              for (final OpenLoop loop in viewModel.items)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          loop.title,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Status: ${loop.status}${loop.dueHint != null ? ' · Due: ${loop.dueHint}' : ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (loop.status == 'open') ...<Widget>[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: <Widget>[
                              FilledButton.tonal(
                                onPressed: () => viewModel.resolveLoop(loop.id),
                                child: const Text('Resolve'),
                              ),
                              OutlinedButton(
                                onPressed: () async {
                                  await viewModel.markScheduled(loop.id);
                                  onScheduleLoop(loop);
                                },
                                child: const Text('Schedule'),
                              ),
                              TextButton(
                                onPressed: () => viewModel.dismissLoop(loop.id),
                                child: const Text('Dismiss'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
