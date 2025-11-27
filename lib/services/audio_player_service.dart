// lib/services/audio_player_service.dart

import 'package:audioplayers/audioplayers.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();

  // 播放本地文件（用户录音或 TTS 文件）
  Future<void> playAudio(String path) async {
    await _player.stop(); 
    await _player.play(DeviceFileSource(path));
  }
  
  // 模拟 TTS 文本转语音，生成本地文件（实际应调用 Azure TTS API 并保存）
  Future<String> simulateTts(String text) async {
    // 模拟文件保存路径，实际中需确保文件真实存在且可播放
    await Future.delayed(const Duration(milliseconds: 500)); 
    return 'simulated_tts_${DateTime.now().millisecondsSinceEpoch}.mp3';
  }

  void stop() {
    _player.stop();
  }

  void dispose() {
    _player.dispose();
  }
}