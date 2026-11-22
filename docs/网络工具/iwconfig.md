# iwconfig

## 功能

配置和查看无线网络接口参数

## 基本用法

```bash
iwconfig [接口] [参数...]
```

iwconfig 是专门针对无线网卡的配置与查看工具，它与配置有线接口的 ifconfig 风格相似，但关注的是无线网络特有的那些属性。不带参数运行时，它会列出系统里所有支持无线扩展的设备，显示每个设备当前连接到的网络名、工作模式、频率、关联的接入点、速率、发射功率以及链路质量等信息；在接口名后面给出参数，则可以修改对应的无线属性。

它管理的参数大体分几类。身份与拓扑方面包括 essid 设置网络名、mode 设置工作模式、ap 指定要关联的接入点、nick 设置本站的昵称；射频方面包括 channel 或 freq 设置信道和频率、txpower 设置发射功率、sens 设置灵敏度；传输方面包括 rate 设置速率、retry 设置重传策略、rts 和 frag 设置阈值；另外还有 power 管理省电、key 或 enc 设置加密密钥、commit 强制应用待生效的更改。参数名都支持缩写，取值小于 1000 通常被当作信道号，大于 1000 被当作以赫兹为单位的频率，频率还能用 k、M、G 作为后缀，例如 2.46G。

查看输出时，ESSID 告诉你当前属于哪个无线网络，Access Point 显示关联到的接入点 MAC，全零地址意味着还没关联成功。Link quality、Signal level、Noise level 来自内核的无线统计，用来判断信号强弱，数值大小依赖具体驱动，不同硬件之间不宜直接横向比较。输出中参数值前的等号表示该项被固定为该值，冒号表示处于自动模式、显示的是当前值且可能变化。

需要注意，无线参数能否设置、取值范围多大完全取决于网卡和驱动，不是所有设备都支持全部选项，设置了不被支持的值通常会被忽略或报错，具体要以所用硬件的说明为准。修改类操作需要管理员权限且是临时的，重启后会丢失；另外如需查看可用信道、扫描附近网络等更完整的信息，通常要配合 iwlist 使用。

## 常用选项

- `interface`：指定要查看或配置的无线接口名，例如 wlan0。不指定时显示所有支持无线扩展的设备。

- `--help`：显示帮助信息，列出可用的参数与语法。

- `--version`：显示工具的版本信息。

- `essid X`：设置 ESSID，也叫网络名，某些产品称为 Domain ID。ESSID 用来识别属于同一虚拟网络的一组 cell，支持通过中继或基础设施实现的透明漫游。部分网卡可用 off 或 any 关闭 ESSID 检查进入混杂状态，用 on 重新开启；如果网络名本身恰好是 off、on、any，需要用 -- 转义。

- `nwid N`：设置 Network ID，用于区分相邻无线网络、创建逻辑上共存的无线网络并识别同一 cell 的节点。该参数主要用于 802.11 之前的旧硬件，现代 802.11 网络用 ESSID 和接入点地址实现类似功能。

- `nick[name]`（`nickname`）：设置本站的昵称或站点名。这个字段不被 MAC、IP、TCP 等协议使用，对实际联网配置基本没有作用，只有少数无线诊断工具可能会用到。

- `mode M`：设置设备的工作模式，取值取决于网络拓扑。Ad-Hoc 表示无接入点的单 cell 网络，Managed 表示连接到由多个接入点组成、可漫游的网络，Master 表示本节点作为接入点，Repeater 表示在其他无线节点间转发数据，Secondary 表示备份主节点或中继，Monitor 表示不关联任何 cell、被动监听该频率上的所有包，Auto 表示自动模式。

- `freq F`：设置工作频率。小于 1000 的值按信道号解释，大于 1000 的按赫兹频率解释，可加 k、M、G 后缀，例如 2.46G；受法规限制，某些频率可能不可用。Managed 模式下信道通常由接入点决定，驱动可能拒绝设置；off 或 auto 可让网卡自动挑选最佳信道，前提是硬件支持。

- `channel C`：设置工作信道，语义与 freq 基本一致，小于 1000 的值被当作信道号。信道一般从 1 开始，可用 iwlist 查看可用信道和当前信道。

- `ap A`：强制网卡关联到指定的接入点。该地址是接入点的 cell identity，由无线扫描报告，可能和接入点的网络 MAC 地址不同；点到点链路中设为对端地址，ad-hoc 链路中设为该网络的 cell identity。连接质量过低时驱动可能自动恢复为自动模式；off 重新启用自动模式但不改变当前接入点，any 或 auto 强制重新关联当前最佳的接入点。

