# iptables

## 功能

管理内核中的包过滤规则与地址转换规则

## 基本用法

```bash
iptables [-t 表名] {-A|-I|-D|-L|-F|-P} 链名 [匹配条件] [-j 动作]
```

iptables 把网络数据包的处理规则组织成表与链两层结构。表是按用途划分的规则集合，最常用的有 filter 表负责过滤放行与阻断、nat 表负责地址转换、mangle 表负责修改数据包的标记与服务类型等属性、raw 表负责在连接跟踪之前处理数据包。不指定表时默认操作 filter 表，这也是绝大多数简单防火墙规则所在的地方。

链是表里按数据包经过位置划分的规则序列。INPUT 链处理发往本机的数据包，OUTPUT 链处理本机发出的数据包，FORWARD 链处理经由本机转发的数据包，PREROUTING 链在路由决策之前处理数据包，POSTROUTING 链在路由决策之后处理数据包。filter 表通常使用 INPUT、OUTPUT、FORWARD 三条链，nat 表主要使用 PREROUTING 与 POSTROUTING 两条链，mangle 表五条链都可以使用，raw 表常用 PREROUTING 与 OUTPUT。要操作非默认的表，必须用 -t 明确指定，例如 -t nat 才会去改地址转换规则。

一条规则由匹配条件和动作两部分组成。匹配条件描述什么样的数据包算命中，例如 -p 指定协议、-s 指定来源地址、-d 指定目标地址、-i 指定进入的接口、-o 指定离开的接口、--sport 与 --dport 指定源端口与目标端口。这些条件可以叠加，叠加后表示同时满足。要注意 --sport 与 --dport 依赖 tcp 或 udp 协议的扩展，通常要和 -p tcp 或 -p udp 一起写才有意义。命中之后由 -j 指定动作，常见的有 ACCEPT 允许通过、DROP 直接丢弃且不回应、REJECT 拒绝并给对方一个回应、LOG 记录日志、MASQUERADE 做源地址伪装、DNAT 做目标地址转换、SNAT 修改源地址。

规则是按顺序逐条检查的，这是使用 iptables 时最需要记住的一点。数据包进入一条链后从上往下匹配，一旦命中某条规则就执行其动作并停止往下检查，因此把宽泛的规则放在前面会让后面的精确规则永远得不到执行。描述习惯上，-A 把新规则追加到链的末尾，-I 把新规则插入到链的最前面（也可以指定插入位置），调整规则顺序往往需要用 -I 指定序号或先删后插。

管理规则时，-L 列出规则，-n 让地址和端口以数字形式显示而不做名称解析，-v 显示详细统计，-t 配合查看其他表，--line-numbers 在每条规则前显示编号，有了编号就能用 -D 按编号删除规则。-F 清空一条链或整个表的所有规则，-P 设置链的默认策略。修改默认策略要格外小心，比如把 INPUT 默认策略设为 DROP 之前若没有放行 SSH 端口，很可能把自己锁在门外。

还有一点必须清楚：用 iptables 命令做的修改只保存在运行中的内核里，系统重启后就会丢失。要让规则长期生效，需要在配置完成后用 iptables-save 把当前规则导出到文件，并在系统启动时用 iptables-restore 重新载入，不同发行版通常也提供了各自的服务或配置机制来完成这件事。

## 常用选项

- `-t 表名`：指定要操作的表，可选 filter、nat、mangle、raw 等，省略时为默认的 filter 表。查看或添加地址转换规则时必须写 -t nat。

- `-A 链名`：在指定链的末尾追加一条规则。追加的规则排在现有规则之后，只有当前面的规则都没有命中时才会被检查。

- `-I 链名 [序号]`：在指定链的开头插入一条规则，给出序号时插入到该位置。因为规则从上到下匹配，插入位置的先后直接决定规则是否会被前面的规则抢先命中。

- `-D 链名 规则序号|规则内容`：从指定链中删除一条规则，可以按 --line-numbers 显示的序号删除，也可以把原来的完整规则内容原样写一遍来删除。

- `-L [链名]`：列出指定链或表中所有链的规则，不写链名时列出该表的全部链。常与 -n、-v、--line-numbers 搭配使用。

- `-F [链名]`：清空指定链或表中所有链的全部规则。注意它不会改变链的默认策略，需要时用 -P 另行设置。

- `-P 链名 策略`：设置链的默认策略，策略通常是 ACCEPT 或 DROP。当数据包没有命中任何规则时就按默认策略处理。

