// lib/pages/main_learning_page.dart

import 'package:flutter/material.dart';
import 'chat_page.dart'; // 功能 2
import 'media_learning_page.dart'; // 功能 5
import 'pronunciation_assessment_page.dart'; // 功能 3 & 4

class MainLearningPage extends StatefulWidget {
  const MainLearningPage({super.key});

  @override
  State<MainLearningPage> createState() => _MainLearningPageState();
}

class _MainLearningPageState extends State<MainLearningPage> {
  int _selectedIndex = 0; 

  final List<Widget> _pages = [
    const DashboardPage(),                      // 0: 学习路线 (功能 1)
    const ChatPage(),                           // 1: 虚拟人物对话 (功能 2)
    const MediaLearningPage(),                  // 2: 媒体学习与知识库 (功能 5)
    const PronunciationAssessmentPage(),        // 3: 发音评估 (功能 3/4)
  ];
  
  // 仅用于演示，实际应从数据库加载路线
  final String _mockLearningRoute = "加载中..."; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI 英语学习助理')),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.school),
                label: Text('学习路线'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.chat),
                label: Text('AI 对话'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.videocam),
                label: Text('媒体学习'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.mic_external_on),
                label: Text('发音纠正'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // 当前选择的页面内容
          Expanded(
            child: _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}

// 学习路线仪表盘 (功能 1 的简单展示)
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 实际应该从 DbService.instance.getUserProfile() 加载数据
    return const SingleChildScrollView(
      padding: EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('我的 AI 学习路线', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Divider(),
          SizedBox(height: 10),
          Text(
            // 假设这里是从数据库加载的LLM生成的路线内容
            '【阶段一：基础积累 (Level A2)】\n目标：掌握1000个核心词汇，完成20次日常对话。',
            style: TextStyle(fontSize: 16),
          ),
          // ... 更多路线内容
          SizedBox(height: 30),
          Text('最新表达评估水平：Intermediate (B1)', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}