- `sens S`：设置灵敏度阈值，即设备对弱信号、干扰等恶劣条件的敏感程度。正值被当作硬件原始值或百分比，负值被当作 dBm。现代网卡中它通常控制切换与漫游阈值，低于该信号水平时开始寻找更好的接入点；老式网卡中则控制判断信道忙的 defer 阈值和接收阈值。

- `rate R`（`bit`、`bitrates`）：设置比特率，单位是比特每秒。可加 k、M、G 后缀表示 10 的三次方、六次方、九次方倍；小于 1000 的值是和设备相关的索引。auto 启用自动速率模式，噪声大时可退到较低速率，多数网卡默认如此；fixed 回到固定速率。若指定速率后再附加 auto，驱动会使用不高于该值的所有速率。

- `rts[_threshold] RT`：设置 RTS/CTS 阈值，即触发请求发送握手的最小包大小。握手能确保在隐藏节点或节点密集环境下的信道空闲，但会增加开销；把阈值设到等于最大包大小相当于关闭该机制，也可用 auto、fixed 或 off。

- `frag[mentation_threshold] FT`：设置分片阈值，即最大分片大小。分片在高噪声环境中能减少错误代价，但通常增加开销；某些网卡还用它控制帧突发，可设为 auto、fixed 或 off。

- `enc E`（`key`、`encryption`）：操作加密密钥和安全模式。密钥可写成十六进制形式如 XXXX-XXXX-XXXX-XXXX，ASCII 字符串用 s: 前缀如 s:password；在密钥前后加 [index] 可设置非当前密钥而不切换活动密钥，只输入 [index] 则切换活动密钥。off 关闭加密，on 重新开启。安全模式 open 通常不使用认证，restricted 只接受加密会话；设置多个密钥需要多条 key 指令。

- `power P`：操作电源管理参数与模式。period 设置唤醒间隔，timeout 设置进入睡眠前的超时，saving 设置通用省电级别，可加 min、max 修饰；默认单位是秒，也可用 m 表示毫秒、u 表示微秒。off 关闭电源管理，on 开启。模式 all 接收所有包，unicast 只收单播丢弃组播广播，multicast 只收组播广播丢弃单播。

- `retry R`：设置 MAC 层重传行为。limit 指定最大重试次数，是无单位的绝对值；lifetime 指定重试的最长时间，默认秒，可用 m、u 表示毫秒微秒。可用 short、long、min、max 修饰边界，例如 802.11 中 min limit 指非 RTS/CTS 包的短重试上限。

- `modu[lation] M`：强制网卡只使用指定的一组调制方式，可用于修复互操作问题；可用调制取决于网卡和驱动，能用 iwlist modulation 查询，auto 让网卡自行选择最佳方式。

- `commit`：强制应用待生效的更改。有些网卡不会立即应用通过无线扩展做的修改，而是聚合起来或等接口启用时才应用，该命令强制提交所有待处理改动，通常不需要，调试时可能有用。

## 常用用法示例

**查看无线接口状态**

不带参数运行，列出所有支持无线扩展的设备及其当前状态，这是最常用的一条命令。

```bash
iwconfig
```

输出（典型）：

```
wlan0     IEEE 802.11  ESSID:"MyHomeWiFi"
          Mode:Managed  Frequency:2.437 GHz  Access Point: 00:1A:2B:3C:4D:5E
          Bit Rate=65 Mb/s   Tx-Power=20 dBm
          Retry short limit:7   RTS thr:off   Fragment thr:off
          Power Management:off
          Link Quality=70/70  Signal level=-40 dBm  Noise level=-95 dBm
          Rx invalid nwid:0  Rx invalid crypt:0  Rx invalid frag:0
          Tx excessive retries:0  Invalid misc:12  Missed beacon:0
```

逐字段解释：

