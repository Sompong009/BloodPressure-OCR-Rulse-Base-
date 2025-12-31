// lib/database/db_utils.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<void> deleteDB() async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'profiles.db');
  await deleteDatabase(path);
  print('Database deleted!');
}
