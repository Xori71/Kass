import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kass/data/database/model/song_ordering.dart';
import 'package:kass/data/repository.dart';
import 'package:kass/data/settings_repository.dart';
import 'package:kass/ui/model/album_view.dart';
import 'package:kass/ui/model/playlist_view.dart';
import 'package:kass/ui/model/song_view.dart';

class LibraryController extends ChangeNotifier {
    List<SongView> songs = [];
    List<PlaylistView> playlists = [];
    List<AlbumView> albums = [];
    final SettingsRepository _settingsRepository;
    final Repository _repository;
    SongOrderingFilter? _currentFilter;
    SongOrderingDirection? _currentDirection;
    StreamSubscription? _sub;

    LibraryController({
        required this._settingsRepository,
        required this._repository
    }) {
        _currentFilter = _settingsRepository.songOrderingFilter;
        _currentDirection = _settingsRepository.songOrderingDirection;
        _populateLibrary();
        _settingsRepository.addListener(_onSettingsChange);
    }

    void _onSettingsChange() {
        final newSongOrderingFilter = _settingsRepository.songOrderingFilter;
        final newSongOrderingDirection = _settingsRepository.songOrderingDirection;

        if (newSongOrderingDirection != _currentDirection ||
            newSongOrderingFilter != _currentFilter
        ) {
            _currentFilter = newSongOrderingFilter;
            _currentDirection = newSongOrderingDirection;
            _populateLibrary();
        }
    }

    void _populateLibrary() {
        _sub?.cancel(); 
        _sub = _repository.getAllSongs(_currentFilter!, _currentDirection!).listen((newSongs) {
            songs = newSongs;
            notifyListeners();
        });
    }
}
