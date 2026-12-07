import 'package:flutter/material.dart' hide NavigationBar;
import '../widgets/navigation_bar.dart' show NavigationBar, StatusBarSpacer;

/// 关于页：移植原 about.html 的个人介绍内容。
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              // ListView 占满全宽,滚动条贴屏幕右缘;宽度约束放在内容层。
              child: SafeArea(
                top: false,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Section(
                              title: '关于我',
                              lines: [
                                'iOS开发、前端入门程序员',
                                '技术栈基本都是前端',
                                '希望JavaScript一统天下吧哈哈哈',
                              ],
                              chips: ['Swift 4.2', 'Objective-C'],
                            ),
                            _Section(
                              title: '生活',
                              lines: [
                                '动漫宅，游戏宅',
                                'Dota 从 2009 年一直到现在变成云玩家',
                                'switch 轻度玩家，可能还是不习惯任豚的画风',
                                '游戏 3D 眩晕症患者',
                              ],
                            ),
                            _Section(
                              title: '社交',
                              lines: [
                                'GitHub：佛系 demo 开发',
                                '掘金：没有能够上台面的分享',
                                '微博：心灵鸡汤博主',
                              ],
                            ),
                            _Section(
                              title: '个人 app',
                              lines: ['CatIdent — 开发中...'],
                            ),
                            const SizedBox(height: 64),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<String> lines;
  final List<String> chips;

  const _Section({required this.title, required this.lines, this.chips = const []});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xB32C2F33),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFF2C14E))),
            const SizedBox(height: 12),
            ...lines.map((line) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(line, style: const TextStyle(color: Colors.white70, height: 1.4)),
                )),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: chips.map((c) => Chip(
                label: Text(c, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                backgroundColor: const Color(0x663A3D42),
                side: const BorderSide(color: Colors.white24),
              )).toList()),
            ],
          ],
        ),
      ),
    );
  }
}
