import 'package:flutter/material.dart';

// ============================================================
// 1. 入口
// ============================================================
void main() => runApp(const MyApp());

// ============================================================
// 2. 根组件
// ============================================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter 导航框架 Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 32, 30, 64),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ============================================================
// 3. 抽屉组件（左右复用）
// ============================================================
enum DrawerType { left, right }
//Drawer本质是一个带阴影的半模态的面板容器，搭配Scaffold
//drawer左边缘右划(主导航菜单)，endDrawer右边缘左滑（辅助菜单）

class AppDrawer extends StatelessWidget {
  final DrawerType drawerType;
  const AppDrawer({super.key, required this.drawerType});

  @override
  Widget build(BuildContext context) {
    final isLeft = drawerType == DrawerType.left;
    return Drawer(
      child: ListView(
        //ListView:可滑动的线性布局（默认垂直主轴），支持懒加载（viewport）
        //懒加载：滚动到可视区域才请求支援
        padding: EdgeInsets.zero,
        //EdgeInsets是给组件加上相应像素的内边距（里边缘的距离）
        //symmetric(对称的)，only单独指定，fromLTRB(指定上下左右)
        //horizontal水平，vertical垂直
        children: [
          // 抽屉头部
          DrawerHeader(
// Drawer 顶部的用户信息展示区——头像、名字、邮箱、背景色，那个东西。
            decoration: BoxDecoration(
              //decoration背景装饰
              color: isLeft ? const Color.fromARGB(255, 55, 64, 71) : const Color.fromARGB(255, 68, 75, 68),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  //CircleAvatar：专属圆形用户头像
                  radius: 30,
                  //radius：半径
                  backgroundColor: Color.fromARGB(255, 129, 128, 134),
                  child: Icon(Icons.person, size: 36, color: Color.fromARGB(255, 3, 20, 33)),
                ),
                const SizedBox(height: 12),
                Text(
                  isLeft ? '左侧菜单' : '右侧菜单',
                  style: const TextStyle(color: Color.fromARGB(255, 222, 207, 207), fontSize: 18),
                ),
                //TextStyle：控制文字样式的类
                Text(
                  isLeft ? 'Left Drawer' : 'End Drawer',
                  style: const TextStyle(color: Color.fromARGB(179, 173, 155, 155), fontSize: 13),
                ),
              ],
            ),
          ),

          // 菜单项 —— 点击跳转详情页并自动关闭抽屉
          ListTile(
            selected: false,
            leading: const Icon(Icons.info),
            title: const Text('关于页面'),
            onTap: () {
              Navigator.pop(context); // 自动关闭抽屉
              //Navigator负责将页面弹出与推出
              Navigator.push(
                //push打开新页面
                context,
                MaterialPageRoute(
  //MaterialPageRoute：带material风格转场的动画页面路由
  //路由：根据URL（网址）决定显示哪个页面，或运行函数
                  builder: (context) => DetailPage(
  //DetailPage：及具体对象的详细页
                    title: isLeft ? '关于' : '关于',
                    message: '你从${isLeft ? "左侧" : "右侧"}抽屉进入了详情页',
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('设置页面'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(
                    title: '设置',
                    message: '这是设置页面捏',
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.feedback),
            title: const Text('反馈'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(
                    title: '反馈',
                    message: '感谢你的反馈！',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 4. 首页内部 —— TabBar + TabBarView 顶部标签导航
// ============================================================
class _TabHomeContent extends StatefulWidget {
  const _TabHomeContent();

  @override
  State<_TabHomeContent> createState() => _TabHomeContentState();
}

class _TabHomeContentState extends State<_TabHomeContent>
    with SingleTickerProviderStateMixin {
  // TabController 控制标签与页面联动
  //Controller控制器
  late TabController _tabController;
//late我先声明一个变量但先不初始化赋值
//正常需要即刻赋值
  final List<String> _tabs = const ['推荐', '热门', '最新'];
//List<String>字符串列表，<>为泛型语法，不加的话啥都可以塞
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose(); // 释放资源
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
  //Column将子组件垂直排列
      children: [
        // 顶部标签栏
        TabBar(
          //TabBar顶部一排可滑动的标签
          controller: _tabController,
          labelColor: Colors.blue,
          //labelColor：被选中时的颜色
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
  //Tab被选中时，导航栏底部提示条的颜色
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
        // 标签对应页面（支持左右滑动切换）
        Expanded(
          //Expanded撑满剩余空间的布局组件
          //必须用在Row Column 或 Flex中
          child: TabBarView(
            controller: _tabController,
            children: const [
              Center(child: Text('📌 推荐内容', style: TextStyle(fontSize: 18))),
              Center(child: Text('🔥 热门内容', style: TextStyle(fontSize: 18))),
              Center(child: Text('🆕 最新内容', style: TextStyle(fontSize: 18))),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// 5. 探索页（一级页面）
// ============================================================
class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.explore, size: 64, color: Colors.orange),
          const SizedBox(height: 16),
          const Text('探索页面', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 24),
          // Navigator 跳转 + 数据传递
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DetailPage(
                    title: '探索详情',
                    message: '你从探索页面跳转过来，这是传递的数据 🎈',
                  ),
                ),
              );
            },
            child: const Text('进入详情页'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 6. 个人页（一级页面）
// ============================================================
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: Colors.blue,
            child: Icon(Icons.person, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text('个人中心', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          const Text('滑动边缘试试打开左右抽屉 👈👉', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

// ============================================================
// 7. 详情页 —— 接收 Navigator 传递的数据
// ============================================================
class DetailPage extends StatelessWidget {
  final String title;
  final String message;

  const DetailPage({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 72, color: Colors.green),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context), // 返回上一页
                child: const Text('返回'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// 8. 主框架页 —— Scaffold + BottomNav + Drawer + endDrawer
// ============================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 底部导航当前选中索引
  int _currentIndex = 0;
  //currentIndex用来选择第几个（常用于底部导航栏）

  // 一级页面列表（与底部导航一一对应）
  final List<Widget> _pages = const [
    _TabHomeContent(),   // 首页 → 内含 TabBar + TabBarView
    ExplorePage(),       // 探索页
    ProfilePage(),       // 个人页
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ---------- AppBar ----------
      appBar: AppBar(
        title: const Text('Flutter 导航框架'),
        backgroundColor: Colors.blue,
        foregroundColor: const Color.fromARGB(255, 201, 201, 208),
        // 右侧按钮演示 Navigator 跳转
        actions: [
          IconButton(
            //默认透明的按钮只显示图标
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DetailPage(
                    title: 'App 信息',
                    message: '这是一个 Flutter 导航框架 Demo\n所有导航组件已集成 ✅',
                  ),
                ),
              );
            },
          ),
        ],
      ),

      // ---------- 左侧抽屉（左边缘侧滑呼出） ----------
      drawer: const AppDrawer(drawerType: DrawerType.left),

      // ---------- 右侧抽屉（右边缘侧滑呼出） ----------
      endDrawer: const AppDrawer(drawerType: DrawerType.right),

      // ---------- 主体内容 ----------
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // ---------- 底部导航栏 ----------
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: '探索'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
      ),
    );
  }
}