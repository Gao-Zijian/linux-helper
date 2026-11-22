# hostnamectl

## 功能

查询和设置系统主机名以及机器标识相关信息

## 基本用法

```bash
hostnamectl [子命令] [选项]
```

hostnamectl 用来查看和修改一台机器的名字以及相关标识。它把主机名分成三类来管理，这种划分是理解它的关键。静态主机名是持久保存的那一个，写入系统的主机名配置文件，开机时被读取，因此重启后依然有效，通常就是命令行提示符里显示的短名字。临时主机名来自运行时的网络环境，例如动态主机配置协议下发的名字，它只在本次运行期间起作用，而且只有在没有设置静态主机名时才会被采用。漂亮主机名则面向人阅读，允许包含空格和大小写混合的字符，例如 Web Server 01，它保存在另一份机器信息文件里，主要用于图形界面和展示场合。

直接执行 hostnamectl 不带任何参数，就相当于执行 status 子命令，它会把三类主机名以及一大串系统标识以键值对列表的形式打印出来。这些字段包括图标名称、机箱类型、机器编号、启动编号、虚拟化环境、操作系统、内核版本和硬件架构。每一项占据一行，左边是字段名，经过对齐后右边是字段值，阅读起来一目了然。机器编号是系统安装时生成的唯一标识，重启也不会变；启动编号则每次开机都会重新生成，用来区分不同的启动周期。虚拟化一栏说明当前是否运行在虚拟机里以及用的是哪种技术，若运行在物理机上通常不显示这一行。

修改操作通过不同的子命令完成，名字都以 set 开头，后面接要修改的字段。修改静态主机名和漂亮主机名会写入相应的配置文件，因而长期有效；修改临时主机名只作用于当前运行，且受静态主机名是否存在的制约。图标名称和机箱类型属于机器信息的一部分，前者是一个用于显示图标的标识，后者描述机器的外形类别，例如台式机、笔记本、服务器或虚拟机。所有修改都需要 root 权限，普通用户只能查看。修改完成后再次执行 status，就能看到新的取值。

查看时还可以用选项限定范围。默认情况下显示所有内容，加上表示静态、临时或漂亮的选项，则只输出对应那一类主机名，这在脚本里取值很方便。还可以把结果以结构化格式输出，便于程序解析。整个命令围绕的是系统层面的标识，不涉及网络接口的 DNS 解析细节，因此和解析相关的名字查询并不在它的职责之内。

## 常用选项

- `status`：显示当前所有主机名和系统标识信息。这是不带参数时的默认子命令，输出为对齐的键值对列表，涵盖静态、临时、漂亮主机名以及机器编号、启动编号、虚拟化、操作系统、内核、架构等字段。

- `set-hostname`：设置静态主机名，后面跟新的名字。结果写入主机名配置文件，重启后依然有效，需要 root 权限。名字只能包含字母、数字和连字符，不能带空格或点号以外的特殊字符。这个子命令还能带上附加开关来区分设置哪一种主机名：`set-hostname NAME --transient` 设置的是临时主机名，只在当前运行期间有效，重启后丢失，仅当系统没有静态主机名时它才成为实际生效的名字；`set-hostname NAME --pretty` 设置的是漂亮主机名，允许空格和更丰富的字符，用于图形界面等展示场合。

- `set-icon-name`：设置图标名称，这是一个用于图形界面选择图标的标识串，例如 computer-vm 或 computer-server。需要 root 权限，结果长期保存。

- `set-chassis`：设置机箱类型，描述机器的外形类别，常见取值有 desktop、laptop、server、vm、tablet 等。需要 root 权限，结果长期保存。

- `--static`：只显示静态主机名。加上它时命令仅输出那一个值，适合在脚本里赋给变量。

- `--transient`：只显示临时主机名。若当前没有生效的临时主机名，输出为空。

- `--pretty`：只显示漂亮主机名。若从未设置过漂亮主机名，输出为空。

- `--json`：以结构化格式输出全部信息，可跟 short 或 pretty 等参数指定排版方式，便于程序读取而不是给人直接阅读。

- `-H`：操作指定的远程主机，后面跟用户名和主机名，需要目标机器上的系统服务支持远程调用。

- `--no-pager`：把结果直接输出到终端，不进入分页器，适合在脚本或日志中捕获输出。

- `-h`：显示简短帮助信息并退出。

## 常用用法示例

**查看全部主机名与系统标识**

直接执行 hostnamectl 或明确写 status，得到完整的键值对列表，这是最常用的查看方式。

```bash
hostnamectl
```

输出：

```
   Static hostname: server01
         Icon name: computer-vm
           Chassis: vm
        Machine ID: c3f8e9a1b2d44f0e9c7d5a6b8e0f1a23
           Boot ID: b1a2c3d4-e5f6-4789-9abc-def012345678
  Virtualization: kvm
  Operating System: Ubuntu 22.04.3 LTS
            Kernel: Linux 5.15.0-88-generic
      Architecture: x86-64
```

