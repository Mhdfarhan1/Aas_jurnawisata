import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/trip_model.dart';
import '../models/notification_model.dart'; // Import Model Notifikasi

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wisata_v3.db'); // Ganti nama DB biar fresh
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Tabel Trips
    await db.execute('''
      CREATE TABLE trips (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        imagePath TEXT
      )
    ''');

    // 2. Tabel Notifications (BARU)
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        time TEXT NOT NULL,
        isUnread INTEGER NOT NULL
      )
    ''');
  }

  // --- CRUD TRIPS ---
  Future<int> create(Trip trip) async {
    final db = await instance.database;
    return await db.insert('trips', trip.toMap());
  }

  Future<List<Trip>> readAllTrips() async {
    final db = await instance.database;
    final result = await db.query('trips', orderBy: 'date DESC');
    return result.map((json) => Trip.fromMap(json)).toList();
  }

  Future<int> update(Trip trip) async {
    final db = await instance.database;
    return await db.update('trips', trip.toMap(), where: 'id = ?', whereArgs: [trip.id]);
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD NOTIFICATIONS (BARU) ---
  Future<int> createNotification(NotificationModel notif) async {
    final db = await instance.database;
    return await db.insert('notifications', notif.toMap());
  }

  Future<List<NotificationModel>> readAllNotifications() async {
    final db = await instance.database;
    // Urutkan dari yang terbaru (id DESC)
    final result = await db.query('notifications', orderBy: 'id DESC');
    return result.map((json) => NotificationModel.fromMap(json)).toList();
  }

  // Fungsi untuk menandai semua notif sudah dibaca
  Future<int> markAllAsRead() async {
    final db = await instance.database;
    return await db.update('notifications', {'isUnread': 0});
  }
}