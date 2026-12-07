import 'package:flutter/material.dart' hide NavigationBar;
import '../widgets/navigation_bar.dart' show NavigationBar, StatusBarSpacer;

/// 首页：头像 + 昵称 + 职业 + “查看文章”按钮。
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      // 全屏背景图（对应原项目 base.css 的 body 背景）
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
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                      child: Card(
                        color: const Color(0xB3222A2E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isWide ? 72 : 48,
                            horizontal: 32,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: isWide ? 72 : 56,
                                backgroundColor: Colors.transparent,
                                backgroundImage: const AssetImage('assets/head.jpg'),
                              ),
                              const SizedBox(height: 24),
                              const Text('semperhhh', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              const Text('iOS', style: TextStyle(fontSize: 18, color: Colors.white60)),
                              const Divider(height: 48, color: Colors.white24),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFF2C14E),
                                  foregroundColor: const Color(0xFF202225),
                                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                                ),
                                onPressed: () => Navigator.of(context).pushNamed('/lists'),
                                child: const Text('查看文章'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
