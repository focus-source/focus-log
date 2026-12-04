import 'package:material_ui/material_ui.dart';

import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/insights/insights_view_model.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.viewModel,
  });

  final InsightsViewModel viewModel;

  Future<void> _showExportDialog(
    BuildContext context,
    String title,
    String content,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: SelectableText(content),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, _) {
        final summary = viewModel.summary;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final (int days, String label) in const [
                  (7, '7d'),
                  (30, '30d'),
                  (90, '90d'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: viewModel.rangeDays == days,
                    onSelected: (_) => viewModel.setRangeDays(days),
                  ),
              ],
            ),
            if (viewModel.statusMessage != null) ...<Widget>[
              const SizedBox(height: 12),
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(viewModel.statusMessage!),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (summary != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Focus Summary (${summary.rangeDays}d)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Focused: ${summary.actualFocusMinutes}m / ${summary.plannedFocusMinutes}m planned',
                      ),
                      Text(
                        'Windows: ${summary.windowsCompleted}/${summary.windowsStarted} completed (${(summary.completionRate * 100).round()}%) · ${summary.windowsEndedEarly} ended early',
                      ),
                      Text(
                        'Interruptions: ${summary.interruptionsCount}${summary.topInterruptionCategory != null ? ' · Top trigger: ${summary.topInterruptionCategory}' : ''}',
                      ),
                      Text(
                        'Shielded completion: ${(summary.shieldedCompletionRate * 100).round()}% vs Unshielded: ${(summary.unshieldedCompletionRate * 100).round()}%',
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Insights & Suggestions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (viewModel.suggestions.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No coaching suggestions yet. Complete a few focus windows to unlock grounded pattern insights.',
                  ),
                ),
              )
            else
              for (final CoachingSuggestion sug in viewModel.suggestions)
                _buildSuggestionCard(context, sug),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('export_csv_btn'),
                    onPressed: () async {
                      final csv = await viewModel.buildCsvExport();
                      if (context.mounted) {
                        await _showExportDialog(context, 'CSV Export', csv);
                      }
                    },
                    icon: const Icon(Icons.table_view_outlined),
                    label: const Text('Export CSV'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('export_json_btn'),
                    onPressed: () async {
                      final jsonText = await viewModel.buildJsonExport();
                      if (context.mounted) {
                        await _showExportDialog(
                          context,
                          'JSON Export',
                          jsonText,
                        );
                      }
                    },
                    icon: const Icon(Icons.data_object),
                    label: const Text('Export JSON'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSuggestionCard(BuildContext context, CoachingSuggestion sug) {
    final metrics = viewModel.parseMetrics(sug);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    sug.title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Chip(label: Text(sug.status)),
              ],
            ),
            const SizedBox(height: 6),
            Text(sug.description),
            if (metrics.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: metrics.entries
                    .map(
                      (MapEntry<String, Object?> e) => Chip(
                        label: Text('${e.key}: ${e.value}'),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (sug.status == 'proposed') ...<Widget>[
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  FilledButton(
                    key: Key('apply_suggestion_${sug.id}'),
                    onPressed: () => viewModel.applySuggestion(sug),
                    child: const Text('Apply'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: Key('dismiss_suggestion_${sug.id}'),
                    onPressed: () => viewModel.dismissSuggestion(sug.id),
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
