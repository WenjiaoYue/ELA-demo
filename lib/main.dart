// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/db_service.dart';
import 'pages/profile_setup_page.dart'; // 初始页面

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化数据库
  await DbService.instance.database; 
  runApp(
    MultiProvider(
      providers: [
        // 可以在这里添加 LLM Service Provider 等
      ],
      child: const AIAssistantApp(),
    ),
  );
}

class AIAssistantApp extends StatelessWidget {
  const AIAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI English Learning App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // 应用程序从配置用户信息的页面开始
      home: const ProfileSetupPage(), 
    );
  }
}