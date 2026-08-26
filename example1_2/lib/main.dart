import 'package:flutter/material.dart';

/// ===== 算法模块 =====

class PiCalculator {
  static double calculate(int iterations) {
    double sum = 0.0;
    int sign = 1;
    for (int i = 0; i < iterations; i++) {
      sum += sign * (1.0 / (2 * i + 1));
      sign = -sign;
    }
    return 4.0 * sum;
  }
}

abstract class IPiCalculator {
  double calculatePi(int precision);
}

class LeibnizPiCalculator implements IPiCalculator {
  @override
  double calculatePi(int precision) {
    if (precision <= 0) throw ArgumentError('必须大于0');
    return PiCalculator.calculate(precision);
  }
}

/// ===== 页面 =====

class PiPage extends StatefulWidget {
  const PiPage({super.key});
  @override
  State<PiPage> createState() => _PiPageState();
}

class _PiPageState extends State<PiPage> {
  final _controller = TextEditingController();
  String _result = '';
  bool _loading = false;
  final IPiCalculator _calc = LeibnizPiCalculator();

  void _calculate() async {
    if (_loading) return;
    final input = int.tryParse(_controller.text);
    if (input == null || input <= 0) {
      setState(() => _result = '请输入正整数');
      return;
    }
    setState(() {
      _loading = true;
      _result = '计算中...';
    });
    await Future.delayed(Duration.zero);
    final pi = _calc.calculatePi(input);
    setState(() {
      _result = 'π ≈ $pi';
      _loading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('π 计算器(edge)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              enabled: !_loading,
              decoration: const InputDecoration(
                labelText: '迭代次数',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading ? null : _calculate,
              child: Text(_loading ? '计算中...' : 'Run'),
            ),
            const SizedBox(height: 8),
            // 5组快速测试
            Wrap(
              spacing: 6,
              children: [10, 100, 1000, 10000, 100000].map((n) {
                return OutlinedButton(
                  onPressed: _loading
                      ? null
                      : () {
                          _controller.text = '$n';
                          _calculate();
                        },
                  child: Text('$n'),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(_result, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

/// ===== 入口 =====

void main() {
  runApp(const MaterialApp(home: PiPage(), debugShowCheckedModeBanner: false));
  //debugShowCheckedModeBanner: false:关闭组件右上角的debug图标
}