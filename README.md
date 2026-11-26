# linux-helper

一个完全离线的 Android 版 Linux 命令速查手册。收录 **247 条**常用 Linux 命令，按功能分为 15 类，每条都包含功能说明、基本用法、常用选项和带输出示例的详细教程。数据全部内置在安装包里，使用时不需要联网。

基于 Flutter 构建，目前只适配 Android。

## 功能特性

- **离线可用**：所有命令数据打包进 APK，无网络请求、无账号、无外部 API。
- **三种找命令的方式**
  - 按命令名字典序浏览
  - 按功能分组浏览，分类可点击折叠/展开（默认全部折叠）
  - 关键词搜索命令名，搜索时自动展开命中的分类
- **左侧抽屉命令列表**：从屏幕左侧 1/3 区域任意位置右划即可划出，也可以点首页的「打开命令列表」按钮或左上角菜单。首页、详情页都能划出。
- **智能定位**：从详情页再次打开抽屉时，列表自动滚动到当前正在查看的命令。

## 命令分类

| 分类 | 条数 | 分类 | 条数 |
| --- | ---: | --- | ---: |
| 文本处理 | 30 | 网络工具 | 28 |
| 文件与目录 | 26 | 系统信息 | 23 |
| Shell 内建 | 23 | 进程管理 | 21 |
| 搜索与查找 | 14 | 压缩与归档 | 14 |
| 系统服务 | 12 | 用户与组 | 11 |
| 权限管理 | 10 | 软件包管理 | 10 |
| 磁盘与文件系统 | 15 | 系统监控与排障 | 6 |
| 编译与构建 | 4 | **合计** | **247** |

## 快速开始

### 环境要求

- Flutter SDK（Dart SDK `^3.14.0`；在 Flutter 3.4x/3.5x 上开发验证）
- Android SDK + JDK 17
- 一台 Android 真机（或模拟器），开启 USB 调试用于真机安装

### 运行与构建

```bash
# 安装依赖
flutter pub get

# 连接设备后直接运行
flutter devices
flutter run

# 构建 release APK
flutter build apk --release
```

产物路径：`build/app/outputs/flutter-apk/app-release.apk`

release 构建固定打包 `arm64-v8a` 与 `armeabi-v7a` 两种 ABI，避免部分手机因 ABI 缺失导致安装异常。安装：

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### 检查

```bash
flutter analyze
flutter test
```

`flutter analyze` 可能有 `material.dart` 废弃提示（Flutter 新版本 SDK 的 info 级提示），不影响构建。`flutter test` 偶发 `WebSocketException: Invalid WebSocket upgrade request` 是本地 `flutter_tester` 连接的环境问题，重跑或重启 daemon 即可；以 `flutter analyze` 无 error 和 APK 构建成功为准。

## 项目结构

```
.
├── lib/
│   ├── main.dart                  # 应用入口、主题配置
│   ├── models/command.dart        # 数据模型 LinuxCommand / CommandCategory
│   ├── pages/
│   │   ├── home_page.dart         # 欢迎页 + 左侧抽屉（搜索、排序、分组定位）
│   │   └── detail_page.dart       # 命令详情页 + 滚动条 + 置顶按钮
│   ├── widgets/markdown_block.dart# 轻量 Markdown 渲染器（不依赖第三方包）
│   └── data/
│       ├── all_commands.dart      # 汇总 15 个分类的命令
│       └── commands_*.dart        # 按分类生成的命令数据（由脚本产出，勿手改）
├── docs/                          # 命令原文（247 个 md，按分类分文件夹）
│   ├── 文件与目录/
│   ├── 文本处理/
│   └── ...
├── tool/
│   ├── gen_data.py                # docs/*.md → lib/data/commands_*.dart
│   └── gen_command_docs.dart      # 生成空白 md 骨架（仅初始化时用）
├── test/widget_test.dart
└── android/                       # Android 工程配置
```

## 数据维护

命令内容以 `docs/` 下的 Markdown 文件为**唯一来源**。`lib/data/commands_*.dart` 是生成物，不要直接编辑。

每个 md 文件的格式固定：

```markdown
# 命令名

## 功能

一句话功能描述

## 基本用法

```bash
命令 [选项] 参数
```

正文说明……

## 常用选项

- `-l`：选项说明……
- `-a`：选项说明……

## 常用用法示例

示例说明……

```bash
示例命令
```
```

修改内容后重新生成数据并构建：

```bash
python tool/gen_data.py
flutter build apk --release
```

`tool/gen_data.py` 只依赖 Python 标准库，用系统 Python 即可运行。它会：

- 遍历 `docs/` 的 15 个分类文件夹，解析每个 md 的四个段落；
- 自动忽略代码块内以 `#` 开头的注释行，避免把示例输出误当成命令标题（历史上 gcc、curl 曾因此标题错乱）；
- 覆盖写入 `lib/data/commands_*.dart`，并打印每个分类的命令数。

> **注意**：`tool/gen_command_docs.dart` 会清空并重建整个 `docs/` 目录。填写内容之后不要再运行它，否则已填充的内容会被覆盖成空骨架。

新增命令时，在对应分类文件夹里新建一个以命令名命名（含 `.md`）的文件，按上面的格式填写，再运行生成脚本即可。

## 已知限制

- 仅提供 Android 构建配置，未适配 iOS / Web / 桌面端。
- 命令内容为用户维护的离线文本，不随系统版本自动更新。
- 详情页内容较长（部分命令教程上千字），低端机首次打开可能有轻微卡顿。

## 许可证

项目内命令文档由维护者整理，仅供个人学习查阅。Flutter 及相关依赖遵循各自许可证。
