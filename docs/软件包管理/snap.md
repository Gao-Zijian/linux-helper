# snap

## 功能

跨发行版的应用软件包管理器

## 基本用法

```bash
snap <子命令> [选项] [包名...]
```

snap 是一种跨 Linux 发行版的软件打包与分发方式，它把应用连同运行所需的依赖一起打包成一个 snap 文件，由后台守护进程 snapd 负责安装、更新和运行。由于自带依赖，同一个 snap 可以在 Ubuntu、Debian、Fedora 等许多发行版上运行，而不必关心底层系统装了哪些库。安装 snap 通常需要 root 权限，查询类操作则普通用户就能执行，可执行文件被放到 /snap/bin 并加入 PATH，因此装好后往往可以直接在终端输入应用名启动。

snap 的一个核心特性是沙箱隔离。默认情况下，snap 中的应用运行在与系统隔离的环境里，借助 AppArmor、seccomp 和命名空间等内核机制限制其权限，只能访问被认定安全的最小资源集合。如果应用需要访问网络、摄像头、声卡或用户主目录等系统资源，必须通过接口（interface）显式授权，由 snapd 把应用的"插头"（plug）和系统的"插槽"（slot）连接起来。这种设计让应用难以越界影响系统或其他程序。

隔离的严格程度由 confinement（约束级别）决定，常见有三种。strict 是默认级别，snap 完全隔离，访问任何系统资源都需要通过接口；classic 让应用像传统软件包一样自由访问系统资源，发布到商店需要人工审核，安装时必须显式加 --classic；devmode 是给打包者开发调试用的模式，snap 以严格隔离运行但拥有对系统资源的完全访问并输出调试信息，它不能发布到 stable 渠道、不会出现在搜索结果里、也不会自动更新。此外还有 --jailmode，可以强制把包按 strict 方式安装，即使打包者声明了 classic 或 devmode。

渠道（channel）决定了安装和更新时追踪哪个版本流。snap 通常有 stable、candidate、beta、edge 四条渠道，稳定性依次降低、新特性依次增多：stable 是普通用户默认使用的稳定版，edge 则最接近开发前沿。渠道归属于一个 track（如默认的 latest），完整写法形如 latest/stable。安装时用 --channel 指定来源，装好后也可以用 snap switch 改变追踪的渠道。发布哪个版本到哪条渠道完全由发布者决定。

更新与回滚是 snap 的另一大特色。snapd 默认每天自动检查四次更新，发现有新修订版就会在后台自动刷新，因此大多数情况下无需手动升级；用 snap refresh 可以立即检查并安装更新，用 snap refresh --hold 还能临时暂停自动更新。每次更新都会保留旧的修订版，一旦新版本出问题，可以用 snap revert 回退到上一个修订版（或用 --revision 指定某个修订版），配置数据也会一并回退；被回退掉的版本会出现在 snap list --all 的输出里，Notes 列标记为 disabled。snap 操作具有原子性：要么完整成功，要么干净地回滚到操作前的状态。

日常常用的子命令包括 install（安装）、remove（卸载）、list（列出已安装）、find（搜索商店）、info（查看详情）、refresh（更新）、revert（回滚）、enable 与 disable（启停）、connections 与 interface（接口）、alias（命令别名）、logs（日志）以及 version（版本信息）。下面逐一介绍。

## 常用选项

snap 的选项以子命令形式呈现，下面按用途列出常用子命令及关键参数。

- `snap install <包名>`：从 Snap Store 安装应用。可一次指定多个包名；首次安装时会自动装好所需的 snap 依赖（如核心平台 snap）。包名可写实例名（如 vlc_my），也可用本地 .snap 文件路径安装。

- `snap remove <包名>`：卸载已安装的 snap，删除该修订版及其私有数据。卸载是可回滚的原子操作，执行时通常需要 root 权限。

- `snap list`：列出所有已安装的 snap。加 `--all` 会把每个 snap 的所有修订版都列出来，包括被回滚后标记为 disabled 的旧版本；加包名可只看指定的 snap。

- `snap find [关键词]`：在 Snap Store 中搜索应用。不带关键词时返回推荐列表，可用 `--section=` 限定分类（如 games、utilities），输出中的 ✓ 表示发布者已通过验证。

- `snap info <包名>`：显示某个 snap 的详细信息，包括描述、发布者、安装大小，以及各渠道（stable/candidate/beta/edge）当前的版本、发布日期、修订号和大小；加 `--verbose` 还能看到 confinement 等更多字段。

- `snap refresh [包名]`：检查并应用更新。不带包名时更新所有 snap；带包名时只更新指定 snap。常用参数有 `--list`（只列出有可用更新的包）、`--channel`（换到指定渠道并刷新）、`--revision`（刷新到指定修订版）、`--hold=<时长>`（暂停自动更新，单位 s/m/h，或 forever）、`--unhold`（取消暂停）。

