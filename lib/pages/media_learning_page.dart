// lib/pages/media_learning_page.dart

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../services/media_service.dart';
import '../services/transcription_service.dart';
import '../services/llm_service.dart';

class MediaLearningPage extends StatefulWidget {
  const MediaLearningPage({super.key});

  @override
  State<MediaLearningPage> createState() => _MediaLearningPageState();
}

class _MediaLearningPageState extends State<MediaLearningPage> {
  final MediaService _mediaService = MediaService();
  final TranscriptionService _transcriptionService = TranscriptionService();
  final LlmService _llmService = LlmService();

  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  List<Map<String, dynamic>> _segments = [];
  String _mediaPath = '';
  String _fullTranscription = '';
  bool _isLoading = false;

  final TextEditingController _kbQueryController = TextEditingController(); // 知识库查询
  String _kbAnswer = '';
  
  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  // ---- 初始化媒体和转写 ----
  Future<void> _processMedia(String path) async {
    setState(() {
      _isLoading = true;
      _mediaPath = path;
      _segments = [];
      _kbAnswer = '';
    });
    
    // 1. 初始化播放器
    _videoController = VideoPlayerController.file(File(path));
    await _videoController!.initialize();
    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: false,
      looping: false,
    );
    
    // 2. 转写内容 (功能 5 - 内容识别)
    final newSegments = await _transcriptionService.transcribeMedia(path);
    _segments = newSegments;
    _fullTranscription = newSegments.map((s) => s['text']).join(' ');

    setState(() => _isLoading = false);
  }
  
  // ---- 影子跟读/发音纠正触发 (功能 5 & 3) ----
  void _startShadowing(String segmentText) {
    // 1. 播放标准读音 (功能 3 逻辑)
    // 2. 触发录音，让用户跟读 segmentText
    // 3. 将用户录音和 segmentText 发送给 PronunciationAssessmentService 进行评估
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('启动影子跟读模式：$segmentText')),
    );
  }
  
  // ---- 知识库对话查询 (功能 5 - 知识库) ----
  Future<void> _queryKnowledgeBase() async {
    if (_kbQueryController.text.isEmpty || _fullTranscription.isEmpty) return;
    
    setState(() => _isLoading = true);
    final answer = await _llmService.queryKnowledgeBase(
      userQuestion: _kbQueryController.text, 
      mediaTranscription: _fullTranscription,
    );
    setState(() {
      _kbAnswer = answer;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('媒体内容学习')),
      body: Row(
        children: [
          // 左侧：媒体播放器和字幕
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMediaControls(),
                  if (_chewieController != null) 
                    AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: Chewie(controller: _chewieController!),
                    ),
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('同步字幕与交互:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  _buildTranscriptionSegments(),
                ],
              ),
            ),
          ),
          // 右侧：知识库对话
          Expanded(
            flex: 1,
            child: _buildKnowledgeBasePanel(),
          ),
        ],
      ),
    );
  }

  // ... (省略 _buildMediaControls, _buildKnowledgeBasePanel, _buildTranscriptionSegments 等 UI 构建方法)
  
  Widget _buildMediaControls() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ElevatedButton(
            onPressed: () async {
              final path = await _mediaService.pickLocalMediaFile();
              if (path != null) await _processMedia(path);
            },
            child: const Text('上传本地文件'),
          ),
          // 远程Link输入框可以设计为弹窗或单独表单
          ElevatedButton(
            onPressed: () async {
              // 简化：模拟输入一个 URL
              const url = 'https://example.com/some_podcast.mp3'; 
              final path = await _mediaService.downloadRemoteMedia(url);
              await _processMedia(path);
            },
            child: const Text('远程Link下载'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTranscriptionSegments() {
    if (_isLoading) return const Center(child: Padding(
      padding: EdgeInsets.all(32.0),
      child: CircularProgressIndicator(),
    ));
    if (_segments.isEmpty) return const Center(child: Padding(
      padding: EdgeInsets.all(32.0),
      child: Text('请先上传媒体文件并等待内容识别...'),
    ));

    return Column(
      children: _segments.map((segment) {
        final text = segment['text'] as String;
        return ListTile(
          title: Text(text),
          subtitle: Text('角色: ${text.contains('Speaker 1') ? '角色A' : '角色B'}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.record_voice_over),
                tooltip: '影子跟读/发音纠正',
                onPressed: () => _startShadowing(text),
              ),
              IconButton(
                icon: const Icon(Icons.notes),
                tooltip: '作为知识库对话',
                onPressed: () {
                   // 模拟将该段文字作为上下文，转到知识库对话
                   _kbQueryController.text = '根据这句话，总结一下主要观点。';
                   _queryKnowledgeBase();
                },
              ),
            ],
          ),
          onTap: () {
            // 点击字幕，跳转到视频对应时间 (实现同步功能)
            final start = (segment['start'] as double);
            _videoController?.seekTo(Duration(seconds: start.toInt()));
            _chewieController?.play();
          },
        );
      }).toList(),
    );
  }
  
  Widget _buildKnowledgeBasePanel() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('知识库对话 (基于媒体内容)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _kbQueryController,
            decoration: const InputDecoration(
              labelText: '输入您对视频内容的问题',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _queryKnowledgeBase(),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _isLoading ? null : _queryKnowledgeBase,
            child: _isLoading ? const CircularProgressIndicator() : const Text('提问'),
          ),
          const Divider(height: 30),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                _kbAnswer.isEmpty ? 'AI 答案将显示在这里...' : _kbAnswer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}