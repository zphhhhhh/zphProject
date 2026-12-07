#!/usr/bin/env dart
// 构建期脚本:把原项目的 Markdown 文章转换为 lib/data/posts_content.dart 常量。
//
// 用法: dart run tool/generate_posts_content.dart <原项目 static 目录> <输出文件>
//
// - 每篇文章生成一个 slug(拼音式不可用,故用 p1..pN 稳定序号 + 标题映射)
// - 相对图片引用 (../../images/imgs/...) 改写为 assets 路径
// - 生成 (title, slug, content) 列表,由 posts.dart 通过标题关联
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final srcDir = Directory(args[0]);
  final outFile = File(args[1]);
  if (!srcDir.existsSync()) {
    stderr.writeln('源目录不存在: ${args[0]}');
    exit(1);
  }

  final files = srcDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.md'))
      // test1.md 是原项目残留的测试碎片(内容是 iOS-认识锁 的片段),
      // 且与正式文章重复,不生成。
      .where((f) => !f.uri.pathSegments.last.startsWith('test'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final buffer = StringBuffer()
    ..writeln('// 由 tool/generate_posts_content.dart 自动生成,请勿手改。')
    ..writeln('// 数据来源:原项目 WorkSpace/templates/static/*.md')
    ..writeln('// 每篇正文按标题与 samplePosts 关联。')
    ..writeln('library;')
    ..writeln()
    ..writeln('/// slug -> Markdown 正文')
    ..writeln('const Map<String, String> postContents = {');

  for (var i = 0; i < files.length; i++) {
    final file = files[i];
    final raw = file.readAsStringSync();
    // 去掉 BOM,统一换行
    var content = raw.replaceFirst('﻿', '').replaceAll('\r\n', '\n');
    // 剥离开头的元信息行(date:/pid:/tag:,原后端模板注入,不属于正文)
    content = _stripMetaLines(content);
    // 相对图片路径改写为 assets 路径
    content = content.replaceAll('../../images/imgs/', '/assets/article_imgs/');
    // Dart 长字符串:转义反斜杠、美元符、单引号,换行用 \n
    final escaped = content
        .replaceAll(r'\', r'\\')
        .replaceAll(r'$', r'\$')
        .replaceAll("'", r"\'")
        .replaceAll('\n', r'\n');
    final title = file.uri.pathSegments.last.replaceAll('.md', '');
    final slug = 'p$i';
    buffer.writeln("  '$slug': '$escaped',");
    // 标题映射放注释之外,单独生成便于核对
    _titleSlug.add((title: title, slug: slug));
  }

  buffer.writeln('};');
  buffer.writeln();
  buffer.writeln('/// 标题 -> slug(用于按标题取正文)');
  buffer.writeln('const Map<String, String> postSlugs = {');
  for (final t in _titleSlug) {
    final escTitle = t.title.replaceAll(r'$', r'\$').replaceAll("'", r"\'");
    buffer.writeln("  '${escTitle}': '${t.slug}',");
  }
  buffer.writeln('};');

  outFile.writeAsStringSync(buffer.toString());
  stdout.writeln('已生成 ${_titleSlug.length} 篇文章 -> ${outFile.path}');
}

final List<({String title, String slug})> _titleSlug = [];

/// 剥离文章开头的元信息行:`date: ...` / `pid: ...;` / `tag: ...;`,
/// 以及元信息后遗留的 front-matter 分隔线 `---`。
String _stripMetaLines(String content) {
  final lines = content.split('\n');
  var i = 0;
  final metaPattern = RegExp(r'^(date|pid|tag):\s*.*$');
  var sawMeta = false;
  while (i < lines.length) {
    final line = lines[i].trim();
    if (metaPattern.hasMatch(lines[i])) {
      sawMeta = true;
      i++;
    } else if (line.isEmpty || (sawMeta && line == '---')) {
      // 空行照常跳过;仅在见过元信息后才把开头的 --- 一并剥掉,
      // 避免误删正文本身使用的分隔线。
      i++;
    } else {
      break;
    }
  }
  return lines.sublist(i).join('\n');
}

// 让 analyzer 不抱怨 convert 未使用(保留以备后续 JSON 输出)
// ignore: unused_element
final _jsonEncoder = JsonEncoder();
