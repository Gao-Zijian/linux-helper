# timedatectl

## 功能

查看和配置系统的时间日期与时区相关设置

## 基本用法

```bash
timedatectl [子命令] [选项]
```

timedatectl 用来查看和控制系统的时间相关设置。不带任何参数直接执行，相当于 status 子命令，它把当前的时间状态以键值对列表的形式打印出来，包括本地时间、协调世界时、硬件时钟时间、所处时区、系统时钟是否已同步、时间同步服务是否开启以及硬件时钟是否按本地时间保存。每一项独占一行，字段名对齐在左侧，值在右侧，读起来非常直观。

要理解输出，先要分清几个时间概念。系统时钟是内核维护的软件时钟，系统运行时所有的时间读取都来自它。硬件时钟是主板上由电池供电的那块时钟，机器关机后仍继续走时，开机时系统通常读取它来初始化系统时钟。本地时间是把协调世界时按时区偏移换算后得到的时间，而协调世界时不带时区偏移。输出中的 RTC time 就是硬件时钟里保存的时间值，它按什么口径保存取决于最后一项设置。

配置操作通过以 set 开头的子命令完成。set-time 设定系统日期时间，set-timezone 设定时区，set-ntp 开启或关闭自动同步，set-local-rtc 决定硬件时钟保存的是协调世界时还是本地时间。这些操作都会改变系统状态，因此需要 root 权限，普通用户只能查看。设定时区之后，本地时间会立即按新时区的偏移重新换算，而协调世界时不受影响。开启自动同步后，系统会定期向网络时间源校准，手动设定的时间可能被随后的一次同步覆盖。

list-timezones 列出系统时区数据库中所有可用的时区名，数量很多，通常配合文本筛选工具查找需要的那一个。时区名采用区域加城市的形式，例如 Asia/Shanghai、America/New_York，选择时要选城市而不是笼统的区域。修改设置后再次执行 status 就能确认结果。整个命令面向的是操作系统层面的时间配置，读取时不需要额外权限，修改时才需要管理员身份。

在脚本中取值时，status 的对齐文本并不便于解析，命令提供了以结构化方式输出单个属性的能力，可以按属性名取出纯粹的值，例如只取时区名或只取同步服务的状态，省去文本处理的麻烦。

## 常用选项

- `status`：显示当前时间和日期的全部状态信息。这是默认子命令，输出包括本地时间、协调世界时、硬件时钟时间、时区、系统时钟同步状态、网络时间同步服务状态以及硬件时钟时制设置。

- `set-time`：设置系统日期和时间，后面跟一个用引号包住的字符串，可以是完整的日期加时间，也可以只有日期或只有时间。此操作需要 root 权限，执行成功时不打印任何内容。

- `set-timezone`：设置系统时区，后面跟时区数据库中的名字，例如 Asia/Shanghai。设置后本地时间会立即按新时区换算，需要 root 权限，执行成功时无输出。

- `list-timezones`：列出所有可用的时区名称，每行一个。输出很长，实际使用时通常接文本筛选工具来查找目标时区。

- `set-local-rtc`：设置硬件时钟的保存口径，参数用 0 或 1 表示。0 表示按协调世界时保存，这是推荐值；1 表示按本地时间保存，主要用于与某些不支持协调世界时硬件时钟的操作系统共处。需要 root 权限。

- `set-ntp`：开启或关闭网络时间同步服务，参数为 true 或 false。开启后系统会自动向时间源校准，需要 root 权限，执行成功时无输出。

- `--adjust-system-clock`：修改硬件时钟时制时，同时据此调整系统时钟。它是对相关设置行为的补充控制，一般不单独使用。

- `show`：以属性列表的形式输出内部状态，每个属性一行，适合程序读取。配合属性名参数可以只取某一项的值，避免解析对齐文本。

- `-p`：与 show 配合使用，指定要显示的属性名，例如 Timezone 或 NTP。

- `--value`：与 show 和 -p 配合使用，只输出属性值本身而不带属性名，便于直接赋给脚本变量。

- `-H`：操作指定的远程主机，后面跟用户名和主机名，需要目标机器支持远程调用。

- `--no-pager`：把结果直接输出到终端，不经过分页器，便于在脚本中捕获。

- `-h`：显示简短帮助信息并退出。

## 常用用法示例

**查看当前时间与时区状态**

不带参数执行，得到完整的键值对列表，这是最常用的查看方式。

```bash
timedatectl
```

输出：

```
               Local time: Mon 2024-01-15 10:30:05 CST
           Universal time: Mon 2024-01-15 02:30:05 UTC
                 RTC time: Mon 2024-01-15 02:30:05
                Time zone: Asia/Shanghai (CST, +0800)
System clock synchronized: yes
              NTP service: active
          RTC in local TZ: no
```

