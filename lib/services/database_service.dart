import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import '../models/models.dart';
import 'encryption_service.dart';
import 'usb_service.dart';
import 'license_service.dart';

/// Service to access content database from encrypted USB
class DatabaseService {
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();

  DatabaseService._();

  final UsbService _usbService = UsbService.instance;
  final EncryptionService _encryptionService = EncryptionService.instance;
  final LicenseService _licenseService = LicenseService.instance;

  Database? _database;
  String? _tempDbPath;

  /// Get database instance
  Database? get database => _database;

  /// Check if database is open
  bool get isOpen => _database != null;

  /// Open the encrypted database from USB
  Future<bool> openDatabase() async {
    try {
      // Close existing database if open
      await closeDatabase();

      // Check USB connection
      if (!_usbService.isConnected) {
        debugPrint('DatabaseService: USB not connected');
        return false;
      }

      // Check if database file exists
      if (!await _usbService.hasDatabaseFile()) {
        debugPrint('DatabaseService: Database file not found on USB');
        return false;
      }

      // Get content key
      final contentKey = _licenseService.contentKey;
      if (contentKey == null) {
        debugPrint('DatabaseService: No content key available');
        return false;
      }

      // Get temp directory
      final tempDir = await getTemporaryDirectory();
      _tempDbPath = path.join(tempDir.path, 'content.db');

      // Decrypt database file to temp location
      final dbPath = _usbService.databaseFilePath!;
      final decryptedPath = await _encryptionService.decryptFileToTemp(
        dbPath,
        contentKey,
        tempDir.path,
      );

      if (decryptedPath == null) {
        debugPrint('DatabaseService: Failed to decrypt database');
        return false;
      }

      _tempDbPath = decryptedPath;

      // Open SQLite database
      _database = await openDatabaseFile(_tempDbPath!, readOnly: true);

      debugPrint('DatabaseService: Database opened successfully');
      return true;
    } catch (e) {
      debugPrint('DatabaseService: Error opening database: $e');
      return false;
    }
  }

  /// Close database and clean up temp file
  Future<void> closeDatabase() async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
      }

      // Clean up temp file
      if (_tempDbPath != null) {
        final tempFile = File(_tempDbPath!);
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
        _tempDbPath = null;
      }
    } catch (e) {
      debugPrint('DatabaseService: Error closing database: $e');
    }
  }

  // === QUERY METHODS ===

  /// Get all boards
  Future<List<Board>> getBoards() async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'boards',
        orderBy: 'display_order ASC, name ASC',
      );
      return results.map((map) => Board.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error getting boards: $e');
      return [];
    }
  }

  /// Get mediums for a board
  Future<List<Medium>> getMediums(int boardId) async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'mediums',
        where: 'board_id = ?',
        whereArgs: [boardId],
        orderBy: 'display_order ASC, name ASC',
      );
      return results.map((map) => Medium.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error getting mediums: $e');
      return [];
    }
  }

  /// Get classes for a medium
  Future<List<ClassModel>> getClasses(int mediumId) async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'classes',
        where: 'medium_id = ?',
        whereArgs: [mediumId],
        orderBy: 'grade_number ASC, display_order ASC',
      );
      return results.map((map) => ClassModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error getting classes: $e');
      return [];
    }
  }

  /// Get subjects for a class
  Future<List<Subject>> getSubjects(int classId) async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'subjects',
        where: 'class_id = ?',
        whereArgs: [classId],
        orderBy: 'display_order ASC, name ASC',
      );
      return results.map((map) => Subject.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error getting subjects: $e');
      return [];
    }
  }

  /// Get chapters for a subject
  Future<List<Chapter>> getChapters(int subjectId) async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'chapters',
        where: 'subject_id = ?',
        whereArgs: [subjectId],
        orderBy: 'chapter_number ASC',
      );
      return results.map((map) => Chapter.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error getting chapters: $e');
      return [];
    }
  }

  /// Get content for a chapter
  Future<List<Content>> getContents(int chapterId) async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'contents',
        where: 'chapter_id = ?',
        whereArgs: [chapterId],
        orderBy: 'display_order ASC, title ASC',
      );
      return results.map((map) => Content.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error getting contents: $e');
      return [];
    }
  }

  /// Get content by ID
  Future<Content?> getContentById(int contentId) async {
    if (_database == null) return null;

    try {
      final results = await _database!.query(
        'contents',
        where: 'id = ?',
        whereArgs: [contentId],
        limit: 1,
      );
      if (results.isEmpty) return null;
      return Content.fromMap(results.first);
    } catch (e) {
      debugPrint('DatabaseService: Error getting content: $e');
      return null;
    }
  }

  /// Search content by title
  Future<List<Content>> searchContent(String query) async {
    if (_database == null) return [];

    try {
      final results = await _database!.query(
        'contents',
        where: 'title LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'title ASC',
        limit: 50,
      );
      return results.map((map) => Content.fromMap(map)).toList();
    } catch (e) {
      debugPrint('DatabaseService: Error searching content: $e');
      return [];
    }
  }

  /// Get content counts per chapter for a subject
  Future<Map<int, int>> getContentCounts(int subjectId) async {
    if (_database == null) return {};

    try {
      final results = await _database!.rawQuery(
        '''
        SELECT c.chapter_id, COUNT(*) as count
        FROM contents c
        JOIN chapters ch ON c.chapter_id = ch.id
        WHERE ch.subject_id = ?
        GROUP BY c.chapter_id
      ''',
        [subjectId],
      );

      return {
        for (final row in results)
          row['chapter_id'] as int: row['count'] as int,
      };
    } catch (e) {
      debugPrint('DatabaseService: Error getting content counts: $e');
      return {};
    }
  }

  // For development: create a sample database
  Future<void> createSampleDatabase(String dbPath) async {
    final db = await openDatabaseFile(dbPath);

    // Create tables
    await db.execute('''
      CREATE TABLE IF NOT EXISTS boards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        icon_path TEXT,
        display_order INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mediums (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        board_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        display_order INTEGER DEFAULT 0,
        FOREIGN KEY (board_id) REFERENCES boards(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS classes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medium_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        grade_number INTEGER NOT NULL,
        display_order INTEGER DEFAULT 0,
        FOREIGN KEY (medium_id) REFERENCES mediums(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        icon_path TEXT,
        color TEXT,
        display_order INTEGER DEFAULT 0,
        FOREIGN KEY (class_id) REFERENCES classes(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        chapter_number INTEGER NOT NULL,
        description TEXT,
        FOREIGN KEY (subject_id) REFERENCES subjects(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS contents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        content_type TEXT NOT NULL,
        file_path TEXT,
        url TEXT,
        thumbnail_path TEXT,
        duration_seconds INTEGER,
        display_order INTEGER DEFAULT 0,
        FOREIGN KEY (chapter_id) REFERENCES chapters(id)
      )
    ''');

    await db.close();
    debugPrint('DatabaseService: Sample database created at $dbPath');
  }
}

/// Helper to open a database file
Future<Database> openDatabaseFile(String path, {bool readOnly = false}) async {
  return await openDatabase(path, readOnly: readOnly, version: 1);
}
