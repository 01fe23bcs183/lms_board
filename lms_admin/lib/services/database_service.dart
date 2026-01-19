import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import '../models/models.dart';

/// Database service for admin local data
class DatabaseService {
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();

  DatabaseService._();

  Database? _database;

  /// Get database instance
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = path.join(dir.path, 'lms_admin.db');

    debugPrint('DatabaseService: Opening database at $dbPath');

    return await openDatabase(dbPath, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Customers table
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        school_name TEXT,
        logo_path TEXT,
        address TEXT,
        contact TEXT,
        email TEXT,
        license_months INTEGER DEFAULT 12,
        max_boards INTEGER DEFAULT 5,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Board authorizations table
    await db.execute('''
      CREATE TABLE board_authorizations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        board_id TEXT NOT NULL,
        board_name TEXT,
        authorized_at TEXT,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
      )
    ''');

    // USB write history table
    await db.execute('''
      CREATE TABLE usb_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        usb_serial TEXT,
        license_id TEXT,
        expires_on TEXT,
        written_at TEXT,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
      )
    ''');

    debugPrint('DatabaseService: Tables created');
  }

  // === CUSTOMER OPERATIONS ===

  Future<List<Customer>> getCustomers() async {
    final db = await database;
    final results = await db.query('customers', orderBy: 'name ASC');
    return results.map((m) => Customer.fromMap(m)).toList();
  }

  Future<Customer?> getCustomer(int id) async {
    final db = await database;
    final results = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return Customer.fromMap(results.first);
  }

  Future<int> insertCustomer(Customer customer) async {
    final db = await database;
    return await db.insert('customers', customer.toMap());
  }

  Future<int> updateCustomer(Customer customer) async {
    final db = await database;
    return await db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<int> deleteCustomer(int id) async {
    final db = await database;
    return await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  // === BOARD AUTHORIZATION OPERATIONS ===

  Future<List<BoardAuth>> getBoardAuths(int customerId) async {
    final db = await database;
    final results = await db.query(
      'board_authorizations',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'authorized_at DESC',
    );
    return results.map((m) => BoardAuth.fromMap(m)).toList();
  }

  Future<int> insertBoardAuth(BoardAuth auth) async {
    final db = await database;
    return await db.insert('board_authorizations', auth.toMap());
  }

  Future<int> deleteBoardAuth(int id) async {
    final db = await database;
    return await db.delete(
      'board_authorizations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteBoardAuthByBoardId(int customerId, String boardId) async {
    final db = await database;
    return await db.delete(
      'board_authorizations',
      where: 'customer_id = ? AND board_id = ?',
      whereArgs: [customerId, boardId],
    );
  }

  // === USB HISTORY OPERATIONS ===

  Future<List<UsbHistory>> getUsbHistory({int? customerId}) async {
    final db = await database;
    final results = await db.query(
      'usb_history',
      where: customerId != null ? 'customer_id = ?' : null,
      whereArgs: customerId != null ? [customerId] : null,
      orderBy: 'written_at DESC',
      limit: 50,
    );
    return results.map((m) => UsbHistory.fromMap(m)).toList();
  }

  Future<int> insertUsbHistory(UsbHistory history) async {
    final db = await database;
    return await db.insert('usb_history', history.toMap());
  }

  // === DASHBOARD STATS ===

  Future<Map<String, int>> getDashboardStats() async {
    final db = await database;

    final customerCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM customers'),
        ) ??
        0;

    final now = DateTime.now().toIso8601String();
    final soon = DateTime.now().add(const Duration(days: 30)).toIso8601String();

    final activeCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM usb_history WHERE expires_on > ?',
            [now],
          ),
        ) ??
        0;

    final expiringSoonCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM usb_history WHERE expires_on > ? AND expires_on < ?',
            [now, soon],
          ),
        ) ??
        0;

    return {
      'customers': customerCount,
      'active': activeCount,
      'expiring_soon': expiringSoonCount,
    };
  }

  /// Close database
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
