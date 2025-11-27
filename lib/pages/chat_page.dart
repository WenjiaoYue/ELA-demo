// lib/pages/chat_page.dart

import 'package:flutter/material.dart';
import 'package:ai_english_learning_app/models/chat_message.dart';
import 'package:ai_english_learning_app/services/llm_service.dart';
import 'package:ai_english_learning_app/services/speech_service.dart';
import 'package:ai_english_learning_app/services/db_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final LlmService _llmService = LlmService();
  final SpeechService _speechService = SpeechService();
  final DbService _dbService = DbService.instance;
  
  bool _isRecording = false; // 录音状态
  final ScrollController _scrollController = ScrollController(); // 滚动控制器

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final history = await _dbService.getChatMessages();
    setState(() {
      _messages.addAll(history);
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ---- 语音输入处理 (功能 2 核心) ----
  void _handleSpeechInput() async {
    if (_isRecording) {
      // 停止录音
      final path = await _speechService.stopRecording();
      setState(() => _isRecording = false);
      
      if (path != null) {
        // 1. 模拟 STT (语音转文字)
        final transcribedText = await _speechService.transcribeAudio(path);

        // 2. 发送转写文本到 LLM
        await _sendAndSaveMessage(
          content: '🎤 [我的录音]: $transcribedText',
          role: 'user',
          llmInput: transcribedText, // 将纯文本内容传给 LLM 进行处理
        );
      }
    } else {
      // 开始录音
      try {
        await _speechService.startRecording();
        setState(() => _isRecording = true);
        
        // 可选：显示录音状态提示
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('正在录音...'), duration: Duration(seconds: 2)),
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('录音失败，请检查麦克风权限。')),
          );
        }
      }
    }
  }

  // ---- 文本输入处理 ----
  void _handleSubmittedText(String text) async {
    _textController.clear();
    if (text.trim().isEmpty) return;

    await _sendAndSaveMessage(
      content: text,
      role: 'user',
      llmInput: text,
    );
  }
  
  // ---- 通用消息发送和存储逻辑 ----
  Future<void> _sendAndSaveMessage({
    required String content, 
    required String role, 
    required String llmInput,
  }) async {
    // 1. 存储用户消息
    final userMessage = ChatMessage(
      content: content,
      role: role,
      timestamp: DateTime.now().toIso8601String(),
    );
    setState(() => _messages.add(userMessage));
    await _dbService.insertChatMessage(userMessage);
    _scrollToBottom();

    // 2. 调用 LLM 服务获取回复 (处理中英夹杂和表达修正)
    final assistantResponse = await _getLlmResponse(llmInput);
    
    // 3. 存储 AI 助教回复
    final assistantMessage = ChatMessage(
      content: assistantResponse,
      role: 'assistant',
      timestamp: DateTime.now().toIso8601String(),
    );
    setState(() => _messages.add(assistantMessage));
    await _dbService.insertChatMessage(assistantMessage);
    _scrollToBottom();
  }
  
  // 调用 LLM 并处理回复
  Future<String> _getLlmResponse(String userInput) async {
    // 构造上下文，只发送最近的几条消息（最多 10 条）
    final contextMessages = _messages.length > 10 
        ? _messages.sublist(_messages.length - 10) 
        : _messages;
        
    String context = contextMessages.map((m) => '${m.role}: ${m.content}').join('\n');
    
    // 调用 LLM 服务
    return await _llmService.getVirtualCharacterResponse(
      userText: userInput, 
      conversationContext: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // 聊天消息列表
        Flexible(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(8.0),
            itemCount: _messages.length,
            itemBuilder: (_, int index) => _buildMessage(_messages[index]),
          ),
        ),
        const Divider(height: 1.0),
        // 输入区域
        _buildTextComposer(),
      ],
    );
  }

  // 构建单条聊天消息 UI
  Widget _buildMessage(ChatMessage message) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
        padding: const EdgeInsets.all(12.0),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue.shade100 : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15.0),
            topRight: const Radius.circular(15.0),
            bottomLeft: Radius.circular(isUser ? 15.0 : 5.0),
            bottomRight: Radius.circular(isUser ? 5.0 : 15.0),
          ),
        ),
        child: Text(
          message.content,
          style: TextStyle(color: isUser ? Colors.blue.shade900 : Colors.black87),
        ),
      ),
    );
  }

  // 构建输入和录音按钮
  Widget _buildTextComposer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: <Widget>[
          // 语音录制按钮
          IconButton(
            icon: Icon(
              _isRecording ? Icons.stop_circle : Icons.mic,
              color: _isRecording ? Colors.red : Colors.blue,
              size: 30,
            ),
            onPressed: _handleSpeechInput,
          ),
          // 文本输入框
          Flexible(
            child: TextField(
              controller: _textController,
              onSubmitted: _handleSubmittedText,
              decoration: const InputDecoration(
                hintText: '发送文本或点击麦克风说话',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              minLines: 1,
              maxLines: 5,
            ),
          ),
          // 发送按钮
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: () => _handleSubmittedText(_textController.text),
          ),
        ],
      ),
    );
  }
}