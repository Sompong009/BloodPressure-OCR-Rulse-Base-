// path: database/db_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/profile_model.dart';
import '../models/measurement_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'profiles.db');
    print('📁 Database path: $path');

    return await openDatabase(
      path,
      version: 4, // เพิ่มเป็น 3 เพื่อบังคับสร้างใหม่
      onCreate: (db, version) async {
        print('✅ Creating new database...');

        // ตารางโปรไฟล์
        await db.execute('''
          CREATE TABLE profiles (
            profileId INTEGER PRIMARY KEY,
            name TEXT,
            birth_date TEXT,
            gender TEXT
          )
        ''');

        // ตารางการวัด พร้อม status
        await db.execute('''
          CREATE TABLE measurements (
            measurementId INTEGER PRIMARY KEY AUTOINCREMENT,
            profileId INTEGER,
            sys INTEGER,
            dia INTEGER,
            pulse INTEGER,
            dateTime TEXT,
            status TEXT,
            edited INTEGER DEFAULT 0,
            FOREIGN KEY (profileId) REFERENCES profiles(profileId) ON DELETE CASCADE
          )
        ''');

        print('✅ Tables created successfully.');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        print('⚙️ Upgrading DB from $oldVersion → $newVersion');
        final tables = await db.rawQuery("PRAGMA table_info(measurements)");
        final columnNames = tables.map((c) => c['name'] as String).toList();
        if (!columnNames.contains('edited')) {
            await db.execute('ALTER TABLE measurements ADD COLUMN edited INTEGER DEFAULT 0');
            print('✅ Column edited added');
        }
        // ตรวจสอบว่ามีตาราง measurements แล้วหรือยัง
        await db.execute('''
          CREATE TABLE IF NOT EXISTS measurements (
            measurementId INTEGER PRIMARY KEY AUTOINCREMENT,
            profileId INTEGER,
            sys INTEGER,
            dia INTEGER,
            pulse INTEGER,
            dateTime TEXT,
            status TEXT,
            FOREIGN KEY (profileId) REFERENCES profiles(profileId) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // ============================
  // 🧍‍♂️ PROFILE FUNCTIONS
  // ============================

  Future<void> insertProfile(ProfileModel profile) async {
    final db = await database;
    await db.insert(
      'profiles',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ProfileModel>> getProfiles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('profiles');
    return List.generate(maps.length, (i) => ProfileModel.fromMap(maps[i]));
  }

  Future<void> updateProfile(ProfileModel profile) async {
    final db = await database;
    await db.update(
      'profiles',
      profile.toMap(),
      where: 'profileId = ?',
      whereArgs: [profile.profileId],
    );
  }

  Future<void> deleteProfile(int? profileId) async {
    if(profileId == null) return;
    final db = await database;
    await db.delete('profiles', where: 'profileId = ?', whereArgs: [profileId]);
  }

  // ============================
  // 📊 MEASUREMENT FUNCTIONS
  // ============================

  Future<void> insertMeasurement(MeasurementModel measurement) async {
    final db = await database;
    await db.insert(
      'measurements',
      measurement.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MeasurementModel>> getMeasurements(int? profileId) async {
    if (profileId == null) return [];
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'measurements',
      where: 'profileId = ?',
      whereArgs: [profileId],
      orderBy: 'dateTime DESC, measurementId DESC'
    );
    return List.generate(maps.length, (i) => MeasurementModel.fromMap(maps[i]));
  }

  Future<void> updateMeasurement(MeasurementModel measurement) async {
    final db = await database;
    await db.update(
      'measurements',
      measurement.toMap(),
      where: 'measurementId = ?',
      whereArgs: [measurement.measurementId],
    );
  }

  Future<void> deleteMeasurement(int measurementId) async {
    final db = await database;
    await db.delete('measurements', where: 'measurementId = ?', whereArgs: [measurementId]);
  }
}
