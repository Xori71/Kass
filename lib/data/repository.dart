import 'package:kass/data/database/database.dart';
import 'package:kass/data/database/model/song_ordering.dart';
import 'package:kass/ui/model/song_view.dart';

class Repository {
    final KassDatabase database;

    Repository(this.database);

    Future<void> insertScannedFiles(List<SongsCompanion> list) async {
        await database.insertScannedFiles(list);
    }

    Stream<List<SongView>> getAllSongs(
        SongOrderingFilter orderBy,
        SongOrderingDirection direction
    ) {
        return database.getAllSongs(orderBy, direction).map(
            (songList) => [
                for (final song in songList)
                    SongView(
                        song.id,
                        song.uri,
                        song.title,
                        song.artist,
                        song.album,
                        song.albumArtist,
                        song.genre,
                        song.date,
                        song.trackNumber,
                        song.trackTotal,
                        song.discNumber,
                        song.discTotal,
                        song.duration
                    ),
            ]
        );
    }

    Future<Map<String, DateTime>> getAllUrisWithTimestamps() async {
        final rows = await database.getAllUrisWithTimestamps();
        final map = <String, DateTime>{};
        for (final row in rows) {
            map[row.read(database.songs.uri)!] = row.read(database.songs.lastModified)!;
        }
        return map;
    }

    Future<void> removeDeletedSongs(List<String> uriList) async {
        await database.removeDeletedSongs(uriList);
    }
}
