import 'package:flutter/material.dart' hide NavigationBar;
import 'package:flutter_markdown/flutter_markdown.dart';
import '../data/posts.dart';
import '../data/posts_content.dart';
import '../models/post.dart';
import '../widgets/navigation_bar.dart';

/// 文章页：正文来自原项目的 Markdown（构建期生成到 posts_content.dart），
/// “喜欢/打赏”按钮保留原交互（点赞弹提示）。
class PostScreen extends StatelessWidget {
  final String title;

  const PostScreen({super.key, required this.title});

  /// 按标题取正文；没有匹配到时回退为提示文案。
  static String _contentFor(String title) {
    final slug = postSlugs[title];
    if (slug != null && postContents.containsKey(slug)) {
      return postContents[slug]!;
    }
    return '# $title\n\n> 未找到这篇文章的正文内容。';
  }

  @override
  Widget build(BuildContext context) {
    final content = _contentFor(title);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    // 按标题找回文章元数据(分类、tag);列表里没有时回退为空 Post。
    final Post post = samplePosts.firstWhere(
      (p) => p.title == title,
      orElse: () => Post(title: title, createdAt: DateTime.now()),
    );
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
              // ListView 占满全宽,滚动条贴屏幕右缘;宽度约束放在内容层。
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isWide ? 900 : double.infinity),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextButton.icon(
                                  onPressed: () => Navigator.of(context).maybePop(),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFFF2C14E),
                                    backgroundColor: const Color(0xB32C2F33),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                                  label: const Text('返回',
                                      style: TextStyle(
                                          fontSize: 18, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xB32C2F33),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                                offset: Offset(0, 1),
                                                blurRadius: 3,
                                                color: Colors.black54),
                                          ]),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // 文章元信息:分类(金底) + tag 灰底 chips
                          if (post.tags.isNotEmpty || post.category.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Chip(
                                  label: Text(post.category,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF202225))),
                                  backgroundColor: const Color(0xFFF2C14E),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                ...post.tags.map((tag) => Chip(
                                      label: Text(tag,
                                          style: const TextStyle(
                                              fontSize: 12, color: Colors.white70)),
                                      backgroundColor: const Color(0x663A3D42),
                                      side: const BorderSide(color: Colors.white24),
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    )),
                              ],
                            ),
                          const SizedBox(height: 24),
                          Card(
                            color: const Color(0xE62C2F33),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              // SelectionArea 让正文支持鼠标选中复制(Web/桌面端)
                              child: SelectionArea(
                                child: MarkdownBody(
                                data: content,
                                styleSheet: MarkdownStyleSheet(
                                  p: const TextStyle(color: Color(0xF0FFFFFF), fontSize: 15, height: 1.7),
                                  h1: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                                  h2: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                  h3: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  // 正文中的代码片段:柔和的青色,不再用亮金色
                                  code: const TextStyle(
                                      color: Color(0xFF9CDCFE), fontFamily: 'monospace', fontSize: 14),
                                  // 代码块:深色底 + 浅色代码,护眼易读
                                  codeblockDecoration: BoxDecoration(
                                    color: const Color(0xFF1E2124),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  codeblockPadding: const EdgeInsets.all(16),
                                  // 引用块:左侧金色竖线 + 半透明底,白字提高对比
                                  blockquote: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 15, height: 1.6),
                                  blockquoteDecoration: BoxDecoration(
                                    color: const Color(0x2A2C2F33),
                                    border: const Border(
                                      left: BorderSide(color: Color(0xFFF2C14E), width: 4),
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  blockquotePadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  horizontalRuleDecoration: const BoxDecoration(
                                    border: Border(top: BorderSide(color: Colors.white24)),
                                  ),
                                  listBullet: const TextStyle(color: Color(0xF0FFFFFF), fontSize: 15),
                                ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('谢谢你的喜欢~')),
                                  );
                                },
                                icon: const Icon(Icons.favorite_border),
                                label: const Text('喜欢'),
                              ),
                              const SizedBox(width: 24),
                              OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('打赏功能待实现')),
                                  );
                                },
                                icon: const Icon(Icons.attach_money),
                                label: const Text('打赏'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 64),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
