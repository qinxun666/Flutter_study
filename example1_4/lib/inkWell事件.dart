import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InkWell Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const InkWellDemoPage(),
    );
  }
}

class InkWellDemoPage extends StatefulWidget {
  const InkWellDemoPage({super.key});

  @override
  State<InkWellDemoPage> createState() => _InkWellDemoPageState();
}

class _InkWellDemoPageState extends State<InkWellDemoPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InkWell 示例'),
      ),
      body: Center(
        child: InkWell(
          // 点击
          onTap: () {
            setState(() {
              _count++;
            });
          },

          // 长按
          onLongPress: () {
            setState(() {
              _count = 0;
            });
          },

          // 水波纹颜色
          splashColor: Colors.orange.withOpacity(0.5),

          // 点击高亮颜色
          highlightColor: Colors.blue.withOpacity(0.2),

          borderRadius: BorderRadius.circular(16),

          child: Ink(
            width: 200,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.blueAccent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '点击我',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '已点击 $_count 次',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '长按重置',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}