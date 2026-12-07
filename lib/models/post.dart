/// 文章元数据（对应原 JS 项目中的 postslist 表 / Markdown front-matter）
class Post {
  final String title;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int likes;
  final int reads;
  final String category;
  final List<String> tags;

  const Post({
    required this.title,
    required this.createdAt,
    this.updatedAt,
    this.likes = 0,
    this.reads = 0,
    this.category = '工作',
    this.tags = const [],
  });

  String get formattedCreatedAt =>
      '${createdAt.year}年 ${createdAt.month}月 ${createdAt.day}号 ${createdAt.hour}时';
}
