import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/settings/settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.dependencies,
    required this.onAccountDeleted,
    this.themeController,
  });

  final AppDependencies dependencies;
  final VoidCallback onAccountDeleted;
  final FocusLogThemeController? themeController;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = SettingsViewModel(dependencies: widget.dependencies)..load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteAccount() async {
    final p = FocusLogPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account & Data'),
          content: const Text(
            'This permanently deletes all local focus windows, interruption logs, open loops, and cloud audio/records.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: p.rust,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirm Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await _vm.deleteAccountAndData();
      if (mounted) {
        Navigator.of(context).pop();
        widget.onAccountDeleted();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    final themeCtrl = widget.themeController;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Privacy')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (BuildContext context, _) {
          if (_vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: <Widget>[
              if (_vm.statusMessage != null) ...<Widget>[
                EarthCard(
                  backgroundColor: p.mossContainer,
                  borderColor: p.moss.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _vm.statusMessage!,
                    style: TextStyle(
                      color: p.mossOnContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (themeCtrl != null) ...<Widget>[
                const EarthSectionLabel('Appearance'),
                const SizedBox(height: 8),
                ListenableBuilder(
                  listenable: themeCtrl,
                  builder: (BuildContext context, _) {
                    return EarthCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Earth Palette Theme',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (final (ThemeMode mode, String label) in const [
                                (ThemeMode.system, 'System'),
                                (ThemeMode.light, 'Warm Parchment'),
                                (ThemeMode.dark, 'Warm Loam'),
                              ])
                                ChoiceChip(
                                  key: Key('theme_mode_${mode.name}'),
                                  label: Text(label),
                                  selected: themeCtrl.mode == mode,
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    themeCtrl.setThemeMode(mode);
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
              ],
              const EarthSectionLabel('Account & Linking'),
              const SizedBox(height: 8),
              EarthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _vm.linkedProviders.isEmpty
                          ? 'Linked providers: none (offline local mode)'
                          : 'Linked providers: ${_vm.linkedProviders.join(', ')}',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton(
                          onPressed: _vm.linkedProviders.contains('apple')
                              ? null
                              : () => _vm.linkProvider('apple'),
                          child: const Text('Link Apple'),
                        ),
                        OutlinedButton(
                          onPressed: _vm.linkedProviders.contains('google')
                              ? null
                              : () => _vm.linkProvider('google'),
                          child: const Text('Link Google'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const EarthSectionLabel('AI & Privacy'),
              const SizedBox(height: 8),
              EarthCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    RadioGroup<LocalPrivacyMode>(
                      groupValue: _vm.privacyMode,
                      onChanged: (LocalPrivacyMode? val) {
                        if (val != null) {
                          HapticFeedback.selectionClick();
                          _vm.setPrivacyMode(val);
                        }
                      },
                      child: const Column(
                        children: <Widget>[
                          RadioListTile<LocalPrivacyMode>(
                            value: LocalPrivacyMode.onDeviceOnly,
                            title: Text('On-Device Only'),
                            subtitle: Text(
                              'Zero cloud audio uploads or cloud AI calls.',
                            ),
                          ),
                          RadioListTile<LocalPrivacyMode>(
                            value: LocalPrivacyMode.onDevicePreferred,
                            title: Text('On-Device Preferred'),
                            subtitle: Text(
                              'Prefer device STT; redact transcripts & task text from telemetry.',
                            ),
                          ),
                          RadioListTile<LocalPrivacyMode>(
                            value: LocalPrivacyMode.cloudAssisted,
                            title: Text('Cloud-Assisted'),
                            subtitle: Text(
                              'Full AI Gateway + Gemini window sizing, re-entry briefs & coaching.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Raw Audio Retention'),
                      trailing: DropdownButton<int>(
                        value: _vm.audioRetentionDays,
                        items: const <int>[1, 7, 14, 30]
                            .map(
                              (int d) => DropdownMenuItem<int>(
                                value: d,
                                child: Text('$d days'),
                              ),
                            )
                            .toList(),
                        onChanged: (int? val) {
                          if (val != null) {
                            _vm.setAudioRetentionDays(val);
                          }
                        },
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Calendar Conflict Warnings'),
                      subtitle: const Text(
                        'Show non-blocking alerts when events overlap planned windows.',
                      ),
                      value: _vm.calendarEnabled,
                      onChanged: _vm.setCalendarEnabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const EarthSectionLabel('App Blocklist & Schedules'),
              const SizedBox(height: 8),
              EarthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_vm.blockRules.isEmpty)
                      const Text('No active block rules configured.')
                    else
                      for (final AppBlockRule rule in _vm.blockRules)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(rule.label),
                          subtitle: Text(
                            '${rule.mode} · Keep on break: ${rule.keepActiveOnBreak ? 'On' : 'Off'}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Switch(
                                value: rule.keepActiveOnBreak,
                                onChanged: (bool val) =>
                                    _vm.toggleKeepActiveOnBreak(rule, val),
                              ),
                              IconButton(
                                onPressed: () => _vm.deleteRule(rule.id),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _vm.createScheduledInterval(
                        label: 'Block Social (90m)',
                        duration: const Duration(minutes: 90),
                      ),
                      icon: const Icon(Icons.schedule),
                      label: const Text('Add 90m Scheduled Block'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const EarthSectionLabel('OS Permissions & Diagnostics'),
              const SizedBox(height: 8),
              EarthCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    for (final AppPermission perm in AppPermission.values)
                      ListTile(
                        title: Text(perm.label),
                        subtitle: Text(
                          (_vm.permissionStatuses[perm] ??
                                  AppPermissionStatus.notDetermined)
                              .label,
                        ),
                        trailing: TextButton(
                          onPressed: () => _vm.requestPermission(perm),
                          child: const Text('Request'),
                        ),
                      ),
                    ListTile(
                      title: const Text('System App Settings'),
                      trailing: TextButton(
                        onPressed: _vm.openOsSettings,
                        child: const Text('Open OS Settings'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const EarthSectionLabel('Sync & Data'),
              const SizedBox(height: 8),
              EarthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text('Pending offline outbox: ${_vm.pendingOutboxCount}'),
                    Text(
                      'Last synced: ${_vm.lastSyncedAt ?? 'Never'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _vm.syncNow,
                      icon: const Icon(Icons.sync),
                      label: const Text('Sync Now'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.rust.withValues(alpha: 0.14),
                        foregroundColor: p.rust,
                      ),
                      onPressed: _confirmDeleteAccount,
                      icon: const Icon(Icons.delete_forever_outlined),
                      label: const Text('Delete Account & Data'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
