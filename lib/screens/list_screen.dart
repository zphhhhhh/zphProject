import 'package:flutter/material.dart' hide NavigationBar;
import '../data/post_repository.dart';
import '../models/post.dart';
import '../widgets/navigation_bar.dart' show NavigationBar, StatusBarSpacer;

/// 列表页：全平台自适应，宽屏时两列/三列网格，手机单列。
/// 数据从 [PostRepository] 异步加载，加载失败时提供重试。
class ListScreen extends StatefulWidget {
  final PostRepository repository;

  const ListScreen({super.key, required this.repository});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  Future<List<PostEntry>>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.loadPosts();
  }

  void _retry() {
    // 仓库会缓存成功的结果，失败时重新 try 一次即可。
    setState(() => _future = widget.repository.loadPosts());
  }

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
            const StatusBarSpacer(),
            const NavigationBar(),
            Expanded(
              child: SafeArea(
                top: false,
                child: FutureBuilder<List<PostEntry>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return _ErrorState(
                        message: '加载文章列表失败：${snapshot.error}',
                        onRetry: _retry,
                      );
                    }
                    final posts = snapshot.data ?? const <PostEntry>[];
                    if (posts.isEmpty) {
                      return const Center(child: Text('暂时没有文章'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      itemCount: (posts.length / columns).ceil(),
                      itemBuilder: (context, row) {
                        // 注意不能用 CrossAxisAlignment.stretch：ListView 的垂直约束
                        // 是无限的，stretch 需要有限高度会直接抛异常。卡片用自然高度。
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(columns, (col) {
                            final index = row * columns + col;
                            if (index >= posts.length) {
                              return const Expanded(child: SizedBox.shrink());
                            }
                            return Expanded(
                                child: _PostCard(post: posts[index].post));
                          }),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 40),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('重试')),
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
