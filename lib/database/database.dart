import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:kass/database/tables/songs.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Songs])
class KassDatabase extends _$KassDatabase {
    KassDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

    @override
    int get schemaVersion => 1;

    static QueryExecutor _openConnection() {
        return driftDatabase(
            name: 'kass_database',
            native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
            ),
        );
    }

    Future<void> insertScannedFiles(List<SongsCompanion> list) async {
        if (list.isEmpty) { return; }
        await batch((batch) {
            batch.insertAll(songs, list, mode: InsertMode.insertOrIgnore);
        });
    }

    Future<Map<String, DateTime>> getAllUrisWithTimestamps() async {
        final query = selectOnly(songs)..addColumns([songs.uri, songs.lastModified]);
        final rows = await query.get();
        final map = <String, DateTime>{};
        for (final row in rows) {
            map[row.read(songs.uri)!] = row.read(songs.lastModified)!;
        }
        return map;
    }

    Future<void> removeDeletedSongs(List<String> uriList) async {
        if (uriList.isEmpty) { return; }
        // Safeguard for older SQLite versions
        const chunkSize = 900;
        await transaction(() async {
            for (var i = 0; i < uriList.length; i += chunkSize) {
                var end = (i + chunkSize < uriList.length) ? i + chunkSize : uriList.length;
                var chunk = uriList.sublist(i, end);
                await (delete(songs)..where((t) => t.uri.isIn(chunk))).go();
            }
        });
    }
}
