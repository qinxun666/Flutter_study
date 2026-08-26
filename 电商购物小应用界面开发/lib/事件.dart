import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GestureDetector Demo',
      debugShowCheckedModeBanner: false,
      home: const GestureDemoPage(),
    );
  }
}

class GestureDemoPage extends StatefulWidget {
  const GestureDemoPage({super.key});

  @override
  State<GestureDemoPage> createState() => _GestureDemoPageState();
}

class _GestureDemoPageState extends State<GestureDemoPage> {
  String _log = '操作手势区域';
  double _posX = 0;
  double _posY = 0;
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GestureDetector 示例'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            _log,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Center(
            //GestureDetector：flutter中常用的交互组件
            child: GestureDetector(
              // 点击
              onTap: () => setState(() => _log = '👆 单击 onTap'),

              // 双击
              onDoubleTap: () => setState(() => _log = '👆👆 双击 onDoubleTap'),

              // 长按
              onLongPress: () => setState(() => _log = '✋ 长按 onLongPress'),

              // 按下
              onTapDown: (_) => setState(() => _log = '👇 按下 onTapDown'),

              // 抬起
              onTapUp: (_) => setState(() => _log = '👆 抬起 onTapUp'),

              // 取消
              onTapCancel: () => setState(() => _log = '❌ 取消 onTapCancel'),

              // 水平拖拽
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _posX += details.delta.dx;
                  _log =
                      '↔️ 水平拖拽 dx: ${_posX.toStringAsFixed(1)}';
                });
              },

              // 垂直拖拽
              onVerticalDragUpdate: (details) {
                setState(() {
                  _posY += details.delta.dy;
                  _log =
                      '↕️ 垂直拖拽 dy: ${_posY.toStringAsFixed(1)}';
                });
              },

              // 缩放
              onScaleUpdate: (details) {
                setState(() {
                  _scale = details.scale;
                  _log = '🔍 缩放 scale: ${_scale.toStringAsFixed(2)}';
                });
              },

              child: Transform.scale(
                scale: _scale,
                child: Transform.translate(
                  offset: Offset(_posX, _posY),
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '手势区域',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}