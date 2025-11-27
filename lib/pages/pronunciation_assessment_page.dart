// lib/pages/pronunciation_assessment_page.dart

import 'package:flutter/material.dart';
import '../models/pronunciation_assessment.dart';
import '../services/db_service.dart';
import '../services/pronunciation_assessment_service.dart';
import '../services/speech_service.dart';
import '../widgets/assessment_result_widget.dart';

class PronunciationAssessmentPage extends StatefulWidget {
  const PronunciationAssessmentPage({super.key});

  @override
  State<PronunciationAssessmentPage> createState() => _PronunciationAssessmentPageState();
}

class _PronunciationAssessmentPageState extends State<PronunciationAssessmentPage> {
  final TextEditingController _textController = TextEditingController();
  final SpeechService _speechService = SpeechService();
  final PronunciationAssessmentService _assessmentService = PronunciationAssessmentService();
  final DbService _dbService = DbService.instance;

  bool _isRecording = false;
  bool _isLoading = false;
  String? _currentRecordingPath;
  PronunciationAssessment? _latestAssessment;

  @override
  void initState() {
    super.initState();
    _textController.text = 'I want to speak English fluently and accurately.'; // 预设一句测试文本
  }
  
  void _toggleRecording() async {
    if (_isRecording) {
      // 停止录音
      final path = await _speechService.stopRecording();
      setState(() {
        _isRecording = false;
        _currentRecordingPath = path;
      });
      if (path != null) {
        _startAssessment();
      }
    } else {
      // 开始录音
      try {
        await _speechService.startRecording();
        setState(() => _isRecording = true);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('录音失败，请检查麦克风权限。')),
          );
        }
      }
    }
  }

  Future<void> _startAssessment() async {
    if (_textController.text.isEmpty || _currentRecordingPath == null) return;

    setState(() => _isLoading = true);

    try {
      final assessment = await _assessmentService.assessPronunciation(
        referenceText: _textController.text,
        userRecordingPath: _currentRecordingPath!,
      );
      
      // 存储评估结果
      await _dbService.insertAssessment(assessment);
      
      setState(() {
        _latestAssessment = assessment;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('评估失败: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('发音与表达修正', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const Divider(),
          const SizedBox(height: 10),
          // 待朗读/修正文本输入
          TextField(
            controller: _textController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: '输入你要朗读或修正的英文文本',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          // 录音和评估按钮
          ElevatedButton.icon(
            onPressed: _textController.text.isNotEmpty ? _toggleRecording : null,
            icon: Icon(_isRecording ? Icons.stop : Icons.mic),
            label: Text(_isRecording ? '停止录音并评估' : '朗读并获取评估'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isRecording ? Colors.red.shade600 : Colors.blue,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(child: CircularProgressIndicator()),
            ),
            
          if (_latestAssessment != null)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              // 引用上一步中构建的评估结果 Widget
              child: AssessmentResultWidget(assessment: _latestAssessment!),
            ),
        ],
      ),
    );
  }
}