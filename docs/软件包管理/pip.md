# pip

## 功能

Python 软件包的安装与管理工具

## 基本用法

```bash
pip <命令> [选项] [包名...]
```

pip 是 Python 的包管理工具，负责从 Python Package Index（PyPI）或其镜像源下载软件包及其依赖，并安装到当前的 Python 环境中。它既能按包名安装最新版本，也能指定精确版本（如 `requests==2.32.3`）、从本地 wheel 文件或源码目录安装，还能列出、卸载和检查已安装的包。日常开发中，绝大多数第三方 Python 库都是通过 pip 获取的。

pip 只负责 Python 层面的包，且总是作用于某个具体的 Python 解释器环境——装进哪个环境，就只有那个解释器能用。它与管理整个操作系统的包管理器职责不同：后者管理系统的底层组件和软件，pip 则专注于 Python 库，因此不应用 pip 去安装系统级软件，两者各司其职、互不替代。为了避免同名依赖在不同项目间相互干扰，最稳妥的做法是先用 python -m venv 为每个项目创建独立的虚拟环境，激活后再用 pip 安装依赖，这样每个项目都有自己隔离的 site-packages，依赖版本互不冲突。若没有虚拟环境，也可用 --user 把包装到当前用户目录，避免改动系统 Python。

把一个项目所需的依赖集中写进 requirements.txt，是 pip 最常见的协作方式。文件内容通常是每行一个包及版本约束，例如 `requests==2.32.3`、`Flask>=3.0`、`numpy<2`；用 pip install -r requirements.txt 可一次性安装全部依赖，用 pip freeze > requirements.txt 则能把当前环境的包导出成同样格式的清单，从而实现环境的可复现。若某个包已有旧版本，默认安装不会替换它，除非显式加 -U（--upgrade）要求升级。

默认情况下 pip 从 https://pypi.org/simple 查找包，网络较慢时可加 -i 换成国内镜像源来加速，遇到需要代理的网络环境可用 --proxy 指定代理地址。缓存机制会把下载过的包保存起来复用，若怀疑缓存导致问题可用 --no-cache-dir 禁用；想把包安装到指定目录而不是当前环境的 site-packages，可以用 -t；需要尝试安装预发布版本时加 --pre，因为 pip 默认只考虑稳定版。此外，pipx 是专门用于在隔离环境中安装和运行 Python 命令行应用的配套工具，它让 black、poetry、httpie 这类 CLI 程序各自拥有独立环境，避免污染全局 Python，与 pip 用于安装库依赖的定位形成互补。

常用的 pip 命令包括 install（安装）、uninstall（卸载）、list（列出）、show（查看元数据）、freeze（导出清单）、check（检查依赖冲突）、download（只下载不安装）、wheel（构建 wheel）、search（搜索）和 cache（管理缓存）。下面逐一介绍。

## 常用选项

pip 的选项以子命令的形式组织，下面按用途列出常用子命令及关键参数。

- `pip install <包名>`：安装包。可以按包名、版本约束、`包名==版本`、本地 wheel 文件路径、源码目录或 requirements 文件安装，pip 会自动解析并安装依赖。除非指定 -U，否则不会替换已安装的版本。

- `-U, --upgrade`：把指定的包升级到最新可用版本。依赖是否跟着升级由 --upgrade-strategy 控制，默认只在依赖不满足要求时才升级（only-if-needed）。

- `-r, --requirement <文件>`：从指定的 requirements 文件安装全部依赖，可多次使用以合并多个清单。文件通常是 requirements.txt 格式，每行一个包及版本约束。

- `--user`：把包装到当前平台的 Python 用户安装目录（通常是 ~/.local，Windows 上通常是 %APPDATA%\Python），而不是系统 site-packages。在虚拟环境里通常不需要它，因为依赖本就装在当前环境。

- `-i, --index-url <URL>`：指定 PyPI 的基础索引地址，默认是 `https://pypi.org/simple`。换用镜像源可加速下载，URL 需指向符合 PEP 503 的仓库；也可用 `--extra-index-url` 在默认索引之外追加一个源。

- `--no-cache-dir`：禁用本地缓存，每次都重新从索引下载。适用于排查因缓存陈旧导致的问题，或在磁盘空间紧张时避免写入缓存。

- `-t, --target <目录>`：把包安装到指定目录，而不是当前环境的 site-packages。默认不覆盖目录中已有的文件，想替换需配合 -U。常用于把依赖打包进项目目录。

