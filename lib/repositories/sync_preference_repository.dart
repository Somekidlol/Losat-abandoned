import 'package:isar_community/isar.dart';
import 'package:losat/repositories/db.dart';
import 'package:losat/models/sync_preference.dart';
import 'package:losat/repositories/db_write_queue.dart';

class SyncPreferenceRepository {
  SyncPreference? getById(int id) => isar.syncPreferences.getSync(id);

  Stream<List<SyncPreference>> watchAllWithSyncId() => isar.syncPreferences
      .filter()
      .syncIdIsNotNull()
      .watch(fireImmediately: true);

  // No updatedAt stamping - SyncPreference is local-only (never synced
  // itself), so it has no such field.
  Future<void> save(SyncPreference preference) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.syncPreferences.putSync(preference)),
  );
}

final syncPreferenceRepository = SyncPreferenceRepository();