- `wlan0` 是无线接口名，`IEEE 802.11` 表示该设备使用的 MAC 协议。
- `ESSID:"MyHomeWiFi"` 是当前所属的网络名，用来识别同一虚拟网络，双引号里是网络名字符串。
- `Mode:Managed` 是工作模式，这里为受管模式，表示连接到接入点；其他可能值有 Ad-Hoc、Master、Monitor 等。
- `Frequency:2.437 GHz` 是当前工作频率，对应 2.4GHz 频段的第 6 信道。
- `Access Point: 00:1A:2B:3C:4D:5E` 是当前关联接入点的 cell identity。若为全零 `00:00:00:00:00:00`，说明网卡没能关联上接入点，通常是配置有问题；ad-hoc 模式下这一字段显示为 Cell。
- `Bit Rate=65 Mb/s` 是当前比特率，值前的等号表示速率被固定为 65 Mb/s；若显示为 `Bit Rate:65 Mb/s` 这样的冒号形式，则表示处于自动模式，当前值可能随信号变化。
- `Tx-Power=20 dBm` 是发射功率，以 dBm 表示，换算关系是 P = 30 + 10·log(W)；设为以 mW 为后缀的值时会自动换算成 dBm。
- `Retry short limit:7` 是重试设置，这里是短重试上限为 7 次。
- `RTS thr:off` 和 `Fragment thr:off` 分别是 RTS/CTS 阈值和分片阈值，off 表示对应的阈值机制处于特定默认或关闭状态。
- `Power Management:off` 表示电源管理已关闭；开启时会显示 period、timeout、saving 以及 all、unicast、multicast 等模式信息。开启省电可能降低响应性，排障时通常先关闭。
- `Link Quality=70/70` 是链路总体质量，分子是当前值、分母是最大值；它综合了误码率、信号质量等因素，完全依赖驱动和硬件，不同设备之间不能直接比较。
- `Signal level=-40 dBm` 是接收信号强度，即 RSSI，数值越接近 0 表示信号越强，-40 dBm 属于很强的信号。单位可能是 dBm 也可能是驱动自定义单位。
- `Noise level=-95 dBm` 是背景噪声水平，越负表示噪声越小；结合信号强度可估算信噪比。是否显示这一项取决于驱动，有些设备不会输出该字段。
- `Rx invalid nwid:0` 是收到但 NWID 或 ESSID 不符的包数，非零可能意味着附近有同频的其他网络或配置不匹配。
- `Rx invalid crypt:0` 是硬件无法解密的包数，非零通常说明加密设置不一致。
- `Rx invalid frag:0` 是分片重组失败的包数，非零往往意味着分片丢失。
- `Tx excessive retries:0` 是多次重试仍发送失败的包数，非零说明链路质量差或对端有问题。
- `Invalid misc:12` 是其他与无线操作相关的丢包数。
- `Missed beacon:0` 是漏收的周期性信标数，持续增长通常表示网卡已移出接入点覆盖范围。

**只查看指定的无线接口**

系统是单无线网卡时差别不大，但有多块无线设备时，指定接口名能只看目标设备。

```bash
iwconfig wlan0
```

输出只包含 wlan0 那一段，字段含义与上一示例完全相同。

**设置网络名 ESSID**

连接到某个无线网络时，第一步通常是设置正确的 ESSID。

```bash
sudo iwconfig wlan0 essid "MyHomeWiFi"
```

设置后用 iwconfig wlan0 确认 ESSID 字段变成 MyHomeWiFi。如果网络名本身含空格，必须用引号包住；ESSID 区分大小写，大小写写错会导致连不上。

**关闭 ESSID 检查**

部分网卡支持忽略 ESSID 进入混杂状态，用于探测或调试。

```bash
sudo iwconfig wlan0 essid any
sudo iwconfig wlan0 essid off
```

any 让网卡接受任意网络的 ESSID，off 的含义类似。用 on 可重新开启检查。不是所有驱动都支持这些特殊值，不支持时会报错。

**设置工作模式**

把无线网卡设为受管模式以连接日常无线路由器，或设为监听模式抓取无线帧。

```bash
sudo iwconfig wlan0 mode Managed
sudo iwconfig wlan0 mode Monitor
```

第一条设置受管模式，第二条设置监听模式。设置后可用 iwconfig wlan0 查看 Mode 字段是否已改变；监听模式常用于无线安全分析，普通上网用 Managed 即可。

**设置工作信道**

在 ad-hoc 网络或作为接入点时，常常需要手工指定信道。

```bash
sudo iwconfig wlan0 channel 6
```

这条把 wlan0 设到第 6 信道，也可用频率写法 `sudo iwconfig wlan0 freq 2.437G` 达到同样目的。在 Managed 模式下信道由接入点决定，驱动往往会拒绝该设置；可用 iwlist 查看当前信道和可用信道。

**指定要关联的接入点**

当周围有多个同名网络时，强制关联到指定 MAC 的接入点可以避免连错。

