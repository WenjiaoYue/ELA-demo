// lib/widgets/assessment_result_widget.dart

import 'package:flutter/material.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import '../models/pronunciation_assessment.dart';
import '../services/audio_player_service.dart';

class AssessmentResultWidget extends StatefulWidget {
  final PronunciationAssessment assessment;
  
  const AssessmentResultWidget({required this.assessment, super.key});

  @override
  State<AssessmentResultWidget> createState() => _AssessmentResultWidgetState();
}

class _AssessmentResultWidgetState extends State<AssessmentResultWidget> {
  final AudioPlayerService _playerService = AudioPlayerService();
  late PlayerController _controller; 
  bool _isPlayerPrepared = false;

  @override
  void initState() {
    super.initState();
    _controller = PlayerController();
    _initPlayer();
  }
  
  // 初始化波形控制器和加载文件
  Future<void> _initPlayer() async {
    try {
      // 尝试加载用户录音文件以提取波形
      await _controller.preparePlayer(
        path: widget.assessment.recordingPath,
        shouldExtractWaveform: true, 
        noOfSamples: 100, 
      );
      setState(() => _isPlayerPrepared = true);
    } catch (e) {
      // 模拟文件路径在真机上可能不存在，需要处理错误
      print('波形加载失败，请确保录音文件存在: $e');
    }
  }

  @override
  void dispose() {
    _playerService.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pa = widget.assessment;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 评分和参考文本
            Row(
              children: [
                _buildScoreIcon(pa.overallScore),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    pa.referenceText, 
                    style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            
            // 你的原声播放和波形 (功能 3)
            const Text('你的原声:', style: TextStyle(fontWeight: FontWeight.bold)),
            _buildAudioSection(
              path: pa.recordingPath, 
              color: Colors.blue.shade100, 
              isUserRecording: true
            ),
            
            const SizedBox(height: 20),
            
            // AI标准读音播放 (功能 3)
            const Text('标准读音 (AI):', style: TextStyle(fontWeight: FontWeight.bold)),
            _buildAudioSection(
              path: pa.standardAudioPath, 
              color: Colors.green.shade100,
              isUserRecording: false
            ),

            const Divider(height: 30),
            
            // 表达修正和详细反馈 (功能 4)
            const Text('AI 修正与反馈:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText( // 使用 SelectableText 方便用户复制修正后的表达
                pa.detailedFeedback,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreIcon(int score) {
    return CircleAvatar(
      radius: 30,
      backgroundColor: score > 85 ? Colors.green : score > 70 ? Colors.orange : Colors.red,
      child: Text(
        score.toString(),
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildAudioSection({
    required String path, 
    required Color color, 
    required bool isUserRecording
  }) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () => _playerService.playAudio(path),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isUserRecording ? '用户录音文件' : 'AI 标准读音',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.stop),
              onPressed: _playerService.stop,
            ),
          ],
        ),
        // 波形可视化 (功能 3)
        if (isUserRecording && _isPlayerPrepared)
          Container(
            height: 60, // 增加高度以模拟音高/音量波形
            width: double.infinity,
            padding: const EdgeInsets.only(top: 8),
            child: AudioWaveforms(
              size: Size(MediaQuery.of(context).size.width - 64, 50),
              playerController: _controller,
              waveformType: WaveformType.long, 
              enableSeek: true,
              waveColor: Colors.blue.shade700,
              // 这里是波形和音高（音高需要更复杂的库和 FFI 桥接，这里仅展示波形）
              // 实际应用中可以根据 Azure PA 返回的每个单词的 Timing/Pitch 数据来高亮波形区域
              samples: [], // 应该使用 _controller.samples，这里简化
            ),
          ),
      ],
    );
  }
}