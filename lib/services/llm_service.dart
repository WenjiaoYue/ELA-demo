// lib/services/llm_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_profile.dart';

class LlmService {
  // static const String apiKey = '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'; 
  static const String baseUrl = 'https://api.openai.com/v1';

  // 功能 1: 制定学习路线
  Future<String> generateLearningRoute(UserProfile profile) async {
    final prompt = '''
      请为这位用户制定一份个性化的英语学习路线。
      用户年龄: ${profile.age}岁。
      学历背景: ${profile.education}。
      学习目标: ${profile.goal}。
      当前水平（推测）: ${profile.proficiencyLevel}。
      
      请以中文或英文格式化输出一份详细的学习计划，包含阶段目标、推荐资源和学习方法。
    ''';

    return await _callLlm(prompt);
  }

  // 功能 2: 虚拟人物对话与中英夹杂处理
  Future<String> getVirtualCharacterResponse({
    required String userText, 
    required String conversationContext, // 历史对话记录
    String characterPersonality = 'Experienced English Tutor',
  }) async {
    final prompt = '''
      你的角色是：$characterPersonality。
      当前对话历史：$conversationContext
      用户输入（可能包含中英夹杂）："$userText"
      
      任务：
      1. 如果用户输入包含中文，请将中文意图准确翻译成地道的英文。
      2. 纠正用户输入中的任何语法错误和不地道的表达，并给出更好的英文表达建议（可选）。
      3. 以你的角色给出专业的回复，继续对话。
      
      请直接给出你的英文回复。
    ''';
    
    // 注意：实际应用中，对话应使用 stream 接口
    return await _callLlm(prompt);
  }

  // 核心 LLM API 调用方法
  Future<String> _callLlm(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini', // 选择一个合适的模型
          'messages': [
            // 设定系统角色
            {'role': 'system', 'content': 'You are a helpful and professional language learning assistant. Always respond in English unless the user explicitly requests Chinese.'}, 
            // 用户的 Prompt
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'] as String;
      } else {
        return 'LLM Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}