```bash
sudo iwconfig wlan0 ap 00:1A:2B:3C:4D:5E
```

设置后查看 Access Point 字段应显示该地址。如果信号太差，驱动可能自动回到自动关联模式；用 ap off 恢复自动模式，用 ap any 强制重新关联当前最佳接入点。

**调整传输速率**

在信号嘈杂的环境里，把速率固定到较低值有时反而更稳定。

```bash
sudo iwconfig wlan0 rate 11M
sudo iwconfig wlan0 rate auto
```

第一条把速率固定为 11 Mb/s，第二条恢复自动速率模式。自动模式下网卡会根据信号好坏在支持的速率间切换，一般是更稳妥的默认选择。

**设置发射功率**

有些网卡允许调整发射功率，降低功率可以减少干扰和耗电。

```bash
sudo iwconfig wlan0 txpower 10
```

这条把发射功率设为 10 dBm；也可用 mW 后缀写成功率值，工具会自动换算成 dBm。并非所有驱动都支持修改发射功率，且受法规限制不能随意调高。

**设置电源管理**

开启省电能延长笔记本续航，但在信号弱时可能造成丢包或延迟升高。

```bash
sudo iwconfig wlan0 power on
sudo iwconfig wlan0 power timeout 100
```

第一条开启电源管理，第二条设置进入睡眠前的超时为 100 秒。排障无线不稳定问题时，常尝试用 power off 关闭省电来排除干扰因素。

**设置重传策略**

调整 MAC 层的重试上限可以影响弱信号下的连接韧性。

```bash
sudo iwconfig wlan0 retry limit 15
```

这条把最大重试次数设为 15 次。也可用 lifetime 指定重试的最长时间，或用 short、long、min、max 修饰边界；具体支持情况依驱动而定。

**设置灵敏度阈值**

在高密度无线环境中，调整漫游阈值可以让网卡更早切换到信号更好的接入点。

```bash
sudo iwconfig wlan0 sens -80
```

负值被解释为 dBm，这里设为 -80 dBm。现代网卡中该值通常控制切换阈值，老式网卡中则与判断信道忙的阈值相关；设置不当会导致频繁切换或迟迟不切换。

**设置网卡昵称**

部分无线工具会显示本站的昵称，它不影响实际联网。

```bash
sudo iwconfig wlan0 nick "my-laptop"
```

设置后有些诊断工具会显示这个昵称，但 MAC、IP 等协议并不使用它，因此对连通性没有影响。

**设置加密密钥**

连接使用 WEP 加密的老式网络时需要设置密钥，现代 WPA 网络一般由 wpa_supplicant 等工具处理。

```bash
sudo iwconfig wlan0 key s:mypassword
sudo iwconfig wlan0 key off
```

第一条用 s: 前缀把 ASCII 字符串设为密钥，第二条关闭加密。密钥也可写成十六进制形式；设置多个密钥需要多条 key 指令，并可用 [index] 指定密钥索引。

**强制应用挂起的更改**

某些网卡不会立即应用无线参数的修改，聚合后等接口启用时才生效。

```bash
sudo iwconfig wlan0 commit
```

这条强制提交所有待生效的修改，通常用于调试。多数情况下驱动会立即应用更改，无需执行此命令。

**查看帮助与版本**

用 --help 和 --version 快速查看支持的参数和当前工具版本。

```bash
iwconfig --help
iwconfig --version
```

第一条列出简要的参数说明，第二条打印版本号，便于确认环境里安装的是哪个版本。

**注意工具的定位与临时性**

iwconfig 依靠内核的无线扩展机制工作，所做的是临时修改，重启之后不再保留。

```bash
iwconfig wlan0
sudo systemctl restart NetworkManager
iwconfig wlan0
```

重启网络服务后，之前用 iwconfig 设置的 ESSID、信道等往往会被配置文件或管理工具覆盖。要永久保存无线配置，应写进 wpa_supplicant、NetworkManager 或发行版的网络配置文件。

需要说明的是，iwconfig 属于较早的无线工具集，它依赖的无线扩展机制如今已被更现代的 nl80211 接口取代，对应的替代工具是 iw。新内核中无线扩展正逐步被淘汰，很多新驱动只支持 nl80211，此时 iwconfig 基本无法发挥作用。不过在大量旧系统、嵌入式设备和现存脚本中它依然广泛存在，理解它的输出与用法仍有现实价值；扫描热点、查看能力等更完整的查询通常要配合同一工具集的 iwlist 完成。