- `-p 协议`：按协议匹配数据包，常用值有 tcp、udp、icmp、all。写 all 表示匹配所有协议，也是省略 -p 时的默认效果。

- `-s 地址`：按来源地址匹配，可以是单个地址或 CIDR 网段，例如 192.168.1.100 或 192.168.1.0/24。写 0.0.0.0/0 表示任意来源。

- `-d 地址`：按目标地址匹配，写法与 -s 相同。用于限定规则只作用于发往特定地址的数据包。

- `--sport 端口`：按源端口匹配，需要配合 -p tcp 或 -p udp 使用，可以写单个端口或端口范围。

- `--dport 端口`：按目标端口匹配，同样需要配合 -p tcp 或 -p udp 使用，是开放或限制服务端口时最常用的条件。

- `-j 动作`：指定规则命中后执行的动作，常见动作有 ACCEPT、DROP、REJECT、LOG、MASQUERADE、DNAT、SNAT，动作后面还可以跟该动作自己的参数。

- `-i 接口`：按数据包进入本机时的网络接口匹配，例如 eth0、lo，常用于区分来自内网还是外网的流量。

- `-o 接口`：按数据包离开本机时的网络接口匹配，做 NAT 上网时常与 -o 一起指定外网接口。

- `-n`：以数字形式显示地址和端口，不做域名与服务名解析。查看规则时加上它可以让输出更快也更精确。

- `-v`：显示详细信息，包括每条规则匹配到的包数、字节数以及对应的网络接口，通常与 -L 一起用。

- `--line-numbers`：列出规则时显示每条规则在链中的序号，配合 -D 按序号删除规则非常方便。

## 常用用法示例

**查看过滤表的全部规则并统计**

用 -L 列出 filter 表的三条链，-n 让地址以数字显示，-v 显示每条规则命中了多少流量。

```bash
iptables -L -n -v
```

输出：

```
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
  245 17436 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0           
   12   720 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    3   180 DROP       tcp  --  *      *       192.168.1.100        0.0.0.0/0           

Chain FORWARD (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  eth1   eth0    192.168.1.0/24       0.0.0.0/0           

Chain OUTPUT (policy ACCEPT 188 packets, 13204 bytes)
 pkts bytes target     prot opt in     out     source               destination         
```

输出以 Chain 开头的行描述一条链及其默认策略，例如 INPUT (policy ACCEPT 0 packets, 0 bytes) 表示 INPUT 链默认放行，并且自上次清空以来没有数据包因默认策略被处理。下面的表头各列含义是：pkts 为该规则匹配到的包数，bytes 为匹配到的字节总数，target 为命中后执行的动作，prot 为匹配的协议，opt 为规则选项通常用 -- 占位，in 为进入接口，out 为离开接口，source 为来源地址，destination 为目标地址。星号表示任意接口，0.0.0.0/0 表示任意地址。末尾的 tcp dpt:22 是附加的匹配说明，表示匹配目标端口为 22 的 tcp 包，state RELATED,ESTABLISHED 表示只匹配已建立或相关的连接。

**开放本机的 SSH 端口**

用 -I 插入到 INPUT 链最前面，确保这条放行规则先于任何宽泛的拒绝规则被检查。

```bash
iptables -I INPUT -p tcp --dport 22 -j ACCEPT
```

输出：

```
（无输出）
```

iptables 在成功添加规则时保持安静，不打印任何内容。可以用 iptables -L INPUT -n -v 确认规则已经出现在链中，并观察 pkts 列是否随新的连接增长。

**封锁指定的来源地址**

丢弃来自某个地址的所有数据包，使用 DROP 时对方不会收到任何回应，连接会一直等待到超时。

```bash
iptables -A INPUT -s 203.0.113.50 -j DROP
```

输出：

```
（无输出）
```

这条规则被追加到 INPUT 链末尾。如果希望立即生效而不被前面的规则抢先命中，改用 -I INPUT 1 插入到第一条。被丢弃的连接在对方看来是网络不通，而不是端口关闭。

**拒绝访问并给出回应**

与 DROP 不同，REJECT 会主动向对方返回不可达信息，让对方立刻知道被拒绝。

```bash
iptables -A INPUT -p tcp --dport 23 -j REJECT --reject-with tcp-reset
```

输出：

```
（无输出）
```

