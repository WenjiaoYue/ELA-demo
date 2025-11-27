// lib/pages/profile_setup_page.dart

import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/db_service.dart';
import '../services/llm_service.dart';
import 'main_learning_page.dart'; // 下一个主学习界面

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  int _age = 20;
  String _education = '大学本科';
  String _goal = '流利地进行商务沟通';
  bool _isLoading = false;

  final LlmService _llmService = LlmService();
  final DbService _dbService = DbService.instance;

  Future<void> _submitProfile() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      // 1. 创建临时的用户 Profile
      UserProfile newProfile = UserProfile(
        age: _age,
        education: _education,
        goal: _goal,
      );

      // 2. 调用 LLM 生成学习路线
      final routeContent = await _llmService.generateLearningRoute(newProfile);

      // 3. 更新并存储 Profile
      newProfile = UserProfile(
        age: _age,
        education: _education,
        goal: _goal,
        learningRoute: routeContent, // 存储 LLM 返回的路线
        proficiencyLevel: 'Intermediate', // 初始设定或可让 LLM 推测
      );
      await _dbService.createUserProfile(newProfile);

      setState(() => _isLoading = false);

      // 4. 跳转到主学习界面
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainLearningPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('制定学习路线')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                decoration: const InputDecoration(labelText: '年龄'),
                keyboardType: TextInputType.number,
                initialValue: _age.toString(),
                onSaved: (value) => _age = int.parse(value!),
                validator: (value) => value == null || int.tryParse(value) == null
                    ? '请输入有效年龄' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                decoration: const InputDecoration(labelText: '学历背景'),
                initialValue: _education,
                onSaved: (value) => _education = value!,
                validator: (value) => value!.isEmpty ? '请输入学历' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                decoration: const InputDecoration(labelText: '学习目标 (例如: 流利进行商务沟通)'),
                maxLines: 3,
                initialValue: _goal,
                onSaved: (value) => _goal = value!,
                validator: (value) => value!.isEmpty ? '请输入目标' : null,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitProfile,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text('生成学习路线', style: TextStyle(fontSize: 18)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}