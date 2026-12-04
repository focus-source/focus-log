import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/data/db/app_database.dart';

class OpenLoopsViewModel extends ChangeNotifier {
  OpenLoopsViewModel({required this.dependencies});

  final AppDependencies dependencies;

  String? _statusFilter = 'open';
  String? get statusFilter => _statusFilter;

  List<OpenLoop> _items = const <OpenLoop>[];
  List<OpenLoop> get items => _items;

  int _openCount = 0;
  int get openCount => _openCount;

  Future<void> load() async {
    final userId = dependencies.currentUserId;
    final filtered = await dependencies.openLoopRepository.listOpenLoops(
      userId,
      status: _statusFilter,
    );
    final openOnly = await dependencies.openLoopRepository.listOpenLoops(
      userId,
      status: 'open',
    );
    _items = filtered;
    _openCount = openOnly.length;
    notifyListeners();
  }

  Future<void> setFilter(String? status) async {
    _statusFilter = status;
    await load();
  }

  Future<void> resolveLoop(String loopId) async {
    await dependencies.openLoopRepository.updateStatus(
      loopId: loopId,
      status: 'resolved',
    );
    await load();
  }

  Future<void> markScheduled(String loopId) async {
    await dependencies.openLoopRepository.updateStatus(
      loopId: loopId,
      status: 'scheduled',
    );
    await load();
  }

  Future<void> dismissLoop(String loopId) async {
    await dependencies.openLoopRepository.updateStatus(
      loopId: loopId,
      status: 'dismissed',
    );
    await load();
  }
}
