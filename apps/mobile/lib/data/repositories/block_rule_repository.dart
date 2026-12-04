import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:focus_log/core/ids/id_generator.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

class BlockRuleRepository {
  BlockRuleRepository({required this.db});

  final AppDatabase db;

  Future<List<AppBlockRule>> listActiveRules(String userId) {
    return (db.select(db.appBlockRules)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<AppBlockRule> upsertRule({
    String? id,
    required String userId,
    required String label,
    required String platform,
    required List<String> platformAppTokens,
    required String mode,
    String? startsAt,
    String? endsAt,
    bool keepActiveOnBreak = false,
    int shieldAttemptsCount = 0,
    bool active = true,
    DateTime? now,
  }) async {
    final nowIso = (now ?? DateTime.now()).toUtc().toIso8601String();
    final ruleId = id ?? IdGenerator.next('rule');

    return db.transaction(() async {
      final existing = await (db.select(db.appBlockRules)
            ..where((t) => t.id.equals(ruleId)))
          .getSingleOrNull();
      final createdAtIso = existing?.createdAt ?? nowIso;

      await db.into(db.appBlockRules).insertOnConflictUpdate(
            AppBlockRulesCompanion.insert(
              id: ruleId,
              userId: userId,
              label: label,
              platform: platform,
              platformAppTokensJson: Value(jsonEncode(platformAppTokens)),
              mode: mode,
              startsAt: Value(startsAt),
              endsAt: Value(endsAt),
              keepActiveOnBreak: Value(keepActiveOnBreak),
              shieldAttemptsCount: Value(shieldAttemptsCount),
              active: Value(active),
              createdAt: createdAtIso,
              updatedAt: nowIso,
            ),
          );

      await db.enqueueOutbox(
        entityType: SyncEngine.entityAppBlockRule,
        entityId: ruleId,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': ruleId,
          'label': label,
          'platform': platform,
          'platform_app_tokens': platformAppTokens,
          'mode': mode,
          'starts_at': startsAt,
          'ends_at': endsAt,
          'keep_active_on_break': keepActiveOnBreak,
          'shield_attempts_count': shieldAttemptsCount,
          'active': active,
          'created_at': createdAtIso,
          'updated_at': nowIso,
        },
      );

      return (db.select(db.appBlockRules)..where((t) => t.id.equals(ruleId)))
          .getSingle();
    });
  }

  Future<AppBlockRule?> incrementShieldAttempts({
    required String ruleId,
    DateTime? now,
  }) async {
    final nowIso = (now ?? DateTime.now()).toUtc().toIso8601String();

    return db.transaction(() async {
      final existing = await (db.select(db.appBlockRules)
            ..where((t) => t.id.equals(ruleId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (existing == null) {
        return null;
      }

      final nextCount = existing.shieldAttemptsCount + 1;
      await (db.update(db.appBlockRules)..where((t) => t.id.equals(ruleId)))
          .write(
            AppBlockRulesCompanion(
              shieldAttemptsCount: Value(nextCount),
              updatedAt: Value(nowIso),
            ),
          );

      final tokens =
          (jsonDecode(existing.platformAppTokensJson) as List<Object?>)
              .whereType<String>()
              .toList();

      await db.enqueueOutbox(
        entityType: SyncEngine.entityAppBlockRule,
        entityId: existing.id,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': existing.id,
          'label': existing.label,
          'platform': existing.platform,
          'platform_app_tokens': tokens,
          'mode': existing.mode,
          'starts_at': existing.startsAt,
          'ends_at': existing.endsAt,
          'keep_active_on_break': existing.keepActiveOnBreak,
          'shield_attempts_count': nextCount,
          'active': existing.active,
          'created_at': existing.createdAt,
          'updated_at': nowIso,
        },
      );

      return (db.select(db.appBlockRules)..where((t) => t.id.equals(ruleId)))
          .getSingle();
    });
  }

  Future<void> softDeleteRule({
    required String ruleId,
    DateTime? now,
  }) async {
    final nowIso = (now ?? DateTime.now()).toUtc().toIso8601String();

    await db.transaction(() async {
      await (db.update(db.appBlockRules)..where((t) => t.id.equals(ruleId)))
          .write(
            AppBlockRulesCompanion(
              active: const Value(false),
              deletedAt: Value(nowIso),
              updatedAt: Value(nowIso),
            ),
          );

      final deleted = await (db.select(db.appBlockRules)
            ..where((t) => t.id.equals(ruleId)))
          .getSingle();

      final tokens =
          (jsonDecode(deleted.platformAppTokensJson) as List<Object?>)
              .whereType<String>()
              .toList();

      await db.enqueueOutbox(
        entityType: SyncEngine.entityAppBlockRule,
        entityId: deleted.id,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': deleted.id,
          'label': deleted.label,
          'platform': deleted.platform,
          'platform_app_tokens': tokens,
          'mode': deleted.mode,
          'starts_at': deleted.startsAt,
          'ends_at': deleted.endsAt,
          'keep_active_on_break': deleted.keepActiveOnBreak,
          'shield_attempts_count': deleted.shieldAttemptsCount,
          'active': deleted.active,
          'created_at': deleted.createdAt,
          'updated_at': deleted.updatedAt,
          'deleted_at': deleted.deletedAt,
        },
      );
    });
  }
}
