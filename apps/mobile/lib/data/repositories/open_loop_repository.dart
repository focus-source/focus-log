import 'package:drift/drift.dart';

import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

class OpenLoopRepository {
  OpenLoopRepository({required this.db});

  final AppDatabase db;

  Future<List<OpenLoop>> listOpenLoops(
    String userId, {
    String? status,
  }) {
    final query = db.select(db.openLoops)
      ..where((t) {
        var predicate = t.userId.equals(userId) & t.deletedAt.isNull();
        if (status != null) {
          predicate = predicate & t.status.equals(status);
        }
        return predicate;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.get();
  }

  Future<OpenLoop> updateStatus({
    required String loopId,
    required String status,
    String? scheduledWindowId,
    DateTime? updatedAt,
  }) async {
    final nowIso = (updatedAt ?? DateTime.now()).toUtc().toIso8601String();

    return db.transaction(() async {
      await (db.update(db.openLoops)..where((t) => t.id.equals(loopId)))
          .write(
            OpenLoopsCompanion(
              status: Value(status),
              scheduledWindowId: scheduledWindowId != null
                  ? Value(scheduledWindowId)
                  : const Value.absent(),
              updatedAt: Value(nowIso),
            ),
          );

      final updated = await (db.select(db.openLoops)
            ..where((t) => t.id.equals(loopId)))
          .getSingle();

      await db.enqueueOutbox(
        entityType: SyncEngine.entityOpenLoop,
        entityId: updated.id,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': updated.id,
          'interruption_log_id': updated.interruptionLogId,
          'focus_window_id': updated.focusWindowId,
          'title': updated.title,
          'due_hint': updated.dueHint,
          'status': updated.status,
          'scheduled_window_id': updated.scheduledWindowId,
          'created_at': updated.createdAt,
          'updated_at': updated.updatedAt,
        },
      );

      return updated;
    });
  }
}
