import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:'登陆界面（谷歌）',
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();

  @override
  void dispose() {
    _userCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool hasInput = _userCtrl.text.isNotEmpty && _pwdCtrl.text.isNotEmpty;
  //bool,变量类型，只能是ture，false
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        //EdgeInsets.all(24)表示四周都设置为24像素的内边距
        //内边距是指子组件与父组件之间的距离
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          //MainAxisAlignment.center表示主轴居中对齐，主轴是纵向的
          children: [
            const Text('欢迎回来', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            TextField(
              controller: _userCtrl,
              onChanged: (_) => setState(() {}), // 输入变化时刷新
              decoration: const InputDecoration(
                //decoration:用来给容器加背景、圆角、边框、阴影、渐变等视觉效果。
                labelText: '用户名',
                //labelText是输入框的提示文字，在输入框内
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pwdCtrl,
              obscureText: true,
              onChanged: (_) => setState(() {}), 
              // 输入变化时刷新
              decoration: const InputDecoration(
                labelText: '密码',
                border: OutlineInputBorder(),
                //OutlineInputBorder()表示圆角矩形边框
              ),
            ),
            const SizedBox(height: 24),
            //SizedBox：给子组件一个明确的宽高
            SizedBox(
              width: double.infinity,
              //infinity表示无限大，double.infinity表示宽度占满父组件的宽度
              height: 48,
              child: ElevatedButton(
                onPressed: hasInput
                    ? () {
                        print('登录！用户名: ${_userCtrl.text}, 密码: ${_pwdCtrl.text}');
                      }
                    : null, // null = 灰色禁用
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasInput ? Colors.blue : null,
                  foregroundColor: hasInput ? Colors.white : null,
                ),
                child: const Text('登录'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}