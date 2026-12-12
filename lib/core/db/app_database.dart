import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'seed_data.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('foodshare.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    if (kIsWeb) {
      // On web, use in-memory database factory for sqflite
      databaseFactory = databaseFactoryFfi;
      return await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onCreate: _createDB,
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        ngo_status TEXT,
        registration_number TEXT,
        cert_photo_path TEXT,
        cnic_photo_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ngo_details (
        ngo_id TEXT PRIMARY KEY,
        about TEXT,
        rating REAL DEFAULT 0.0,
        meals_delivered INTEGER DEFAULT 0,
        jazzcash_number TEXT,
        easypaisa_number TEXT,
        bank_details TEXT,
        FOREIGN KEY (ngo_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE donations (
        id TEXT PRIMARY KEY,
        donor_id TEXT NOT NULL,
        ngo_id TEXT,
        volunteer_id TEXT,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        quantity TEXT NOT NULL,
        pickup_before INTEGER,
        address TEXT NOT NULL,
        photo_path TEXT,
        food_safety_checked INTEGER DEFAULT 0,
        status TEXT NOT NULL,
        delivery_photo_path TEXT,
        eta_minutes INTEGER,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (donor_id) REFERENCES users (id),
        FOREIGN KEY (ngo_id) REFERENCES users (id),
        FOREIGN KEY (volunteer_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE ngo_needs (
        id TEXT PRIMARY KEY,
        ngo_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        target_amount INTEGER NOT NULL,
        current_amount INTEGER DEFAULT 0,
        deadline INTEGER NOT NULL,
        is_urgent INTEGER DEFAULT 0,
        note TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (ngo_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        text TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        is_read INTEGER DEFAULT 0,
        donation_id TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE chats (
        id TEXT PRIMARY KEY,
        donation_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        FOREIGN KEY (donation_id) REFERENCES donations (id),
        FOREIGN KEY (sender_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE ratings (
        id TEXT PRIMARY KEY,
        donation_id TEXT NOT NULL,
        rater_id TEXT NOT NULL,
        rated_user_id TEXT NOT NULL,
        rating INTEGER NOT NULL,
        tags TEXT,
        comment TEXT,
        timestamp INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE reports (
        id TEXT PRIMARY KEY,
        reporter_id TEXT NOT NULL,
        reason TEXT NOT NULL,
        details TEXT,
        photo_path TEXT,
        timestamp INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_donations (
        id TEXT PRIMARY KEY,
        donor_id TEXT NOT NULL,
        item TEXT NOT NULL,
        pickup_time TEXT NOT NULL,
        weekdays TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        auto_ngo_id TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE inventory (
        id TEXT PRIMARY KEY,
        ngo_id TEXT NOT NULL,
        item_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        target_quantity INTEGER NOT NULL,
        unit TEXT NOT NULL,
        is_low INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE ngo_posts (
        id TEXT PRIMARY KEY,
        ngo_id TEXT NOT NULL,
        title TEXT NOT NULL,
        text TEXT NOT NULL,
        photo_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE volunteer_stats (
        volunteer_id TEXT PRIMARY KEY,
        is_available INTEGER DEFAULT 1,
        rating REAL DEFAULT 5.0,
        deliveries_count INTEGER DEFAULT 0,
        points INTEGER DEFAULT 0,
        rank TEXT DEFAULT 'Bronze Helper'
      )
    ''');

    await db.execute('''
      CREATE TABLE favorite_ngos (
        id TEXT PRIMARY KEY,
        donor_id TEXT NOT NULL,
        ngo_id TEXT NOT NULL
      )
    ''');

    // Seed initial data
    await SeedData.seed(db);
  }

  Future<void> resetDemoData() async {
    final db = await database;
    await SeedData.seed(db);
  }
}