- `--proxy <URL>`：指定网络代理地址，形式如 `http://user:pass@proxy.host:port`。在需要通过代理访问外网的环境中，让 pip 的下载请求走代理。

- `--pre`：包含预发布版本和开发版本。默认 pip 只查找稳定版，加上它才会考虑 alpha、beta、rc 等版本；若版本约束本身写了预发布版（如 `>=0.0.dev0`），pip 也会自动放宽。

- `pip uninstall <包名>`：卸载已安装的包，通常带 -y 跳过确认提示。可一次卸载多个包。

- `pip list`：列出当前环境已安装的包及版本。常用参数有 `--outdated`（只列出有新版本的包）、`--format=columns/freezer/json`（切换输出格式）。

- `pip show <包名>`：显示某个已安装包的元数据，如名称、版本、摘要、主页、作者、许可证、安装位置及依赖关系。

- `pip freeze`：以 `包名==版本` 格式输出当前环境的全部包，常用于生成 requirements.txt，也便于版本锁定。

- `pip check`：检查当前环境中已安装包之间的依赖是否兼容，发现缺失或不匹配的依赖时会列出问题。

- `pip download <包名>`：把包及其依赖下载到本地而不安装，常用于离线部署。用 -d 指定保存目录，用 `--no-deps` 可只下载指定包本身。

- `pip wheel <包名或目录>`：为包及其依赖构建 wheel 文件，用 -w 指定输出目录，便于搭建本地 wheelhouse 供离线安装。

- `pip search <关键词>`：按关键词搜索索引中的包。需要说明的是，PyPI 已停用旧版搜索接口，因此该命令在默认源上通常会报错，实践中多改用 PyPI 网站或具体索引提供的搜索。

- `pip cache`：查看和管理 pip 的下载缓存。常用子命令有 `dir`（显示缓存目录）、`list`（列出缓存内容）、`info`（查看缓存统计）、`remove <包名>`（删除指定包的缓存）、`purge`（清空全部缓存）。

- `--no-deps`：安装时不安装依赖，只装指定的包本身。用于依赖已由其他方式满足、或需要精确控制依赖的场景。

- `-e, --editable <路径或URL>`：以可编辑模式安装本地项目或 VCS 仓库，代码改动会立即生效，无需重复安装，适合开发自己的包。

- `-c, --constraint <文件>`：用约束文件限制依赖版本，文件写法类似 requirements.txt，但只约束版本、不触发安装。

- `--upgrade-strategy <策略>`：控制升级时依赖的处理方式，取 `only-if-needed`（默认，仅在依赖不满足时升级）或 `eager`（即使已满足也升级到最新）。

- `--force-reinstall`：即使包已是最新版本也强制重新安装。

- `--no-index`：忽略包索引，只从 `--find-links` 指定的本地目录或 URL 查找包，配合 `-f/--find-links` 可用于完全离线的安装。

- `--prefer-binary`：在同版本可用时优先选择 wheel 等二进制包，而不是需要本地编译的源码包，能减少编译失败。

- `--break-system-packages`：允许 pip 修改被标记为"外部管理"（EXTERNALLY-MANAGED）的 Python 安装。强行使用可能破坏系统 Python，除非清楚后果否则不要加。

常用的排布方式是先写 `python -m pip` 再接子命令（Windows 上常用 `py -m pip`），这样能明确用的是哪个 Python 解释器的 pip，避免多版本 Python 环境中装错位置；直接使用 `pip` 命令在多数环境下等价。

## 常用用法示例

**安装一个包**

从 PyPI 下载并安装 requests 及其依赖。

```bash
pip install requests
```

**安装指定版本的包**

用版本约束精确锁定版本，避免升级带来不兼容。

```bash
pip install "requests==2.32.3"
```

**升级已安装的包**

用 -U 把 requests 升级到最新版本，默认会保留已装版本不变的行为被此选项覆盖。

```bash
pip install -U requests
```

**从 requirements 文件批量安装**

一次性安装清单里列出的所有依赖，是部署项目环境的标准做法。

```bash
pip install -r requirements.txt
```

**导出当前环境的依赖清单**

把已安装包写成 `包名==版本` 的形式，便于提交到版本库或在别处复现。

```bash
pip freeze > requirements.txt
```

生成的文件类似：

```
certifi==2024.7.4
charset-normalizer==3.3.2
idna==3.8
requests==2.32.3
urllib3==2.2.2
```

**列出已安装的包**

查看当前环境中所有包的名称和版本。

```bash
pip list
```

典型输出：

