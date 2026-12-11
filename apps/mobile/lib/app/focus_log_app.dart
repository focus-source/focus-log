import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/features/focus_setup/home_shell.dart';
import 'package:focus_log/features/onboarding/onboarding_flow_screen.dart';

class FocusLogApp extends StatefulWidget {
  const FocusLogApp({
    super.key,
    this.dependencies,
    this.skipOnboarding,
    this.themeController,
  });

  final AppDependencies? dependencies;
  final bool? skipOnboarding;
  final FocusLogThemeController? themeController;

  @override
  State<FocusLogApp> createState() => _FocusLogAppState();
}

class _FocusLogAppState extends State<FocusLogApp> {
  late final AppDependencies _deps;
  late final bool _ownsDependencies;
  late final FocusLogThemeController _themeController;
  late final bool _ownsThemeController;
  bool? _onboardingDone;

  @override
  void initState() {
    super.initState();
    _ownsDependencies = widget.dependencies == null;
    _deps = widget.dependencies ?? AppDependencies.production();
    _ownsThemeController = widget.themeController == null;
    _themeController = widget.themeController ?? FocusLogThemeController();
    _deps.syncLifecycleCoordinator.attach();
    if (widget.skipOnboarding != null) {
      _onboardingDone = widget.skipOnboarding;
    } else {
      _loadOnboardingState();
    }
  }

  Future<void> _loadOnboardingState() async {
    await _deps.hydrateSession();
    final done = await _deps.profileRepository.isOnboardingComplete();
    if (!mounted) {
      return;
    }
    setState(() {
      _onboardingDone = done;
    });
    if (done) {
      _deps.syncLifecycleCoordinator.scheduleSync(immediate: true);
    }
  }

  @override
  void dispose() {
    _deps.syncLifecycleCoordinator.detach();
    if (_ownsDependencies) {
      _deps.dispose();
    }
    if (_ownsThemeController) {
      _themeController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Focus Log',
          theme: FocusLogTheme.light(),
          darkTheme: FocusLogTheme.dark(),
          themeMode: _themeController.mode,
          home: switch (_onboardingDone) {
            null => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            false => OnboardingFlowScreen(
              dependencies: _deps,
              onCompleted: () {
                setState(() {
                  _onboardingDone = true;
                });
              },
            ),
            true => HomeShell(
              dependencies: _deps,
              themeController: _themeController,
              onAccountDeleted: () {
                setState(() {
                  _onboardingDone = false;
                });
              },
            ),
          },
        );
      },
    );
  }
}
