# zph_project

一个用 Flutter 编写的个人博客应用，移植自早期的 SemmmProject（Swift/Perfect + 原生 iOS 博客项目）。目前数据层为**本地真实数据版**：41 篇文章的元数据存于 JSON、Markdown 正文存于独立 `.md` 文件，应用运行时从 assets 读取，未接入后端或数据库。

## 功能

- **首页**：个人介绍卡片与「查看文章」入口
- **文章列表**：按标题、分类、标签、创建时间展示全部文章，点击进入详情
- **文章详情**：Markdown 正文渲染（图片、代码块）、喜欢/打赏按钮（交互占位）
- **关于页**：项目与个人简介
- **深色主题**：Material 3 暗色配色（黄色主色）
- **多平台**：同一套代码可构建 iOS、Android、macOS、Web

## 数据层

文章数据与代码分离，放在 `assets/data/`：

```
assets/data/
  posts.json          41 篇文章的元数据（标题/时间/分类/标签/正文路径）
  posts/<slug>.md     40 篇 Markdown 正文（test1 为重复占位条目，无正文）
```

应用通过 `lib/data/post_repository.dart` 的 `PostRepository` 异步读取并缓存数据：

- `loadPosts()` —— 全部文章元数据
- `findByTitle(title)` —— 按标题查元数据
- `loadContent(title)` —— 按标题读 Markdown 正文

页面只依赖 `PostRepository`，以后要换成远程 API / CMS，只需替换这一层，UI 无需改动。加载失败时列表页提供重试，详情页给出错误提示。

## 项目结构

```
lib/
  main.dart                 应用入口与路由（含 Web 直达链接 /posts?title=... 解析）
  models/post.dart          文章数据模型
  data/post_repository.dart 数据访问层（JSON + Markdown，内存缓存）
  data/posts.dart           历史占位常量（仅迁移脚本使用）
  data/posts_content.dart   历史正文常量（仅迁移脚本使用）
  screens/                  首页、列表、详情、关于四个页面
  widgets/navigation_bar.dart 顶部导航栏
tool/
  generate_posts_content.dart  早期构建期脚本：原项目 Markdown → Dart 常量
  migrate_to_assets.dart       一次性脚本：Dart 常量 → assets/data/*.json + *.md
assets/data/               真实文章数据（见上）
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

- 把 `PostRepository` 换成远程数据源（CDN JSON / GitHub API / CMS），本地 assets 作为离线兜底
- 实现真正的喜欢、打赏等交互（需后端或本地持久化）
