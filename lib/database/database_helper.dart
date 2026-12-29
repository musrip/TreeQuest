
import 'dart:convert';
import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:cryptography/cryptography.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance =
      DatabaseHelper._();

  static Database? _database;

  // Password hashing algorithm
  final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await initDatabase();

    return _database!;
  }

  // Initialize database
  Future<Database> initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'treequest.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createTables,
    );
  }

  // Create database tables
  Future<void> createTables(
    Database db,
    int version,
  ) async {
    await db.execute(
      'CREATE TABLE users ('
      'user_id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'name TEXT NOT NULL, '
      'username TEXT UNIQUE, '
      'password_hash TEXT, '
      'role TEXT NOT NULL DEFAULT "user"'
      ')',
    );

    await db.execute(
      'CREATE TABLE tree_species ('
      'species_id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'species_name TEXT NOT NULL UNIQUE, '
      'description TEXT'
      ')',
    );

    await db.execute(
      'CREATE TABLE planting_records ('
      'record_id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'user_id INTEGER NOT NULL, '
      'species_id INTEGER NOT NULL, '
      'quantity INTEGER NOT NULL CHECK(quantity > 0), '
      'location TEXT NOT NULL, '
      'planting_date TEXT NOT NULL, '
      'reward_points INTEGER NOT NULL, '
      'FOREIGN KEY (user_id) REFERENCES users(user_id), '
      'FOREIGN KEY (species_id) REFERENCES tree_species(species_id)'
      ')',
    );

    final species = [
      'Meranti',
      'Mangrove',
      'Angsana',
      'Cengal',
      'Other',
    ];

    for (final name in species) {
      await db.insert(
        'tree_species',
        {'species_name': name},
      );
    }
  }

  // Generate secure password hash
  Future<String> hashPassword(String password) async {
    final random = Random.secure();

    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    final secretKey = await _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    final hash = await secretKey.extractBytes();

    return '${base64Encode(salt)}:${base64Encode(hash)}';
  }

  // Verify password
  Future<bool> verifyPassword(
    String password,
    String storedHash,
  ) async {
    try {
      final parts = storedHash.split(':');

      if (parts.length != 2) return false;

      final salt = base64Decode(parts[0]);
      final expectedHash = base64Decode(parts[1]);

      final secretKey = await _pbkdf2.deriveKey(
        secretKey: SecretKey(utf8.encode(password)),
        nonce: salt,
      );

      final actualHash =
          await secretKey.extractBytes();

      if (actualHash.length != expectedHash.length) {
        return false;
      }

      int difference = 0;

      for (int i = 0; i < actualHash.length; i++) {
        difference |= actualHash[i] ^ expectedHash[i];
      }

      return difference == 0;
    } catch (_) {
      return false;
    }
  }

  // Check whether admin account exists
  Future<bool> adminExists() async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['admin'],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  // Create first admin account
  Future<bool> createAdmin({
    required String name,
    required String username,
    required String password,
  }) async {
    if (name.trim().isEmpty ||
        username.trim().isEmpty ||
        password.length < 12) {
      return false;
    }

    final db = await database;
    final passwordHash = await hashPassword(password);

    return await db.transaction((txn) async {
      final existingAdmin = await txn.query(
        'users',
        where: 'role = ?',
        whereArgs: ['admin'],
        limit: 1,
      );

      if (existingAdmin.isNotEmpty) {
        return false;
      }

      await txn.insert(
        'users',
        {
          'name': name.trim(),
          'username': username.trim(),
          'password_hash': passwordHash,
          'role': 'admin',
        },
      );

      return true;
    });
  }

  // Authenticate admin
  Future<bool> loginAdmin({
    required String username,
    required String password,
  }) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ? AND role = ?',
      whereArgs: [
        username.trim(),
        'admin',
      ],
      limit: 1,
    );

    if (result.isEmpty) return false;

    final storedHash =
        result.first['password_hash'] as String?;

    if (storedHash == null) return false;

    return await verifyPassword(
      password,
      storedHash,
    );
  }

  // Insert planting record
  Future<int> insertPlantingRecord({
    required String name,
    required String species,
    required int quantity,
    required String location,
    required String plantingDate,
  }) async {
    final db = await database;

    if (quantity <= 0 ||
        name.trim().isEmpty ||
        location.trim().isEmpty) {
      throw ArgumentError('Invalid planting record');
    }

    return await db.transaction((txn) async {
      final users = await txn.query(
        'users',
        where: 'name = ? AND role = ?',
        whereArgs: [
          name.trim(),
          'user',
        ],
        limit: 1,
      );

      int userId;

      if (users.isEmpty) {
        userId = await txn.insert(
          'users',
          {
            'name': name.trim(),
            'role': 'user',
          },
        );
      } else {
        userId = users.first['user_id'] as int;
      }

      final speciesList = await txn.query(
        'tree_species',
        where: 'species_name = ?',
        whereArgs: [species],
        limit: 1,
      );

      if (speciesList.isEmpty) {
        throw Exception('Tree species not found');
      }

      final speciesId =
          speciesList.first['species_id'] as int;

      return await txn.insert(
        'planting_records',
        {
          'user_id': userId,
          'species_id': speciesId,
          'quantity': quantity,
          'location': location.trim(),
          'planting_date': plantingDate,
          'reward_points': quantity * 10,
        },
      );
    });
  }

  // Retrieve all planting records
  Future<List<Map<String, dynamic>>>
      getAllRecords() async {
    final db = await database;

    return await db.rawQuery(
      'SELECT planting_records.*, '
      'users.name, '
      'tree_species.species_name '
      'FROM planting_records '
      'INNER JOIN users '
      'ON planting_records.user_id = users.user_id '
      'INNER JOIN tree_species '
      'ON planting_records.species_id = tree_species.species_id '
      'ORDER BY planting_records.record_id DESC',
    );
  }

  // Update planting record
  Future<int> updateRecord({
    required int recordId,
    required int quantity,
    required String location,
    required String plantingDate,
  }) async {
    final db = await database;

    if (quantity <= 0 || location.trim().isEmpty) {
      throw ArgumentError('Invalid planting record');
    }

    return await db.update(
      'planting_records',
      {
        'quantity': quantity,
        'location': location.trim(),
        'planting_date': plantingDate,
        'reward_points': quantity * 10,
      },
      where: 'record_id = ?',
      whereArgs: [recordId],
    );
  }

  // Delete planting record
  Future<int> deleteRecord(int recordId) async {
    final db = await database;

    return await db.delete(
      'planting_records',
      where: 'record_id = ?',
      whereArgs: [recordId],
    );
  }

  // Calculate total trees planted
  Future<int> getTotalTrees() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) AS total '
      'FROM planting_records',
    );

    return (result.first['total'] as num).toInt();
  }

  // Calculate total reward points
  Future<int> getTotalPoints() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(reward_points), 0) AS total '
      'FROM planting_records',
    );

    return (result.first['total'] as num).toInt();
  }
}
