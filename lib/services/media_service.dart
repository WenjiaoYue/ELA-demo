// lib/services/media_service.dart

import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:http/http.dart' as http;

class MediaService {
  // 1. 本地文件上传/选择
  Future<String?> pickLocalMediaFile() async {
    // 允许选择视频或音频文件
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'mp3', 'wav'], 
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      // 将文件复制到应用沙盒目录（模拟 Enjoy App 的 libraryPath 机制）
      final appDir = await getApplicationDocumentsDirectory();
      final newPath = p.join(appDir.path, 'media', p.basename(file.path));
      
      final newFile = await file.copy(newPath);
      return newFile.path;
    }
    return null;
  }

  // 2. 远程 Link 上传/下载 (对标 youtubedr.ts)
  Future<String> downloadRemoteMedia(String url) async {
    // **注意：在真实场景中，需要一个后端服务来解析和下载视频。**
    // 这里的 Flutter 代码仅模拟下载逻辑：
    if (url.contains('youtube.com')) {
      return 'youtube_video_id_${DateTime.now().millisecondsSinceEpoch}.mp4'; // 模拟返回一个本地路径
    }
    
    // 假设它是一个可以直接下载的音频文件
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = p.basename(Uri.parse(url).path);
      final filePath = p.join(appDir.path, 'media', fileName);
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      return filePath;
    } else {
      throw Exception('无法下载远程媒体');
    }
  }
}

// lib/services/llm_service.dart (新增方法)

// 功能 5: 根据媒体内容进行知识库对话
Future<String> queryKnowledgeBase({
  required String userQuestion,
  required String mediaTranscription, // 媒体的全部转写内容作为知识库
}) async {
  // 1. 模拟 RAG (检索增强生成)
  // 实际：根据 userQuestion 从 mediaTranscription 中检索最相关的几段文本。
  // 简化：直接将问题和全部转写内容作为 Prompt 发送。
  
  final prompt = '''
    你是一个针对特定媒体内容的知识问答助手。请仅根据下面提供的“媒体内容”来回答用户的问题。
    
    --- 媒体内容 (知识库) ---
    $mediaTranscription
    --- 
    
    用户问题: $userQuestion
    请用流利、地道的英文回答。
  ''';

  return await _callLlm(prompt); // 调用原有的核心 LLM 接口
}