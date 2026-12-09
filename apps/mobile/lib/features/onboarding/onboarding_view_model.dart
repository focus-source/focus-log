import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/core/services/permission_service.dart';

class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({required this.dependencies});

  final AppDependencies dependencies;

  int _step = 0;
  int get step => _step;

  List<String> _linkedProviders = const <String>[];
  List<String> get linkedProviders => _linkedProviders;

  final Set<String> _selectedDistractions = <String>{};
  Set<String> get selectedDistractions => Set<String>.unmodifiable(_selectedDistractions);

  LocalPrivacyMode _privacyMode = LocalPrivacyMode.onDevicePreferred;
  LocalPrivacyMode get privacyMode => _privacyMode;

  AppPermissionStatus _micStatus = AppPermissionStatus.notDetermined;
  AppPermissionStatus get micStatus => _micStatus;

  AppPermissionStatus _notificationStatus = AppPermissionStatus.notDetermined;
  AppPermissionStatus get notificationStatus => _notificationStatus;

  AppPermissionStatus _blockingStatus = AppPermissionStatus.notDetermined;
  AppPermissionStatus get blockingStatus => _blockingStatus;

  static const Map<String, String> knownPackageTokens = <String, String>{
    'Instagram': 'com.instagram.android',
    'X': 'com.twitter.android',
    'YouTube': 'com.google.android.youtube',
    'TikTok': 'com.zhiliaoapp.musically',
    'Reddit': 'com.reddit.frontpage',
  };

  final Set<String> _selectedBlockedApps = <String>{'Instagram', 'X', 'YouTube'};
  Set<String> get selectedBlockedApps => Set<String>.unmodifiable(_selectedBlockedApps);

  List<String> _availableApps = const <String>[
    'Instagram',
    'X',
    'YouTube',
    'TikTok',
    'Reddit',
  ];
  List<String> get availableApps => _availableApps;

  final Map<String, String> _labelToPackage = Map<String, String>.from(
    knownPackageTokens,
  );

  Future<void> loadInstalledApps() async {
    final installed = await dependencies.appShieldBridge.listInstalledApps();
    if (installed.isEmpty) {
      return;
    }
    final labels = <String>[];
    for (final app in installed) {
      if (!app.isSystemApp || knownPackageTokens.values.contains(app.packageName)) {
        _labelToPackage[app.displayName] = app.packageName;
        labels.add(app.displayName);
      }
    }
    if (labels.isNotEmpty) {
      _availableApps = labels;
      notifyListeners();
    }
  }

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  Future<void> signInWithProvider(String provider) async {
    _isBusy = true;
    notifyListeners();
    try {
      final oidcToken = await dependencies.oidcSignInService.signIn(provider);
      if (oidcToken != null) {
        try {
          final remote = await dependencies.remoteCloudClient.exchangeOidcToken(
            oidcToken,
          );
          if (remote != null) {
            await dependencies.tokenStore.saveTokens(remote.tokens);
            await dependencies.setCurrentUserId(remote.userId);
            _linkedProviders = await dependencies.profileRepository
                .setLinkedProviders(remote.linkedProviders);
            _step = 1;
            dependencies.syncLifecycleCoordinator.scheduleSync();
            return;
          }
        } catch (_) {
          // Fall back to local/dev session tokens when offline or pre-store.
        }
      }

      await dependencies.tokenStore.saveTokens(
        AuthTokens(
          accessToken: 'local_${provider}_access',
          refreshToken: 'local_${provider}_refresh',
          expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
        ),
      );
      _linkedProviders = await dependencies.profileRepository.linkProvider(
        provider,
      );
      _step = 1;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void skipSignIn() {
    _step = 1;
    notifyListeners();
  }

  void toggleDistraction(String tag) {
    if (_selectedDistractions.contains(tag)) {
      _selectedDistractions.remove(tag);
    } else {
      _selectedDistractions.add(tag);
    }
    notifyListeners();
  }

  void setPrivacyMode(LocalPrivacyMode mode) {
    _privacyMode = mode;
    notifyListeners();
  }

  Future<void> savePrivacyAndContinue() async {
    _isBusy = true;
    notifyListeners();
    try {
      await dependencies.profileRepository.updatePrivacyMode(
        dependencies.currentUserId,
        _privacyMode,
      );
      _step = 2;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> requestMicrophone() async {
    _micStatus = await dependencies.permissionService.request(
      AppPermission.microphone,
    );
    _step = 3;
    notifyListeners();
  }

  void skipMicrophone() {
    _step = 3;
    notifyListeners();
  }

  Future<void> requestNotifications() async {
    _notificationStatus = await dependencies.permissionService.request(
      AppPermission.notifications,
    );
    _step = 4;
    notifyListeners();
  }

  void skipNotifications() {
    _step = 4;
    notifyListeners();
  }

  void toggleBlockedApp(String appName) {
    if (_selectedBlockedApps.contains(appName)) {
      _selectedBlockedApps.remove(appName);
    } else {
      _selectedBlockedApps.add(appName);
    }
    notifyListeners();
  }

  Future<void> chooseAppsAndFinish() async {
    _isBusy = true;
    notifyListeners();
    try {
      _blockingStatus = await dependencies.permissionService.request(
        AppPermission.appBlocking,
      );
      if (_selectedBlockedApps.isNotEmpty) {
        final resolvedTokens = _selectedBlockedApps
            .map((label) => _labelToPackage[label] ?? label)
            .toList()
          ..sort();
        await dependencies.blockRuleRepository.upsertRule(
          userId: dependencies.currentUserId,
          label: 'Focus Distractions',
          platform: 'all',
          platformAppTokens: resolvedTokens,
          mode: 'focus_window',
          keepActiveOnBreak: false,
        );
      }
      await dependencies.profileRepository.setOnboardingComplete(true);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> skipBlocklistAndFinish() async {
    _isBusy = true;
    notifyListeners();
    try {
      await dependencies.profileRepository.setOnboardingComplete(true);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
