import 'package:flutter/material.dart' hide NavigationBar;
import '../models/post.dart';
import '../widgets/navigation_bar.dart';

/// 列表页：全平台自适应，宽屏时两列/三列网格，手机单列。
class ListScreen extends StatelessWidget {
  final List<Post> posts;

  const ListScreen({super.key, required this.posts});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1200 ? 3 : (width >= 700 ? 2 : 1);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        child: Column(
          children: [
            const NavigationBar(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 24),
              itemCount: (posts.length / columns).ceil(),
              itemBuilder: (context, row) {
                // 注意不能用 CrossAxisAlignment.stretch：ListView 的垂直约束
                // 是无限的，stretch 需要有限高度会直接抛异常。卡片用自然高度。
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(columns, (col) {
                    final index = row * columns + col;
                    if (index >= posts.length) return const Expanded(child: SizedBox.shrink());
                    return Expanded(child: _PostCard(post: posts[index]));
                  }),
                );
              },
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Post post;

  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xB32C2F33),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.of(context).pushNamed('/posts', arguments: post.title),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                children: [
                  ...post.tags.map((tag) => Chip(
                        label: Text(tag, style: const TextStyle(fontSize: 11, color: Colors.white70)),
                        backgroundColor: const Color(0x663A3D42),
                        side: const BorderSide(color: Colors.white24),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      )),
                  Chip(
                    label: Text(post.category,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF202225))),
                    backgroundColor: const Color(0xFFF2C14E),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('· 创建于：${post.formattedCreatedAt}',
                  style: const TextStyle(fontSize: 12, color: Colors.white54)),
              const SizedBox(height: 6),
              Text(post.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.favorite_border, size: 14, color: Colors.white54),
                  const SizedBox(width: 4),
                  Text('${post.likes} 喜欢', style: const TextStyle(fontSize: 12, color: Colors.white54)),
                  const SizedBox(width: 16),
                  const Icon(Icons.visibility_outlined, size: 14, color: Colors.white54),
                  const SizedBox(width: 4),
                  Text('${post.reads} 阅读', style: const TextStyle(fontSize: 12, color: Colors.white54)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
