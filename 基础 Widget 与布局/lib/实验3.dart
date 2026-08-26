import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          //EdgeInsets.all(24)表示四周都设置为24像素的内边距
          //内边距是指子组件与父组件之间的距离
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            //MainAxisAlignment.center表示主轴居中对齐，主轴是纵向的
            children: const [
              Text('欢迎回来', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(height: 32),
              TextField(
                decoration: InputDecoration(
                  //decoration:用来给容器加背景、圆角、边框、阴影、渐变等视觉效果。
                  labelText: '用户名',
                  //labelText是输入框的提示文字，在输入框内
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                obscureText: true,
                //obscureText: true表示密码模式，会被隐藏
                decoration: InputDecoration(
                  labelText: '密码',
                  border: OutlineInputBorder(),
                  //OutlineInputBorder()表示圆角矩形边框
                ),
              ),
              SizedBox(height: 24),
              //SizedBox：给子组件一个明确的宽高
              SizedBox(
                width: double.infinity,
    //infinity表示无限大，double.infinity表示宽度占满父组件的宽度
                height: 48,
                child: ElevatedButton(
                  onPressed: null, // 先不接逻辑
                  child: Text('登录'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}