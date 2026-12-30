import 'dart:io';

import 'package:kass/controllers/model/theme_type.dart';
import 'package:kass/data/database/model/song_ordering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository extends ChangeNotifier {
    final SharedPreferencesWithCache _prefs;

    SettingsRepository._(this._prefs);
    
    static Future<SettingsRepository> create() async {
        final prefs = await SharedPreferencesWithCache.create(
            cacheOptions: const SharedPreferencesWithCacheOptions(
                allowList: <String>{"scan_dir", "theme", "song_sort_filter", "song_sort_dir"}
            )
        );

        if (prefs.getString("scan_dir") == null) {
            final defaultScanDir = await _resolveDefaultScanDir();
            await prefs.setString("scan_dir", defaultScanDir);
        }
        return SettingsRepository._(prefs);
    }

    ThemeType get theme {
        var rawTheme = _prefs.getString("theme");
        if (rawTheme == null) return ThemeType.system;

        return ThemeType.values.firstWhere((e) =>
            e.name.toLowerCase() == rawTheme.toLowerCase(),
            orElse: () => ThemeType.system
        );
    }

    String get scanDir {
        return _prefs.getString("scan_dir")!; 
    }

    SongOrderingFilter get songOrderingFilter {
        final rawFilter = _prefs.getString("song_sort_filter");
        if (rawFilter == null) return SongOrderingFilter.title;

        return SongOrderingFilter.values.firstWhere((e) =>
            e.name.toLowerCase() == rawFilter.toLowerCase(),
            orElse: () => SongOrderingFilter.title
        );
    }

    SongOrderingDirection get songOrderingDirection {
        final rawDirection = _prefs.getString("song_sort_dir");
        if (rawDirection == null) return SongOrderingDirection.asc;

        return SongOrderingDirection.values.firstWhere((e) =>
            e.name.toLowerCase() == rawDirection.toLowerCase(),
            orElse: () => SongOrderingDirection.asc
        );
    }

    Future<void> setTheme(ThemeType theme) async {
        await _prefs.setString("theme", theme.toString().toLowerCase()); 
    }

    Future<void> setScanDir(String scanDir) async {
        await _prefs.setString("scan_dir", scanDir);
    }

    Future<void> setSongOrderingFilter(SongOrderingFilter filter) async {
        await _prefs.setString("song_sort_filter", filter.toString().toLowerCase());
    }

    Future<void> setSongOrderingDirection(SongOrderingDirection direction) async {
        await _prefs.setString("song_sort_dir", direction.toString().toLowerCase());
    }

    static Future<String> _resolveDefaultScanDir() async {
        if (Platform.isAndroid) {
            const androidMusicFolder = "/storage/emulated/0/Music";
            if (await Directory(androidMusicFolder).exists()) {
                return androidMusicFolder;
            }
            return " ";
        }

        if (Platform.isLinux) {
            final homeFolder = Platform.environment["HOME"];
            if (homeFolder == null) { return " "; }
            final defaultMusicFolder = "$homeFolder/Music";
            return defaultMusicFolder;
        }

        return " ";
    }
}
