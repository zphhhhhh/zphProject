import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/post.dart';

/// 一条文章数据：元数据 + 正文文件引用。
/// 对应 assets/data/posts.json 里的一个对象。
class PostEntry {
  final Post post;
  final String slug;
  /// 相对于 assets/data 的正文路径，null 表示没有正文（如 test1 占位条目）。
  final String? contentPath;

  const PostEntry({
    required this.post,
    required this.slug,
    this.contentPath,
  });

  PostEntry copyWith({Post? post}) => PostEntry(
        post: post ?? this.post,
        slug: slug,
        contentPath: contentPath,
      );
}

/// 应用的数据访问层。
///
/// 当前实现从 assets/data 读取真实数据文件（JSON + Markdown）：
///   - posts.json     文章元数据与正文路径
///   - posts/<slug>.md   Markdown 正文
///
/// 列表和正文都是异步读取并缓存到内存，页面只依赖此类，
/// 以后换成远程 API / CMS 时只需替换本文件，UI 无需改动。
class PostRepository {
  PostRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  List<PostEntry>? _entries;
  final Map<String, String> _contentCache = {};

  /// 加载全部文章元数据（按 JSON 中的顺序，即原来的时间倒序）。
  Future<List<PostEntry>> loadPosts() async {
    final cached = _entries;
    if (cached != null) return cached;

    final raw = await _bundle.loadString('assets/data/posts.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    final entries = decoded.map(_parseEntry).toList(growable: false);
    _entries = entries;
    return entries;
  }

  /// 按标题读取 Markdown 正文。找不到正文时返回 null。
  Future<String?> loadContent(String title) async {
    final entries = await loadPosts();
    final entry = entries.cast<PostEntry?>().firstWhere(
          (e) => e?.post.title == title,
          orElse: () => null,
        );
    if (entry == null || entry.contentPath == null) return null;

    final path = 'assets/data/${entry.contentPath}';
    final cached = _contentCache[path];
    if (cached != null) return cached;

    final raw = await _bundle.loadString(path);
    // 部分老文章正文里用了 HTML <img> 标签,flutter_markdown 不渲染 HTML,
    // 统一转成标准 Markdown 图片语法再交给 MarkdownBody。
    final content = _normalizeMarkdown(raw);
    _contentCache[path] = content;
    return content;
  }

  /// 按标题查一条文章元数据；不存在返回 null。
  Future<PostEntry?> findByTitle(String title) async {
    final entries = await loadPosts();
    for (final entry in entries) {
      if (entry.post.title == title) return entry;
    }
    return null;
  }

  /// 把正文里残留的 HTML <img> 标签转成 Markdown 图片语法。
  static final RegExp _htmlImg = RegExp(
    r"""<img\s[^>]*?src\s*=\s*["']?([^"' >]+)["']?[^>]*>""",
    caseSensitive: false,
  );

  String _normalizeMarkdown(String raw) {
    return raw.replaceAllMapped(_htmlImg, (m) {
      final src = m.group(1)!;
      return '![]($src)';
    });
  }

  PostEntry _parseEntry(dynamic raw) {
    final map = raw as Map<String, dynamic>;
    final tags = (map['tags'] as List<dynamic>? ?? [])
        .map((t) => t.toString())
        .toList(growable: false);
    final post = Post(
      slug: map['slug'] as String? ?? '',
      title: map['title'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
      likes: map['likes'] as int? ?? 0,
      reads: map['reads'] as int? ?? 0,
      category: map['category'] as String? ?? '工作',
      tags: tags,
    );
    return PostEntry(
      post: post,
      slug: map['slug'] as String? ?? '',
      contentPath: map['content'] as String?,
    );
  }
}
