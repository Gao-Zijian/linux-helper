# chroot

## 功能

把进程的根目录切换到指定目录

## 基本用法

```bash
chroot [选项] 新根目录 [命令 [参数 ...]]
```

chroot 把一条命令的运行环境"搬进"指定目录，让这个目录在命令眼中变成整个文件系统的根，也就是 /。最常见的写法是 chroot /mnt/sysroot /bin/bash：命令里的 /bin/bash 不再是宿主系统上的 /bin/bash，而是 /mnt/sysroot/bin/bash，进来之后你敲 ls / 看到的是 /mnt/sysroot 里面的内容，完全看不到外面系统的文件。如果不指定命令，chroot 会尝试运行目标环境里的 /bin/sh -i，也就是一个交互式 shell。

它有两个典型用途。一是在一个隔离的目录树里构建或测试环境，比如在 /mnt/sysroot 中装好一套最小系统，进去安装软件、验证配置，而不会污染正在运行的系统。二是系统出故障无法启动时，用 Live 光盘把硬盘上的系统挂载到 /mnt/sysroot，再 chroot 进去修复引导程序、重设密码或回滚配置。

要让它成功，目标目录必须是一套"能独立运行"的环境：至少要有要执行的程序，以及这个程序依赖的动态链接库、必要的配置文件和设备节点。只建一个空目录然后 chroot 进去运行 bash，几乎一定失败，因为 bash 本身和它依赖的库都不在里面。这也是为什么 chroot 常和包管理器的"安装到指定根目录"功能配合使用，先用包管理器把基础系统装进目标目录，再进去操作。

执行 chroot 需要 root 权限，普通用户会得到 Operation not permitted 的错误。进入以后用 exit 或 Ctrl+D 就能回到原来的环境。退出码也值得留意：chroot 自身失败返回 125，命令找到了但无法调用返回 126，命令根本找不到返回 127，其他情况返回命令自己的退出状态。

## 常用选项

- `--groups=组列表`：指定命令运行时的附加组，多个组用逗号分隔，例如 --groups=1001,1002。组可以用名称或数字 GID 表示，名称必须能在当前系统的用户数据库中解析。

- `--userspec=用户:组`：指定运行命令时使用的用户和组，两者都可以用名称或数字 ID，中间用冒号分隔，例如 --userspec=1000:1000 或 --userspec=nobody:nogroup。省略组时使用该用户的主组。名称的解析在进入 chroot 之前完成。

- `--skip-chdir`：默认切换根目录后会把工作目录改成新的 /，加上该选项则跳过这一步，保留原来的工作目录。当新根目录恰好就是当前目录时，可以避免不必要的目录切换。

- `--help`：显示帮助信息并退出。

- `--version`：显示版本信息并退出。

chroot 改变的是进程视野中的根目录，并不是一个安全边界。留下来的 root 权限仍然在目标环境里有效，理论上可以设法逃出 chroot 并访问外面的文件系统，例如通过打开的文件描述符、挂载操作或特定 ioctl 来完成；因此绝不能把 chroot 当作隔离不可信代码的手段。它与容器和虚拟机有本质区别：容器在 chroot 式根目录隔离之外还组合了命名空间、控制组、能力限制和 seccomp 等多层机制，虚拟机则进一步隔离内核；chroot 只换了根目录这一项，进程仍然共享宿主的内核、网络、进程空间、用户权限和系统调用接口。需要真正隔离时应使用容器或虚拟机技术，而不是单纯的 chroot。

## 常用用法示例

**进入目标目录构成的隔离环境**

最常见的用法是把一个目录当作新的根系统，并在其中启动 bash。

```bash
sudo chroot /mnt/sysroot /bin/bash
```

输出：

```
root@host:/#
```

提示符中的路径变成 /，说明在命令眼中 /mnt/sysroot 已经成为根目录；此后所有的路径都从这个新根开始解析。退出时用 exit 或 Ctrl+D。

**失败：目标环境里没有要执行的命令**

如果目录是空的或程序没有安装进去，chroot 本身能切换根目录，但 exec 命令会失败。

```bash
sudo chroot /mnt/sysroot /bin/bash
```

输出：

```
chroot: failed to run command '/bin/bash': No such file or directory
```

退出码是 127，表示命令找不到。解决方法是用包管理器把基础系统和 bash 安装到 /mnt/sysroot 中，确认 /mnt/sysroot/bin/bash 确实存在再试。

**失败：程序在但依赖的动态库缺失**

即使二进制文件存在，目标环境缺少它链接的共享库时也无法运行。

```bash
sudo chroot /mnt/sysroot /bin/bash
```

输出：

```
/bin/bash: error while loading shared libraries: libtinfo.so.6: cannot open shared object file: No such file or directory
```

退出码同样是 127，但错误来自动态链接器而不是 chroot。需要把缺失的库及其依赖一同复制到目标环境的 /lib 或 /lib64 中，可用 ldd 在宿主上查看 bash 依赖哪些库。

**不指定命令时运行默认 shell**

