# getent

## 功能

从名称服务切换库读取系统数据库中的条目

## 基本用法

```bash
getent [选项...] 数据库 [键...]
```

getent 用来查询系统数据库里的记录，它的特别之处在于并不固定去读某一个本地文件，而是按照 /etc/nsswitch.conf 中配置的来源顺序，通过名称服务切换（NSS）机制逐个查找。也就是说，同样查一个用户，结果可能来自本地的 /etc/passwd，也可能来自 LDAP 或 NIS；查一个主机名，结果可能来自 /etc/hosts，也可能由 DNS 返回。它把各种来源统一成一个入口，所以脚本里不必关心信息究竟存放在哪里，只要按数据库名和键去问即可。

用法是给出一个数据库名和一或多个键。给了键就只返回匹配的记录，不给键就列出该数据库支持的全部记录，但并非所有数据库都支持枚举，比如 ethers 就必须给键。常见的数据库包括 passwd（用户）、group（组）、hosts（主机名与地址）、services（服务与端口）、protocols（协议）、networks（网络名）等，此外还有 ahosts、ahostsv4、ahostsv6、shadow、gshadow、aliases、ethers、netgroup、initgroups、rpc 等。

理解它和直接查看 /etc/hosts 或直接用 DNS 查询工具的区别很重要：直接读 /etc/hosts 只能看到本地静态配置的那几行，看不到 DNS 里的域名；直接做 DNS 查询则只会得到 DNS 的答案，不会包含本机 hosts 文件里手工写的映射。getent 按 nsswitch 配置的顺序把两类来源都纳入，因此看到的结果更接近系统实际解析时使用的结果，这正是排查"为什么这个域名在本机能通、别的机器不通"这类问题时的价值所在。需要批量查询时，只要一次给出多个键，它会依次输出每条匹配记录，省去反复调用。

## 常用选项

- `hosts`：主机数据库。给主机名就返回其地址，给 IPv4 或 IPv6 地址就做反向查询返回主机名；不给键则枚举主机表。结果取决于 /etc/nsswitch.conf 中 hosts 一行的配置顺序。
- `ahosts`：与 hosts 类似，但内部调用 getaddrinfo，给键时返回所有套接字地址结构，结果中会把 IPv4 和 IPv6 地址都列出来。ahostsv4 与 ahostsv6 分别只取 IPv4 和 IPv6 地址。
- `passwd`：用户账号数据库。给用户名或 UID 返回对应的一条记录，不给键则列出全部用户；来源可以是 /etc/passwd，也可以是 NSS 配置中的其他后端。
- `group`：用户组数据库。给组名或 GID 返回对应记录，不给键则列出全部组。
- `services`：网络服务数据库，记录服务名与端口号、协议的对应关系。给服务名或端口号查询，不给键则列出全部服务。
- `protocols`：网络协议数据库，记录协议名与协议编号。给协议名或编号查询，不给键则列出全部协议。
- `networks`：网络名数据库，记录网络名与网络地址的对应关系。给网络名或地址查询，不给键则列出全部网络。
- `shadow`：影子口令数据库，给用户名查询对应记录，不给键则枚举；通常需要相应权限才能读取。
- `gshadow`：组影子口令数据库，给组名查询对应记录。
- `aliases`：邮件别名数据库，给别名查询对应的邮件目标。
- `ethers`：以太网地址数据库，给主机名或 MAC 地址查询另一端的地址。该数据库不支持枚举，必须提供键。
- `netgroup`：网络组数据库，给一个网络组名查询其中的主机、用户和域三元组；也可以给三个键做匹配。不支持枚举。
- `initgroups`：给定用户名，列出其所属的所有组。不支持枚举，必须提供键。
- `rpc`：RPC 程序号数据库，给程序名或编号查询对应记录。
- `-s 服务` / `--service 服务`：用指定的 NSS 服务覆盖所有数据库。例如 getent -s files passwd 强制只从本地文件查用户，绕过 LDAP 等网络来源，用于确认本地文件里究竟有什么。
- `-s 数据库:服务` / `--service 数据库:服务`：只对指定数据库用指定服务覆盖，其余数据库照旧。该选项可以重复多次，但同一数据库以最后一次为准。
- `-i` / `--no-idn`：在 ahosts 及 getaddrinfo 的查询中禁用国际化域名编码，避免自动把非 ASCII 域名转成 punycode。处理不支持 IDN 的环境时可能用到。
- `-?` / `--help`：打印用法摘要后退出。
- `--usage`：打印简短的用法说明后退出。
- `-V` / `--version`：打印版本信息、许可证与免责声明后退出。

## 常用用法示例

**按域名查询主机地址并解释字段**

getent hosts 返回的结果只包含地址和规范主机名，格式紧凑，适合脚本取值。

```bash
getent hosts example.com
```

输出：

```
93.184.215.14   example.com
```

第一列是查到的 IP 地址，第二列是对应的主机名。若该主机配了多条地址或别名，会按需出现多行或在同一行列多个名字；若 nsswitch 中 hosts 配置了文件优先，则 /etc/hosts 里的静态映射会先于 DNS 结果返回。

**查询本机 localhost 的映射**

