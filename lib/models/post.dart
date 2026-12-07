/// 文章元数据（对应 assets/data/posts.json 中的一条记录）。
class Post {
  /// 稳定标识，用于关联 Markdown 正文文件。
  final String slug;
  final String title;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int likes;
  final int reads;
  final String category;
  final List<String> tags;

  const Post({
    this.slug = '',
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