```
Package            Version
------------------ -------
certifi            2024.7.4
charset-normalizer 3.3.2
idna               3.8
pip                24.2
requests           2.32.3
setuptools         72.1.0
urllib3            2.2.2
```

第一行是表头：Package 列是包名，Version 列是已安装的版本号。下面每行对应一个包，例如 `requests 2.32.3` 表示当前环境装的是 2.32.3 版的 requests；列宽会按最长包名自动对齐。这是当前 Python 环境的快照，切换虚拟环境后结果会不同。

**只列出有新版本的包**

快速查看哪些包可以升级。

```bash
pip list --outdated
```

输出类似：

```
Package  Version  Latest   Type
-------- -------  -------  ----
requests 2.31.0   2.32.3   wheel
```

Version 是当前版本，Latest 是可升级到的最新版本，Type 表示分发类型（wheel 或 sdist）。

**查看某个包的详细信息**

显示 requests 的元数据和依赖关系。

```bash
pip show requests
```

典型输出：

```
Name: requests
Version: 2.32.3
Summary: Python HTTP for Humans.
Home-page: https://requests.readthedocs.io
Author: Kenneth Reitz
License: Apache-2.0
Location: /path/to/venv/lib/python3.12/site-packages
Requires: certifi, charset-normalizer, idna, urllib3
Required-by: some-project
```

字段逐行解释：Name 是包名；Version 是已安装的版本；Summary 是包的简短描述；Home-page 是项目主页地址；Author 是作者；License 是所采用的开源许可证；Location 是包实际安装到的目录，由此可看出它属于哪个 Python 环境或虚拟环境；Requires 是该包运行所依赖的其他包列表；Required-by 是当前环境中哪些包依赖它，为空则说明没有别的包依赖它。

**检查依赖冲突**

检查已安装包之间是否有版本不兼容或缺失依赖。

```bash
pip check
```

若环境健康，输出 `No broken requirements found.`；否则会列出类似 `some-project 1.0 has requirement requests<2.32, but you have requests 2.32.3.` 的冲突信息。

**只下载包而不安装**

为离线环境准备安装包，把 requests 及其依赖下载到本地目录。

```bash
pip download requests -d ./packages
```

**为项目构建 wheel**

把当前目录的项目及其依赖构建成 wheel，存入本地 wheelhouse。

```bash
pip wheel . -w ./wheelhouse
```

**搜索包**

按关键词在索引中搜索（在 PyPI 上该接口已停用，通常会报错）。

```bash
pip search http
```

在仍支持搜索的私有索引上会返回类似：

```
requests (2.32.3) - Python HTTP for Humans.
httpx (0.27.0) - The next generation HTTP client.
```

**查看缓存目录**

显示 pip 下载缓存所在的路径，便于手动检查或清理。

```bash
pip cache dir
```

输出类似 `/root/.cache/pip`。

**列出缓存内容**

查看缓存里都存了哪些包。

```bash
pip cache list
```

**清空全部缓存**

删除所有下载缓存以释放空间或排除缓存干扰。

```bash
pip cache purge
```

**安装到用户目录**

不改动系统 Python，把包装到当前用户目录。

```bash
pip install --user requests
```

**使用镜像源加速**

把默认 PyPI 换成国内镜像，下载更快更稳定。

```bash
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple requests
```

**安装时禁用缓存**

绕过本地缓存，重新从索引拉取最新版本。

```bash
pip install --no-cache-dir requests
```

**安装到指定目录**

把包及依赖安装到 ./libs 目录，而不是当前环境的 site-packages。

```bash
pip install -t ./libs requests
```

**通过代理安装**

让下载请求走指定的 HTTP 代理。

```bash
pip install --proxy http://user:pass@proxy.host:8080 requests
```

**安装预发布版本**

允许安装 alpha、beta、rc 等预发布版本（默认只看稳定版）。

```bash
pip install --pre some-package
```

**在虚拟环境中安装依赖**

先创建并激活虚拟环境，再安装依赖，使项目彼此隔离。

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

激活后终端提示符通常会出现 `(.venv)` 前缀，此时用 pip 安装的包只会进入该虚拟环境，退出后用 `deactivate` 即可回到原环境。

**用 pipx 安装命令行工具**

对 black 这类独立 CLI 程序，用 pipx 装到隔离环境，避免污染全局 Python。

```bash
pipx install black
pipx run cowsay hello
```

`pipx install` 会把工具装进独立虚拟环境并链接其命令，`pipx run` 则可临时运行一次而不安装。
