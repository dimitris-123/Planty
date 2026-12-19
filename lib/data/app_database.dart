import 'package:sqflite/sqflite.dart';

import 'demo_data.dart';
import 'plant_repository.dart';

abstract final class AppDatabase {
  static const version = 1;

  /// Relative paths resolve inside the application's database directory.
  static Future<Database> open({
    String path = 'planty.db',
    DatabaseFactory? factory,
    bool seedDemoPlants = false,
  }) => (factory ?? databaseFactory).openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _create(db, version);
        if (seedDemoPlants) await insertDemoPlants(PlantRepository(db));
      },
    ),
  );

  // Match the range of DateTime.fromMicrosecondsSinceEpoch.
  static String _timestamp(String column) =>
      "typeof($column) = 'integer' AND $column BETWEEN -8640000000000000000 AND 8640000000000000000";

  // SQLite's default trim removes only spaces. Match Dart's String.trim.
  static const _whitespace =
      'char(9,10,11,12,13,32,133,160,5760,8192,8193,8194,8195,8196,8197,'
      '8198,8199,8200,8201,8202,8232,8233,8239,8287,12288,65279)';

  static String _requiredText(String column) =>
      "typeof($column) = 'text' AND length(trim($column, $_whitespace)) > 0";

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE plants (
        id INTEGER PRIMARY KEY AUTOINCREMENT CHECK (id > 0),
        name TEXT NOT NULL CHECK (${_requiredText('name')}),
        room TEXT NOT NULL CHECK (${_requiredText('room')}),
        species TEXT NOT NULL CHECK (${_requiredText('species')}),
        photo_path TEXT,
        note TEXT,
        watering_interval_days INTEGER NOT NULL CHECK (
          typeof(watering_interval_days) = 'integer' AND watering_interval_days > 0
        ),
        reminder_enabled INTEGER NOT NULL CHECK (reminder_enabled IN (0, 1)),
        created_at INTEGER NOT NULL CHECK (${_timestamp('created_at')})
      )
    ''');
    await db.execute('''
      CREATE TABLE care_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT CHECK (id > 0),
        plant_id INTEGER NOT NULL REFERENCES plants(id) ON DELETE CASCADE,
        type TEXT NOT NULL CHECK (type IN ('watering', 'soilCheck', 'healthCheck')),
        scheduled_at INTEGER NOT NULL CHECK (${_timestamp('scheduled_at')}),
        completed_at INTEGER CHECK (completed_at IS NULL OR (${_timestamp('completed_at')}))
      )
    ''');
    await db.execute('''
      CREATE TABLE light_readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT CHECK (id > 0),
        plant_id INTEGER NOT NULL REFERENCES plants(id) ON DELETE CASCADE,
        lux REAL NOT NULL CHECK (typeof(lux) = 'real' AND lux BETWEEN 0 AND 1.7976931348623157e308),
        timestamp INTEGER NOT NULL CHECK (${_timestamp('timestamp')})
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        watering_reminders INTEGER NOT NULL CHECK (watering_reminders IN (0, 1)),
        weather_alerts INTEGER NOT NULL CHECK (weather_alerts IN (0, 1)),
        daily_care_summary INTEGER NOT NULL CHECK (daily_care_summary IN (0, 1)),
        dark_mode INTEGER NOT NULL CHECK (dark_mode IN (0, 1)),
        logged_in INTEGER NOT NULL CHECK (logged_in IN (0, 1))
      )
    ''');
  }
}
