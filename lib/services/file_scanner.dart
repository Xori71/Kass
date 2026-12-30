import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:drift/drift.dart';
import 'package:kass/data/database/database.dart';
import 'package:kass/data/repository.dart';
import 'package:kass/data/settings_repository.dart';
import 'package:permission_handler/permission_handler.dart';

class FileScanner {
    bool isScanning = false;
    final Repository _repository;
    final SettingsRepository _settingsRepository;
    String? _currentScanDir;

    FileScanner({
        required this._repository,
        required this._settingsRepository
    }) {
        _currentScanDir = _settingsRepository.scanDir;
        scanDir(_currentScanDir!);
        _settingsRepository.addListener(_onSettingsChange);
    }

    void _onSettingsChange() {
        final newScanDir = _settingsRepository.scanDir;
        if (newScanDir != _currentScanDir) {
            scanDir(newScanDir);
        }
    }

    Future<void> scanDir(String path) async {
        if (!await _requestAndroidPermissions()) return;

        if (isScanning) return;
        isScanning = true;

        final directory = Directory(path.trim());
        // DEBUG
        print("Scanning $directory");
        var exists = await directory.exists();
        // TODO: Implement more robust error information
        if (!exists) {
            // DEBUG
            print("$directory does not exist");
            isScanning = false;
        }

        // Map of file URIs as keys and lastModified tags as indices
        final map = await _repository.getAllUrisWithTimestamps();
        final result = await Isolate.run(() async {
            List<SongsCompanion> songsCompanionList = [];

            for (final entity in directory.listSync(recursive: true, followLinks: false)) {
                if (entity is! File) continue;

                final isSupported = supportedFileExtensions.any(
                    (ext) => entity.path.toLowerCase().endsWith(ext),
                );
                if (!isSupported) continue;

                final track = File(entity.path);
                final modificationDate = track.lastModifiedSync();
                final uri = track.uri.toString();
                final savedModificationDate = map.remove(uri);
                if (savedModificationDate != null &&
                    savedModificationDate.millisecondsSinceEpoch ~/ 1000 ==
                    modificationDate.millisecondsSinceEpoch ~/ 1000
                ) {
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
            return (songList: songsCompanionList, songsToRemove: map.keys.toList());
        });

        await _repository.insertScannedFiles(result.songList);
        // Quick clean-up of deleted songs
        await _repository.removeDeletedSongs(result.songsToRemove);
        isScanning = false;
    }

    Future<bool> _requestAndroidPermissions() async {
        if (!Platform.isAndroid) return true;

        if (await Permission.audio.request().isGranted) return true;
        if (await Permission.storage.request().isGranted) return true;

        return false;
    }
}
