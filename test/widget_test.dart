// 基础冒烟测试：验证应用能正常构建并渲染首页。
import 'package:flutter_test/flutter_test.dart';

import 'package:zph_project/main.dart';

void main() {
  testWidgets('首页渲染冒烟测试', (WidgetTester tester) async {
    await tester.pumpWidget(const BlogApp());

    // 首页应显示昵称和职业信息
    expect(find.text('semperhhh'), findsOneWidget);
    expect(find.text('iOS'), findsOneWidget);
    expect(find.text('查看文章'), findsOneWidget);
  });
}
