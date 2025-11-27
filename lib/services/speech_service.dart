// lib/services/speech_service.dart

import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class SpeechService {
  final AudioRecorder _audioRecorder = AudioRecorder();

  // 1. 开始录音
  Future<String> startRecording() async {
    // 检查权限
    if (await _audioRecorder.hasPermission()) {
      final directory = await getApplicationDocumentsDirectory();
      // 生成唯一的 m4a 文件路径
      final filePath = p.join(directory.path, 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a');
      
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc), // 使用 m4a 格式
        path: filePath,
      );
      return filePath;
    } else {
      throw Exception('Recording permission denied');
    }
  }

  // 2. 停止录音
  Future<String?> stopRecording() async {
    final path = await _audioRecorder.stop();
    return path;
  }

  // 3. 模拟 STT (语音转文字)
  // 实际项目中应调用 Azure/Google 或本地 Whisper (对标 Enjoy App 的 echogarden) API。
  // 此处为简化演示，返回模拟转写结果，以接入 LLM 对话流。
  Future<String> transcribeAudio(String audioPath) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(seconds: 1)); 
    
    // 模拟用户的中英夹杂输入
    final simulatedInputs = [
      'Hi there, 我想和你练习一下口语。',
      'I want to improve my English, 怎么样才能学得更快？',
      'That is very good. 谢谢你的建议。',
    ];

    return simulatedInputs[DateTime.now().millisecond % simulatedInputs.length];
  }
}