省略命令时，chroot 会尝试执行目标环境中的 /bin/sh -i。

```bash
sudo chroot /mnt/sysroot
```

若目标环境里有 /bin/sh，会直接进入交互式 shell；若没有，则输出 chroot: failed to run command '/bin/sh': No such file or directory，退出码为 127。

**在隔离环境中执行单条命令**

不需要交互时可以直接给出命令和参数，执行完自动返回原环境。

```bash
sudo chroot /mnt/sysroot /bin/echo hello
```

输出：

```
hello
```

echo 来自目标环境而不是宿主系统；输出的 hello 说明命令在隔离环境中正常运行。

**确认根目录已经改变**

进入后用 pwd 和 ls 观察，可以直观看到现在处于新环境中。

```bash
sudo chroot /mnt/sysroot /bin/sh -c 'pwd; ls /'
```

输出：

```
/
bin
dev
etc
home
lib
proc
sys
usr
```

第一行 / 是当前工作目录，也是新的根；后面各行是目标环境根目录下实际存在的条目，看不到宿主系统的目录，证明隔离已经生效。

**指定运行命令的用户和组**

用 --userspec 可以让命令在隔离环境中以非 root 身份运行。

```bash
sudo chroot --userspec=1000:1000 /mnt/sysroot /bin/sh -c 'id'
```

输出：

```
uid=1000 gid=1000 groups=1000
```

uid 和 gid 都是 1000，说明身份已按 --userspec 指定。这里用数字 ID 避免解析问题；写名称时须保证该用户能在当前系统中解析到，因为解析发生在 chroot 之前。

**为命令指定附加组**

用 --groups 在 --userspec 之外追加多个附加组，组之间用逗号分隔。

```bash
sudo chroot --userspec=1000:1000 --groups=1001,1002 /mnt/sysroot /bin/sh -c 'id'
```

输出：

```
uid=1000 gid=1000 groups=1000,1001,1002
```

groups 字段列出了主组 1000 以及通过 --groups 加入的 1001 和 1002；若名称在目标环境中不存在，id 只能显示数字而不显示组名。

**跳过切换工作目录**

--skip-chdir 让 chroot 之后保留原工作目录，适合新根目录就是当前目录的场景。

```bash
cd /mnt/sysroot
sudo chroot --skip-chdir . /bin/true
```

该命令没有输出，退出码为 0。/bin/true 来自目标环境，说明命令已在新根下执行；由于指定了 --skip-chdir，chroot 没有额外执行切换到 / 的动作。

**查看帮助信息**

-h 的替代选项 --help 会列出 chroot 支持的全部选项。

```bash
chroot --help
```

输出包括用法行和 --groups、--userspec、--skip-chdir、--help、--version 的说明，末尾还会提示 chroot 的退出码含义：125 表示自身失败，126 表示命令无法调用，127 表示命令找不到。

**查看版本信息**

--version 显示程序版本，可用于确认不同发行版上的行为差异。

```bash
chroot --version
```

输出：

```
chroot (GNU coreutils) 9.1
```

第一行是程序和版本；后面通常还有版权声明和许可证信息，因版本而异。

**普通用户执行被拒绝**

chroot 系统调用要求相应权限，普通用户无法成功。

```bash
chroot /mnt/sysroot /bin/bash
```

输出：

```
chroot: cannot change root directory to '/mnt/sysroot': Operation not permitted
```

退出码是 125，表示 chroot 命令本身失败。需要以 root 身份或通过 sudo 执行。

**用退出码区分失败原因**

根据退出码可以快速判断问题出在切换根目录还是命令本身。

```bash
sudo chroot /no/such/dir /bin/bash; echo $?
```

输出：

```
chroot: cannot change root directory to '/no/such/dir': No such file or directory
125
```

125 说明失败发生在 chroot 切换根目录这一步，原因是目录不存在；若是 126 则说明命令找到了但没有执行权限或格式不对，若是 127 则是命令或依赖库找不到。

**利用 chroot 修复无法启动的系统**

系统引导损坏时，可以从 Live 环境挂载原系统再进入修复。

```bash
sudo mount /dev/sda1 /mnt/sysroot
sudo chroot /mnt/sysroot /bin/bash
passwd root
grub-install /dev/sda
exit
```

mount 把原系统根目录挂到 /mnt/sysroot，chroot 进入其中，后续两条命令作用于原系统本身而不是 Live 环境，最后 exit 返回。由于 chroot 不是安全边界，这种操作完全继承宿主内核的能力，务必确认挂载的是目标系统而不是错误的磁盘。

**退出隔离环境**

在交互式 chroot shell 中用 exit 返回原来的环境。

```bash
sudo chroot /mnt/sysroot /bin/bash
exit
whoami
```

输出：

```
root@host:/# exit
exit
alice
```

最后一行 alice 说明已经回到原用户。如果 chroot 时用了 --userspec 指定其他用户，返回的仍然是发起 chroot 的原用户，因为 chroot 只改变了子进程的根目录。
