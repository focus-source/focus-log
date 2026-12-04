import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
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
  });

  final AppDependencies dependencies;
  final VoidCallback onAccountDeleted;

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
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          dependencies: widget.dependencies,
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
      MaterialPageRoute<void>(
        builder: (_) => ActiveSessionScreen(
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Log'),
        actions: <Widget>[
          ListenableBuilder(
            listenable: _focusSetupVm,
            builder: (BuildContext context, _) {
              return ActionChip(
                key: const Key('header_shield_chip'),
                avatar: Icon(
                  _focusSetupVm.shieldsActive
                      ? Icons.shield
                      : Icons.shield_outlined,
                  size: 18,
                ),
                label: Text(
                  _focusSetupVm.shieldsActive ? 'Shields: Active' : 'Shields: Off',
                ),
                onPressed: _openSettings,
              );
            },
          ),
          IconButton(
            key: const Key('settings_gear_btn'),
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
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
      bottomNavigationBar: ListenableBuilder(
        listenable: _openLoopsVm,
        builder: (BuildContext context, _) {
          final openCount = _openLoopsVm.openCount;
          return NavigationBar(
            selectedIndex: _selectedTab,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedTab = index;
              });
              _refreshAllTabs();
            },
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.center_focus_strong_outlined),
                label: 'Focus',
              ),
              NavigationDestination(
                icon: const Icon(Icons.checklist_outlined),
                label: 'Open Loops ($openCount)',
              ),
              const NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                label: 'Insights',
              ),
            ],
          );
        },
      ),
    );
  }
}