不带外部网络也能验证本地主机表是否被正确读取。

```bash
getent hosts localhost
```

输出：

```
127.0.0.1       localhost
::1             localhost ip6-localhost ip6-loopback
```

第一行是 IPv4 的回环地址 127.0.0.1，第二行是 IPv6 的回环地址 ::1，后面跟的是该地址对应的所有别名。能看到 IPv6 行说明本地主机表里配置了 IPv6 映射。

**按 IP 地址做反向查询**

给 getent hosts 一个地址，它会返回对应的主机名。

```bash
getent hosts 8.8.8.8
```

输出：

```
8.8.8.8         dns.google
```

这里第一列是给定的地址，第二列是反查得到的名字。若该地址没有配置 PTR 记录或本地映射，命令可能没有任何输出。

**查询指定用户并解释 passwd 字段**

passwd 数据库的一行包含七个用冒号分隔的字段。

```bash
getent passwd root
```

输出：

```
root:x:0:0:root:/root:/bin/bash
```

七个字段依次是：用户名 root；密码字段 x（真正的口令放在 shadow 中）；UID 为 0；GID 为 0；用户描述或全名 root；家目录 /root；登录 shell 为 /bin/bash。若某用户不允许登录，最后一个字段常是 /sbin/nologin 或 /usr/sbin/nologin。

**按 UID 查询用户名**

数字键会被当成 UID 处理，方便从权限信息反查用户。

```bash
getent passwd 1000
```

输出：

```
alice:x:1000:1000:Alice:/home/alice:/bin/bash
```

这里返回的是 UID 为 1000 的用户记录，字段含义与上例相同。

**列出全部用户**

不给键时枚举整个 passwd 数据库，按 nsswitch 配置汇总各来源的账号。

```bash
getent passwd
```

输出形如：

```
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
alice:x:1000:1000:Alice:/home/alice:/bin/bash
```

每行一个用户，字段依次同上。相比直接 cat /etc/passwd，这个结果还可能包含 LDAP、NIS 等网络来源的账号。

**查询指定用户组**

group 数据库的一行包含四个字段。

```bash
getent group sudo
```

输出：

```
sudo:x:27:alice,bob
```

字段依次是：组名 sudo；组密码字段 x；GID 为 27；属于该组的用户列表 alice,bob。列表为空时最后一个字段留空。

**按 GID 查询组名**

数字键被当作 GID 处理。

```bash
getent group 27
```

输出：

```
sudo:x:27:alice,bob
```

返回 GID 为 27 的组记录。

**查询服务名与端口的对应**

services 数据库记录服务占用的端口和协议。

```bash
getent services ssh
```

输出：

```
ssh             22/tcp
```

第一列是服务名，第二列是端口号与协议。

**按端口号反查服务**

给数字键会按端口号查询。

```bash
getent services 80
```

输出：

```
http            80/tcp
www             80/tcp
```

同一个端口可能对应多个服务别名，因此会输出多行。

**查询网络协议编号**

protocols 数据库记录协议名与编号。

```bash
getent protocols tcp
```

输出：

```
tcp             6
```

第一列是协议名，第二列是协议编号，这里 TCP 的编号是 6。

**查询网络名与地址**

networks 数据库记录网络名对应的网络地址。

```bash
getent networks
```

输出形如：

```
loopback        127.0.0.0
link-local      169.254.0.0
```

第一列是网络名，第二列是网络地址。

**强制只从本地文件查询用户**

用 -s files 覆盖 nsswitch 配置，只读取本地文件。

```bash
getent -s files passwd root
```

输出：

```
root:x:0:0:root:/root:/bin/bash
```

这样可以直接确认 /etc/passwd 里的内容，而不受 LDAP 等网络来源干扰；若某个账号只存在于网络服务中，这条命令就查不到它。

**对比不同来源的解析结果**

分别指定 files 和 dns，可以看出本地映射与 DNS 答案的差异。

```bash
getent -s files hosts localhost
getent -s dns hosts example.com
```

输出：

```
127.0.0.1       localhost
93.184.215.14   example.com
```

第一条只查本地文件，所以能看到 localhost 的静态映射；第二条只查 DNS，因此能拿到公网域名地址。默认情况下 getent 会按 nsswitch 的顺序自动尝试所有来源，无需手工指定。

**一次批量查询多个键**

给出多个键时，getent 会依次输出各自的匹配记录。

```bash
getent passwd root daemon bin
```

输出：

```
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
```

每行对应一个键的结果，键的顺序与输出顺序一致；查不到的键不会产生输出，脚本中要注意结果条数可能少于键的个数。

**使用 ahosts 一次拿到所有地址**

ahosts 会调用 getaddrinfo，把 IPv4 与 IPv6 地址都列出来。

```bash
getent ahosts example.com
```

输出形如：

```
93.184.215.14   STREAM example.com
93.184.215.14   DGRAM
93.184.215.14   RAW
2606:2800:21f:... STREAM example.com
```

每行依次是地址、套接字类型（STREAM、DGRAM、RAW）和规范的主机名；ahostsv4、ahostsv6 则分别只返回 IPv4 或 IPv6 版本的这类结果。
