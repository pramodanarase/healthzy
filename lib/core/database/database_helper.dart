import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Simple SQLite database helper
/// Handles all local database operations
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('healthzy.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        user_id TEXT PRIMARY KEY,
        phone TEXT UNIQUE NOT NULL,
        name TEXT,
        age INTEGER,
        height REAL,
        weight REAL,
        target_weight REAL,
        medical_history TEXT,
        allergies TEXT,
        wake_time TEXT,
        bed_time TEXT,
        activity_level TEXT,
        medical_reports TEXT,
        commitment_fee_paid INTEGER DEFAULT 0,
        payment_date TEXT,
        subscription_status TEXT,
        subscription_plan TEXT,
        subscription_start TEXT,
        subscription_expiry TEXT,
        assigned_coach TEXT,
        assigned_date TEXT,
        created_at TEXT,
        last_active TEXT
      )
    ''');

    // Daily logs table
    await db.execute('''
      CREATE TABLE daily_logs (
        log_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        meal_breakfast TEXT,
        meal_breakfast_time TEXT,
        meal_lunch TEXT,
        meal_lunch_time TEXT,
        meal_dinner TEXT,
        meal_dinner_time TEXT,
        meal_pre_workout TEXT,
        meal_pre_workout_time TEXT,
        steps INTEGER DEFAULT 0,
        step_goal INTEGER DEFAULT 5000,
        yoga_completed INTEGER DEFAULT 0,
        yoga_video TEXT,
        exercise_completed INTEGER DEFAULT 0,
        exercise_type TEXT,
        exercise_proof TEXT,
        mood TEXT,
        adherence_score INTEGER DEFAULT 0,
        created_at TEXT,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (user_id)
      )
    ''');

    // Plans table
    await db.execute('''
      CREATE TABLE plans (
        plan_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        week_start TEXT NOT NULL,
        week_end TEXT NOT NULL,
        monday_diet TEXT,
        monday_exercise TEXT,
        tuesday_diet TEXT,
        tuesday_exercise TEXT,
        wednesday_diet TEXT,
        wednesday_exercise TEXT,
        thursday_diet TEXT,
        thursday_exercise TEXT,
        friday_diet TEXT,
        friday_exercise TEXT,
        saturday_diet TEXT,
        saturday_exercise TEXT,
        sunday_diet TEXT,
        sunday_exercise TEXT,
        created_by TEXT,
        created_at TEXT,
        last_modified TEXT,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (user_id)
      )
    ''');

    // Chat messages table
    await db.execute('''
      CREATE TABLE chat_messages (
        message_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        coach_id TEXT NOT NULL,
        sender TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        read INTEGER DEFAULT 0,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Sync status table
    await db.execute('''
      CREATE TABLE sync_status (
        table_name TEXT PRIMARY KEY,
        last_sync TEXT,
        sync_status TEXT
      )
    ''');

    // Indexes for performance
    await db.execute('CREATE INDEX idx_daily_logs_user_date ON daily_logs(user_id, date)');
    await db.execute('CREATE INDEX idx_chat_user ON chat_messages(user_id, timestamp)');
    await db.execute('CREATE INDEX idx_plans_user ON plans(user_id, week_start)');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

