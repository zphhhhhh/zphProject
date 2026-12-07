import 'package:flutter/material.dart';

/// 对应原项目的 navigation-bar 组件：点击 Logo 回首页，右侧“关于”入口。
class NavigationBar extends StatelessWidget {
  final String title;

  const NavigationBar({super.key, this.title = 'semperhhh | 博客'});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 700;
    return Container(
      height: 64,
      color: const Color(0xFF2C2F33),
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 32),
      child: Row(
        children: [
          GestureDetector(
            // 已经在首页时不做任何跳转,避免重复入栈/清栈
            onTap: ModalRoute.of(context)?.isFirst == true
                ? null
                : () => Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false),
            child: Row(
              children: [
                const Icon(Icons.home_rounded, color: Color(0xFFF2C14E), size: 28),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 17)),
              ],
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/about'),
            child: const Text('关于', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
