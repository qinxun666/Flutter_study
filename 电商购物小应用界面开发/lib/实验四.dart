import 'package:flutter/material.dart';

void main() {
  runApp(const BlueEShopApp());
}

/// 蓝色主题电商应用
class BlueEShopApp extends StatelessWidget {
  const BlueEShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blue E-Shop',
      theme: ThemeData(
        //primarySwatch​ 是"品牌色板"（一整套深浅变化的颜色）
        //scaffoldBackgroundColor​ 是 Scaffold这个具体组件的背景色。
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 24, 18, 56),
        ),
      ),
      home: const ProductGridPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 商品网格主页
class ProductGridPage extends StatelessWidget {
  const ProductGridPage({super.key});
//final表示内容只赋值一次但可变，const表示内容不可变
  final List<Map<String, String>> products = const [
    {'name': '蓝牙耳机', 'price': '¥199', 'image': 'https://ibb.co/LXK5r4QW'},
    {'name': '智能手表', 'price': '¥899', 'image': 'https://picsum.photos/200?2'},
    {'name': '移动电源', 'price': '¥129', 'image': 'https://picsum.photos/200?3'},
    {'name': '机械键盘', 'price': '¥459', 'image': 'https://picsum.photos/200?4'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 126, 127, 129),
      appBar: AppBar(title: const Text('Blue E-Shop'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      //constraints父盒子给子盒子一个规定的范围子盒子无法超出范围
      //Container则不设宽高可穿透父盒子
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              //GridView为二维网格布局+滚动的组件
              //要靠gridDelegate来指定网格的布局方式
              crossAxisCount: 2,
              //交叉轴数列（滚动时横向几列）
              mainAxisSpacing: 12,
              //主轴列间距（滚动时纵向间距）
              crossAxisSpacing: 12,
              //每格最大的宽度
              childAspectRatio: 0.75,
              //格子的宽高比（宽/高）
            ),
            itemBuilder: (context, index) {
              //itemBuilder是列表/网格类组件，决定第index个位置是啥
              //context是Widget在树的身份证，index是当前item的索引
              final product = products[index];
              return ProductCard(product: product);
            },
          ),
        ),
      ),
    );
  }
}

/// 商品卡片组件
class ProductCard extends StatelessWidget {
  final Map<String, String> product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              product['image']!,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(product['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(product['price']!, style: const TextStyle(color: Color.fromARGB(255, 25, 40, 52))),
          ),
        ],
      ),
    );
  }
}