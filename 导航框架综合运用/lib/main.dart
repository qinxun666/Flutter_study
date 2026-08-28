import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

/// ================= 路由常量 =================
class Routes {
  static const home = '/';
  static const detail = '/detail';
}

/// ================= 实体类 =================
class User {
  final int id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
      };
}

/// ================= App =================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter 综合实验',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MainShell(),
    );
  }
}

/// ================= 主骨架（底部导航） =================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final pages = const [
    HomePage(),
    AnimationPage(),
    NetworkPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '导航'),
          BottomNavigationBarItem(icon: Icon(Icons.animation), label: '动画'),
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: '网络'),
        ],
      ),
    );
  }
}

/// ================= 首页（导航 / 抽屉 / 弹窗 / 手势） =================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('首页'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showSheet(context),
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('左侧菜单')),
            ListTile(
              title: const Text('跳转详情页'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DetailPage(
                    title: '来自抽屉',
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      endDrawer: const Drawer(child: Center(child: Text('右侧菜单'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => _showDialog(context),
              child: const InkWell(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('点击弹窗（手势+水波纹）'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Listener(
              onPointerDown: (_) =>
                  ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Listener 指针事件')),
              ),
              child: const FlutterLogo(size: 80),
            ),
          ],
        ),
      ),
    );
  }

  void _showDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('AlertDialog'),
        content: const Text('支持返回键拦截'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          )
        ],
      ),
    );
  }

  void _showSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => const SizedBox(height: 200, child: Center(child: Text('BottomSheet'))),
    );
  }
}

/// ================= 动画页 =================
class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key});

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('动画')),
      body: Column(
        children: [
          // 隐式动画
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: _expanded ? 200 : 100,
            height: 100,
            color: _expanded ? Colors.blue : Colors.red,
          ),
          ElevatedButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: const Text('隐式动画'),
          ),

          // 显式动画
          ScaleTransition(
            scale: _animation,
            child: const FlutterLogo(size: 80),
          ),
          ElevatedButton(
            onPressed: () => _controller.forward(from: 0),
            child: const Text('显式动画'),
          ),

          // Hero 动画
          Hero(
            tag: 'hero',
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DetailPage(
                    title: 'Hero动画',
                    color: Colors.green,
                  ),
                ),
              ),
              child: const FlutterLogo(size: 80),
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= 网络 + JSON + 本地缓存 =================
class NetworkPage extends StatefulWidget {
  const NetworkPage({super.key});

  @override
  State<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage> {
  User? user;
  bool loading = false;

  Future<void> fetchUser() async {
    setState(() => loading = true);
    try {
      final res = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/users/1'))
          .timeout(const Duration(seconds: 5));

      final json = jsonDecode(res.body);
      final u = User.fromJson(json);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cache_user', jsonEncode(u.toJson()));

      setState(() => user = u);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('网络请求成功')),
      );
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      final cache = prefs.getString('cache_user');
      if (cache != null) {
        setState(() => user = User.fromJson(jsonDecode(cache)));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已加载本地缓存')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('网络异常: $e')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('网络')),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(user == null
                      ? '暂无数据'
                      : '${user!.name}\n${user!.email}'),
                  ElevatedButton(
                    onPressed: fetchUser,
                    child: const Text('发起网络请求'),
                  ),
                ],
              ),
      ),
    );
  }
}

/// ================= 详情页（Hero） =================
class DetailPage extends StatelessWidget {
  final String title;
  final Color color;

  const DetailPage({super.key, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('返回键拦截')),
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Hero(
            tag: 'hero',
            child: FlutterLogo(size: 150, colors: color),
          ),
        ),
      ),
    );
  }
}