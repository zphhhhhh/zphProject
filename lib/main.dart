import 'package:flutter/material.dart';
import 'package:zph_project/data/posts.dart';
import 'package:zph_project/screens/home_screen.dart';
import 'package:zph_project/screens/list_screen.dart';
import 'package:zph_project/screens/post_screen.dart';
import 'package:zph_project/screens/about_screen.dart';

void main() => runApp(const BlogApp());

class BlogApp extends StatelessWidget {
  const BlogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'semperhhh | 博客',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF2C14E),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: '.SF Pro Text',
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/lists': (_) => ListScreen(posts: samplePosts),
        '/about': (_) => const AboutScreen(),
      },
      onGenerateRoute: (settings) {
        // 初始路由(Web 直达链接)是完整路径含 query,如 /posts?title=xxx;
        // 站内导航是纯路径 + arguments。统一解析后两种都支持。
        final uri = Uri.parse(settings.name ?? '/');
        if (uri.path == '/posts') {
          String title = '';
          if (settings.arguments is String && (settings.arguments as String).isNotEmpty) {
            title = settings.arguments as String;
          } else {
            title = uri.queryParameters['title'] ?? '';
          }
          return MaterialPageRoute(
            // uri.queryParameters 的值已是解码后的原文,不要再 decode 一次
            builder: (_) => PostScreen(title: title),
          );
        }
        return null;
      },
    );
  }
}
