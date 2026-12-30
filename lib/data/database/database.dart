import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:kass/data/database/model/song_ordering.dart';
import 'package:kass/data/tables/songs.dart';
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

    // TODO: Make the function receive the data from the preferences file
    Stream<List<Song>> getAllSongs(
        SongOrderingFilter orderBy,
        SongOrderingDirection direction
    ) {
        final orderingMode = direction == SongOrderingDirection.asc ? OrderingMode.asc : OrderingMode.desc;
        return (select(songs)
            ..orderBy([
                (t) => switch(orderBy) {
                    SongOrderingFilter.title => OrderingTerm(expression: t.title, mode: orderingMode),
                    SongOrderingFilter.artist => OrderingTerm(expression: t.artist, mode: orderingMode),
                    SongOrderingFilter.album => OrderingTerm(expression: t.album, mode: orderingMode),
                    SongOrderingFilter.albumArtist => OrderingTerm(expression: t.albumArtist, mode: orderingMode),
                    SongOrderingFilter.date => OrderingTerm(expression: t.date, mode: orderingMode),
                    SongOrderingFilter.duration => OrderingTerm(expression: t.duration, mode: orderingMode)
                },
                // Tie-breaker
                (t) => OrderingTerm(expression: t.artist, mode: orderingMode),
                // Keeps the ordering deterministic
                (t) => OrderingTerm(expression: t.id, mode: orderingMode)
            ])
        ).watch();
    }

    Future<List<TypedResult>> getAllUrisWithTimestamps() async {
        final query = selectOnly(songs)..addColumns([songs.uri, songs.lastModified]);
        final rows = await query.get();
        return rows;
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