- `snap revert <包名>`：把 snap 回退到上一个修订版，配置数据一并回退。可用 `--revision <编号>` 指定回退到某个历史修订版。注意用户数据目录中的内容通常不随之回退。

- `snap enable <包名>` / `snap disable <包名>`：启用或禁用一个已安装的 snap。禁用后其命令不可用、服务停止，但未卸载，可随时重新启用。

- `snap connections [包名]`：列出 snap 的接口连接情况，显示每个插件（plug）连接到哪个插槽（slot）以及是否为手动连接（manual）。不带包名时列出系统全部连接。

- `snap interface <接口名>` / `snap interfaces`：查看某个接口或全部接口的说明及已连接的 plug 和 slot。连接与断开接口分别用 `snap connect <snap>:<plug> <slot>` 和 `snap disconnect <snap>:<plug>`。

- `snap alias <包.应用> <别名>` / `snap aliases`：为 snap 提供的命令创建别名，便于用更短的名字调用；`snap unalias <别名>` 删除别名。

- `snap logs [包名]`：查看 snap 服务的日志。对排查后台服务故障很有用，可加 `-n <行数>` 限制输出行数，或 `-f` 持续跟踪。

- `snap version`：显示 snap 客户端、snapd 守护进程、内核和发行版等版本信息，常用于确认环境。

- `snap run <包名>`：显式运行 snap 中的应用。多数情况下直接输入应用名即可，但当命令与系统已有命令冲突或需要精确指定时，用 snap run 更可靠。

- `snap switch --channel=<渠道> <包名>`：改变某个 snap 追踪的渠道，但不立即下载新版本，需随后执行 snap refresh 才会切换过去。

- `--classic`：安装时启用 classic 约束，让应用像传统包一样自由访问系统资源。仅对发布者声明支持 classic 且通过审核的 snap 有效。

- `--devmode`：安装时启用开发模式，以严格隔离运行但赋予完全的系统访问并输出调试信息。是给打包者测试用的，不能发布到 stable 渠道，也不会自动更新。

- `--jailmode`：安装时强制使用严格隔离，即使该 snap 声明的是 classic 或 devmode。适合希望把应用关进沙箱的场景。

- `--channel=<渠道>`：安装或刷新时指定要使用的渠道，如 `--channel=edge vlc`，完整形式可写 `--channel=latest/beta`。

- `--revision=<编号>`：安装、刷新或回滚时指定具体的修订号（Rev），用于精确锁定或回退到某个版本。

- `--verbose`：输出更详细的信息，常用于 snap info 和 snap list，以显示 confinement、开发模式等额外字段。

- `--all`：用于 snap list，列出每个 snap 的所有历史修订版，包括已禁用（disabled）的版本。

snap 的子命令大多接受包名作为参数，参数顺序一般不影响结果；对系统状态的修改（install、remove、refresh、revert、enable、disable、connect 等）需要 root 权限。

## 常用用法示例

**安装一个 snap 应用**

从 Snap Store 安装 VLC，依赖会自动装好。

```bash
sudo snap install vlc
```

**安装 classic 约束的应用**

某些需要自由访问系统的应用（如代码编辑器）必须显式加 --classic，否则会拒绝安装。

```bash
sudo snap install --classic code
```

**从指定渠道安装**

安装 edge 渠道的版本以体验最新特性，稳定性低于默认的 stable。

```bash
sudo snap install --channel=edge vlc
```

**安装本地 snap 文件并使用开发模式**

调试自己打包的 snap 时，用 --devmode 放宽权限并输出调试信息。

```bash
sudo snap install --devmode ./my-app_1.0_amd64.snap
```

**卸载一个 snap**

删除 VLC 及其数据。

```bash
sudo snap remove vlc
```

**列出已安装的 snap**

查看系统里所有 snap 的版本、修订号和追踪渠道。

```bash
snap list
```

典型输出：

```
Name    Version    Rev    Tracking       Publisher    Notes
core22  20231123   1033   latest/stable  canonical✓   base
firefox 120.0.1-1  3504   latest/stable  mozilla✓     -
snapd   2.60.4     20290  latest/stable  canonical✓   snapd
vlc     3.0.19     3721   latest/stable  videolan✓    -
```

字段逐行解释：Name 是 snap 的名称；Version 是所安装版本的应用版本号，由开发者自行命名；Rev 是修订号（revision），由商店在上传时自动分配，每次发布都是唯一且递增的编号，即使版本号相同也能靠它区分不同构建；Tracking 是追踪的渠道（完整形式含 track，如 latest/stable）；Publisher 是发布者名称，带 ✓ 表示已通过身份验证的可信发布者；Notes 是备注，常见的有 base（该 snap 是其他 snap 依赖的基础平台）、snapd（snapd 自身）、classic（以 classic 约束安装）、held（更新被暂停）或 disabled（被回滚禁用的旧版本），普通应用通常显示 `-`。

