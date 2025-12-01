import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';
import '../models/todo.dart';

class TodoDatabase {
  static final TodoDatabase _instance = TodoDatabase._internal();
  static Database? _database;

  factory TodoDatabase() {
    return _instance;
  }

  TodoDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'todo_app.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        dueDate TEXT,
        priority TEXT NOT NULL DEFAULT 'medium'
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute(
          'ALTER TABLE todos ADD COLUMN priority TEXT NOT NULL DEFAULT "medium"',
        );
      } catch (e) {
        // Columna ya existe
      }
    }
  }

  // Obtener todos los TODOs
  Future<List<Todo>> getAllTodos() async {
    final db = await database;
    final maps = await db.query('todos', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  // Obtener un TODO por ID
  Future<Todo?> getTodoById(int id) async {
    final db = await database;
    final maps = await db.query('todos', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Todo.fromMap(maps.first);
  }

  // Insertar un nuevo TODO
  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    return await db.insert('todos', todo.toMap());
  }

  // Actualizar un TODO
  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  // Eliminar un TODO
  Future<int> deleteTodo(int id) async {
    final db = await database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  // Obtener TODOs completados
  Future<List<Todo>> getCompletedTodos() async {
    final db = await database;
    final maps = await db.query(
      'todos',
      where: 'isCompleted = ?',
      whereArgs: [1],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  // Obtener TODOs pendientes
  Future<List<Todo>> getPendingTodos() async {
    final db = await database;
    final maps = await db.query(
      'todos',
      where: 'isCompleted = ?',
      whereArgs: [0],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  // Cerrar la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  // Eliminar y recrear la base de datos
  Future<void> resetDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'todo_app.db');

    // Cerrar la conexión actual
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    // Eliminar el archivo de BD
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
