#!/usr/bin/env dart
// 一次性迁移脚本：把旧的 Dart 常量数据 (posts.dart / posts_content.dart)
// 还原成 assets/data 下的真实数据文件：
//   - assets/data/posts.json          文章元数据（含 content 文件引用）
//   - assets/data/posts/<slug>.md     Markdown 正文
//
// 用法（在项目根目录）：dart run tool/migrate_to_assets.dart
// 原始 Markdown 源文件已不在本机，所以从现存常量反向还原；内容逐字保留。
import 'dart:convert';
import 'dart:io';

import 'package:zph_project/data/posts.dart';
import 'package:zph_project/data/posts_content.dart';

/// 把 Dart 源码里的字面量还原为真实字符串。
/// posts_content.dart 的生成逻辑转义了 \\、\$、\' 和换行 \n。
String _unescape(String value) {
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final ch = value[i];
    if (ch != r'\' || i + 1 >= value.length) {
      buffer.write(ch);
      continue;
    }
    final next = value[++i];
    switch (next) {
      case 'n':
        buffer.write('\n');
      case 'r':
        buffer.write('\r');
      case 't':
        buffer.write('\t');
      case r'\':
        buffer.write(r'\');
      case r'$':
        buffer.write(r'$');
      case "'":
        buffer.write("'");
      default:
        // 未知转义：原样保留反斜杠和字符，避免丢信息。
        buffer.write(r'\');
        buffer.write(next);
    }
  }
  return buffer.toString();
}

void main() {
  final postsDir = Directory('assets/data/posts');
  postsDir.createSync(recursive: true);

  var written = 0;
  final entries = <Map<String, dynamic>>[];

  for (final post in samplePosts) {
    final slug = postSlugs[post.title];
    final content = slug != null ? postContents[slug] : null;

    if (content != null) {
      final text = _unescape(content);
      File('${postsDir.path}/$slug.md').writeAsStringSync(text);
      written++;
    }

    entries.add({
      'slug': slug,
      'title': post.title,
      'createdAt': post.createdAt.toIso8601String(),
      if (post.updatedAt != null) 'updatedAt': post.updatedAt!.toIso8601String(),
      'likes': post.likes,
      'reads': post.reads,
      'category': post.category,
      'tags': post.tags,
      'content': slug != null ? 'posts/$slug.md' : null,
    });
  }

  final json = JsonEncoder.withIndent('  ').convert(entries);
  File('assets/data/posts.json').writeAsStringSync('$json\n');

  stdout.writeln('已迁移 ${entries.length} 篇文章元数据、$written 个 Markdown 文件到 assets/data/');
}