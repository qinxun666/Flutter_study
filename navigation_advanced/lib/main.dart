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
// 3. 抽屉组件（左右复用）—— 原有代码，完整保留
// ============================================================
enum DrawerType { left, right }
//enum：枚举，此处表示分别定义两个DrawerType
class AppDrawer extends StatelessWidget {
  final DrawerType drawerType;
  const AppDrawer({super.key, required this.drawerType});

  @override
  Widget build(BuildContext context) {
    final isLeft = drawerType == DrawerType.left;
    return Drawer(
      child: ListView(
        //滚动列表
        padding: EdgeInsets.zero,
        //内边距
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: isLeft
                  ? const Color.fromARGB(255, 55, 64, 71)
                  : const Color.fromARGB(255, 68, 75, 68),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color.fromARGB(255, 129, 128, 134),
                  child: Icon(Icons.person, size: 36, color: Color.fromARGB(255, 3, 20, 33)),
                ),
                const SizedBox(height: 12),
                Text(
                  isLeft ? '左侧菜单' : '右侧菜单',
                  style: const TextStyle(color: Color.fromARGB(255, 222, 207, 207), fontSize: 18),
                ),
                Text(
                  isLeft ? 'Left Drawer' : 'End Drawer',
                  style: const TextStyle(color: Color.fromARGB(179, 173, 155, 155), fontSize: 13),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('关于页面'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(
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
// 4. 首页内部 —— TabBar + TabBarView 顶部标签导航（原有，完整保留）
// ============================================================
class _TabHomeContent extends StatefulWidget {
  const _TabHomeContent();

  @override
  State<_TabHomeContent> createState() => _TabHomeContentState();
}

class _TabHomeContentState extends State<_TabHomeContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = const ['推荐', '热门', '最新'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
        Expanded(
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
// 5. 探索页（原有，完整保留）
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
// 6. 个人页（原有，完整保留）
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
// 7. 详情页 —— 接收 Navigator 传递的数据（原有，完整保留）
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
                onPressed: () => Navigator.pop(context),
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
// 8. 【新增】对话框与弹窗交互页面 —— 满足要求③
//    包含 AlertDialog、SimpleDialog、BottomSheet、SnackBar
// ============================================================
class _DialogDemoPage extends StatelessWidget {
  const _DialogDemoPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ---- AlertDialog：操作确认 ----
            ElevatedButton.icon(
              icon: const Icon(Icons.warning),
              label: const Text('AlertDialog 退出确认'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('确认退出？'),
                    content: const Text('你确定要离开当前页面吗？'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('取消'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        child: const Text('确认'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // ---- SimpleDialog：选项选择 ----
            ElevatedButton.icon(
              icon: const Icon(Icons.list),
              label: const Text('SimpleDialog 模式选择'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => SimpleDialog(
                    title: const Text('请选择功能模式'),
                    children: [
                      SimpleDialogOption(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('已选择：普通模式')),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('🟢 普通模式'),
                        ),
                      ),
                      SimpleDialogOption(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('已选择：开发者模式')),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('🔵 开发者模式'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // ---- BottomSheet：底部菜单 ----
            ElevatedButton.icon(
              icon: const Icon(Icons.expand_less),
              label: const Text('BottomSheet 底部菜单'),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (ctx) => SizedBox(
                    height: 180,
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        const Text('底部菜单', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        ListTile(
                          leading: const Icon(Icons.share),
                          title: const Text('分享'),
                          onTap: () {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('分享功能触发')),
                            );
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.copy),
                          title: const Text('复制链接'),
                          onTap: () {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('链接已复制')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // ---- SnackBar 直接触发 ----
            ElevatedButton.icon(
              icon: const Icon(Icons.message),
              label: const Text('SnackBar 消息提示'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('这是一条 SnackBar 消息 ✅')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 9. 【新增】手势与事件监听页面 —— 满足要求④
//    包含 GestureDetector、InkWell、FocusNode、WillPopScope
// ============================================================
class _GestureDemoPage extends StatefulWidget {
  const _GestureDemoPage();

  @override
  State<_GestureDemoPage> createState() => _GestureDemoPageState();
}

class _GestureDemoPageState extends State<_GestureDemoPage> {
  // 手势状态变量
  bool _tapPressed = false;
  double _boxSize = 100;
  Offset _dragOffset = Offset.zero;

  // FocusNode 焦点管理
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // WillPopScope 拦截系统返回键
    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('确认返回？'),
            content: const Text('返回将离开手势演示页，确认吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('确认'),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('手势演示区', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // ---- GestureDetector：点击 + 长按 + 拖拽 ----
            GestureDetector(
              onTap: () => setState(() => _tapPressed = !_tapPressed),
              onLongPress: () => setState(() => _boxSize = _boxSize == 100 ? 150 : 100),
              onPanUpdate: (details) => setState(() => _dragOffset += details.delta),
              child: Transform.translate(
                offset: _dragOffset,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _boxSize,
                  height: _boxSize,
                  decoration: BoxDecoration(
                    color: _tapPressed ? Colors.red : Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('点我/长按/拖拽', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text('触摸反馈（InkWell 水波纹）', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 12),

            // ---- InkWell 水波纹反馈 ----
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('水波纹点击反馈 ✅')),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('点击我（水波纹）'),
                ),
              ),
            ),
            const SizedBox(height: 32),

            const Text('焦点管理（FocusNode）', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 12),

            // ---- FocusNode 焦点控制 ----
            TextField(
              focusNode: _focusNode,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: '点击输入框获取焦点',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _focusNode.requestFocus(),
                  child: const Text('获取焦点'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _focusNode.unfocus(),
                  child: const Text('失去焦点'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('💡 按系统返回键会弹窗确认', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 10. 主框架页 —— Scaffold + BottomNav + Drawer + AppBar 定制
//      满足要求②：AppBar 个性化定制
// ============================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  // 页面控制器 —— 用于底部导航与 PageView 联动
  late PageController _pageController;

  // 三个一级页面：原有 Tab 首页 + 对话框页 + 手势页
  final List<Widget> _pages = const [
    _TabHomeContent(),     // 首页 → 内含 TabBar + TabBarView
    _DialogDemoPage(),     // 对话框与弹窗演示
    _GestureDemoPage(),    // 手势与事件监听演示
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ---------- AppBar 定制（要求②）----------
      appBar: AppBar(
        // 左侧菜单按钮 —— 手动打开左侧抽屉
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: const Text('Flutter 导航框架'),
        // 自定义标题样式
        titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        // 渐变背景装饰
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Color.fromARGB(255, 50, 100, 180)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 4, // 阴影深度
        // 右侧功能图标
        actions: [
          // 搜索图标
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('搜索功能（演示）')),
              );
            },
          ),
          // 原有 info 按钮 —— Navigator 跳转
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DetailPage(
                    title: 'App 信息',
                    message: '这是一个 Flutter 导航框架 Demo\n所有导航组件已集成 ✅\n新增：弹窗、手势、焦点、返回拦截',
                  ),
                ),
              );
            },
          ),
          // 更多菜单
          PopupMenuButton<String>(
            onSelected: (value) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('选择了：$value')),
              );
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(value: '设置', child: Text('设置')),
              PopupMenuItem<String>(value: '关于', child: Text('关于')),
              PopupMenuItem<String>(value: '退出', child: Text('退出')),
            ],
          ),
        ],
      ),

      // ---------- 左侧抽屉（左边缘侧滑呼出） ----------
      drawer: const AppDrawer(drawerType: DrawerType.left),

      // ---------- 右侧抽屉（右边缘侧滑呼出） ----------
      endDrawer: const AppDrawer(drawerType: DrawerType.right),

      // ---------- 主体内容 —— PageView 支持左右滑动切换 ----------
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        children: _pages,
      ),

      // ---------- 底部导航栏 ----------
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: '弹窗'),
          BottomNavigationBarItem(icon: Icon(Icons.gesture), label: '手势'),
        ],
      ),
    );
  }
}