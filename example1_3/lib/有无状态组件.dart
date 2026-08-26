import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());

}

class MyApp extends StatelessWidget {
//定义无状态组件（无用户交互纯展示）
//StatelessWidget表示无状态组件，创建后内部状态不变，常用于静态内容展示
//其相对简单，由build构建,代码结构只需要单个类
//要点：build返回一个widget(用override）
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
          //debugShowCheckedModeBanner: false:关闭组件右上角的debug图标
          //在materialAPP里关
      title: 'Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color.fromARGB(255, 70, 130, 150)),
      ),
      home: const MyHomePage(title: 'StatelessWidget'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  //StatefulWidget表示有状态组件，内部可变
  //需要两个类，一个继承StatefulWidget，一个继承State<第一个类的类名>
  //需要build方法（override），再将之前的骨架组件换为有状态的组件
  const MyHomePage({super.key, required this.title});
  //super.key是父类的构造函数，required表示必须传入参数
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
  //createState告诉你状态归谁管
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
//viod表示没有返回值，_counter是一个私有变量，表示计数器的值
  void _incrementCounter() {
    //incrementCounter方法用于增加计数器的值
    setState(() {
      //setState方法用于通知框架状态发生了变化，框架会调用build方法重新构建UI
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              //$表示插入一个值或变量
              style: Theme.of(context).textTheme.headlineMedium,
              //style用来控制文字的外观样式
              //eg:color fontSize fontWeight.bold(加粗)
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        //onPressed：按钮被按的时候触发的回调函数
        tooltip: 'Increment',
        //tooltip:鼠标悬停时的小提示文字
        child: const Icon(Icons.add),
      ),
    );
  }
}
