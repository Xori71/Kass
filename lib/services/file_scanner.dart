import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:drift/drift.dart';
import 'package:kass/database/database.dart';

class FileScanner {
    final KassDatabase database;

    FileScanner(this.database);

    Future<void> scanDir(String path) async {
        final directory = Directory(path);
        var exists = await directory.exists();
        // TODO: Implement more robust error information
        if (!exists) { return; }

        // Map of file URIs as keys and lastModified tags as indices
        final map = await database.getAllUrisWithTimestamps();
        List<SongsCompanion> songsCompanionList = [];
        await for (var entity in directory.list(recursive: true, followLinks: false)) {
            if (entity is File) {
                final isSupported = supportedFileExtensions.any(
                    (ext) => entity.path.toLowerCase().endsWith(ext),
                );
                if (!isSupported) {
                    continue;
                }

                final track = File(entity.path);
                final modificationDate = await track.lastModified();
                final uri = track.uri.toString();
                if (map[uri] != null && map[uri]!.isAtSameMomentAs(modificationDate)) {
                    map.remove(uri);
                    continue;
                }

                // TODO: Parse album art as well
                final metadata = readMetadata(track, getImage: false);
                final songsCompanion = SongsCompanion(
                    uri: Value(uri),
                    thumbnailUri: Value(null),
                    title: Value(metadata.title),
                    artist: Value(metadata.artist),
                    album: Value(metadata.album),
                    albumArtist: Value(metadata.albumArtist),
                    genre: Value(metadata.genres.join()),
                    date: Value(metadata.year),
                    trackNumber: Value(metadata.trackNumber),
                    trackTotal: Value(metadata.trackTotal),
                    discNumber: Value(metadata.discNumber),
                    discTotal: Value(metadata.totalDisc),
                    duration: Value(metadata.duration?.inMilliseconds),
                    lastModified: Value(modificationDate)
                );
                songsCompanionList.add(songsCompanion);
            }
        }
        await database.insertScannedFiles(songsCompanionList);
        final uriList = map.keys.toList();
        // Quick clean-up of deleted songs
        await database.removeDeletedSongs(uriList); 
    }
}
