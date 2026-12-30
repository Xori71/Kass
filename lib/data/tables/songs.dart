import 'package:drift/drift.dart';

class Songs extends Table {
    IntColumn get id => integer().autoIncrement()();
    TextColumn get uri => text().named('uri').unique()();
    TextColumn get thumbnailUri => text().named('thumbnail_uri').nullable()();
    TextColumn get title => text().named('title').nullable()();
    TextColumn get artist => text().named('artist').nullable()();
    TextColumn get album => text().named('album').nullable()();
    TextColumn get albumArtist => text().named('album_artist').nullable()();
    // TextColumn get composer => text().named('composer').nullable()();
    TextColumn get genre => text().named('genre').nullable()();
    DateTimeColumn get date => dateTime().named('date').nullable()();
    IntColumn get trackNumber => integer().named('track_number').nullable()();
    IntColumn get trackTotal => integer().named('track_total').nullable()();
    IntColumn get discNumber => integer().named('disc_number').nullable()();
    IntColumn get discTotal => integer().named('disc_total').nullable()();
    IntColumn get duration => integer().nullable()();
    DateTimeColumn get lastModified => dateTime().named('lastModified')();
}
