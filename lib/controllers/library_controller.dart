import 'package:flutter/widgets.dart';

class LibraryController extends ChangeNotifier {
    List<Song> songs = [];
    Map<String, List<Song>> playlists = {};
    Map<String, List<Song>> albums = {};
    final SettingsController settingsController;

    LibraryController({required this.settingsController});

    void populateLibrary() {
        
    }
}
