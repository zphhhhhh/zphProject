# zph_project

一个用 Flutter 编写的个人博客应用，移植自早期的 SemmmProject（Swift/Perfect + 原生 iOS 博客项目）。目前是**占位数据版**：41 篇文章的标题、元数据和 Markdown 正文已经导入，导航与阅读功能可以完整跑通，但数据仍来自代码里的静态常量，未接入后端或数据库。

## 功能

- **首页**：个人介绍卡片与「查看文章」入口
- **文章列表**：按标题、分类、标签、创建时间展示全部文章，点击进入详情
- **文章详情**：Markdown 正文渲染（图片、代码块）、喜欢/打赏按钮（交互占位）
- **关于页**：项目与个人简介
- **深色主题**：Material 3 暗色配色（黄色主色）
- **多平台**：同一套代码可构建 iOS、Android、macOS、Web

## 项目结构

```
lib/
  main.dart                 应用入口与路由（含 Web 直达链接 /posts?title=... 解析）
  models/post.dart          文章数据模型
  data/posts.dart           41 篇文章的元数据占位数据
  data/posts_content.dart   由工具生成的 Markdown 正文映射
  screens/                  首页、列表、详情、关于四个页面
  widgets/navigation_bar.dart 顶部导航栏
tool/generate_posts_content.dart  从原项目 Markdown 生成正文数据
assets/article_imgs/        文章配图
.github/workflows/deploy.yml  GitHub Pages 自动部署
```

## 本地运行

需要 Flutter SDK（Dart >= 3.0）：

```bash
flutter pub get
flutter run          # 桌面/移动端
flutter build web --release --base-href="/zphProject/"   # Web
```

## 部署

推送到 `main` 分支后，GitHub Actions 会自动构建 Web 版并发布到 GitHub Pages，在线地址：<https://zphhhhhh.github.io/zphProject/>（base-href `/zphProject/` 对应仓库名，区分大小写）。

## 后续计划

- 将 `posts.dart` / `posts_content.dart` 的静态数据替换为本地 JSON 或 Markdown front-matter 解析
- 实现真正的喜欢、打赏等交互