每一行左边是字段名，右边是字段值，逐行说明如下。Static hostname 是静态主机名 server01，持久保存并在开机时生效。Icon name 是图标名称 computer-vm，用于图形界面选择图标。Chassis 是机箱类型 vm，说明这是一台虚拟机。Machine ID 是机器编号，一串十六进制字符，安装系统时生成且终身不变，用于唯一标识这台机器。Boot ID 是启动编号，采用通用唯一识别码的格式，每次开机都会重新生成，可用来区分不同启动周期。Virtualization 是虚拟化环境 kvm，表示运行在内核虚拟机之上，物理机上通常没有这一行。Operating System 是操作系统及版本 Ubuntu 22.04.3 LTS。Kernel 是内核版本 Linux 5.15.0-88-generic。Architecture 是硬件架构 x86-64，说明是 64 位系统。这里没有出现漂亮主机名和临时主机名，是因为当前未设置漂亮主机名，且已有静态主机名所以临时主机名未被采用。

**设置静态主机名**

用 set-hostname 修改持久生效的静态主机名，改完立刻查看确认。

```bash
sudo hostnamectl set-hostname server02
hostnamectl --static
```

输出：

```
server02
```

第一条命令把静态主机名改成 server02，结果写入配置文件，重启后仍然有效。第二条命令只取出静态主机名这一项，输出 server02 表明修改成功。需要注意的是，新的静态主机名会让原先由网络下发的临时主机名退居次要位置，实际生效的名字将以静态值为准。

**设置漂亮主机名**

漂亮主机名允许包含空格，适合写成对人类友好的描述。

```bash
sudo hostnamectl set-hostname "Web Server 01" --pretty
hostnamectl --pretty
```

输出：

```
Web Server 01
```

第一条命令设置漂亮主机名为 Web Server 01，里面的空格被完整保留。第二条命令只显示漂亮主机名，确认设置成功。这个值主要用于图形界面的展示，不会改变命令行提示符里显示的短名字。

**清除漂亮主机名**

把漂亮主机名设为空字符串即可取消它。

```bash
sudo hostnamectl set-hostname "" --pretty
hostnamectl --pretty
```

输出：

```
（无输出）
```

第二条命令没有任何输出，说明漂亮主机名已经被清除。设置空值时不需要额外参数，命令会删除对应的配置字段。此时再看完整的 status 输出，就不会再出现 Pretty hostname 这一行。

**设置临时主机名**

临时主机名只在本次运行有效，且在没有静态主机名时才会真正生效。

```bash
sudo hostnamectl set-hostname temp01 --transient
hostnamectl --transient
```

输出：

```
temp01
```

第一条命令设置临时主机名为 temp01，第二条命令把它单独取出来确认。要理解它的实际地位：由于本机已有静态主机名 server02，系统对外生效的仍是静态值，临时主机名只是被记录下来备用。一旦删除静态主机名，临时值就会顶上来成为当前主机名。机器重启后这个临时设置也会消失。

**分别查看三类主机名**

用三个限定选项可以只取某一类主机名，方便在脚本中分别使用。

```bash
hostnamectl --static
hostnamectl --transient
hostnamectl --pretty
```

输出：

```
server02
temp01
Web Server 01
```

三行依次是静态主机名、临时主机名和漂亮主机名。静态值来自配置文件，临时值来自运行时设置，漂亮值是面向展示的描述。若某类主机名未设置，对应行会是空的，脚本中因此要做空值判断。

**设置图标名称与机箱类型**

这两个字段描述机器的外观属性，常用于图形界面呈现。

```bash
sudo hostnamectl set-icon-name computer-server
sudo hostnamectl set-chassis server
hostnamectl
```

输出：

```
   Static hostname: server02
 Pretty hostname: Web Server 01
         Icon name: computer-server
           Chassis: server
        Machine ID: c3f8e9a1b2d44f0e9c7d5a6b8e0f1a23
           Boot ID: b1a2c3d4-e5f6-4789-9abc-def012345678
  Operating System: Ubuntu 22.04.3 LTS
            Kernel: Linux 5.15.0-88-generic
      Architecture: x86-64
```

前两条命令分别把图标名称设为 computer-server、机箱类型设为 server，都需 root 权限且长期保存。第三条命令的输出里，Icon name 已变成 computer-server，Chassis 已变成 server。这次输出还多出了 Pretty hostname 一行，其值是前面设置过的 Web Server 01，说明漂亮主机名确实被持久保存了。虚拟化一行此次未出现，是因为示例环境的细节展示随配置而异。

**以结构化格式输出**

--json 让输出变成便于程序解析的格式，适合写脚本处理。

```bash
hostnamectl --json=short
```

输出：

```
{"StaticHostname":"server02","PrettyHostname":"Web Server 01","IconName":"computer-server","Chassis":"server","MachineID":"c3f8e9a1b2d44f0e9c7d5a6b8e0f1a23","BootID":"b1a2c3d4-e5f6-4789-9abc-def012345678","OperatingSystem":"Ubuntu 22.04.3 LTS","KernelName":"Linux","KernelRelease":"5.15.0-88-generic","Architecture":"x86-64"}
```

这一行是键值形式的结构化数据，每个字段以双引号括起的名字开头，后跟冒号和对应的值，字段之间用逗号分隔，整体用大括号包住。字段名与 status 输出里的项一一对应，例如 StaticHostname 对应静态主机名，KernelRelease 对应内核发行版本，程序可以直接按名取出所需值，而不必去解析对齐的文本。
