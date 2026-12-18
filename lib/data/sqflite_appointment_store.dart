
import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';
import 'package:path/path.dart';
class SqfliteAppointmentStore implements AppointmentStore {
  final DatabaseFactory? _factory;
  final String? _path;

  Database? _db;

  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _path = path;

  //opens the database and creates the table if it doesn't exist.
  Future<Database> get database async {
  if (_db != null) {
    return _db!;
  }

  final factory = _factory ?? databaseFactory;

  final databasesPath = await factory.getDatabasesPath();
  final dbPath = _path ?? join(databasesPath, 'medibook.db');

  _db = await factory.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            doctorId INTEGER,
            doctorName TEXT,
            patientName TEXT,
            phone TEXT,
            date TEXT,
            time TEXT,
            userEmail TEXT
          )
        ''');
      },
    ),
  );

  return _db!;
}

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await database;
    final values = appointment.toMap()..remove('id');
    return db.insert('appointments', values);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await database;

    final rows = await db.query(
      'appointments',
      orderBy: Variant.sortNewestFirst ? 'id DESC' : 'id ASC',
    );

    return rows.map((row) {
      return Appointment.fromMap(row);
    }).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await database;

    await db.delete(
      'appointments',where: 'id = ?', whereArgs: [id],
    );
  }

  @override
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
}
