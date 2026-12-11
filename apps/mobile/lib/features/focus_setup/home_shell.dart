import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/active_session/active_session_screen.dart';
import 'package:focus_log/features/focus_setup/focus_setup_screen.dart';
import 'package:focus_log/features/focus_setup/focus_setup_view_model.dart';
import 'package:focus_log/features/insights/insights_screen.dart';
import 'package:focus_log/features/insights/insights_view_model.dart';
import 'package:focus_log/features/open_loops/open_loops_screen.dart';
import 'package:focus_log/features/open_loops/open_loops_view_model.dart';
import 'package:focus_log/features/settings/settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.dependencies,
    required this.onAccountDeleted,
    this.themeController,
  });

  final AppDependencies dependencies;
  final VoidCallback onAccountDeleted;
  final FocusLogThemeController? themeController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0;
  late final FocusSetupViewModel _focusSetupVm;
  late final OpenLoopsViewModel _openLoopsVm;
  late final InsightsViewModel _insightsVm;

  @override
  void initState() {
    super.initState();
    _focusSetupVm = FocusSetupViewModel(dependencies: widget.dependencies)
      ..loadSummary();
    _openLoopsVm = OpenLoopsViewModel(dependencies: widget.dependencies)
      ..load();
    _insightsVm = InsightsViewModel(dependencies: widget.dependencies)
      ..load();
  }

  @override
  void dispose() {
    _focusSetupVm.dispose();
    _openLoopsVm.dispose();
    _insightsVm.dispose();
    super.dispose();
  }

  Future<void> _refreshAllTabs() async {
    await Future.wait(<Future<void>>[
      _focusSetupVm.loadSummary(),
      _openLoopsVm.load(),
      _insightsVm.load(),
    ]);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      earthPageRoute<void>(
        (_) => SettingsScreen(
          dependencies: widget.dependencies,
          themeController: widget.themeController,
          onAccountDeleted: widget.onAccountDeleted,
        ),
      ),
    );
    if (mounted) {
      await _refreshAllTabs();
    }
  }

  Future<void> _startFocusSession(
    FocusWindow window,
    bool keepBlocklistOnBreak,
  ) async {
    await Navigator.of(context).push(
      earthPageRoute<void>(
        (_) => ActiveSessionScreen(
          dependencies: widget.dependencies,
          window: window,
          keepBlocklistOnBreak: keepBlocklistOnBreak,
        ),
      ),
    );
    if (mounted) {
      await _refreshAllTabs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: p.moss,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.spa_outlined,
                size: 16,
                color: p.mossOn,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Focus Log'),
          ],
        ),
        actions: <Widget>[
          ListenableBuilder(
            listenable: _focusSetupVm,
            builder: (BuildContext context, _) {
              final active = _focusSetupVm.shieldsActive;
              return ActionChip(
                key: const Key('header_shield_chip'),
                backgroundColor: active ? p.mossContainer : p.recessed,
                side: BorderSide(
                  color: active ? p.moss.withValues(alpha: 0.4) : p.borderHairline,
                ),
                avatar: Icon(
                  active ? Icons.shield : Icons.shield_outlined,
                  size: 16,
                  color: active ? p.mossOnContainer : p.inkSecondary,
                ),
                label: Text(
                  active ? 'Shields: Active' : 'Shields: Off',
                  style: TextStyle(
                    color: active ? p.mossOnContainer : p.inkSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                onPressed: _openSettings,
              );
            },
          ),
          IconButton(
            key: const Key('settings_gear_btn'),
            tooltip: 'Settings',
            icon: Icon(Icons.settings_outlined, color: p.inkPrimary),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: <Widget>[
          FocusSetupScreen(
            viewModel: _focusSetupVm,
            onStartWindow: _startFocusSession,
          ),
          OpenLoopsScreen(
            viewModel: _openLoopsVm,
            onScheduleLoop: (OpenLoop loop) {
              _focusSetupVm.setTaskInput(loop.title);
              setState(() {
                _selectedTab = 0;
              });
            },
          ),
          InsightsScreen(viewModel: _insightsVm),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.borderHairline)),
        ),
        child: ListenableBuilder(
          listenable: _openLoopsVm,
          builder: (BuildContext context, _) {
            final openCount = _openLoopsVm.openCount;
            return NavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (int index) {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedTab = index;
                });
                _refreshAllTabs();
              },
              destinations: <NavigationDestination>[
                const NavigationDestination(
                  icon: Icon(Icons.center_focus_strong_outlined),
                  selectedIcon: Icon(Icons.center_focus_strong),
                  label: 'Focus',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.checklist_outlined),
                  selectedIcon: const Icon(Icons.checklist),
                  label: 'Open Loops ($openCount)',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights),
                  label: 'Insights',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
