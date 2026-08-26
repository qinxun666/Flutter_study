import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
  //runApp函数为flutter内部提供的一个函数
  //widget为部件（UI，页面构成）
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    //materialApp是一个widget，提供了Material Design风格的应用程序
    return MaterialApp(
      title: 'banana',
      theme: ThemeData(
          useMaterial3: false,
          brightness: Brightness.light,
          primaryColor: Colors.blueGrey,
          scaffoldBackgroundColor: Color(0xFFF2F2F7),
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            ),
      ),
      
      home: const MyHomePage(title: 'Hello World'),
      //home属性是MaterialApp的一个属性，表示应用程序的主页
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //scaffold组件，构建页面的核心布局的组件
        //appbar组件，构建页面的顶部导航栏的组件
        //只有顶部导航栏有固定高度，底部和中间部分的高度会互抢或自适应
        //body组件，构建页面的主体内容的组件
        //bottomNavigationBar组件，构建页面的底部导航栏的组件
        //backgroundColor属性，设置appbar的背景颜色
        //floatingActionButton属性，设置页面的悬浮按钮
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          //mainAxisAlignment属性，设置子组对齐方式
          //container方便加背景色，边距，padding，圆角等
          //center表示子组在主轴方向上居中对齐
          //column表示垂直，row表示水平
          children: [
            const Text('You have hello the world this many times:'),
            Text(
              '$_counter',
              //Dart 的字符串插值写法，等价于 _counter.toString()
              style: Theme.of(context).textTheme.headlineMedium,
              //headlineMedium标题
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Hi',
        child: const Icon(Icons.add_card_rounded),
      ),
    );
  }
}
