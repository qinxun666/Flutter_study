import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:fluttertoast/fluttertoast.dart';

// ==================== 入口 ====================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化数据库
  await DBHelper.instance.database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter 综合实验',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const MainShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==================== 数据模型 ====================
class PostItem {
  final int id;
  final String title;
  final String body;

  PostItem({required this.id, required this.title, required this.body});

  factory PostItem.fromJson(Map<String, dynamic> json) {
    return PostItem(
      id: json['id'],
      title: json['title'],
      body: json['body'],
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'body': body};
}

// ==================== 文件存储工具 ====================
class FileHelper {
  static Future<String> get _path async =>
      (await getApplicationDocumentsDirectory()).path;

  static Future<File> get _file async => File('${await _path}/cache.txt');

  static Future<void> write(String data) async {
    await (await _file).writeAsString(data);
  }

  static Future<String?> read() async {
    try {
      return await (await _file).readAsString();
    } catch (_) {
      return null;
    }
  }

  static Future<void> delete() async {
    final f = await _file;
    if (await f.exists()) await f.delete();
  }
}

// ==================== SharedPreferences 工具 ====================
class SPHelper {
  static const _kAnim = 'anim_enabled';
  static const _kNavIndex = 'nav_index';
  static const _kDialogShown = 'dialog_shown';

  static Future<void> setAnim(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kAnim, v);
  static Future<bool> getAnim() async =>
      (await SharedPreferences.getInstance()).getBool(_kAnim) ?? true;

  static Future<void> setNavIndex(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_kNavIndex, v);
  static Future<int> getNavIndex() async =>
      (await SharedPreferences.getInstance()).getInt(_kNavIndex) ?? 0;

  static Future<void> setDialogShown(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kDialogShown, v);
  static Future<bool> getDialogShown() async =>
      (await SharedPreferences.getInstance()).getBool(_kDialogShown) ?? false;