**列出所有修订版**

加上 --all 可以看到被回滚后禁用的旧版本。

```bash
snap list --all vlc
```

输出类似：

```
Name  Version  Rev  Tracking       Publisher   Notes
vlc   3.0.5-1  768  latest/stable  videolan✓   disabled
vlc   3.0.19   3721 latest/stable  videolan✓   -
```

**在商店中搜索应用**

按名称或描述搜索，✓ 表示发布者已验证。

```bash
snap find "media player"
```

输出类似：

```
Name  Version  Developer   Notes  Summary
vlc   3.0.4    videolan✓   -      The ultimate media player.
```

**查看 snap 的详细信息**

了解 VLC 的发布者、描述以及各渠道的版本情况。

```bash
snap info vlc
```

典型输出：

```
name:      vlc
summary:   The ultimate media player
publisher: VideoLAN✓
license:   GPL-2.0+
description: |
  VLC is the ultimate media player and media framework.
commands:
  - vlc
channels:
  latest/stable:    3.0.19                       2023-10-13  (3721)  336MB  -
  latest/candidate: 3.0.19                       2023-10-02  (3721)  336MB  -
  latest/beta:      3.0.20-27-g795b1bc62b        2023-12-13  (3862)  336MB  -
  latest/edge:      4.0.0-dev-26928-g9bc7ded0f0  2023-12-13  (3863)  692MB  -
installed:          3.0.19                                   (3721)  336MB  -
```

channels 段解释：每条渠道依次给出渠道名、该渠道当前版本号、发布日期、修订号（括号内）、下载大小和备注；stable 是默认稳定渠道，candidate 是候选发布，beta 和 edge 更前沿但可能不稳定；installed 行显示本机实际安装的版本、修订号和大小，可与 stable 行对照判断是否为最新。

**手动检查并更新**

立即检查指定 snap 的追踪渠道是否有新版本并刷新。

```bash
sudo snap refresh vlc
```

若已是最新，输出 `All snaps up to date.`；否则显示类似 `vlc 3.0.20 from VideoLAN✓ refreshed`。

**只列出可更新的 snap**

不实际更新，仅查看哪些 snap 有新版本可用。

```bash
snap refresh --list
```

**临时暂停自动更新**

把 VLC 的自动更新暂停 24 小时，单位可用 s、m、h，省略时长则无限期暂停。

```bash
sudo snap refresh --hold=24h vlc
```

输出类似：

```
General refreshes of "vlc" held until 2023-10-26T14:10:53+01:00
```

**取消暂停自动更新**

恢复 VLC 的正常自动更新。

```bash
sudo snap refresh --unhold vlc
```

**回退到上一个版本**

新版本有问题时，回退到更新前的修订版，配置数据也会一并回退。

```bash
sudo snap revert vlc
```

输出类似 `vlc reverted to 3.0.5-1`；也可加 `--revision 768` 指定回退到某个历史修订版。注意用户数据目录里的内容通常不会跟着回退。

**禁用一个 snap**

临时停用而不卸载，其命令和服务都会停止。

```bash
sudo snap disable vlc
```

**重新启用一个 snap**

把已禁用的 snap 恢复可用。

```bash
sudo snap enable vlc
```

**查看接口连接情况**

列出 VLC 的插件连接到了哪些系统插槽，manual 表示手动连接。

```bash
snap connections vlc
```

输出类似：

```
Interface  Plug              Slot    Notes
network    vlc:network       :network  -
home       vlc:home          :home     -
```

**手动连接接口**

当应用需要访问某资源却未自动连接时，手动把 plug 接到 slot。

```bash
sudo snap connect vlc:camera :camera
```

**查看接口说明**

查看 network 接口的作用及当前连接情况。

```bash
snap interface network
```

**创建命令别名**

为 snap 内的应用创建短别名，方便调用。

```bash
sudo snap alias vlc.vlc myplayer
snap aliases
```

`snap aliases` 输出类似：

```
Command   Alias      Notes
vlc.vlc   myplayer   manual
```

**查看 snap 服务日志**

排查后台服务问题时查看日志，用 -n 限制行数。

```bash
sudo snap logs vlc -n 20
```

**查看 snap 版本信息**

确认客户端、守护进程和内核版本。

```bash
snap version
```

输出类似：

```
snap    2.60.4
snapd   2.60.4
series  16
kernel  6.5.0-25-generic
```

**切换追踪渠道**

把 VLC 切换到 beta 渠道追踪，随后执行 snap refresh 才会真正下载切换。

```bash
sudo snap switch --channel=beta vlc
sudo snap refresh vlc
```

**显式运行 snap 中的应用**

当命令名与系统已有命令冲突时，用 snap run 精确启动。

```bash
snap run vlc
```
