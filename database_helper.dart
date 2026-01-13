import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:pengeluaran_app/models/expense.dart';
import 'package:pengeluaran_app/models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 4, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE users (
  id $idType,
  username $textType,
  password $textType
)
''');

    await db.execute('''
CREATE TABLE expenses ( 
  id $idType, 
  name $textType,
  amount $intType,
  date $textType,
  category $textType,
  userId $intType,
  FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
  )
''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      await db.execute('''
CREATE TABLE users (
  id $idType,
  username $textType,
  password $textType
)
''');
    }
    if (oldVersion < 3) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const intType = 'INTEGER NOT NULL';
      await db.execute('''
CREATE TABLE expenses_temp ( 
  id $idType, 
  name $textType,
  amount REAL NOT NULL,
  date $textType,
  category $textType
  )
''');
      await db.execute('INSERT INTO expenses_temp(id, name, amount, date, category) SELECT id, name, amount, date, category FROM expenses');
      await db.execute('DROP TABLE expenses');
      await db.execute('''
CREATE TABLE expenses ( 
  id $idType, 
  name $textType,
  amount $intType,
  date $textType,
  category $textType,
  userId $intType,
  FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
  )
''');
      await db.execute('DROP TABLE expenses_temp');
    }
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE expenses ADD COLUMN amount_temp INTEGER');
      await db.execute('UPDATE expenses SET amount_temp = CAST(amount AS INTEGER)');
      await db.execute('ALTER TABLE expenses DROP COLUMN amount');
      await db.execute('ALTER TABLE expenses RENAME COLUMN amount_temp TO amount');
    }
  }

  Future<User> createUser(User user) async {
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    return user.copy(id: id);
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      columns: ['id', 'username', 'password'],
      where: 'username = ?',
      whereArgs: [username],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<Expense> create(Expense expense) async {
    final db = await instance.database;
    final id = await db.insert('expenses', expense.toMap());
    return expense.copy(id: id);
  }

  Future<Expense> readExpense(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'expenses',
      columns: ['id', 'name', 'amount', 'date', 'category', 'userId'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Expense.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<Expense>> readAllExpenses(int userId) async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('expenses', orderBy: orderBy, where: 'userId = ?', whereArgs: [userId]);

    return result.map((json) => Expense.fromMap(json)).toList();
  }

  Future<int> update(Expense expense) async {
    final db = await instance.database;
    return db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
