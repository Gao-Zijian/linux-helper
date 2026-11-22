# telnet

## 功能

基于 Telnet 协议进行远程登录或测试端口连通性

## 基本用法

```bash
telnet [选项] [主机 [端口]]
```

telnet 是一个基于 Telnet 协议的远程登录工具。连上之后，本机的键盘输入会被送到远端，远端的输出会显示在本机终端上，就像坐在那台机器前面操作一样。最经典的用途是登录远程主机的命令行服务，例如 telnet 192.168.1.10 会尝试连接该主机的 23 端口并进入登录流程。它也可以在主机名后面直接跟一个端口号，例如 telnet 192.168.1.10 80，用来和测试某个服务端口是否监听、是否能正常对话。

不过要特别强调，Telnet 协议以明文方式传输所有数据，包括登录时输入的用户名和密码。任何在链路上抓包的人都能看到这些内容，因此它不适合在不可信的网络里做真正的远程管理，生产环境应改用加密的 SSH。如今 telnet 最常见的角色反而是网络排查：因为它能和目标端口建立一条原始的 TCP 连接并让你手工输入内容，所以常被用来确认某个端口是否开放、服务是否响应，以及服务返回的横幅信息是什么。

连上之后有一个必须知道的操作：按 Ctrl+]（即按住 Ctrl 再按右方括号）会进入 telnet 的本地命令模式，屏幕出现 telnet> 提示符，此时输入 quit 可以断开连接并退出，输入 close 只关闭当前连接而回到命令模式，输入 ? 可以查看所有可用命令。这个转义字符默认是 Ctrl+]，可以用 -e 修改，用 -E 彻底关闭。如果连接根本建立不起来，telnet 通常会在 Trying ... 之后打印 Connection refused 或超时提示，这也是判断端口状态的直接依据。

## 常用选项

- `-l 用户`：连接时把指定的用户名作为 USER 环境变量发给远端，用于自动登录。它要求远端支持 TELNET 的 NEW-ENVIRON 选项，并且隐含了 -a 的行为，例如 telnet -l alice 192.168.1.10。

- `-a`：尝试自动登录。它会通过 ENVIRON 选项把当前用户名（取自登录名）发给远端，省去手动输入用户名的步骤；若远端不支持该选项则退化为普通连接，例如 telnet -a 192.168.1.10。

- `-e 字符`：设置转义字符，默认是 Ctrl+]。连接过程中按下它会进入本地 telnet> 命令模式；若省略参数则不使用转义字符，例如 telnet -e '^P' host 把 Ctrl+P 设为转义键。书写时通常用 ^ 表示 Ctrl，如 ^] 代表 Ctrl+]。

- `-E`：禁用转义字符功能，使任何字符都不会被当作转义键。这样连接期间就无法用 Ctrl+] 回到命令模式，适合把 telnet 输出交给脚本处理，避免误触，例如 telnet -E host 80。

- `-8`：请求使用 8 位数据通道，即在输入输出两个方向上都尝试协商 TELNET 的 BINARY 选项。默认情况下 telnet 不是 8 位干净的，传输二进制数据或某些非 ASCII 内容时需要打开它，例如 telnet -8 host。

- `-K`：明确禁止自动登录远端系统，即使本地配置倾向于自动登录也不发送用户名。当你希望完全手工完成登录过程时使用它。

- `-N`：只使用数字主机地址，不尝试把 IP 反解析成符号主机名。在一些 BSD 与 macOS 版本上提供该选项，用于加快连接、避免 DNS 查询带来的延迟，例如 telnet -N 192.168.1.10。

- `-S 服务类型`：为 telnet 连接设置 IP 服务类型（TOS）字段，参数可以是数值，也可以是系统支持的符号名。用于给连接打上特定的 QoS 标记，例如 telnet -S 0x28 host。

- `-x`：在条件允许时打开数据流加密（依赖 Kerberos 等认证与加密机制）。并非所有系统和远端都支持，若不支持则不起作用；它的存在也提醒我们普通 telnet 默认是不加密的。

- `-4`：强制使用 IPv4 地址解析和连接，例如 telnet -4 host，避免优先走到 IPv6。

- `-6`：强制使用 IPv6 地址解析和连接，例如 telnet -6 host，仅在双方都支持 IPv6 时可用。

## 常用用法示例

**测试端口是否连通并查看交互过程**

用 telnet 加主机和端口建立连接，观察前几行输出即可判断端口状态。

```bash
telnet 192.168.1.10 80
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
```

逐行说明：Trying 行显示正在尝试连接的地址；Connected 行说明 TCP 连接已经建立，端口是开放的；Escape character is '^]' 提示按 Ctrl+] 可进入本地命令模式。此后光标停留，等待你输入内容发给对端，输入的内容会由 80 端口上的 Web 服务处理。要退出时按 Ctrl+]，在出现的 telnet> 提示符后输入 quit 回车即可。

**端口未开放时的表现**

连接一个没有服务监听的端口，telnet 会明确报错。

```bash
telnet 192.168.1.10 23
```

输出：

```
Trying 192.168.1.10...
telnet: connect to address 192.168.1.10: Connection refused
Unable to connect to remote host: Connection refused
```