--reject-with tcp-reset 让对方收到一个 TCP 复位包，连接尝试会马上失败而不是挂起。这对内网服务更友好，但也等于明确告诉对方端口是存在的。

**记录被丢弃的数据包**

LOG 动作只记录不拦截，常放在 DROP 规则之前用来观察有哪些流量被拒绝。

```bash
iptables -A INPUT -p tcp --dport 3306 -j LOG --log-prefix "IPT-mysql-drop: "
```

输出：

```
（无输出）
```

匹配的数据包会被写入系统日志，日志内容可以用 dmesg 或查看 /var/log 下的日志文件获得，前缀 IPT-mysql-drop 便于在大量日志中筛选。LOG 本身不会放行或丢弃数据包，需要另外写一条 DROP 或 ACCEPT 规则决定它的去向。

**配置端口转发**

在 nat 表的 PREROUTING 链做目标地址转换，把访问本机 8080 端口的流量转到内网主机的 80 端口。

```bash
iptables -t nat -A PREROUTING -p tcp --dport 8080 -j DNAT --to-destination 192.168.1.10:80
```

输出：

```
（无输出）
```

--to-destination 指定改写后的目标地址和端口。要让回程流量也正确返回，通常还需要一条 SNAT 或 MASQUERADE 规则，并且内核需要开启转发功能。转发的流量还会经过 filter 表的 FORWARD 链，因此那里也要有相应的放行规则。

**配置内网共享上网**

把来自内网网段、从外网接口离开的流量做源地址伪装，让多台内网机器共用一个公网地址上网。

```bash
iptables -t nat -A POSTROUTING -s 192.168.1.0/24 -o eth0 -j MASQUERADE
```

输出：

```
（无输出）
```

MASQUERADE 会自动使用外网接口当前的地址作为源地址，适合拨号或动态获取地址的场景。执行前需要确保系统已经开启 IP 转发，否则数据包不会进入 FORWARD 链。

**查看地址转换规则**

地址转换规则都在 nat 表里，必须用 -t nat 指定才能看到。

```bash
iptables -t nat -L -n -v
```

输出：

```
Chain PREROUTING (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
   18  1080 DNAT       tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:8080 to:192.168.1.10:80

Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy ACCEPT 64 packets, 4800 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain POSTROUTING (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
   56  4120 MASQUERADE  all  --  *      eth0    192.168.1.0/24       0.0.0.0/0           
```

PREROUTING 链中的 DNAT 规则末尾的 to:192.168.1.10:80 就是改写后的目标地址，POSTROUTING 链中的 MASQUERADE 规则 out 列为 eth0，表示只有从这个接口离开的流量才做伪装。nat 表的 INPUT 与 OUTPUT 链通常为空，这是因为地址转换主要发生在路由前后。

**按序号删除规则**

先用 --line-numbers 找到序号，再用 -D 删除，比重新写一遍规则内容更不容易出错。

```bash
iptables -L INPUT -n --line-numbers
iptables -D INPUT 4
iptables -L INPUT -n --line-numbers
```

输出：

```
Chain INPUT (policy ACCEPT)
num  target     prot opt source               destination         
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
2    ACCEPT     icmp --  0.0.0.0/0            0.0.0.0/0           
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4    DROP       tcp  --  192.168.1.100        0.0.0.0/0           

Chain INPUT (policy ACCEPT)
num  target     prot opt source               destination         
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
2    ACCEPT     icmp --  0.0.0.0/0            0.0.0.0/0           
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
```

第一段是删除前的列表，num 列显示第 4 条就是要删除的规则；删除命令本身没有输出；第二段是删除后的列表，原来的第 4 条已经消失。删除后后续规则的序号会自动前移，因此连续删除多条时要重新查看序号，或者从后往前删。

**清空规则并设置默认策略**

-F 清空所有规则，-P 设置链的默认策略，两者配合可以把防火墙恢复成一个明确的基线状态。

```bash
iptables -F
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT
iptables -L INPUT -n --line-numbers
```

输出：

```
Chain INPUT (policy DROP)
num  target     prot opt source               destination         
```

最后的列表为空，且 Chain 行显示 policy DROP，说明 INPUT 链已经没有任何规则，所有进入本机的数据包都会按默认策略被丢弃。实际操作时务必先写好放行 SSH 的规则再收紧默认策略，否则会中断自己的远程连接。这些改动只存在于当前运行的系统中，重启后会丢失，需要另外用 iptables-save 保存并用 iptables-restore 在启动时恢复。
