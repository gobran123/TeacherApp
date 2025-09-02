import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/class_model.dart';
import '../models/student_model.dart';
import '../models/assignment_model.dart';
import '../models/attendance_model.dart';
import '../models/grade_model.dart';
import '../models/auth_model.dart';
import '../models/behavior_model.dart';
import '../models/message_model.dart';
import '../models/excuse_model.dart';
import '../models/notification_model.dart';
import '../models/schedule_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  Future<void> updateStudent(StudentModel student) async {
    final db = await database;
    await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<void> deleteStudent(int id) async {
    final db = await database;
    await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'teacher_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // إنشاء جدول الفصول
    await db.execute('''
      CREATE TABLE classes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        stage TEXT NOT NULL,
        students_count INTEGER DEFAULT 0,
        description TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // إنشاء جدول الطلاب
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        student_id TEXT UNIQUE NOT NULL,
        class_id INTEGER NOT NULL,
        phone_number TEXT,
        parent_phone TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول الواجبات
    await db.execute('''
      CREATE TABLE assignments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        class_id INTEGER NOT NULL,
        due_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول الحضور
    await db.execute('''
      CREATE TABLE attendance(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        class_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        is_present INTEGER NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE,
        UNIQUE(student_id, date)
      )
    ''');

    // إنشاء جدول الدرجات
    await db.execute('''
      CREATE TABLE grades(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        class_id INTEGER NOT NULL,
        subject TEXT NOT NULL,
        grade REAL NOT NULL,
        max_grade REAL DEFAULT 100.0,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول المستخدمين
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone_number TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        school_id TEXT,
        teacher_id TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // إنشاء جدول الجلسات
    await db.execute('''
      CREATE TABLE sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        token TEXT NOT NULL,
        expires_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول السلوكيات
    await db.execute('''
      CREATE TABLE behaviors(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        class_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        points INTEGER NOT NULL,
        date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول الرسائل
    await db.execute('''
      CREATE TABLE messages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender_id INTEGER NOT NULL,
        receiver_id INTEGER,
        class_id INTEGER,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        attachment_url TEXT,
        is_read INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (receiver_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول الأعذار
    await db.execute('''
      CREATE TABLE excuses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        class_id INTEGER NOT NULL,
        parent_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        reason TEXT NOT NULL,
        attachment_url TEXT,
        status TEXT DEFAULT 'pending',
        teacher_notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE,
        FOREIGN KEY (parent_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول الإشعارات
    await db.execute('''
      CREATE TABLE notifications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        data TEXT,
        is_read INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول الجدول الدراسي
    await db.execute('''
      CREATE TABLE schedules(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_id INTEGER NOT NULL,
        subject TEXT NOT NULL,
        day TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        room TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء جدول جدول الامتحانات
    await db.execute('''
      CREATE TABLE exam_schedules(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_id INTEGER NOT NULL,
        subject TEXT NOT NULL,
        exam_date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        room TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE
      )
    ''');

    // إدراج بيانات أولية
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    // إدراج فصول تجريبية
    List<ClassModel> sampleClasses = [
      ClassModel(name: 'الصف الأول الابتدائي', stage: 'ابتدائي', studentsCount: 25, createdAt: DateTime.now()),
      ClassModel(name: 'الصف الثاني الابتدائي', stage: 'ابتدائي', studentsCount: 28, createdAt: DateTime.now()),
      ClassModel(name: 'الصف الثالث الابتدائي', stage: 'ابتدائي', studentsCount: 24, createdAt: DateTime.now()),
      ClassModel(name: 'الصف الرابع الابتدائي', stage: 'ابتدائي', studentsCount: 26, createdAt: DateTime.now()),
      ClassModel(name: 'الصف الخامس الابتدائي', stage: 'ابتدائي', studentsCount: 27, createdAt: DateTime.now()),
      ClassModel(name: 'الصف السادس الابتدائي', stage: 'ابتدائي', studentsCount: 29, createdAt: DateTime.now()),
    ];

    for (var classModel in sampleClasses) {
      await db.insert('classes', classModel.toMap());
    }

    // إدراج طلاب تجريبيين للفصل الأول
    for (int i = 1; i <= 25; i++) {
      StudentModel student = StudentModel(
        name: 'طالب $i',
        studentId: '2024001$i',
        classId: 1,
        createdAt: DateTime.now(), className: '', nameEnglish: '', department: '', section: '', stage: '', studentCode: '',
        
      );
      await db.insert('students', student.toMap());
    }
  }

  // دوال CRUD للفصول
  Future<List<ClassModel>> getAllClasses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('classes');
    return List.generate(maps.length, (i) => ClassModel.fromMap(maps[i]));
  }

  Future<int> insertClass(ClassModel classModel) async {
    final db = await database;
    return await db.insert('classes', classModel.toMap());
  }

  Future<void> updateClass(ClassModel classModel) async {
    final db = await database;
    await db.update(
      'classes',
      classModel.toMap(),
      where: 'id = ?',
      whereArgs: [classModel.id],
    );
  }

  Future<void> deleteClass(int id) async {
    final db = await database;
    await db.delete('classes', where: 'id = ?', whereArgs: [id]);
  }

  // دوال CRUD للطلاب
  Future<List<StudentModel>> getStudentsByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => StudentModel.fromMap(maps[i]));
  }

  Future<int> insertStudent(StudentModel student) async {
    final db = await database;
    return await db.insert('students', student.toMap());
  }

  // دوال CRUD للواجبات
  Future<List<AssignmentModel>> getAssignmentsByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'assignments',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => AssignmentModel.fromMap(maps[i]));
  }

  Future<int> insertAssignment(AssignmentModel assignment) async {
    final db = await database;
    return await db.insert('assignments', assignment.toMap());
  }

  // دوال CRUD للحضور
  Future<List<AttendanceModel>> getAttendanceByClassAndDate(int classId, DateTime date) async {
    final db = await database;
    String dateStr = date.toIso8601String().split('T')[0];
    final List<Map<String, dynamic>> maps = await db.query(
      'attendance',
      where: 'class_id = ? AND date = ?',
      whereArgs: [classId, dateStr],
    );
    return List.generate(maps.length, (i) => AttendanceModel.fromMap(maps[i]));
  }

  Future<int> insertAttendance(AttendanceModel attendance) async {
    final db = await database;
    return await db.insert(
      'attendance',
      attendance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // دوال CRUD للدرجات
  Future<List<GradeModel>> getGradesByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'grades',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => GradeModel.fromMap(maps[i]));
  }

  Future<int> insertGrade(GradeModel grade) async {
    final db = await database;
    return await db.insert('grades', grade.toMap());
  }

  // دوال CRUD للمصادقة والمستخدمين
  Future<UserModel?> getUserByPhone(String phoneNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'phone_number = ?',
      whereArgs: [phoneNumber],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  // دوال CRUD للسلوكيات
  Future<List<BehaviorModel>> getBehaviorsByStudent(int studentId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'behaviors',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => BehaviorModel.fromMap(maps[i]));
  }

  Future<int> insertBehavior(BehaviorModel behavior) async {
    final db = await database;
    return await db.insert('behaviors', behavior.toMap());
  }

  // دوال CRUD للرسائل
  Future<List<MessageModel>> getMessagesByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'class_id = ?',
      whereArgs: [classId],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => MessageModel.fromMap(maps[i]));
  }

  Future<int> insertMessage(MessageModel message) async {
    final db = await database;
    return await db.insert('messages', message.toMap());
  }

  // دوال CRUD للأعذار
  Future<List<ExcuseModel>> getExcusesByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'excuses',
      where: 'class_id = ?',
      whereArgs: [classId],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => ExcuseModel.fromMap(maps[i]));
  }

  Future<int> insertExcuse(ExcuseModel excuse) async {
    final db = await database;
    return await db.insert('excuses', excuse.toMap());
  }

  Future<void> updateExcuseStatus(int id, ExcuseStatus status, String? notes) async {
    final db = await database;
    await db.update(
      'excuses',
      {
        'status': status.toString().split('.').last,
        'teacher_notes': notes,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // دوال CRUD للإشعارات
  Future<List<NotificationModel>> getNotificationsByUser(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => NotificationModel.fromMap(maps[i]));
  }

  Future<int> insertNotification(NotificationModel notification) async {
    final db = await database;
    return await db.insert('notifications', notification.toMap());
  }

  // دوال CRUD للجدول الدراسي
  Future<List<ScheduleModel>> getSchedulesByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'schedules',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => ScheduleModel.fromMap(maps[i]));
  }

  Future<int> insertSchedule(ScheduleModel schedule) async {
    final db = await database;
    return await db.insert('schedules', schedule.toMap());
  }

  // دوال CRUD لجدول الامتحانات
  Future<List<ExamScheduleModel>> getExamSchedulesByClass(int classId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'exam_schedules',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => ExamScheduleModel.fromMap(maps[i]));
  }

  Future<int> insertExamSchedule(ExamScheduleModel examSchedule) async {
    final db = await database;
    return await db.insert('exam_schedules', examSchedule.toMap());
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

// Singleton للوصول السهل
final DatabaseHelper dbHelper = DatabaseHelper();