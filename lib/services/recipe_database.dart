import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/saved_recipe.dart';

class RecipeDatabase {
  RecipeDatabase._();
  static final RecipeDatabase instance = RecipeDatabase._();

  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'saboria.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE saved_recipes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          api_id TEXT NOT NULL UNIQUE,
          name TEXT NOT NULL,
          category TEXT NOT NULL,
          area TEXT NOT NULL,
          image_url TEXT NOT NULL,
          instructions TEXT NOT NULL,
          ingredients TEXT NOT NULL,
          servings INTEGER NOT NULL,
          rating INTEGER NOT NULL,
          notes TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      '''),
    );
  }

  Future<SavedRecipe> create(SavedRecipe recipe) async {
    final db = await database;
    final id = await db.insert(
      'saved_recipes',
      recipe.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return recipe.copyWith(id: id);
  }

  Future<List<SavedRecipe>> readAll() async {
    final db = await database;
    final rows = await db.query('saved_recipes', orderBy: 'created_at DESC');
    return rows.map(SavedRecipe.fromMap).toList();
  }

  Future<int> update(SavedRecipe recipe) async {
    final db = await database;
    return db.update(
      'saved_recipes',
      recipe.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('saved_recipes', where: 'id = ?', whereArgs: [id]);
  }
}