Connection refused 表示目标主机可达但拒绝了该连接，通常说明该端口没有服务在监听，或被防火墙主动拒绝；这与超时不同，后者多见于主机不可达或报文被静默丢弃。

**手工发送 HTTP 请求**

连上 Web 服务的 80 端口后，可以直接用键盘敲入 HTTP 请求查看响应头。

```bash
telnet www.example.com 80
```

连接后输入以下内容再回车两次：

```
GET / HTTP/1.0
Host: www.example.com
```

输出（节选）：

```
HTTP/1.0 200 OK
Content-Type: text/html
Content-Length: 1256
Server: ECS (sjc/4E74)

<!doctype html>
<html>...
```

第一行是 HTTP 状态码 200，表示请求成功；随后几行是响应头，说明内容类型、长度和服务器信息；空行之后是网页正文。这种方式能直观看到服务器返回的原始内容，常用于调试 HTTP 服务。

**抓取服务横幅信息**

连上服务端口但不输入任何内容，很多服务会主动吐出版本横幅。

```bash
telnet mail.example.com 25
```

输出：

```
Trying 203.0.113.10...
Connected to mail.example.com.
Escape character is '^]'.
220 mail.example.com ESMTP Postfix
```

220 开头的行是 SMTP 服务器主动发送的问候语，里面常包含软件名称和版本，可用于识别服务类型；按 Ctrl+] 再输入 quit 退出。

**使用指定的用户名自动登录**

用 -l 把用户名发给远端，尝试跳过手工输入用户名的步骤。

```bash
telnet -l alice 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
Password:
```

远端支持 NEW-ENVIRON 时会自动填入 alice，于是直接提示输入密码；若不支持，仍会要求手工输入用户名。注意密码依然以明文传输。

**尝试自动登录当前用户**

用 -a 发送当前本地用户名。

```bash
telnet -a 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
Last login: Mon Nov 21 09:12:33 2026 from 192.168.1.5
```

远端接受了自动登录，直接进入系统并显示上次登录信息；这要求远端支持并信任 ENVIRON 选项。

**禁止自动登录**

用 -K 强制手工完成整个登录过程。

```bash
telnet -K 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
login:
```

即使本地有自动登录配置，这里仍出现 login: 提示等待手工输入用户名。

**修改转义字符**

用 -e 把转义键改成 Ctrl+P，避免与某些应用的快捷键冲突。

```bash
telnet -e '^P' 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^P'.
```

提示里的转义字符变成了 ^P，此后要进入命令模式需按 Ctrl+P 而不是 Ctrl+]。

**禁用转义字符**

用 -E 关闭转义功能，使所有输入都原样发给对端。

```bash
telnet -E 192.168.1.10 80
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
```

注意这里不再出现 Escape character is ... 的提示，因为没有任何字符能触发本地命令模式；要结束连接只能由对端关闭或用其他方式终止进程。

**请求 8 位数据通道**

用 -8 在连接中协商二进制传输。

```bash
telnet -8 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
```

输出外观和普通连接一样，区别是底层会尝试协商 BINARY 选项，使 8 位字节能够不被转义地传输，适合传输非 ASCII 数据。

**设置服务类型标记**

用 -S 给连接指定 TOS 值，用于配合网络的 QoS 策略。

```bash
telnet -S 0x28 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
```

输出本身不显示 TOS，需要在网络设备上查看数据包的 DSCP 标记才能确认设置是否生效。

**启用数据流加密（在支持的系统上）**

用 -x 请求加密传输，但依赖 Kerberos 等机制。

```bash
telnet -x 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
Warning: no encryption negotiated
```

若双方无法协商加密，会给出未加密的警告，此时通信仍是明文，不能当作安全通道使用。

**强制使用 IPv4**

用 -4 确保通过 IPv4 连接。

```bash
telnet -4 www.example.com 80
```

输出：

```
Trying 93.184.216.34...
Connected to www.example.com.
Escape character is '^]'.
```

Trying 行显示的是 IPv4 地址，说明没有解析到 IPv6。

**强制使用 IPv6**

用 -6 只走 IPv6。

```bash
telnet -6 ipv6.google.com 80
```

输出：

```
Trying 2404:6800:4005:80c::200e...
Connected to ipv6.google.com.
Escape character is '^]'.
```

Trying 行显示的是 IPv6 地址；若本机没有 IPv6 连通性，会得到 Network is unreachable 之类的错误。

**不解析主机名**

用 -N 让地址保持数字形式，避免反向 DNS 查询。

```bash
telnet -N 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is '^]'.
```

Connected 行不会试图显示 hostname，全部以 IP 呈现；该选项常见于 BSD 与 macOS 版本。

**进入本地命令模式查看可用命令**

不带主机参数直接运行 telnet，会先进入 telnet> 命令模式。

```bash
telnet
```

输出：

```
telnet> ?
Commands may be abbreviated.  Commands are:

close     close current connection
display   display operating parameters
open      connect to a site
quit      exit telnet
send      transmit special characters
set       set operating parameters
status    print status information
toggle    toggle operating parameters
z         suspend telnet
?         print help information
telnet>
```

提示符下可以用 open host [port] 发起连接，用 quit 退出；在连接过程中按 Ctrl+] 也会回到这个命令模式。
