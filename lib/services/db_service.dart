// lib/services/db_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_profile.dart';
import '../models/chat_message.dart';
import '../models/pronunciation_assessment.dart';

class DbService {
  static final DbService instance = DbService._init();
  static Database? _database;

  DbService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('learning_db.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. 用户配置表 (功能 1)
    await db.execute('''
      CREATE TABLE user_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        age INTEGER NOT NULL,
        education TEXT NOT NULL,
        goal TEXT NOT NULL,
        learningRoute TEXT NOT NULL,
        proficiencyLevel TEXT NOT NULL
      )
    ''');
    
    // 2. 聊天记录表 (功能 2)
    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        role TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');
    
    // 3. 发音评估记录表 (功能 3 & 4)
    await db.execute('''
      CREATE TABLE pronunciation_assessments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        referenceText TEXT NOT NULL,
        recordingPath TEXT NOT NULL,
        overallScore INTEGER NOT NULL,
        detailedFeedback TEXT NOT NULL,
        assessmentDate TEXT NOT NULL,
        standardAudioPath TEXT NOT NULL
      )
    ''');
    
    // 4. 录音记录表（简化，实际应包含 mediaId 等）
    await db.execute('''
      CREATE TABLE recordings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        path TEXT NOT NULL,
        transcription TEXT,
        date TEXT NOT NULL
      )
    ''');
  }

  // --- UserProfile CRUD (功能 1) ---
  // (保持上一步的 createUserProfile 和 getUserProfile 不变)
  
  // --- ChatMessage CRUD (功能 2) ---
  Future<int> insertChatMessage(ChatMessage message) async {
    final db = await instance.database;
    return await db.insert('chat_messages', message.toMap());
  }

  Future<List<ChatMessage>> getChatMessages() async {
    final db = await instance.database;
    final maps = await db.query('chat_messages', orderBy: 'id DESC', limit: 50);
    return List.generate(maps.length, (i) {
      return ChatMessage(
        id: maps[i]['id'] as int,
        content: maps[i]['content'] as String,
        role: maps[i]['role'] as String,
        timestamp: maps[i]['timestamp'] as String,
      );
    }).reversed.toList();
  }

  // --- PronunciationAssessment CRUD (功能 3 & 4) ---
  Future<int> insertAssessment(PronunciationAssessment assessment) async {
    final db = await instance.database;
    return await db.insert('pronunciation_assessments', assessment.toMap());
  }

  Future<List<PronunciationAssessment>> getAssessments() async {
    final db = await instance.database;
    final maps = await db.query('pronunciation_assessments', orderBy: 'assessmentDate DESC');
    return List.generate(maps.length, (i) {
      // 简化映射，以实际代码为准
      return PronunciationAssessment(
        id: maps[i]['id'] as int,
        referenceText: maps[i]['referenceText'] as String,
        recordingPath: maps[i]['recordingPath'] as String,
        overallScore: maps[i]['overallScore'] as int,
        detailedFeedback: maps[i]['detailedFeedback'] as String,
        assessmentDate: maps[i]['assessmentDate'] as String,
        standardAudioPath: maps[i]['standardAudioPath'] as String,
      );
    });
  }
}