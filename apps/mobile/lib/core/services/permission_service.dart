enum AppPermission {
  microphone('Microphone'),
  notifications('Notifications'),
  appBlocking('App Blocklist'),
  calendar('Calendar');

  const AppPermission(this.label);
  final String label;
}

enum AppPermissionStatus {
  notDetermined('Not Asked'),
  granted('Granted'),
  denied('Denied');

  const AppPermissionStatus(this.label);
  final String label;
}

abstract interface class AppPermissionService {
  Future<AppPermissionStatus> status(AppPermission permission);
  Future<AppPermissionStatus> request(AppPermission permission);
  Future<bool> openSystemSettings();
}

/// Test-friendly permission service simulating OS prompt grants/denials.
class InMemoryPermissionService implements AppPermissionService {
  InMemoryPermissionService({
    Map<AppPermission, AppPermissionStatus>? initialStatuses,
    Set<AppPermission>? denyOnRequest,
  }) : _statuses = Map<AppPermission, AppPermissionStatus>.from(
         initialStatuses ?? const <AppPermission, AppPermissionStatus>{},
       ),
       _denyOnRequest = Set<AppPermission>.from(
         denyOnRequest ?? const <AppPermission>{},
       );

  final Map<AppPermission, AppPermissionStatus> _statuses;
  final Set<AppPermission> _denyOnRequest;
  int openSettingsCalls = 0;

  @override
  Future<AppPermissionStatus> status(AppPermission permission) async {
    return _statuses[permission] ?? AppPermissionStatus.notDetermined;
  }

  @override
  Future<AppPermissionStatus> request(AppPermission permission) async {
    if (_denyOnRequest.contains(permission)) {
      _statuses[permission] = AppPermissionStatus.denied;
      return AppPermissionStatus.denied;
    }
    _statuses[permission] = AppPermissionStatus.granted;
    return AppPermissionStatus.granted;
  }

  @override
  Future<bool> openSystemSettings() async {
    openSettingsCalls += 1;
    return true;
  }
}