  static Future<void> clearAll() async =>
      await (await SharedPreferences.getInstance()).clear();
}

// ==================== SQLite 工具 ====================
class DBHelper {
  static final DBHelper instance = DBHelper._();
  DBHelper._();
  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = '${await getDatabasesPath()}/app.db';
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE records(
          id INTEGER PRIMARY KEY,
          title TEXT,
          body TEXT,
          timestamp TEXT
        )
      '''),
    );
  }

  Future<void> insertRecord(PostItem item) async {
    final db = await database;
    await db.insert(
      'records',
      {
        'id': item.id,
        'title': item.title,
        'body': item.body,
        'timestamp': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAllRecords() async {
    return (await database).query('records', orderBy: 'timestamp DESC');
  }

  Future<void> deleteRecord(int id) async {
    (await database).delete('records', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    (await database).delete('records');
  }
}

// ==================== 自定义 AppBar ====================
class CustomAppBar extends AppBar {
  CustomAppBar({super.key, required String title})
      : super(
          title: Text(title),
          centerTitle: true,
          elevation: 4,
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          ],
        );
}

// ==================== 主壳（底部导航 + 抽屉） ====================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final _pages = const [
    HomePage(),
    NetworkPage(),
    StoragePage(),
    AnimationPage(),
  ];

  @override
  void initState() {
    super.initState();
    _loadNavState();
  }

  Future<void> _loadNavState() async {
    final idx = await SPHelper.getNavIndex();
    setState(() => _currentIndex = idx);
  }

  Future<void> _onTabTapped(int idx) async {
    setState(() => _currentIndex = idx);
    await SPHelper.setNavIndex(idx); // 持久化导航状态
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: '综合实验 App'),
      drawer: _buildDrawer(),
      endDrawer: _buildEndDrawer(),
      body: WillPopScope(
        // 返回键拦截
        onWillPop: () async {
          if (_currentIndex != 0) {
            _onTabTapped(0);
            return false;
          }
          return true;
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: '网络'),
          BottomNavigationBarItem(icon: Icon(Icons.storage), label: '存储'),
          BottomNavigationBarItem(icon: Icon(Icons.animation), label: '动画'),
        ],
      ),
    );
  }

  Widget _buildDrawer() => Drawer(
        child: ListView(
          children: const [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.indigo),
              child: Text('左侧菜单', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            ListTile(leading: Icon(Icons.settings), title: Text('设置')),
            ListTile(leading: Icon(Icons.info), title: Text('关于')),
          ],
        ),
      );

  Widget _buildEndDrawer() => Drawer(
        child: ListView(
          children: const [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Text('右侧菜单', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            ListTile(leading: Icon(Icons.logout), title: Text('退出')),
          ],
        ),
      );
}

// ==================== 首页 ====================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('欢迎！使用底部导航切换页面', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('AlertDialog'),
                content: const Text('这是一个弹窗'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('确定')),
                ],
              ),
            ),
            child: const Text('显示 AlertDialog'),
          ),
          ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => SimpleDialog(
                title: const Text('SimpleDialog'),
                children: [
                  SimpleDialogOption(onPressed: () => Navigator.pop(context), child: const Text('选项1')),
                  SimpleDialogOption(onPressed: () => Navigator.pop(context), child: const Text('选项2')),
                ],
              ),
            ),
            child: const Text('显示 SimpleDialog'),
          ),
          ElevatedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('这是 SnackBar 消息')),
            ),
            child: const Text('显示 SnackBar'),
          ),
          ElevatedButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (_) => SizedBox(
                height: 200,
                child: Column(
                  children: const [
                    ListTile(leading: Icon(Icons.share), title: Text('分享')),
                    ListTile(leading: Icon(Icons.copy), title: Text('复制')),
                  ],
                ),
              ),
            ),
            child: const Text('底部 BottomSheet'),
          ),
        ],
      ),
    );
  }
}

// ==================== 网络页面 ====================
class NetworkPage extends StatefulWidget {
  const NetworkPage({super.key});

  @override
  State<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage> {
  List<PostItem> _posts = [];
  bool _loading = false;

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      // HTTP GET
      final res = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=10'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        final posts = data.map((e) => PostItem.fromJson(e)).toList();
        setState(() => _posts = posts);

        // 自动保存到文件
        await FileHelper.write(res.body);
        // 自动保存到 SQLite
        for (var p in posts) {
          await DBHelper.instance.insertRecord(p);
        }
        Fluttertoast.showToast(msg: '数据已缓存到本地');
      }
    } catch (e) {
      // 异常捕获 → 尝试离线读取
      final cached = await FileHelper.read();
      if (cached != null) {
        final List data = json.decode(cached);
        setState(() => _posts = data.map((e) => PostItem.fromJson(e)).toList());
        Fluttertoast.showToast(msg: '网络失败，已加载本地缓存');
      } else {
        Fluttertoast.showToast(msg: '网络异常且无缓存: $e');
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
            onPressed: _fetchData,
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('发起 HTTP GET 请求'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _posts.length,
            itemBuilder: (_, i) => Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                title: Text(_posts[i].title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(_posts[i].body, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailPage(item: _posts[i]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Hero 动画 + 路由传参
class DetailPage extends StatelessWidget {
  final PostItem item;
  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('详情')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'post_${item.id}',
              child: Material(
                child: Text(item.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            Text(item.body, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// ==================== 存储页面 ====================
class StoragePage extends StatefulWidget {
  const StoragePage({super.key});

  @override
  State<StoragePage> createState() => _StoragePageState();
}

class _StoragePageState extends State<StoragePage> {
  List<Map<String, dynamic>> _records = [];
  bool _animEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final records = await DBHelper.instance.getAllRecords();
    final anim = await SPHelper.getAnim();
    setState(() {
      _records = records;
      _animEnabled = anim;
    });
  }

  Future<void> _toggleAnim(bool v) async {
    await SPHelper.setAnim(v);
    setState(() => _animEnabled = v);
    Fluttertoast.showToast(msg: '动画开关已${v ? '开启' : '关闭'}');
  }

  Future<void> _clearSP() async {
    await SPHelper.clearAll();
    Fluttertoast.showToast(msg: 'SharedPreferences 已清空');
    _loadAll();
  }

  Future<void> _clearDB() async {
    await DBHelper.instance.clearAll();
    await FileHelper.delete();
    Fluttertoast.showToast(msg: '数据库和文件已清空');
    _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SP 配置区
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SharedPreferences 配置', style: TextStyle(fontWeight: FontWeight.bold)),
                  SwitchListTile(
                    title: const Text('动画效果'),
                    value: _animEnabled,
                    onChanged: _toggleAnim,
                  ),
                  ElevatedButton(onPressed: _clearSP, child: const Text('清空 SP')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // 文件操作区
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('文件存储', style: TextStyle(fontWeight: FontWeight.bold)),
                  ElevatedButton(
                    onPressed: () async {
                      await FileHelper.write('自定义文本 ${DateTime.now()}');
                      Fluttertoast.showToast(msg: '文本已写入文件');
                    },
                    child: const Text('写入自定义文本'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final data = await FileHelper.read();
                      Fluttertoast.showToast(msg: '读取: ${data?.substring(0, data.length > 30 ? 30 : data.length)}...');
                    },
                    child: const Text('读取文件'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // SQLite 数据展示
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('SQLite 记录', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton(onPressed: _clearDB, child: const Text('清空全部', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                  ..._records.map((r) => Dismissible(
                        key: Key(r['id'].toString()),
                        onDismissed: (_) async {
                          await DBHelper.instance.deleteRecord(r['id']);
                          _loadAll();
                        },
                        child: ListTile(
                          title: Text(r['title'] ?? '', maxLines: 1),
                          subtitle: Text(r['timestamp'] ?? ''),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 动画页面 ====================
class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key});

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _animation = Tween(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 隐式动画
          AnimatedOpacity(
            opacity: _visible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 800),
            child: Container(
              width: double.infinity,
              height: 100,
              color: Colors.indigo,
              child: const Center(child: Text('隐式动画 (AnimatedOpacity)', style: TextStyle(color: Colors.white))),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => setState(() => _visible = !_visible),
            child: Text(_visible ? '隐藏' : '显示'),
          ),
          const SizedBox(height: 24),
          // 显式动画
          FadeTransition(
            opacity: _animation,
            child: Container(
              width: double.infinity,
              height: 100,
              color: Colors.teal,
              child: const Center(child: Text('显式动画 (FadeTransition)', style: TextStyle(color: Colors.white))),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(onPressed: () => _controller.forward(), child: const Text('播放')),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () => _controller.reverse(), child: const Text('反转')),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () => _controller.reset(), child: const Text('重置')),
            ],
          ),
          const SizedBox(height: 24),
          // 手势交互
          const Text('手势区域（点击/双击/长按）', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Fluttertoast.showToast(msg: '单击'),
            onDoubleTap: () => Fluttertoast.showToast(msg: '双击'),
            onLongPress: () => Fluttertoast.showToast(msg: '长按'),
            child: Container(
              width: double.infinity,
              height: 120,
              color: Colors.amber.shade200,
              child: const Center(child: Text('手势交互区域')),
            ),
          ),
          const SizedBox(height: 24),
          // Listener 底层指针
          const Text('Listener 指针监听', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Listener(
            onPointerDown: (e) => Fluttertoast.showToast(msg: '按下: ${e.position}'),
            onPointerMove: (e) {},
            onPointerUp: (e) => Fluttertoast.showToast(msg: '抬起'),
            child: Container(
              width: double.infinity,
              height: 80,
              color: Colors.purple.shade100,
              child: const Center(child: Text('指针监听区域')),
            ),
          ),
        ],
      ),
    );
  }
}