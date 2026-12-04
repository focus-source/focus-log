import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/features/onboarding/onboarding_view_model.dart';

class OnboardingFlowScreen extends StatefulWidget {
  const OnboardingFlowScreen({
    super.key,
    required this.dependencies,
    required this.onCompleted,
  });

  final AppDependencies dependencies;
  final VoidCallback onCompleted;

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  late final OnboardingViewModel _vm;

  static const List<String> _distractionOptions = <String>[
    'Calls / Walk-ups',
    'Messages / Email',
    'Social / Feeds',
    'Internal Urges',
  ];

  static const List<String> _appOptions = <String>[
    'Instagram',
    'Facebook',
    'X',
    'YouTube',
    'TikTok',
    'Reddit',
  ];

  @override
  void initState() {
    super.initState();
    _vm = OnboardingViewModel(dependencies: widget.dependencies);
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Log Setup'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (BuildContext context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  LinearProgressIndicator(value: (_vm.step + 1) / 5),
                  const SizedBox(height: 8),
                  Text(
                    'Step ${_vm.step + 1} of 5',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 20),
                  switch (_vm.step) {
                    0 => _buildSignInStep(context),
                    1 => _buildPrivacyStep(context),
                    2 => _buildMicStep(context),
                    3 => _buildNotificationsStep(context),
                    _ => _buildBlocklistStep(context),
                  },
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSignInStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Sign in to sync your focus windows, open loops, and weekly insights.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        const Text(
          'Link Apple or Google anytime in Settings so focus history stays unified across devices.',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _vm.isBusy ? null : () => _vm.signInWithProvider('apple'),
          icon: const Icon(Icons.apple),
          label: const Text('Continue with Apple'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _vm.isBusy ? null : () => _vm.signInWithProvider('google'),
          icon: const Icon(Icons.account_circle_outlined),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _vm.isBusy ? null : _vm.skipSignIn,
          child: const Text('Use Offline / Skip Sign-In'),
        ),
      ],
    );
  }

  Widget _buildPrivacyStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Choose how Focus Log processes voice notes and coaching.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Text(
          'How does focus usually break for you?',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _distractionOptions
              .map(
                (String tag) => FilterChip(
                  label: Text(tag),
                  selected: _vm.selectedDistractions.contains(tag),
                  onSelected: (_) => _vm.toggleDistraction(tag),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 20),
        Card(
          child: RadioGroup<LocalPrivacyMode>(
            groupValue: _vm.privacyMode,
            onChanged: (LocalPrivacyMode? val) {
              if (val != null) {
                _vm.setPrivacyMode(val);
              }
            },
            child: const Column(
              children: <Widget>[
                RadioListTile<LocalPrivacyMode>(
                  value: LocalPrivacyMode.onDevicePreferred,
                  title: Text('On-Device Preferred (Default)'),
                  subtitle: Text(
                    'Keep voice transcription and parsing on your device whenever supported; limit cloud AI enrichment.',
                  ),
                ),
                Divider(height: 1),
                RadioListTile<LocalPrivacyMode>(
                  value: LocalPrivacyMode.cloudAssisted,
                  title: Text('Cloud-Assisted'),
                  subtitle: Text(
                    'Use cloud AI (via Cloudflare AI Gateway + Gemini) for richer interruption summaries, follow-up extraction, and multi-session coaching.',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'You can switch between on_device_only (zero cloud audio or AI calls), on_device_preferred, and cloud_assisted anytime in Settings. Raw voice audio auto-deletes after transcription (default: 7 days).',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _vm.isBusy ? null : _vm.savePrivacyAndContinue,
          child: const Text('Continue'),
        ),
      ],
    );
  }

  Widget _buildMicStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Log interruptions in under 300 ms without breaking your train of thought.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        const Text(
          'When a call, colleague, or message interrupts you, tap once to speak what happened and capture any follow-up before you forget.',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _vm.requestMicrophone,
          icon: const Icon(Icons.mic),
          label: const Text('Enable Microphone'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _vm.skipMicrophone,
          child: const Text('Not Now'),
        ),
      ],
    );
  }

  Widget _buildNotificationsStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'See remaining focus time and log interruptions from your lock screen.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        const Text(
          'Used for focus/break timer alerts, Live Activities or persistent timer notifications, and quick interruption logging.',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _vm.requestNotifications,
          icon: const Icon(Icons.notifications_active_outlined),
          label: const Text('Allow Notifications'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _vm.skipNotifications,
          child: const Text('Maybe Later'),
        ),
      ],
    );
  }

  Widget _buildBlocklistStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Optional: shield distracting apps during focus windows or scheduled hours.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        const Text(
          'Pick apps like Instagram or Facebook. Shields turn on only when you enable them for a focus window or time interval, and lift automatically on breaks by default.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _appOptions
              .map(
                (String appName) => FilterChip(
                  label: Text(appName),
                  selected: _vm.selectedBlockedApps.contains(appName),
                  onSelected: (_) => _vm.toggleBlockedApp(appName),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _vm.isBusy
              ? null
              : () async {
                  await _vm.chooseAppsAndFinish();
                  if (context.mounted) {
                    widget.onCompleted();
                  }
                },
          icon: const Icon(Icons.shield_outlined),
          label: const Text('Choose Apps to Block'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _vm.isBusy
              ? null
              : () async {
                  await _vm.skipBlocklistAndFinish();
                  if (context.mounted) {
                    widget.onCompleted();
                  }
                },
          child: const Text('Skip for Now'),
        ),
      ],
    );
  }
}
