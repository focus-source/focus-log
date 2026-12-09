import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/data/repositories/profile_repository.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

/// Coordinates automatic, debounced background/foreground sync runs whenever
/// local records mutate or the app resumes from the background.
class SyncLifecycleCoordinator with WidgetsBindingObserver {
  SyncLifecycleCoordinator({
    required this.syncEngine,
    required this.tokenStore,
    required this.profileRepository,
    required this.userIdProvider,
    this.debounceDuration = const Duration(seconds: 2),
  });

  final SyncEngine syncEngine;
  final TokenStore tokenStore;
  final ProfileRepository profileRepository;
  final String Function() userIdProvider;
  final Duration debounceDuration;

  Timer? _debounceTimer;
  bool _isSyncing = false;
  bool _attached = false;

  void attach() {
    if (_attached) {
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _attached = true;
  }

  void detach() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    if (_attached) {
      WidgetsBinding.instance.removeObserver(this);
      _attached = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      scheduleSync(immediate: true);
    }
  }

  void scheduleSync({bool immediate = false}) {
    _debounceTimer?.cancel();
    if (immediate) {
      unawaited(triggerSyncIfAuthenticated());
      return;
    }
    _debounceTimer = Timer(debounceDuration, () {
      unawaited(triggerSyncIfAuthenticated());
    });
  }

  Future<SyncRunSummary?> triggerSyncIfAuthenticated() async {
    if (_isSyncing) {
      return null;
    }
    final tokens = await tokenStore.readTokens();
    if (tokens == null || tokens.accessToken.startsWith('local_')) {
      return null;
    }

    _isSyncing = true;
    try {
      final userId = userIdProvider();
      final privacyMode = await profileRepository.getPrivacyMode(userId);
      return await syncEngine.syncNow(
        userId: userId,
        privacyMode: privacyMode,
      );
    } catch (_) {
      // Offline / transient network errors stay safely queued in Drift outbox.
      return null;
    } finally {
      _isSyncing = false;
    }
  }
}