逐行说明如下。Local time 是本地时间 Mon 2024-01-15 10:30:05 CST，由协调世界时按时区偏移换算而来。Universal time 是协调世界时 Mon 2024-01-15 02:30:05 UTC，不带时区偏移。RTC time 是硬件时钟里的时间 Mon 2024-01-15 02:30:05，这里与协调世界时一致，因为硬件时钟按协调世界时保存。Time zone 是所处时区 Asia/Shanghai，括号里的 CST 是时区缩写，+0800 表示比协调世界时快八小时。System clock synchronized 为 yes，说明系统时钟已与可靠时间源同步。NTP service 为 active，说明网络时间同步服务正在运行。RTC in local TZ 为 no，说明硬件时钟按协调世界时而非本地时间保存，这是推荐设置。

**查找可用时区**

list-timezones 输出全部时区，配合筛选工具找出需要的名字。

```bash
timedatectl list-timezones | grep "^Asia/" | head -5
```

输出：

```
Asia/Almaty
Asia/Amman
Asia/Anadyr
Asia/Aqtau
Asia/Aqtobe
```

每一行是一个时区名，采用区域和城市组合的命名方式。这里先列出所有以 Asia/ 开头的时区，再取前五个，按字母顺序排列。查找具体城市时可以用更精确的筛选，例如 grep Shanghai 会找到 Asia/Shanghai。设置时区时要使用完整名字，不能只写区域部分。

**设置系统时区**

set-timezone 后面跟完整时区名，设置后本地时间立即按新时区换算。

```bash
sudo timedatectl set-timezone Asia/Shanghai
timedatectl | grep "Time zone"
```

输出：

```
                Time zone: Asia/Shanghai (CST, +0800)
```

第一条命令把时区设为 Asia/Shanghai，执行成功时没有任何输出。第二条命令筛出时区那一行，确认已经设置为亚洲上海时区，缩写 CST，偏移 +0800。若把时区改成 America/New_York，这一行会变成相应的 EST 或 EDT 以及负的偏移量，而协调世界时那一行不会变化，变的只是本地时间的换算结果。

**设置系统日期和时间**

set-time 接受完整的日期时间字符串，需要 root 权限。

```bash
sudo timedatectl set-time "2024-01-15 10:30:05"
timedatectl | grep "Local time"
```

输出：

```
               Local time: Mon 2024-01-15 10:30:05 CST
```

第一条命令执行成功时没有输出，这是正常的，说明系统时间已写入。第二条命令筛出本地时间一行，显示 Mon 2024-01-15 10:30:05 CST，与设定值一致。需要注意，如果网络时间同步服务处于开启状态，系统随后会自动校准，手动设定的时间可能被覆盖，因此手动设定前通常先关闭同步服务。普通用户执行第一条命令会收到需要认证或权限不足的提示。

**只设置日期或只设置时间**

set-time 也接受只含日期或只含时间的参数，未给出的部分保持不变。

```bash
sudo timedatectl set-time 2024-01-15
sudo timedatectl set-time 10:30:05
timedatectl | grep "Local time"
```

输出：

```
               Local time: Mon 2024-01-15 10:30:05 CST
```

第一条命令只改日期为 2024-01-15，第二条命令只改时间为 10:30:05，最后一行显示两者都已是设定值。两条命令执行成功时同样没有输出。这种方式适合只修正其中一个部分而不想动另一个的场景，例如发现日期错了但时间准确时，只传日期即可。

**开启或关闭时间自动同步**

set-ntp 用 true 和 false 控制网络时间同步服务的开关。

```bash
sudo timedatectl set-ntp false
timedatectl | grep "NTP service"
sudo timedatectl set-ntp true
timedatectl | grep "NTP service"
```

输出：

```
              NTP service: inactive
              NTP service: active
```

第一条命令关闭自动同步后，状态显示 inactive，表示服务已停止，此时手动设定的时间不会被覆盖。第三条命令重新开启后，状态变为 active，服务恢复运行，系统会周期性地向时间源校准。两处 set-ntp 命令本身执行成功时都没有输出。这个开关在做时间相关实验或需要冻结时间时非常有用。

**设置硬件时钟的时制**

set-local-rtc 决定硬件时钟按协调世界时还是本地时间保存。

```bash
sudo timedatectl set-local-rtc 1
timedatectl | grep "RTC in local TZ"
sudo timedatectl set-local-rtc 0
timedatectl | grep "RTC in local TZ"
```

输出：

```
          RTC in local TZ: yes
          RTC in local TZ: no
```

第一条命令用参数 1 把硬件时钟设为按本地时间保存，状态行显示 yes。第三条命令用参数 0 改回按协调世界时保存，状态行显示 no，这也是推荐值，因为协调世界时不受夏令时切换影响，能避免时间跳变。两条设置命令执行成功时都没有输出。只有在需要与不支持协调世界时硬件时钟的其他系统共处时，才考虑把它设成 yes。

**在脚本中读取单个属性**

show 配合属性名和值参数，可以只取出纯值供脚本使用。

```bash
timedatectl show -p Timezone --value
timedatectl show -p NTP --value
```

输出：

```
Asia/Shanghai
yes
```

第一行是 Timezone 属性的值，即 Asia/Shanghai，不带属性名和括号说明。第二行是 NTP 属性的值 yes，表示自动同步处于开启状态。与解析 status 的对齐文本相比，这种方式返回的结果干净，直接赋值给变量即可，例如 TZ_NAME=$(timedatectl show -p Timezone --value)，适合写在自动化脚本里做条件判断。
