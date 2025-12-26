import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Enum untuk status task
  static const String STATUS_NOT_STARTED = 'not_started';
  static const String STATUS_IN_PROGRESS = 'in_progress';
  static const String STATUS_PENDING = 'pending';
  static const String STATUS_COMPLETED = 'completed';

  // Enum untuk prioritas task
  static const String PRIORITY_LOW = 'low';
  static const String PRIORITY_MEDIUM = 'medium';
  static const String PRIORITY_HIGH = 'high';
  static const String PRIORITY_URGENT = 'urgent';

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes_tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // Meningkatkan versi database
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabel Notes
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabel Tasks dengan kolom baru
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        priority TEXT NOT NULL DEFAULT 'medium',
        status TEXT NOT NULL DEFAULT 'not_started',
        is_completed INTEGER NOT NULL DEFAULT 0,
        due_date TIMESTAMP,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Menambahkan kolom baru ke tabel tasks yang sudah ada
      await db.execute(
        'ALTER TABLE tasks ADD COLUMN priority TEXT NOT NULL DEFAULT "medium"',
      );
      await db.execute(
        'ALTER TABLE tasks ADD COLUMN status TEXT NOT NULL DEFAULT "not_started"',
      );
    }
  }

  // CRUD Operations untuk Notes
  Future<int> createNote(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('notes', row);
  }

  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await instance.database;
    return await db.query('notes', orderBy: 'created_at DESC');
  }

  Future<Map<String, dynamic>?> getNote(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'notes',
      columns: ['id', 'title', 'content', 'created_at', 'updated_at'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> updateNote(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update('notes', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteNote(int id) async {
    final db = await instance.database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD Operations untuk Tasks dengan fitur baru
  Future<int> createTask(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('tasks', row);
  }

  Future<List<Map<String, dynamic>>> getAllTasks() async {
    final db = await instance.database;
    return await db.query('tasks', orderBy: 'priority DESC, created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getTasksByStatus(String status) async {
    final db = await instance.database;
    return await db.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'priority DESC, created_at DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getTasksByPriority(String priority) async {
    final db = await instance.database;
    return await db.query(
      'tasks',
      where: 'priority = ?',
      whereArgs: [priority],
      orderBy: 'created_at DESC',
    );
  }

  Future<Map<String, dynamic>?> getTask(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'tasks',
      columns: [
        'id',
        'title',
        'description',
        'priority',
        'status',
        'is_completed',
        'due_date',
        'created_at',
        'updated_at',
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> updateTask(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update('tasks', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTaskStatus(int id, String status) async {
    final db = await instance.database;
    return await db.update(
      'tasks',
      {
        'status': status,
        'is_completed': status == STATUS_COMPLETED ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateTaskPriority(int id, String priority) async {
    final db = await instance.database;
    return await db.update(
      'tasks',
      {'priority': priority, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await instance.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
