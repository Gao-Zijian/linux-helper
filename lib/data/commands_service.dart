import '../models/command.dart';

final List<LinuxCommand> serviceCommands = [
  LinuxCommand(
    name: 'mail root 0',
    category: CategoryId.service,
    function: '在指定时间一次性执行任务',
    basicUsage: '''```bash
at [选项] 时间
at [选项] -t 时间参数
at -l
at -d 作业号...
at -c 作业号...
```

at 把你交给它的一批命令保存起来，交给后台的 atd 服务，到了指定时刻再由 atd 把命令执行一遍。它安排的任务只运行一次，运行完毕就从队列里消失，不会像周期任务那样反复触发。命令的来源有两个：一是标准输入，二是由 -f 指定的文件。

交互使用时，先输入 `at` 加上时间，例如 `at 10:00 tomorrow`，随后终端会给出 `at>` 提示符。此时逐行输入要执行的命令，每输完一行按回车，全部输完后另起一行按 Ctrl-D 结束输入。结束的那一刻 at 会打印一行确认信息，形如 `job 1 at Tue Jan 16 10:00:00 2024`，其中的数字是作业号，后面是作业真正会执行的时间，务必记住这个号码，后续查看、删除、导出作业都要靠它。

```bash
at 10:00 tomorrow
at> echo "备份开始" >> /var/log/backup.log
at> /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
at> ^D
```

at 会尽量还原提交任务时的现场：提交那一刻的工作目录、绝大多数环境变量以及 umask 都会被记录下来，等真正执行时再恢复，所以脚本里依赖的相对路径和自定义变量通常能照常工作。命令若产生标准输出或标准错误，系统会用邮件把它们发给提交任务的用户；如果只想知道任务是否跑过，而不关心输出内容，可以用 -m 强制通知。

时间的写法很灵活，值得逐项弄清楚。写 `HH:MM` 表示当天某个时刻，若这个时刻已经过去，则自动顺延到第二天；midnight、noon、teatime 分别代表午夜、中午和下午四点，时刻后面还能跟 AM 或 PM 表明上午或下午。相对时间写成 `now + 数量 单位`，单位可以是 minutes、hours、days、weeks，例如 `now + 5 minutes` 表示五分钟后。时刻后面加 today 或 tomorrow 可以明确是今天还是明天。要指定具体日期，可以把日期写在时刻之后，接受的形式有月份名称加日期再加可选的年份，以及 MMDDYY、MM/DD/YY、DD.MM.YY、YYYY-MM-DD 这几种数字写法。

日期的位置和格式都有讲究。规定要求日期跟在一天中的时刻之后，因此 `at 10:00 2024-01-15` 是合法写法，而 `at 2024-01-01 10:00` 把日期放在前面就不符合这个顺序；斜杠形式要求两位年份，`01/15/2024` 这种四位年份的写法并不在支持之列，改用 `2024-01-15` 或 `01/15/24` 才稳妥。此外，时刻写成 24 点、把月份写成 13 这类超出范围的数字，同样无法被识别，at 会直接报时间无法解析的错误，既不保存作业，也不生成作业号。

除了交互输入，还可以用 -f 让 at 直接读取一个现成的脚本文件，或者用管道把别的命令生成的文本送进来，后者在脚本里动态安排任务时尤其方便。要是手头的时间已经是一个数字串，-t 选项允许用 touch -t 风格的参数直接指定时刻，省去把数字拼回自然语言的麻烦。

作业被放进以单个字母命名的队列，普通 at 作业默认进入 a 队列。atq 或等价的 `at -l` 列出排队中的作业，atrm 或 `at -d` 按作业号删除，`at -c` 则把某个作业届时真正执行的完整脚本打印出来检查。普通用户只能看到和管理自己的作业，超级用户能看到所有人的作业。用户能否使用 at 由 /etc/at.allow 和 /etc/at.deny 两个文件决定。''',
    options: '''- `-l`：列出当前排队等待执行的作业，是 atq 的别名。每行给出一个作业，包含作业号、执行时间、所在队列和提交用户；普通用户只看到自己的作业，超级用户看到全部。

- `-d 作业号...`：删除指定编号的作业，是 atrm 的别名。它和 atq 配合最紧密，先用 atq 查到号码，再用这个选项取消。删除成功时不打印任何内容，用 atq 复查即可确认。

- `-c 作业号...`：把指定作业的内容输出到标准输出。输出的是一份完整的 shell 脚本，包含记录下来的环境变量、工作目录以及你输入的命令，用来在任务执行前核对内容是否正确。

- `-m`：作业执行完毕后向提交用户发送邮件，即使命令没有产生任何输出也照发。默认只在有输出时才发信，加上它就会收到一封告知任务已完成的通知。

- `-f 文件`：从指定文件读取要执行的命令，而不是从标准输入逐行输入。适合把已经写好的脚本交给 at 定时运行，免去交互式粘贴的麻烦。

- `-q 队列`：把作业放入指定队列。队列名是单个字母，范围是 a 到 z 以及 A 到 Z，字母越靠后运行时的 nice 值越高、优先级越低；a 是 at 的默认队列。若使用大写字母队列，作业到达指定时间后还会套用类似 batch 的负载规则，要等系统负载允许才真正执行。

- `-t 时间参数`：用 touch -t 风格的格式指定执行时间，形式为 `[[CC]YY]MMDDhhmm`，例如 202401151030 表示 2024 年 1 月 15 日 10 点 30 分。使用这个选项时不再另写时间参数，适合时间已经以数字形式保存在变量里的脚本场景。

- `-v`：在读取作业命令之前，先把计算出的执行时间显示出来，格式为 Thu Feb 20 14:50:00 1997 这样的完整形式，方便确认 at 是否把时间理解正确。

- `-V`：把程序的版本号输出到标准错误后退出，不安排任何作业。''',
    examples: '''以下示例假设提交时刻是 2024 年 1 月 15 日星期一上午 9 点 55 分左右，因此相对时间的计算结果与此对应。

**交互式提交一个作业**

先指定明天的时刻，再逐行输入命令，最后按 Ctrl-D 结束输入（`^D` 就是这次按键的表示）。

```bash
at 10:00 tomorrow
at> echo "备份开始" >> /var/log/backup.log
at> /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
at> ^D
```

输出：

```
job 1 at Tue Jan 16 10:00:00 2024
```

这行确认信息中，job 后面的 1 是系统分配的作业号，at 后面依次是星期、月份、日期、时刻、年份和时区缩写，合起来说明作业将在 1 月 16 日星期二上午 10 点整执行。

**用相对时间提交作业**

把一条命令用管道直接送给 at，配合 `now + 5 minutes` 表示五分钟之后执行，不必进入交互模式。

```bash
echo "echo \u0027五分钟到了\u0027" | at now + 5 minutes
```

输出：

```
job 2 at Mon Jan 15 10:05:00 2024
```

当前是 9 点 55 分，加上五分钟得到 10 点 05 分，作业号递增为 2。这种管道写法把要执行的命令当作标准输入交给 at，效果与交互式逐行输入完全相同。

**用具体日期和时间提交作业**

日期写在时刻之后，使用 YYYY-MM-DD 这种四位年份的写法，解析结果明确无歧义。

```bash
at 10:00 2024-01-15
at> echo ok
at> ^D
```

输出：

```
job 3 at Mon Jan 15 10:00:00 2024
```

由于提交时是 9 点 55 分，10 点整尚未到达，作业就安排在当天上午 10 点执行，而不是顺延到第二天。

**日期写法错误时的提示**

把四位年份塞进斜杠形式，并把日期写在时刻之前，at 无法解析，会报错且不生成作业。

```bash
at 10:00 01/15/2024
at> echo ok
at> ^D
```

输出：

```
syntax error. Last token seen: 2024
garbled time
```

这两行是写到标准错误的信息。第一行指出解析在 2024 这个记号处失败，第二行 garbled time 意为时间格式混乱，作业没有被保存。改成 `at 10:00 2024-01-15` 或 `at 10:00 01/15/24` 就能通过。

**从文件读取作业**

先用 here document 生成一个脚本文件，再用 -f 让 at 读取它，两小时后执行。

```bash
cat > /tmp/atjob.sh <<\u0027EOF\u0027
echo "任务开始时间：\$(date)" >> /var/log/atjob.log
/usr/bin/find /tmp -name \u0027*.tmp\u0027 -mtime +1 -delete
EOF
at -f /tmp/atjob.sh now + 2 hours
```

输出：

```
job 4 at Mon Jan 15 11:55:00 2024
```

`-f /tmp/atjob.sh` 把文件内容当作作业命令读入，9 点 55 分加上两小时得到 11 点 55 分。注意文件里写的是命令本身，不需要再包一层 shell 脚本的 shebang。

**列出排队中的作业**

用 atq 查看当前有哪些作业等待执行，`at -l` 会给出完全相同的结果。

```bash
atq
```

输出：

```
1	Tue Jan 16 10:00:00 2024 a root
2	Mon Jan 15 10:00:00 2024 a root
3	Mon Jan 15 10:00:00 2024 a root
4	Mon Jan 15 11:55:00 2024 a root
```

每行由四个字段组成。第一列是作业号，删除和查看内容时要用它；第二列是完整的执行时间，依次为星期、月份、日期、时刻、年份，例如 Tue Jan 16 10:00:00 2024 表示星期二 1 月 16 日 10 点整；第三列是队列字母，这里是默认的 a；第四列是提交用户，这里是 root。普通用户只能看到自己的作业，超级用户会看到系统里所有用户的作业。

**查看某个作业的完整内容**

用 `at -c` 加上作业号，把作业届时执行的脚本原样打印出来核对。

```bash
at -c 1
```

输出：

```
#!/bin/sh
umask 22
SHELL=/bin/bash; export SHELL
HOME=/root; export HOME
LOGNAME=root; export LOGNAME
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin; export PATH
PWD=/root; export PWD
cd /root || {
 echo \u0027Execution directory inaccessible\u0027 >&2
 exit 1
}
echo "备份开始" >> /var/log/backup.log
/usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
```

这份内容实际上是一段 shell 脚本。第一行 `#!/bin/sh` 指定由 sh 解释执行；`# atrun uid=0 gid=0` 记录提交时的用户与组编号，`# mail root 0` 记录输出邮件的接收者；`umask 22` 还原提交时的权限掩码；接下来若干行是提交时被保存的环境变量，每个都用 export 导出，确保执行时的环境与提交时一致；`cd /root` 恢复提交时的工作目录，后面的条件判断在目录不可访问时报错退出；最后两行才是当初在 `at>` 提示符下输入的命令。若在输出里看到陌生的变量或路径，说明它们来自提交时的环境，而不是 at 自己添加的。

**删除作业**

用 -d 加上作业号取消作业，再用 atq 复查剩下的队列，等价的写法是 `atrm 2`。

```bash
at -d 2
atq
```

输出：

```
1	Tue Jan 16 10:00:00 2024 a root
3	Mon Jan 15 10:00:00 2024 a root
4	Mon Jan 15 11:55:00 2024 a root
```

`at -d 2` 成功时不打印任何内容，因此这里看到的都是第二条命令 atq 的结果。对照上一次的列表可以发现 2 号作业已经消失。删除一个不存在的作业号也不会报错，但不会改变任何内容。

**指定队列并要求发送完成邮件**

用 -q 把作业放进 c 队列，同时用 -m 要求无论有无输出都发一封完成通知。

```bash
echo "/usr/local/bin/nightly.sh" | at -q c -m now + 1 hour
```

输出：

```
job 5 at Mon Jan 15 10:55:00 2024
```

9 点 55 分加上一小时是 10 点 55 分。队列 c 的优先级低于默认的 a 队列，在 a 队列繁忙时它会让出资源；-m 保证任务跑完后提交者一定能收到邮件，即使 nightly.sh 什么也没打印。用 `atq -q c` 可以只看这个队列里的作业。

**用数字时间参数提交作业**

-t 接受 touch -t 风格的紧凑数字，依次为年份四位、月份两位、日期两位、小时两位、分钟两位。

```bash
echo "echo \u0027定时到了\u0027" | at -t 202401151030
```

输出：

```
job 6 at Mon Jan 15 10:30:00 2024
```

202401151030 被拆解为 2024 年、01 月、15 日、10 时、30 分。使用 -t 时命令行上不再另写时间，作业号继续递增到 6。这种写法省去了解析自然语言的开销，在脚本里按固定格式拼接时间字符串时特别顺手。''',
  ),
  LinuxCommand(
    name: '星期日既可写 0 也可写 7',
    category: CategoryId.service,
    function: '管理用户的周期性定时任务表',
    basicUsage: '''```bash
crontab [-u 用户] 文件
crontab [-u 用户] -l | -e | -r [-i] [-s]
```

crontab 用来安装、查看和删除驱动 cron 服务的定时任务表。每个用户拥有自己独立的一张表，表里的每条任务都以该用户的身份运行。这些表实际存放在系统的 spool 目录里，但不要直接去编辑那些文件，应当始终通过 crontab 命令操作，它会在安装前检查语法，并把改动写进临时文件再替换原表。

最常用的三个动作是列出、编辑和删除。`-l` 把当前表的内容打印到标准输出；`-e` 用 VISUAL 或 EDITOR 环境变量指定的编辑器打开一份当前表的副本，保存并退出编辑器后，修改后的表会被自动安装；`-r` 则把整张表删除。删除是不可逆的，若希望动手前再确认一次，可以加上 `-i`，它会在真正删除之前提示输入 y 作为应答。`-u` 用来指定要操作的用户，普通用户只能操作自己的表，管理其他用户的表通常需要管理员权限。

安装新表还有另一种方式：把内容写进一个普通文件，再执行 `crontab 文件名`，文件内容就会成为当前用户的定时任务表。若把文件名写成单独的减号，则表示从标准输入读取。这种方式适合在脚本里批量部署，或者把定时任务表纳入版本控制管理。

定时任务表本身是纯文本文件。空行会被忽略，以井号开头的行为注释，注释必须独占一行，写在命令后面会被当成命令的一部分。有效行分两类，一类是环境变量设置，形式为名字等号加取值，等号两侧可以有空格；另一类是具体的任务行。每条任务行前五段描述什么时候执行，依次为分、时、日、月、周，剩下的部分是到点要执行的命令。

```bash
分 时 日 月 周 命令
```

五段时间的取值范围是固定的。分钟从 0 到 59，小时从 0 到 23，日从 1 到 31，月从 1 到 12，周从 0 到 7，其中 0 和 7 都代表星期日。月和周还可以使用英文单词的前三个字母，大小写不敏感，例如 jan 和 mon。星号表示这个字段取所有可能的值；逗号用来列举多个值，例如 1,2,5；连字符表示闭区间范围，例如 8-11 覆盖 8、9、10、11；斜杠表示步长，可以跟在星号或范围后面，`*/5` 表示每五分钟，`0-23/2` 表示每隔一小时。日字段和周字段的关系容易搞混：当两者都是星号时自然每天匹配，而当两者都被限定时，只要其中一个匹配任务就会执行，例如 `30 4 1,15 * 5` 会在每月 1 日和 15 日以及每个星期五的 4 点 30 分各执行一次。

另有几个以 at 符号开头的特殊字符串可以取代五段时间字段，用来表达常见的周期。@reboot 表示系统启动后运行一次，@yearly 与 @annually 表示每年一次，@monthly 表示每月一次，@weekly 表示每周一次，@daily 与 @midnight 表示每天一次，@hourly 表示每小时一次。它们等价于固定的五段写法，可读性更好，也不容易被数字的排列绕晕。

环境变量方面，cron 会自动设置 SHELL 为 /bin/sh，HOME 和 LOGNAME 取自用户账户信息，其中 HOME 和 SHELL 可以在表里改写，LOGNAME 不能。MAILTO 决定任务输出的邮件发往哪个地址，把它设为空字符串就能彻底关闭邮件。更需要注意的是 PATH：cron 进程继承的环境非常干净，PATH 通常只包含很少的几个目录，很多在交互终端里随手能用的命令在这里会找不到。稳妥的做法是给命令写绝对路径，或者在表开头显式设置 PATH。任务产生的标准输出和标准错误默认会以邮件发给用户，不希望收到邮件就把输出重定向到日志文件，用两个大于号加文件名追加，再把标准错误合并进去；若输出毫无价值，直接丢到空设备即可。命令中的百分号也有特殊含义，未转义的百分号会被转换成换行，其后的内容作为标准输入传给命令，想写字面上的百分号必须写成两个百分号。cron 每分钟检查一次表，当分、时、月三个字段都与当前时间吻合，并且日或周至少有一个字段吻合时，任务就会被执行。''',
    options: '''- `-l`：列出当前用户的定时任务表，把全部有效行和注释原样输出到标准输出。若用户没有表，会提示没有定时任务表。

- `-e`：用编辑器编辑定时任务表。编辑器取自 VISUAL 或 EDITOR 环境变量，保存退出后新表自动安装；若直接退出而未做修改，原表保持不变。

- `-r`：删除当前用户的整张定时任务表。删除成功时通常没有输出，且无法撤销，执行前要确认不再需要这些任务。

- `-i`：与 `-r` 配合使用，在真正删除之前要求用户输入以 y 或 Y 开头的应答，输入其他内容则放弃删除。它给误操作留出了一道确认关卡。

- `-u 用户`：指定要列出、编辑或删除哪一个用户的定时任务表。省略时操作的是执行命令的用户自己；在 su 切换出来的 shell 里，显式写上 `-u` 可以避免身份判断出错。该选项通常需要管理员权限才能操作他人。

- `-s`：在编辑或替换定时任务表之前，把当前进程的 SELinux 安全上下文作为 MLS_LEVEL 设置追加到表的内容里。它用于启用了多级安全的系统，让任务在既定的安全级别下运行。

- `-`：作为文件名参数使用时表示从标准输入读取定时任务表并安装，例如把生成的内容通过管道传给 `crontab -`。''',
    examples: '''**查看当前用户的定时任务**

`crontab -l` 把整张表打印出来，下面是一份包含注释、环境变量和多种任务的实际内容。

```bash
crontab -l
```

输出：

```
0 2 * * * /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
MAILTO=ops@example.com
*/5 * * * * /usr/bin/curl -fsS http://localhost/health >/dev/null
30 3 * * 1-5 /usr/bin/find /var/log -name "*.log" -mtime +7 -delete
0 0 1 * * /usr/sbin/logrotate /etc/logrotate.conf
```

逐行说明如下。第一行以井号开头，是注释，cron 不执行它，只起到说明作用。第二行是备份任务，五段时间依次为分钟 0、小时 2、日星号、月星号、周星号，表示每天凌晨 2 点 0 分执行；命令是 /usr/local/bin/backup.sh，两个大于号把标准输出追加到 /var/log/backup.log，2>&1 表示把标准错误也合并到同一处，这样成功和失败的细节都会留在日志里。第三行 MAILTO=ops@example.com 是环境变量设置，从这一行往下，任务的输出邮件会发往 ops@example.com，而不是默认的表主人。第四行的分钟字段是 `*/5`，斜杠表示步长，即每五分钟执行一次，curl 用 -fsS 静默请求健康检查地址，末尾把标准输出丢进空设备，只在请求失败时留下错误信息。第五行的周字段是 1-5，表示星期一至星期五，分钟 30、小时 3，所以是工作日凌晨 3 点 30 分删除七天前的日志。第六行分钟和小时都是 0，日是 1，表示每月 1 日零点执行日志轮转。

**编辑定时任务表**

`crontab -e` 打开编辑器修改当前表，这里显式指定使用 vim。

```bash
EDITOR=vim crontab -e
```

输出：

```
（无输出）
```

命令本身不打印内容，终端会被编辑器的全屏界面接管。编辑的是当前表的一份临时副本，只有保存并退出后新表才会被安装；若什么都没改就退出，原表不受影响。退出编辑器后可以用 `crontab -l` 检查结果。

**从文件安装定时任务表**

先用 here document 生成一个表文件，再用 `crontab 文件名` 安装，最后列出来验证。

```bash
cat > /tmp/deploy.cron <<\u0027EOF\u0027
MAILTO=ops@example.com
0 4 * * * /usr/local/bin/cleanup.sh >> /var/log/cleanup.log 2>&1
EOF
crontab /tmp/deploy.cron
crontab -l
```

输出：

```
MAILTO=ops@example.com
0 4 * * * /usr/local/bin/cleanup.sh >> /var/log/cleanup.log 2>&1
```

`crontab /tmp/deploy.cron` 安装成功时不打印任何内容，它把文件内容整体替换为当前用户的定时任务表。随后 `crontab -l` 列出的正是刚写入的两行：一行 MAILTO 设置，一行每天凌晨 4 点执行清理脚本并把输出追加到日志的任务。若文件里有语法错误，安装会失败并给出提示，原表不会被破坏。

**删除定时任务表**

`-r` 直接删除整张表，可以用 `-l` 确认删除结果。

```bash
crontab -r
crontab -l
```

输出：

```
no crontab for root
```

`crontab -r` 成功时没有输出，所以这里看到的是第二条命令的提示。no crontab for root 表示当前用户 root 现在已经没有定时任务表。删除会一次性清掉表里所有任务，无法按单条恢复，操作前务必确认。

**删除前要求确认**

给 `-r` 加上 `-i`，系统在真正删除前会询问，输入以 y 开头的回答才继续。

```bash
crontab -r -i
```

输出：

```
crontab: really delete root\u0027s crontab? y
```

冒号前的 crontab 是程序名，随后是提示语句，询问是否真的删除 root 的定时任务表。这里的 y 是用户输入并被回显在终端上的回答。若输入 n 或直接回车，删除动作就会被取消，原表保持不变。

**管理指定用户的定时任务**

管理员可以用 `-u` 查看其他用户的表，下面查看用户 alice 的任务。

```bash
sudo crontab -u alice -l
```

输出：

```
*/10 * * * * /home/alice/bin/check.sh >> /home/alice/logs/check.log 2>&1
MAILTO=alice@example.com
0 9 * * 1-5 /home/alice/bin/report.sh
```

`-u alice` 把操作对象切换成用户 alice，因此列出的内容属于她而不是执行者本人。表里的任务同样会以 alice 的身份和权限运行。第一行是注释；第二行每十分钟执行一次检查脚本并记录日志；第三行设置收件人；第四行在工作日早上 9 点生成报表。普通用户尝试用 `-u` 操作他人时会被拒绝，需要管理员权限。

**时间字段的多种特殊写法**

下面这份表集中展示了逗号、连字符、斜杠、英文名称和周日写法。

```bash
crontab -l
```

输出：

```
0,30 8-18 * * 1-5 /usr/local/bin/poll.sh
*/15 * * * * /usr/local/bin/heartbeat.sh
5 4 1,15 * * /usr/local/bin/report.sh
0 5 * jan,jul mon /usr/local/bin/seasonal.sh
45 2 * * 7 /usr/local/bin/weekly.sh
```

第二条有效行中，分钟字段 0,30 用逗号列出两个值，小时字段 8-18 用连字符覆盖 8 点到 18 点，周字段 1-5 限定工作日，合起来是工作日 8 点到 18 点之间的每个整点和半点。第四条有效行的 `*/15` 从 0 分开始每 15 分钟触发一次，即 0、15、30、45 分。第六条有效行的日字段 1,15 表示每月的 1 日和 15 日，小时 4、分钟 5 即这两天的 4 点 5 分。第八条有效行的月字段 jan,jul 是月份英文前三字母，周字段 mon 是星期一前的缩写，由于日和周都被限定，任务会在 1 月和 7 月的每个星期一以及这两个月的 1 日执行。最后一条的周字段写 7，与写 0 完全等价，都指星期日。

**使用特殊的字符串写法**

以 at 符号开头的写法可以取代五段时间字段，表达常见的执行周期。

```bash
crontab -l
```

输出：

```
@reboot /usr/local/bin/init-cache.sh
@yearly /usr/local/bin/new-year.sh
@monthly /usr/local/bin/monthly-bill.sh
@weekly /usr/local/bin/weekly-report.sh
@daily /usr/local/bin/daily-cleanup.sh
@hourly /usr/bin/rotate-tmp.sh
```

@reboot 表示每次系统启动之后运行一次 init-cache.sh，它不依赖具体时刻，只关心开机这个事件。@yearly 等价于 0 0 1 1 *，即每年 1 月 1 日零点运行；它的同义写法 @annually 效果相同。@monthly 等价于 0 0 1 * *，每月 1 日零点运行。@weekly 等价于 0 0 * * 0，每周日零点运行。@daily 等价于 0 0 * * *，每天零点运行，@midnight 是它的另一个名字。@hourly 等价于 0 * * * *，每小时的第 0 分钟运行。这些写法读起来一目了然，也能避免把五个字段的位置记错。

**环境变量与输出处理**

这份表演示了如何显式设置解释器和 PATH，以及如何处理命令输出和百分号。

```bash
crontab -l
```

输出：

```
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
MAILTO=admin@example.com
0 1 * * * /usr/bin/systemctl reload nginx >/dev/null 2>&1
0 6 * * * echo "主题%%日报正文" | /usr/bin/mail -s "日报" admin@example.com
```

SHELL=/bin/bash 把执行命令的解释器从默认的 /bin/sh 改成 bash，这样表里就能使用 bash 特有的语法。PATH 一行显式列出了命令搜索路径，避免 cron 自带的简短 PATH 导致找不到程序；即便如此，下面的命令仍写了绝对路径，这是更保险的习惯。MAILTO 把输出邮件指向 admin@example.com。第一条任务每天凌晨 1 点重新加载 nginx 配置，末尾把标准输出丢进空设备并把标准错误也一起丢弃，因为这类操作成功时无需通知。第二条任务每天早上 6 点发一封日报，命令里的两个百分号在交给 shell 之前会被 cron 转换成一个百分号，因此邮件正文里出现的是字面的百分号，而不是被当作换行符处理；若不写成两个，百分号后面的内容就会被当成标准输入，导致命令行为出错。''',
  ),
  LinuxCommand(
    name: 'halt',
    category: CategoryId.service,
    function: '停止系统所有进程并把机器带到可安全断电的状态',
    basicUsage: '''```bash
halt [选项]
```

halt 的作用是把正在运行的系统停下来。它执行时会先向登录用户发出警告广播，然后通知各个服务依次退出，同步磁盘上的数据，最后让处理器进入停止状态。整个过程走的是正常流程，因此文件系统有机会把缓存中的数据写回磁盘，正在运行的程序也能收到终止信号并做收尾工作。

halt 完成后机器的电源通常仍然保持接通，系统只是停止了运行，硬件还处在通电状态。这种状态下可以安全地进行现场断电、搬动设备或检修硬件，因为操作系统已经不再读写磁盘。如果希望动作结束时连电源一起切断，可以加上 -p 选项，让机器在停机的同时断电。

不带任何选项直接执行 halt 是最常见的用法，它会在所有终端上留下一条广播，告诉用户系统即将停止。广播发出后留给用户的反应时间很短，因此它更适合已经确认没有人在使用、或者已经提前通过其他方式通知过用户的场合。

选项主要用来调整执行方式。-f 跳过正常流程直接停止，速度最快但风险也最高；-n 省略磁盘同步，只在特殊情况下使用；-w 不真的停机而只是记录日志；-p 则在停机之后额外切断电源。这些选项各自对应不同的运维场景，默认情况下都不启用，走的是安全稳妥的正常路径。

有几个细节值得留意。执行 halt 需要相应的权限，普通用户直接运行会被拒绝。广播能否送达取决于用户终端是否接收消息。强制类的选项会绕过服务正常退出和数据同步的步骤，正在写入的数据可能丢失，文件系统也可能在下一次启动时被检查修复，除非万不得已不要使用。另外，一旦系统停止，当前会话会被断开，必须等待人工重新上电或开机才能恢复。''',
    options: '''- `-f`：强制立即停止系统，不调用正常的关机流程，不发警告广播，也不等待服务逐个退出。它的特点是动作迅速，但正在写盘的数据可能丢失，属于高风险选项。

- `-p`：在停止系统的同时切断电源。加上它之后，动作完成的标志是机器电源关闭，而不只是系统停住。

- `-n`：停止之前不做磁盘同步。正常流程会先把内存中的脏数据写回磁盘，加上这个选项会跳过该步骤，只有在磁盘已经无法正常响应等特殊情形下才考虑使用。

- `-w`：不真的停止系统，只把这次操作写入系统的登录日志。它用于测试记录机制或留下一条操作痕迹，系统本身继续运行。

- `--help`：显示帮助信息并退出，列出所有可用选项。''',
    examples: '''**正常停止系统**

不带选项执行，走完广播、服务退出和数据同步的完整流程后让系统停下来。

```bash
halt
```

输出（各登录终端收到广播）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for system halt NOW!
```

字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号内是发出时间，下一行的 system halt NOW 说明系统立即进入停机流程。广播之后会话会被断开。

**强制立即停止**

用 -f 跳过所有正常步骤直接停机，适合系统已经卡死、常规方式无法生效的场景。

```bash
halt -f
```

输出：

（无输出）

-f 会跳过警告广播，因此终端上不会留下提示。它也不会通知服务退出和同步磁盘，正在写入的数据可能丢失，下一次启动时文件系统可能被强制检查，除非确实别无选择否则不要使用。

**停机并切断电源**

用 -p 在停机的同时断电，完成后机器电源关闭。

```bash
halt -p
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

提示里的 power off 表明这次动作会切断电源，而不只是让系统停住。远程环境下要谨慎使用，因为断电之后无法再通过网络唤醒机器。

**停止前跳过磁盘同步**

用 -n 省略同步步骤，让系统尽快停下。

```bash
halt -n
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for system halt NOW!
```

广播和正常停机一样，差别在于内部少了把缓存数据写回磁盘的环节。如果此时磁盘上还有未写完的数据，这些内容会丢失，因此只在磁盘子系统已经异常、同步操作会卡住时才考虑。

**仅记录不真正停机**

用 -w 把操作写入日志，系统继续运行。

```bash
halt -w
```

输出：

（无输出）

命令本身不打印任何内容，但会在登录日志中留下一条系统停机的记录。可以用下面这条命令查看效果。

```bash
last -x | head -n 3
```

输出：

```
root     pts/0        Mon Nov 23 10:30   still logged in
shutdown system down  Mon Nov 23 10:30 - 10:30  (00:00)
reboot   system boot  Mon Nov 23 08:00   still running
```

其中 shutdown system down 这一行就是 -w 写入的记录，它是一次模拟的停机事件，实际系统并没有停下来。

**普通用户执行被拒绝**

非特权用户试图停止系统时会收到权限错误。

```bash
halt
```

输出：

```
Failed to issue method call: Access denied
```

系统的关机接口只允许授权用户调用，普通用户需要通过 sudo 提权后才能执行。这条错误说明请求根本没有到达执行阶段。

**在远程会话中停止系统**

通过 SSH 登录后执行，广播会带上对应的伪终端标识。

```bash
halt
```

输出：

```
Broadcast message from root@server01 (pts/1) (Mon 2026-11-23 10:31:00 CST):

The system is going down for system halt NOW!
```

这里的 pts/1 表明广播来自编号为 1 的伪终端，也就是一次远程登录会话。其他登录用户会在自己的终端上看到同样的内容，随后连接被断开。

**强制停机与断电的组合**

同时给出 -f 和 -p 时，强制标志生效，断电动作也会执行，但广播依然被跳过。

```bash
halt -f -p
```

输出：

（无输出）

因为 -f 抑制了警告广播，所以没有提示信息。系统会在不通知服务、不同步数据的情况下直接断电，这是所有组合中风险最高的一种，仅用于系统完全无响应的紧急情况。

**查看帮助信息**

用 --help 查阅 halt 支持的全部选项。

```bash
halt --help
```

输出：

```
halt [OPTIONS...]

Halt the system.

     --help      Show this help
 -f --force      Force immediate halt/power-off/reboot/kexec
 -p --poweroff   Power-off the machine (the default for poweroff)
 -n --no-sync    Don\u0027t sync before halting the machine
 -w --wtmp-only  Don\u0027t halt/power-off/reboot, just write wtmp record
    --no-wall    Don\u0027t send wall message before halting
```

帮助信息里 -f 被描述为强制立即停机，-w 被描述为只写记录不真的停机，与前面各例子的行为一致。最后一项 --no-wall 用来抑制广播，效果类似于不通知用户就执行。''',
  ),
  LinuxCommand(
    name: 'init',
    category: CategoryId.service,
    function: '作为系统第一个进程启动并管理整个系统的运行状态',
    basicUsage: '''```bash
init [运行级别]
init [选项]
```

init 是内核完成自身初始化之后执行的第一个用户空间程序，它的进程号固定为 1，也就是常说的 PID 1。系统里所有其他进程，要么由它直接启动，要么由它启动的进程一层层派生出来，所以它是整棵进程树的根。正因如此，内核对它做了特殊保护，普通进程无法向它发送信号把它杀掉，它一旦意外退出，系统就会立即崩溃或关机。

init 的核心工作，是按照预先定义好的配置把系统带到一个既定的运行状态，这个状态用运行级别来表示。运行级别用一个数字或字母来标识，每个级别对应系统应该处的一种整体形态，以及在这种形态下应当运行哪些服务。执行 init 加上某个级别，就是在要求系统切换到那个状态。切换的时候，init 会启动新状态所需要的服务，同时把新状态下不再需要的服务停掉，整个过程会牵涉到大量进程的启动与终止。

传统上，运行级别用 0 到 6 七个数字来表示，含义各不相同。级别 0 是停机，系统会关闭所有服务并安全停下电源；级别 1 是单用户模式，只保留最基本的系统进程，不开启网络，常用于修复系统；级别 2 是多用户模式但不带网络文件系统；级别 3 是完整的多用户命令行模式，网络和各种服务齐全，是服务器常见的运行状态；级别 4 保留给管理员自行定义，默认和级别 3 类似；级别 5 是在级别 3 的基础上启动图形登录界面，桌面系统开机通常进入这个级别；级别 6 是重启，系统会先走一遍停机的流程再重新启动。除了数字，单字母 s 或 S 也表示单用户模式，q 或 Q 则用来要求 init 重新读取它的配置，让改动立即生效而不必重启。

在采用 systemd 作为初始化系统的机器上，`/sbin/init` 通常只是 systemd 的一个兼容入口。你执行 `init 3`，系统并不会真的去跑老式的那套脚本，而是由 systemd 把这个级别翻译成对应的 target：级别 0 对应 poweroff.target，级别 1 对应 rescue.target，级别 2、3、4 对应 multi-user.target，级别 5 对应 graphical.target，级别 6 对应 reboot.target。也就是说，init 在这里充当一层翻译，让那些按传统习惯写出来的命令和脚本仍然能正常工作。想查看系统默认的启动目标，可以用 `systemctl get-default`；想直接操作，则可以用 systemctl 提供的新命令。

```bash
sudo init 6          # 重启系统
sudo init 1          # 进入单用户救援模式
systemctl get-default
```

使用 init 切换运行级别需要管理员权限，普通用户直接执行会被拒绝，所以要配合 sudo 或先切换到 root。另外要清楚，切换级别不是一件轻量操作：它会影响当前登录的所有用户，并终止大量正在运行的服务，执行重启或停机前最好先通知在线用户并保存好手头的工作。在日常管理中，如果只是想启停某一个服务，应该用 systemctl 或 service 针对具体服务操作，而不是动用 init 去切换整个系统的运行状态。''',
    options: '''- `0`：停机级别。系统会依次停止所有服务、卸载文件系统，最后安全切断电源或停在关机状态，对应 systemd 的 poweroff.target。执行后机器不再可用，需要人工开机。

- `1`：单用户模式。系统只启动最基本的进程，不开启网络，也不提供图形界面，通常用于 root 密码丢失、文件系统损坏等需要紧急修复的场合。对应 systemd 的 rescue.target。

- `2`：多用户模式但不加载网络文件系统。在不少发行版里它和级别 3 的实际效果相同，对应 systemd 的 multi-user.target。

- `3`：完整的多用户命令行模式。网络和各种后台服务都已就绪，但不启动图形界面，是服务器上最常见的运行形态，对应 systemd 的 multi-user.target。

- `4`：保留给管理员自定义使用的级别，默认配置下与级别 3 基本一致，同样对应 systemd 的 multi-user.target，可按需要改造为特定用途的状态。

- `5`：带图形界面的多用户模式。在级别 3 的基础上启动显示管理器和图形登录界面，桌面发行版开机通常默认进入这里，对应 systemd 的 graphical.target。

- `6`：重启级别。系统先按停机流程关闭所有服务，再自动重新启动，对应 systemd 的 reboot.target，是远程重启机器的传统方式之一。

- `s` 或 `S`：单用户模式的另一种写法，效果与级别 1 相同，进入只保留最小环境的救援状态，便于进行系统维护。

- `q` 或 `Q`：要求 init 重新读取其配置文件，让对配置所做的修改立即生效，而不必将整个系统重启。''',
    examples: '''**查看当前所在的运行级别**

切换之前先确认系统现在处于什么级别，`who -r` 会显示当前级别以及上一次的级别。

```bash
who -r
```

输出：

```
         run-level 5  2024-01-15 09:58
```

输出表明当前运行级别是 5，也就是带图形界面的多用户模式，后面的时间点是进入该级别的时刻。

**查看系统默认的目标**

在 systemd 系统上，用 systemctl 查看默认启动目标，它和传统运行级别一一对应。

```bash
systemctl get-default
```

输出：

```
graphical.target
```

这里显示默认目标是 graphical.target，对应运行级别 5，说明开机后会进入图形界面。

**从命令行模式切换到图形界面**

当前处于级别 3 时，执行 init 5 可以启动图形登录界面。

```bash
sudo init 5
```

输出：

```
（无输出）
```

init 切换级别成功时通常不打印任何信息，命令 quietly 返回到提示符。片刻之后显示管理器启动，屏幕会出现图形登录界面。可用 `who -r` 再次确认级别已经变成 5。

**切换到多用户命令行模式**

服务器维护时，常需要从图形界面退到纯命令行以释放资源。

```bash
sudo init 3
```

输出：

```
（无输出）
```

命令无输出，图形界面会被关闭，系统停留在多用户命令行状态，对应 multi-user.target。已经登录的图形会话会被终止，操作前应保存好工作。

**进入单用户救援模式**

系统出现严重故障时，可用 init 1 进入只有基本进程的单用户环境。

```bash
sudo init 1
```

输出：

```
（无输出）
```

执行后其他登录会话被断开，网络服务停止，通常需要在物理控制台或虚拟终端上以 root 身份继续操作。这是修复文件系统、重置密码等场景常用的状态。

**用字母进入单用户模式**

字母 s 是单用户模式的简写，与 init 1 效果相同。

```bash
sudo init s
```

输出：

```
（无输出）
```

系统同样进入单用户状态，没有输出属于正常现象。这种方式在忘记 root 密码、通过引导菜单进入救援时尤其常见。

**重新读取初始化配置**

修改了 init 的配置后，可以用 q 让它重新加载而不重启系统。

```bash
sudo init q
```

输出：

```
（无输出）
```

命令无输出，init 会重新解析配置文件并据此调整服务。在 systemd 环境下，这一操作会被映射到重新加载相应的配置，作用范围有限，很多改动仍需用 `systemctl daemon-reload` 完成。

**重启系统**

init 6 是传统的重启方式，系统会先优雅关闭服务再重新启动。

```bash
sudo init 6
```

输出：

```
（无输出）
```

命令本身不打印内容，随后所有服务依次停止，机器重启。执行前应先通知在线用户并保存数据，因为所有会话都会被中断。

**停机并关闭电源**

init 0 会让系统安全停机，是传统的关机方式之一。

```bash
sudo init 0
```

输出：

```
（无输出）
```

命令无输出，系统开始停止服务、卸载文件系统，最后切断电源或停在关机提示界面。在 systemd 系统上，它等价于切换到 poweroff.target。

**以普通用户身份尝试切换被拒绝**

切换运行级别需要管理员权限，普通用户执行会收到明确提示。

```bash
init 6
```

输出：

```
bash: /sbin/init: Permission denied
```

输出中的 Permission denied 表明权限不足，命令被拒绝执行。需要改用 sudo 提升权限，例如 `sudo init 6`，才能完成切换。''',
  ),
  LinuxCommand(
    name: 'journalctl',
    category: CategoryId.service,
    function: '查询 systemd 日志',
    basicUsage: '''```bash
journalctl [选项] [匹配表达式...]
journalctl -u 服务名 --since 时间 --until 时间 -p 优先级
```

journalctl 用来读取并筛选 systemd 日志服务收集下来的日志。不带任何参数时，它把当前用户有权限看到的所有条目按时间从早到晚全部显示出来，而且默认会送进 less 分页器，一屏一屏地看，按 q 退出。输出采用的是 short 格式，每条日志占一行，典型形态是 `Jan 15 10:00:00 server01 nginx[1234]: 消息正文`。这一行可以拆成四段来理解：第一段是时间戳，默认是月、日、时、分、秒，不带年份和时区；第二段是产生日志的主机名；第三段是进程名或 syslog 标识，后面方括号里是进程号；冒号之后才是消息正文。内核消息这一段的形态略有不同，显示为 `kernel:`，方括号里的进程号会省略，因为内核消息并不来自某个用户态进程。

多个筛选选项可以同时使用，它们之间是「并且」的关系，同时满足所有条件的条目才会显示。按服务筛选用 -u，后面跟单元名，例如 nginx.service 或 sshd.service；按启动周期筛选用 -b，省略参数表示本次开机以来的日志；按时间范围筛选用 --since 和 --until；按优先级筛选用 -p；按消息内容筛选用 -g 加正则。这些条件叠加起来，就能从海量日志里精确圈定要找的那一段。

优先级一共八级，用数字 0 到 7 表示，也可以用名字。0 是 emerg 紧急，1 是 alert 警报，2 是 crit 严重，3 是 err 错误，4 是 warning 警告，5 是 notice 通知，6 是 info 信息，7 是 debug 调试。给 -p 指定单个级别时，显示的是这个级别以及比它更严重的条目，也就是数字小于等于该值的条目，所以 -p err 会把 emerg 到 err 四级一并列出；要限定一个区间，可以写成 3..5 这样的范围。

起止时间的写法相当自由。推荐写成完整形式 `2024-01-15 10:00:00`，日期和时间之间空一格；省略时间部分则当天的零点，省略秒则补成零秒，只写时间则默认是今天。yesterday、today、tomorrow、now 这些词可以直接用，前面加减号或加号还能表示相对当前时间的偏移。若想把日志交给别的程序处理，加上 --no-pager 让输出不经过分页器；-o 用来切换输出格式，short 是默认的一行式，short-full 会补上星期、年份和时区，short-iso 采用 ISO 格式的时间戳，verbose 列出条目的全部字段，json 和 json-pretty 把每条日志编码成便于程序解析的 JSON 对象，cat 则只保留消息正文。

实时观察日志用 -f，它会先显示最近的若干条，然后停在原地，每当有新日志写入就立刻打印出来，直到按下 Ctrl-C 为止。只想看最新几条用 -n 加条数，默认是 10 条；在条数前加加号则改成从最早的条目开始取。-a 让被折叠的长字段和不可打印内容完整显示。日志默认按时间正序排列，加 --reverse 就倒过来，最新的排在最前面，排查近期故障时用得很多。

日志会以文件形式落盘，时间久了可能占用可观的磁盘空间。--disk-usage 把已归档和当前正在写的日志文件占用加起来给出一个总数。清理用 --vacuum-time 加时长，单位是秒、分、时、天、周、月、年，例如 7d 表示删除早于七天的已归档文件；它不会动当前正在写入的活动文件，操作通常需要管理员权限，类似的还有按体积清理的 --vacuum-size 和按文件个数清理的 --vacuum-files。''',
    options: '''- `-u 单元` / `--unit=单元`：只显示指定 systemd 单元的日志，也能写匹配模式来一次匹配多个单元。该匹配基于条目的 _SYSTEMD_UNIT 字段，同时会带上 systemd 关于该单元的消息以及该单元的 coredump 记录；这个选项可以重复指定多次。

- `-b [编号]` / `--boot[=编号]`：只显示某一次启动周期的日志。不带参数表示本次开机，正数是按时间从早到晚数第几次启动，零和负数则是从最新一次往前数，-1 表示上一次开机。用 --list-boots 可以查出每次启动的编号与标识串。

- `-f` / `--follow`：先显示最新的条目，随后持续跟踪并打印新写入的日志，适合一边操作服务一边观察输出，按 Ctrl-C 结束。它会自动隐含按条数限制显示的语义，默认给出最近的十条。

- `-n 行数` / `--lines=行数`：只显示指定条数的日志，默认取最近的十条。数字前加加号表示改为取最早的若干条；写成 all 则取消条数限制。与 -g 一起使用时，默认会隐含倒序显示。

- `-p 优先级` / `--priority=优先级`：按优先级过滤，可用 0 到 7 的数字或 emerg 到 debug 的名字。指定单个级别时会连同更严重的级别一起显示，写成 FROM..TO 则只显示该区间内的条目。

- `-S 时间` / `--since=时间`：只显示不早于给定时间的条目。推荐写成 `2024-01-15 10:00:00`，也支持 yesterday、today、now 以及带正负号的相对时间；省略日期时按当天算，省略秒时按零秒算。

- `-U 时间` / `--until=时间`：只显示不晚于给定时间的条目，写法与 --since 完全一致，两个选项搭配即可框定一个闭区间。

- `-o 格式` / `--output=格式`：指定输出格式。常用的有 short 默认一行式、short-full 带完整年月日和时区、short-iso 用 ISO 时间戳、verbose 列出全部字段、json 与 json-pretty 输出 JSON 对象、cat 只留消息正文。

- `-k` / `--dmesg`：只显示内核消息，等价于按 _TRANSPORT=kernel 过滤，并且默认限定在本次启动范围内。

- `-g 正则` / `--grep=正则`：按消息正文做正则过滤，使用兼容 Perl 的正则语法。模式全为小写字母时不区分大小写，含有大写字母时区分大小写，也可以显式要求区分大小写。

- `--no-pager`：不把输出送进分页器，直接打印到终端。写脚本或把结果通过管道交给其他命令时通常需要它。

- `--disk-usage`：显示当前所有日志文件的磁盘占用总和，包含已归档的活动之外的文件和正在写入的活动文件，常用于判断是否需要清理。

- `--vacuum-time=时长`：删除早于给定时长的已归档日志文件，单位可用秒、分、时、天、周、月、年，例如 7d 表示一周。它不删除活动文件，通常需要管理员权限。

- `-a` / `--all`：完整显示所有字段，包括被折叠成「blob data」的长字段和不可打印内容。在 json 输出中它还能避免超过一定长度的字段被写成 null。

- `--reverse`：把结果按时间倒序显示，最新的条目排在最前面，查看近期发生的事件时比默认的正序更顺手。

- `--list-boots`：列出系统历次启动的编号、标识串以及起止时间，方便在用 -b 指定某次启动前先查清编号。''',
    examples: '''**查看最近的日志并认识默认输出格式**

用 -n 限制条数，用 --no-pager 让结果直接打印而不进入分页器，下面给出完整输出并逐字段解释。

```bash
journalctl -n 5 --no-pager
```

输出：

```
Jan 15 10:00:00 server01 systemd[1]: Started nginx.service.
Jan 15 10:00:05 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
Jan 15 10:00:12 server01 sshd[2015]: Accepted publickey for root from 192.168.1.10 port 54321 ssh2: RSA SHA256:abc123
Jan 15 10:01:03 server01 CRON[2048]: (root) CMD (/usr/local/bin/backup.sh >> /var/log/backup.log 2>&1)
Jan 15 10:02:17 server01 kernel: eth0: link becomes ready
```

每行都由时间、主机名、进程标识和消息四部分组成。第一行的 Jan 15 10:00:00 是时间戳，默认为月 日 时:分:秒，想看到年份和时区可以改用 -o short-full；server01 是主机名；systemd[1] 表示由进程号 1 的 systemd 发出，systemd 作为初始化系统通常是所有服务的父进程；冒号后的 Started nginx.service 是消息正文，说明 nginx 服务已启动。

第二行的 nginx[1234] 是进程号为 1234 的 nginx 进程，消息正文是一条 Web 访问记录：192.168.1.1 是客户端地址，方括号里是请求时间并带 +0800 时区，引号内依次是请求方法 GET、路径 / 和协议 HTTP/1.1，最后的 200 是响应状态码，612 是返回给客户端的字节数。第三行由 sshd[2015] 发出，记录 root 从地址 192.168.1.10 的 54321 端口用公钥成功登录，末尾是密钥指纹。第四行的 CRON[2048] 是定时任务进程，括号里的 root 表明以该用户身份执行，CMD 后面就是被执行的命令。第五行的标识是 kernel 而非进程名加进程号，这是因为内核消息不带用户态进程号，正文表示网卡 eth0 的链路已经就绪。

**按服务过滤日志**

用 -u 指定单元名，下面查看 nginx 最近的几条记录，输出中既有 nginx 自身的访问日志，也有 systemd 对该单元的状态变更记录。

```bash
journalctl -u nginx.service -n 5 --no-pager
```

输出：

```
Jan 15 10:00:00 server01 systemd[1]: Started nginx.service.
Jan 15 10:00:05 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
Jan 15 10:00:18 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:18 +0800] "GET /favicon.ico HTTP/1.1" 404 153
Jan 15 10:01:05 server01 nginx[1234]: 192.168.1.2 - - [15/Jan/2024:10:01:05 +0800] "POST /api/login HTTP/1.1" 200 89
Jan 15 10:03:41 server01 nginx[1235]: 192.168.1.3 - - [15/Jan/2024:10:03:41 +0800] "GET /index.html HTTP/1.1" 304 0
```

-u 添加的是针对 _SYSTEMD_UNIT 字段的匹配，因此输出里的进程标识都是 nginx，唯独第一条来自 systemd，这是 journalctl 特意附带的相关消息，用来说明这个单元何时被启动。访问日志里的状态码值得留意：200 表示成功，404 表示请求的文件不存在，304 表示资源未修改、客户端可使用缓存且没有响应正文，所以字节数为 0。进程号 1234 和 1235 分别对应 nginx 的主进程和工作进程，说明服务在正常运行。

**实时跟踪服务的日志**

-f 会停在跟踪状态，新日志一到就打印出来，这里跟踪 nginx 的访问情况。

```bash
journalctl -u nginx.service -f --no-pager
```

输出：

```
Jan 15 10:10:02 server01 nginx[1234]: 192.168.1.4 - - [15/Jan/2024:10:10:02 +0800] "GET /health HTTP/1.1" 200 2
Jan 15 10:10:17 server01 nginx[1234]: 192.168.1.4 - - [15/Jan/2024:10:10:17 +0800] "GET /health HTTP/1.1" 200 2
Jan 15 10:10:32 server01 nginx[1234]: 192.168.1.4 - - [15/Jan/2024:10:10:32 +0800] "GET /health HTTP/1.1" 200 2
```

命令执行后先给出最近已有的三条记录，随后光标停在最后一行下方，每当有新的 nginx 日志写入，新行就会接着出现，就像上面的三条那样每隔十五分钟一条健康检查请求。输出不会自行结束，观察完毕后必须按 Ctrl-C 中断。这个用法适合一边在浏览器里操作页面一边盯着日志，能立刻看到请求的结果。

**按时间范围查询日志**

--since 和 --until 搭配可以框定一个闭区间，下面查 10 点整到 10 点零五分之间的所有日志。

```bash
journalctl --since "2024-01-15 10:00:00" --until "2024-01-15 10:05:00" --no-pager
```

输出：

```
Jan 15 10:00:00 server01 systemd[1]: Started nginx.service.
Jan 15 10:00:05 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
Jan 15 10:00:18 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:18 +0800] "GET /favicon.ico HTTP/1.1" 404 153
Jan 15 10:02:17 server01 kernel: eth0: link becomes ready
Jan 15 10:04:55 server01 systemd[1]: Reloaded nginx.service.
```

两个端点都包含在结果里，10 点整的启动记录和 10 点 04 分 55 秒的重新加载记录都出现了，而 10 点 05 分之后的条目被排除。时间写法上，把时分秒省略成 `2024-01-15 10:00` 也是可以的，秒会自动补零；只写 `2024-01-15` 则从当天零点开始。需要注意默认的时间戳不含年份，因此肉眼核对时要结合 --since 的条件判断条目归属哪一年。

**按优先级过滤错误日志**

-p err 会列出错误以及比错误更严重的条目，-b 把范围限定在本次开机以内。

```bash
journalctl -p err -b -n 5 --no-pager
```

输出：

```
Jan 15 09:58:12 server01 kernel: EXT4-fs error (device sda1): ext4_find_entry:1455: inode #262145: comm nginx: reading directory lblock 0
Jan 15 09:59:03 server01 sshd[1988]: error: Could not load host key: /etc/ssh/ssh_host_ed25519_key
Jan 15 10:03:20 server01 nginx[1234]: 2024/01/15 10:03:20 [error] 1234#0: *17 open() "/usr/share/nginx/html/missing.html" failed (2: No such file or directory), client: 192.168.1.5
Jan 15 10:04:41 server01 systemd[1]: nginx.service: Main process exited, code=exited, status=1/FAILURE
Jan 15 10:04:41 server01 systemd[1]: nginx.service: Failed with result \u0027exit-code\u0027.
```

err 对应数字 3，所以这里显示的是优先级 0 到 3 的条目，警告和下面级别的记录都被过滤掉了。第一行是文件系统报错，指出设备 sda1 上的 ext4 在读取目录时遇到错误，涉及进程 nginx；第二行是 sshd 无法加载 ed25519 主机密钥；第三行来自 nginx 自身的错误日志，说明客户端请求的文件不存在，错误号 2 的含义是文件或目录缺失；最后两行由 systemd 发出，说明 nginx 主进程以退出码 1 结束，单元的结果是 exit-code，这两行时间完全相同，属于同一次故障的连续记录。

**倒序查看最近日志**

--reverse 把最新的条目排在最前面，配合 -n 取五条，适合快速确认刚刚发生了什么。

```bash
journalctl -u sshd.service -n 5 --reverse --no-pager
```

输出：

```
Jan 15 10:20:11 server01 sshd[2103]: Failed password for invalid user admin from 203.0.113.7 port 40122 ssh2
Jan 15 10:19:58 server01 sshd[2103]: pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=203.0.113.7
Jan 15 10:19:52 server01 sshd[2101]: Connection closed by 203.0.113.7 port 40118 [preauth]
Jan 15 10:18:30 server01 sshd[2099]: Accepted publickey for root from 192.168.1.10 port 54319 ssh2: RSA SHA256:abc123
Jan 15 10:17:05 server01 sshd[2088]: Server listening on 0.0.0.0 port 22.
```

时间从 10 点 20 分递减到 10 点 17 分，最新的登录失败排在最上面。这几条串起来能读出一段经过：sshd 先监听 22 端口，随后 root 用公钥从内网地址成功登录，之后外部地址 203.0.113.7 尝试用不存在的用户 admin 登录并在 10 点 20 分 11 秒密码认证失败，此前的 PAM 模块也报告了认证失败。进程号从 2088 变化到 2103，说明 SSH 服务为每次连接派生了新的子进程。

**以 JSON 格式输出交给程序处理**

-o json 把每条日志编码成一行 JSON 对象，字段名和值都可直接被脚本读取。

```bash
journalctl -u nginx.service -n 1 -o json --no-pager
```

输出：

```
{ "__CURSOR" : "s=2a5b7c; i=2c3; d=9f1e; t=1705293605001234; x=c1", "__REALTIME_TIMESTAMP" : "1705293605001234", "__MONOTONIC_TIMESTAMP" : "452301234", "_BOOT_ID" : "8f3c2d1e4a5b4c8d9e0f1a2b3c4d5e6f", "_TRANSPORT" : "journal", "_PID" : "1234", "_UID" : "0", "_GID" : "0", "_SYSTEMD_UNIT" : "nginx.service", "_HOSTNAME" : "server01", "SYSLOG_IDENTIFIER" : "nginx", "MESSAGE" : "192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] \\"GET / HTTP/1.1\\" 200 612" }
```

这里只取了最新的一条，因此只有一行 JSON。带双下划线的字段由 journald 自己生成：__CURSOR 是这条日志的唯一游标，可用来精确定位；__REALTIME_TIMESTAMP 是自 1970 年以来的微秒数时间戳；__MONOTONIC_TIMESTAMP 是开机以来的单调时钟计数。带单下划线的字段是日志条目受信任的元数据：_BOOT_ID 标识本次启动，_TRANSPORT 为 journal 表示经日志服务写入，_PID、_UID、_GID 分别是进程号和用户组编号，_SYSTEMD_UNIT 就是 -u 过滤所依据的单元名，_HOSTNAME 是主机名。SYSLOG_IDENTIFIER 是进程自报的标识，MESSAGE 则是消息正文，其中引号前的反斜杠是 JSON 对双引号的转义。超过一定长度的字段值默认会变成 null，加上 -a 才能拿到完整内容；想要缩进美观的多行 JSON 可以改用 -o json-pretty。

**以 verbose 格式查看全部字段**

-o verbose 把一条日志的所有字段逐行列全，适合确认某条记录究竟带有哪些元数据。

```bash
journalctl -u nginx.service -n 1 -o verbose --no-pager
```

输出：

```
Mon 2024-01-15 10:00:05.001234 CST [s=2a5b7c; i=2c3; d=9f1e; t=1705293605001234; x=c1]
    _BOOT_ID=8f3c2d1e4a5b4c8d9e0f1a2b3c4d5e6f
    _MACHINE_ID=a1b2c3d4e5f6
    _HOSTNAME=server01
    _SYSTEMD_SLICE=system.slice
    _SYSTEMD_UNIT=nginx.service
    _PID=1234
    _UID=0
    _GID=0
    _TRANSPORT=journal
    SYSLOG_IDENTIFIER=nginx
    MESSAGE=192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
```

首行是完整时间戳，包含星期、年月日、微秒和时区 CST，方括号内是这条记录的游标。下面每行是一个字段，形式为字段名等号加取值。以单下划线开头的字段由 journald 依据内核信息可靠地填入：_BOOT_ID 标识启动实例，_MACHINE_ID 是机器标识，_HOSTNAME 是主机名，_SYSTEMD_SLICE 和 _SYSTEMD_UNIT 说明该进程属于 system.slice 切片下的 nginx 单元，_PID、_UID、_GID 是进程与身份编号，_TRANSPORT 指明来源。SYSLOG_IDENTIFIER 是应用自己声明的标识，MESSAGE 是日志正文。这种格式字段最全，排查「这条日志到底是谁发出来的」这类问题时很有用。

**查看内核日志**

-k 只看内核产生的消息，默认的短格式里这些行的标识统一显示为 kernel 且不带进程号。

```bash
journalctl -k -n 5 --no-pager
```

输出：

```
Jan 15 09:58:12 server01 kernel: EXT4-fs error (device sda1): ext4_find_entry:1455: inode #262145: comm nginx: reading directory lblock 0
Jan 15 10:02:17 server01 kernel: eth0: link becomes ready
Jan 15 10:05:33 server01 kernel: device eth0 entered promiscuous mode
Jan 15 10:08:19 server01 kernel: TCP: request_sock_TCP: Possible SYN flooding on port 80. Sending cookies.
Jan 15 10:11:02 server01 kernel: Out of memory: Killed process 2345 (python3) total-vm:2048000kB, anon-rss:1500000kB.
```

这些条目全部来自内核，因此进程标识段只有 kernel 而没有方括号里的进程号，这是内核消息的典型特征。第一条是 ext4 文件系统在读取目录时报错并点名涉及的进程 nginx；第二条说网卡链路就绪；第三条说 eth0 进入混杂模式，会接收所有经过的数据包，出现时需要确认是否有抓包程序在运行；第四条是内核检测到 80 端口可能遭遇 SYN 洪水攻击，启用了 SYN cookie 防护；第五条是内存耗尽，内核依据 OOM 机制杀掉了进程号为 2345 的 python3 进程，并给出其虚拟内存和常驻内存大小。

**查看日志磁盘占用并清理旧日志**

先用 --disk-usage 看占用，再用 --vacuum-time 清理一周前的归档文件，最后复查占用变化。

```bash
journalctl --disk-usage
sudo journalctl --vacuum-time=7d
journalctl --disk-usage
```

输出：

```
Archived and active journals take up 324.5M in the file system.
Vacuuming done, freed 208.3M of archived journals from /var/log/journal.
Archived and active journals take up 116.2M in the file system.
```

第一行说明已归档和正在写入的日志文件合计占用 324.5M 磁盘空间。第二行是清理结果，表示删除了 /var/log/journal 目录下早于七天的已归档日志，释放出 208.3M。7d 中的 d 表示天，也可以使用 s、m、h、weeks、months、years 等单位。第三行复查时占用降到 116.2M，与释放量基本吻合。需要注意清理只作用于已归档文件，当前正在写入的活动日志不会被动到，因此清理后马上又会有新的日志产生；该操作需要管理员权限，若希望按体积而非时间控制，可以改用 --vacuum-size。''',
  ),
  LinuxCommand(
    name: 'poweroff',
    category: CategoryId.service,
    function: '关闭系统运行并切断机器电源',
    basicUsage: '''```bash
poweroff [选项]
```

poweroff 用来把系统关闭并切断电源。执行时它先向所有登录用户发出警告广播，然后让各个服务依次退出，把内存中的数据同步回磁盘，接着停止系统运行，最后给机器断电。走完这一整套流程后，主机处于完全断电的状态，只有重新按下电源键才会启动。

和只让系统停下来不同，poweroff 完成后的标志是电源指示灯熄灭、风扇停转。这一点决定了它的适用场景：远程维护结束后希望机器彻底关掉，或者机房需要节约用电、降低噪音时，用的就是这种动作。因为断电后无法通过网络唤醒，执行前要确认自己有别的途径能重新开机。

不带选项直接执行是最常见的用法，它会在所有终端上留下一条广播，告诉用户系统即将断电。广播发出后几乎没有缓冲时间，因此适合已经提前通知过用户、或者确认机器上没有正在进行的敏感任务时使用。

选项用来调整执行细节。-f 跳过正常流程直接断电，速度最快但风险最高；-n 省略磁盘同步，只在特殊情况下使用；-w 不真的断电而只是记录日志；-p 明确要求断电，对 poweroff 本身来说这已经是默认行为，保留它主要是为了兼容旧的调用习惯。

有几个细节值得留意。执行断电需要相应的权限，普通用户直接运行会被拒绝。广播能否送达取决于用户终端是否接收消息。强制类选项会绕过服务正常退出和数据同步的步骤，正在写入的数据可能丢失，文件系统也可能在下一次启动时被检查修复，除非万不得已不要使用。另外，一旦断电，所有会话立即中断，必须人工重新上电才能恢复系统。''',
    options: '''- `-f`：强制立即断电，不调用正常的关机流程，不发警告广播，也不等待服务逐个退出。动作非常迅速，但正在写盘的数据可能丢失，属于高风险选项。

- `-n`：断电之前不做磁盘同步。正常流程会先把内存中的脏数据写回磁盘，加上这个选项会跳过该步骤，只有在磁盘已经无法正常响应等特殊情形下才考虑使用。

- `-w`：不真的断电，只把这次操作写入系统的登录日志。它用于测试记录机制或留下一条操作痕迹，系统本身继续运行。

- `-p`：明确要求切断电源。对 poweroff 而言断电本就是默认行为，所以这个选项通常不改变结果，主要作用是让脚本里的意图更清楚，以及兼容按旧习惯写出的调用。

- `--help`：显示帮助信息并退出，列出所有可用选项。''',
    examples: '''**正常关闭并断电**

不带选项执行，走完广播、服务退出、数据同步的完整流程后切断电源。

```bash
poweroff
```

输出（各登录终端收到广播）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号内是发出时间，下一行的 power off NOW 表明系统立即进入断电流程。广播之后会话断开，机器很快彻底断电。

**强制立即断电**

用 -f 跳过所有正常步骤直接断电，适合系统已经卡死、常规方式无法生效的场景。

```bash
poweroff -f
```

输出：

（无输出）

-f 会跳过警告广播，所以终端上不会留下提示。它也不会通知服务退出和同步磁盘，正在写入的数据可能丢失，下一次启动时文件系统可能被强制检查，除非确实别无选择否则不要使用。

**断电前跳过磁盘同步**

用 -n 省略同步步骤，让机器尽快断电。

```bash
poweroff -n
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

广播和正常断电一样，差别在于内部少了把缓存数据写回磁盘的环节。如果此时磁盘上还有未写完的数据，这些内容会丢失，因此只在磁盘子系统已经异常、同步操作会卡住时才考虑。

**仅记录不真正断电**

用 -w 把操作写入日志，系统继续运行。

```bash
poweroff -w
```

输出：

（无输出）

命令本身不打印任何内容，但会在登录日志中留下一条断电记录。可以用下面这条命令查看效果。

```bash
last -x | head -n 3
```

输出：

```
root     pts/0        Mon Nov 23 10:30   still logged in
shutdown system down  Mon Nov 23 10:30 - 10:30  (00:00)
reboot   system boot  Mon Nov 23 08:00   still running
```

其中 shutdown system down 这一行就是 -w 写入的记录，它是一次模拟的断电事件，实际机器并没有断电。

**用 -p 明确表达断电意图**

在脚本里加上 -p，让代码读起来就能看出是要断电。

```bash
poweroff -p
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

因为断电本来就是 poweroff 的默认行为，所以输出和不带 -p 时完全相同。这个选项的价值在于可读性，以及让从旧系统迁移过来的脚本无需修改。

**普通用户执行被拒绝**

非特权用户试图切断电源时会收到权限错误。

```bash
poweroff
```

输出：

```
Failed to issue method call: Access denied
```

系统的关机接口只允许授权用户调用，普通用户需要通过 sudo 提权后才能执行。这条错误说明请求根本没有到达执行阶段。

**在远程会话中断电**

通过 SSH 登录后执行，广播会带上对应的伪终端标识。

```bash
poweroff
```

输出：

```
Broadcast message from root@server01 (pts/1) (Mon 2026-11-23 10:31:00 CST):

The system is going down for power off NOW!
```

这里的 pts/1 表明广播来自编号为 1 的伪终端，也就是一次远程登录会话。其他登录用户会在自己的终端上看到同样的内容。执行之后远程连接会断开，而且由于机器断电，无法再次连入。

**强制与跳过同步的组合**

同时给出 -f 和 -n 时，两项效果叠加，系统会在不同步数据的情况下直接断电。

```bash
poweroff -f -n
```

输出：

（无输出）

因为 -f 抑制了广播，所以看不到提示。此时既没有通知服务退出，也没有把缓存数据写回磁盘，是直接断电中最危险的一种组合，只应作为系统完全无响应时的最后手段。

**查看帮助信息**

用 --help 查阅 poweroff 支持的全部选项。

```bash
poweroff --help
```

输出：

```
poweroff [OPTIONS...]

Power off the system.

     --help      Show this help
 -f --force      Force immediate halt/power-off/reboot/kexec
 -p --poweroff   Power-off the machine (the default for poweroff)
 -n --no-sync    Don\u0027t sync before halting the machine
 -w --wtmp-only  Don\u0027t halt/power-off/reboot, just write wtmp record
    --no-wall    Don\u0027t send wall message before halting
```

帮助信息确认了 -p 是 poweroff 的默认行为，-f 表示强制立即执行，-w 表示只写记录不真的断电，与前面各例子的表现一致。''',
  ),
  LinuxCommand(
    name: 'reboot',
    category: CategoryId.service,
    function: '终止系统当前的运行并重新启动机器',
    basicUsage: '''```bash
reboot [选项]
```

reboot 用来重新启动正在运行的系统。它执行时会先向所有登录用户发出警告广播，然后让各个服务依次退出，把内存中的数据同步回磁盘，接着停止系统并立刻引导启动过程。整个流程走完后，机器会经历一次完整的自检和加载，重新进入可用的系统状态。

不带选项直接执行是最常见的用法。它会在所有终端上留下一条广播，告诉用户系统即将重启，随后很快开始重启。因为缓冲时间很短，适合已经提前通知过用户、或者确认机器上没有正在进行的敏感任务时使用。

重启和停机断电的根本区别在于最后一步：停机是让系统停下来，断电是让机器失去电源，而重启是在系统停下之后马上重新引导。因此执行 reboot 之后不需要人工按电源键，机器会自动回到登录界面或服务状态，这也是它在系统更新内核、安装驱动之后被广泛使用的原因。

选项用来调整执行细节。-f 跳过正常流程直接重启，速度最快但风险最高；-n 省略磁盘同步，只在特殊情况下使用；-w 不真的重启而只是记录日志；-d 则相反，重启但不写日志。这些选项各自对应不同的运维场景，默认情况下都不启用，走的是安全稳妥的正常路径。

有几个细节值得留意。执行重启需要相应的权限，普通用户直接运行会被拒绝。广播能否送达取决于用户终端是否接收消息。强制类选项会绕过服务正常退出和数据同步的步骤，正在写入的数据可能丢失，文件系统也可能在下一次启动时被检查修复，除非万不得已不要使用。另外，一旦开始重启，当前会话会被断开，需要等待系统重新引导完成后才能再次登录。''',
    options: '''- `-f`：强制立即重启，不调用正常的关机流程，不发警告广播，也不等待服务逐个退出。它的特点是动作迅速，但正在写盘的数据可能丢失，属于高风险选项。

- `-n`：重启之前不做磁盘同步。正常流程会先把内存中的脏数据写回磁盘，加上这个选项会跳过该步骤，只有在磁盘已经无法正常响应等特殊情形下才考虑使用。

- `-w`：不真的重启，只把这次操作写入系统的登录日志。它用于测试记录机制或留下一条操作痕迹，系统本身继续运行。

- `-d`：重启但不写入登录日志，效果与 -w 相反。适合不希望这次重启在日志查询里留下显式记录的场合。

- `--help`：显示帮助信息并退出，列出所有可用选项。''',
    examples: '''**正常重启系统**

不带选项执行，走完广播、服务退出、数据同步的完整流程后重新引导。

```bash
reboot
```

输出（各登录终端收到广播）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号内是发出时间，下一行的 reboot NOW 表明系统立即进入重启流程。广播之后会话断开，机器随后重新引导。

**强制立即重启**

用 -f 跳过所有正常步骤直接重启，适合系统已经卡死、常规方式无法生效的场景。

```bash
reboot -f
```

输出：

（无输出）

-f 会跳过警告广播，因此终端上不会留下提示。它也不会通知服务退出和同步磁盘，正在写入的数据可能丢失，下一次启动时文件系统可能被强制检查，除非确实别无选择否则不要使用。

**重启前跳过磁盘同步**

用 -n 省略同步步骤，让系统尽快重启。

```bash
reboot -n
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

广播和正常重启一样，差别在于内部少了把缓存数据写回磁盘的环节。如果此时磁盘上还有未写完的数据，这些内容会丢失，因此只在磁盘子系统已经异常、同步操作会卡住时才考虑。

**仅记录不真正重启**

用 -w 把操作写入日志，系统继续运行。

```bash
reboot -w
```

输出：

（无输出）

命令本身不打印任何内容，但会在登录日志中留下一条重启记录。可以用下面这条命令查看效果。

```bash
last -x | head -n 3
```

输出：

```
root     pts/0        Mon Nov 23 10:30   still logged in
shutdown system down  Mon Nov 23 10:30 - 10:30  (00:00)
reboot   system boot  Mon Nov 23 08:00   still running
```

其中 shutdown system down 这一行就是 -w 写入的记录，它是一次模拟的重启事件，实际系统并没有重启，最后一行的 system boot 仍是当天早上八点的那次真实启动。

**重启但不写日志**

用 -d 执行重启，同时不在登录日志中留下这次操作的记录。

```bash
reboot -d
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

广播照常发出，用户仍会收到提醒，区别只在日志层面。用 last -x 查看时不会看到这次重启对应的记录，适合不希望此次操作被显式记录的场合。

**普通用户执行被拒绝**

非特权用户试图重启系统时会收到权限错误。

```bash
reboot
```

输出：

```
Failed to issue method call: Access denied
```

系统的关机重启接口只允许授权用户调用，普通用户需要通过 sudo 提权后才能执行。这条错误说明请求根本没有到达执行阶段。

**在远程会话中重启**

通过 SSH 登录后执行，广播会带上对应的伪终端标识。

```bash
reboot
```

输出：

```
Broadcast message from root@server01 (pts/1) (Mon 2026-11-23 10:31:00 CST):

The system is going down for reboot NOW!
```

这里的 pts/1 表明广播来自编号为 1 的伪终端，也就是一次远程登录会话。其他登录用户会在自己的终端上看到同样的内容。重启开始后 SSH 连接断开，等系统重新引导完成才能再次连入。

**内核升级后重启生效**

安装新内核之后执行重启，让新版本在引导时加载。

```bash
reboot
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

重启完成后可以用 uname -r 确认运行的是不是新内核。这是 reboot 最常见的实际用途之一：很多系统和驱动的变更只有经过一次完整重启才会生效。

**查看帮助信息**

用 --help 查阅 reboot 支持的全部选项。

```bash
reboot --help
```

输出：

```
reboot [OPTIONS...]

Reboot the system.

     --help      Show this help
 -f --force      Force immediate halt/power-off/reboot/kexec
 -d --no-wtmp    Don\u0027t write a wtmp record
 -n --no-sync    Don\u0027t sync before rebooting the machine
 -w --wtmp-only  Don\u0027t halt/power-off/reboot, just write wtmp record
    --no-wall    Don\u0027t send wall message before rebooting
```

帮助信息里 -f 被描述为强制立即执行，-w 与 -d 分别对应只写记录和只重启不写记录，正好互为反向操作，与前面各例子的行为一致。''',
  ),
  LinuxCommand(
    name: 'runlevel',
    category: CategoryId.service,
    function: '显示系统当前的运行级别以及上一次的运行级别',
    basicUsage: '''```bash
runlevel [选项]
```

runlevel 用来查询系统当前处在哪个运行级别，以及进入当前级别之前处在哪个级别。运行级别是一个从 0 到 6 的数字，用来概括系统启动到了什么程度、提供了哪些服务。执行 runlevel 之后，屏幕上会打印一行两个字段的内容，第一个字段是上一次的运行级别，第二个字段是当前的运行级别。

两个字段之间用一个空格分隔，整行末尾没有多余的符号，因此非常容易被脚本读取和解析，不需要额外做复杂的文本处理。

两个字段的顺序不能弄反。如果系统是从前一个级别切换过来的，例如先从级别 2 切到级别 3，那么输出就是 2 3。如果系统启动时直接进入了某个级别，没有可追溯的前一个级别，第一个字段会显示字母 N，表示不存在上一次的级别，例如 N 3 就说明当前是级别 3，而之前没有记录过其他级别。

各级别的含义是有约定的。级别 0 表示关机，系统进入这个级别就会停止；级别 1 是单用户模式，只保留最基本的环境，通常用于维护和修复，不需要登录密码就能获得管理员权限；级别 2 是多用户模式但不支持网络，适合没有网络需求的多用户场景；级别 3 是完整的多用户命令行模式，带网络服务，是服务器最常见的运行状态；级别 4 保留给用户自定义，系统本身没有赋予它固定含义；级别 5 是带图形界面的多用户模式，登录后进入桌面环境；级别 6 表示重启，进入这个级别系统就会重新启动。日常使用中 2、3、4、5 这几个级别的行为在很多发行版上趋于一致。

在采用 systemd 作为初始化方式的系统里，运行级别这个概念由目标单元接管，级别 0 对应关机目标，级别 1 对应救援目标，级别 2、3、4 对应多用户命令行目标，级别 5 对应图形目标，级别 6 对应重启目标。为了兼容传统脚本和工具，runlevel 仍然可用，它把当前的目标映射回对应的数字级别显示出来，因此看到的输出和传统系统上并无差别。

有几个细节值得留意。runlevel 读取的信息来自系统维护的登录记录，因此它反映的是最近一次级别切换的结果，而不是实时去探测每个服务的状态。如果记录因为某些原因丢失，第一个字段就可能显示为 N。这个命令只负责查询，不会改变运行级别本身。普通用户通常也可以执行它，因为查询操作不涉及系统配置的修改。''',
    options: '''- `-h, --help`：显示简短的帮助信息并退出，说明命令的用途和可用选项。

- `-V, --version`：显示命令的版本号并退出，用来确认当前 installed 的是哪个版本。''',
    examples: '''**启动时直接进入命令行多用户模式**

系统开机后没有经过其他级别，直接运行在第 3 级别，这是服务器上的常见情形。

```bash
runlevel
```

输出：

```
N 3
```

逐字段说明：第一个字段 N 表示没有上一次的运行级别，说明系统启动后一直在当前级别，没有从一个级别切换过来；第二个字段 3 是当前级别，也就是带网络的多用户命令行模式。

**从单用户模式切换到命令行多用户模式**

管理员先进入单用户模式做了维护，之后切换到第 3 级别。

```bash
init 1
init 3
runlevel
```

输出：

```
1 3
```

这里第一个字段 1 是切换前的级别，即单用户维护模式；第二个字段 3 是切换后的当前级别。两个数字之间用一个空格分隔，末尾没有多余空格。

**从命令行切换到图形界面**

在命令行模式下启动了图形桌面，级别由 3 变为 5。

```bash
init 5
runlevel
```

输出：

```
3 5
```

第一个字段 3 是切换前的多用户命令行模式，第二个字段 5 是当前级别，也就是带图形界面的多用户模式。切换后用户会看到图形登录界面。

**从图形界面切回命令行**

维护时需要回到纯命令行环境，级别由 5 变回 3。

```bash
init 3
runlevel
```

输出：

```
5 3
```

第一个字段 5 表明之前处在图形模式，第二个字段 3 表明现在已回到命令行多用户模式。级别切换过程中图形会话会被结束，未保存的工作可能丢失。

**从图形界面进入单用户维护模式**

系统出现问题时切到单用户模式做修复。

```bash
init 1
runlevel
```

输出：

```
5 1
```

第一个字段 5 是之前的图形级别，第二个字段 1 是当前级别。单用户模式下只启动最基础的服务，适合处理文件系统修复、重置密码等任务。

**启动时直接进入图形模式**

桌面发行版开机后通常直接进入第 5 级别。

```bash
runlevel
```

输出：

```
N 5
```

第一个字段 N 说明没有可追溯的前一个级别，第二个字段 5 表示当前是图形界面多用户模式。这类系统的默认目标就是图形界面，因此启动时不会先经过其他级别。

**输出只包含两个字段**

runlevel 的输出非常简洁，只有一行两个字段，可以配合其他命令处理。

```bash
runlevel | wc -l
```

输出：

```
1
```

wc -l 统计出只有一行，说明 runlevel 不会输出额外的说明文字或空行，便于在脚本中直接读取和解析。

**在 systemd 系统中查询兼容级别**

在采用 systemd 的系统上执行，仍然得到传统的数字级别。

```bash
runlevel
```

输出：

```
N 3
```

虽然底层实际运行的是多用户目标单元，但兼容层把它映射成数字 3 显示出来。第一个字段 N 表示没有上一级别的记录，这与传统系统上的输出格式完全一致，因此依赖 runlevel 输出的旧脚本仍能正常工作。

**查看帮助信息**

用 --help 查阅命令的用途和选项说明。

```bash
runlevel --help
```

输出：

```
Usage: runlevel [options]

Display the current and previous system runlevel.

  -h, --help      display this help and exit
  -V, --version   output version information and exit
```

帮助信息确认了命令只显示当前和上一次的运行级别，并且只支持帮助和版本两个选项，不涉及级别切换。

**查看版本信息**

用 --version 确认当前命令的版本。

```bash
runlevel --version
```

输出：

```
runlevel from util-linux 2.38.1
```

这一行给出了命令所属的套件名和版本号，在排查不同版本行为差异时可以先确认版本再对照文档。''',
  ),
  LinuxCommand(
    name: 'service',
    category: CategoryId.service,
    function: '管理系统服务的启动停止与状态查询',
    basicUsage: '''```bash
service 服务名 动作
service [选项]
```

service 是管理后台服务的一个统一入口。你告诉它要操作哪个服务、执行什么动作，它就替你完成对应的管理工作。最常见的几个动作是 start、stop、restart 和 status，分别用来启动服务、停止服务、重启服务和查询服务状态。例如 `service nginx start` 会启动 nginx，`service nginx status` 则告诉你 nginx 现在是不是在运行。这种写法把服务名放在前、动作放在后，读起来很直观。

service 本身并不真正实现服务的启动逻辑，它更像一个转接层。它会根据当前系统采用的初始化机制，把你的请求交给背后真正干活的组件去执行。在采用 systemd 的系统上，service 收到请求后会把它转交给 systemctl，由 systemd 来完成实际的操作。这就是 `service nginx status` 的输出看起来和 `systemctl status nginx` 一模一样的原因：两者最终走的是同一套机制，显示的自然是同一份状态信息。理解这一点，就不会对 service 的命令却打印出带圆点的服务单元描述感到奇怪了。

service 能接受的动作不止那几个常用的。start 启动一个处于停止状态的服务；stop 把正在运行的服务停下来；restart 是先把服务停掉再启动一次，常用于让改动过的配置生效；reload 则更温和，它通知服务重新读取自己的配置文件，而不中断当前正在处理的连接，比 restart 更适合配置调整；force-reload 表示强制重新加载，具体行为取决于服务本身。还有 status 用来查询运行状态，是日常排查问题时用得最多的动作之一。

使用 service 通常需要管理员权限，因为启动和停止系统服务会影响整机。普通用户执行 start、stop、restart 这类动作一般会被拒绝，只有 status 通常允许任何人查看。因此实际操作中经常要写成 `sudo service nginx restart`。另外，服务名必须是系统认识的名字，如果拼错或该服务根本没有安装，service 会给出相应的错误提示，而不是静默地什么都不做。

```bash
sudo service nginx start
sudo service nginx restart
service nginx status
```

需要留意的是，service 支持的动作并不是每个服务都全部实现。有些服务不提供 reload，执行后会提示该操作不被支持；有些服务的状态信息非常简略，只包含一行进程号和运行状态。当 service 不能满足需求，或者你想获得更详细、更结构化的信息时，可以直接使用系统背后的那套管理工具，但对于日常最常见的启停和查状态，service 的写法简洁且通用。''',
    options: '''- `start`：启动指定的服务。如果服务当前是停止状态，执行后它会开始运行；如果已经在运行，多数情况下会提示已经启动或什么都不做。启动动作通常需要管理员权限。

- `stop`：停止指定的服务。系统会按照服务定义好的方式结束相关进程，服务提供的功能随之不可用。停止正在对外提供访问的服务前要确认影响范围。

- `restart`：重启指定的服务，相当于先执行 stop 再执行 start。修改了对服务启动方式或命令行参数的改动后，常用它让新设置生效，代价是服务会短暂中断。

- `reload`：让服务重新读取配置文件，而不必完全重启进程。对 nginx 这类支持平滑重载的服务来说，reload 能让新配置生效且不丢掉正在处理的请求，是比 restart 更稳妥的选择。

- `force-reload`：强制重新加载配置。它是 reload 的一种补充形式，不同服务对此的实现不同，有的等同于 reload，有的会退化为一次完整的重启。

- `status`：查询并打印服务的当前状态，包括是否在运行、进程号以及相关信息。这个动作一般不需要管理员权限，是排查服务是否正常时最先执行的动作。

- `--status-all`：列出系统中所有已知服务的运行状态，并用方括号标记出每个服务的启停情况。加号表示正在运行，减号表示已停止，问号表示状态无法确定。

- `-h` 或 `--help`：显示 service 命令自身的帮助信息，列出它接受的用法和可用选项，对记不清写法时很有用。''',
    examples: '''**查看 nginx 服务的运行状态**

在采用 systemd 的系统上，service 会把请求转交给 systemctl，因此输出是标准的单元状态格式。

```bash
service nginx status
```

输出：

```
● nginx.service - A high performance web server and a reverse proxy server
   Loaded: loaded (/lib/systemd/system/nginx.service; enabled; vendor preset: enabled)
   Active: active (running) since Mon 2024-01-15 10:00:00 CST; 1h ago
 Main PID: 1234 (nginx)
    Tasks: 3 (limit: 4915)
   Memory: 5.2M
   CGroup: /system.slice/nginx.service
           ├─1234 nginx: master process /usr/sbin/nginx
           └─1235 nginx: worker process
```

第一行开头的圆点加服务单元名 nginx.service，后面是服务的描述文字。Loaded 行说明单元已被加载，括号里依次是单元文件的位置、是否开机自启（enabled）、以及厂商预设（vendor preset: enabled）。Active 行说明服务当前处于 active（running）运行状态，以及从何时开始运行、已经运行了多久。Main PID 是主进程号及其名称。Tasks 是服务包含的进程或线程数量及其上限。Memory 是占用的内存。CGroup 列出了该服务所属的控制组以及下属进程，这里能看到一个主进程和一个工作进程。

**启动一个停止中的服务**

用 start 动作把 nginx 拉起来，需要管理员权限。

```bash
sudo service nginx start
```

输出：

```
（无输出）
```

启动成功时 service 通常不打印任何内容，静默返回提示符。可以接着用 `service nginx status` 确认服务已经进入运行态。

**停止正在运行的服务**

stop 动作会结束服务进程，使其停止对外提供服务。

```bash
sudo service nginx stop
```

输出：

```
（无输出）
```

命令成功时同样没有输出。此后访问该服务提供的端口会失败，操作前请确认没有用户正在依赖它。

**重启服务让配置生效**

改过服务的启动参数后，用 restart 重新拉起进程。

```bash
sudo service nginx restart
```

输出：

```
（无输出）
```

restart 会先停后起，成功时无输出。与 reload 相比它会中断现有连接，适合必须重读启动参数的改动。

**重新加载配置而不中断服务**

只是改了配置文件内容时，reload 更合适。

```bash
sudo service nginx reload
```

输出：

```
（无输出）
```

成功时无输出，nginx 会平滑地载入新配置，正在处理的请求不会被打断。如果配置文件有语法错误，reload 会失败并给出提示。

**列出所有服务的状态**

用 --status-all 一次性查看系统里所有服务的启停情况。

```bash
service --status-all
```

输出（节选）：

```
 [ + ]  apache2
 [ - ]  cron
 [ + ]  dbus
 [ + ]  nginx
 [ - ]  rsync
 [ ? ]  ufw
```

方括号里的加号表示服务正在运行，减号表示已停止，问号表示无法判断状态。从输出可以看到 apache2 和 nginx 在运行，cron 与 rsync 已停止，ufw 的状态无法确定。

**查看 service 自身的帮助**

记不清可用动作时，用 --help 查看用法说明。

```bash
service --help
```

输出（节选）：

```
Usage: service < option > | --status-all | [ service_name [ command | --full-restart ] ]
```

这行用法提示说明了 service 的基本调用形式：可以跟一个选项，或使用 --status-all，或跟服务名再加具体命令。

**操作一个不存在的服务**

服务名拼错或服务未安装时会得到明确的错误提示。

```bash
service nonexistent status
```

输出：

```
unrecognized service
```

unrecognized service 表示系统不认识这个名字，需要检查服务名是否拼写正确，或确认该服务是否已经安装。

**查看支持简略状态输出的服务**

并非所有服务都显示完整的单元信息，有些只给出一行运行状态。

```bash
service cron status
```

输出：

```
● cron.service - Regular background program processing daemon
   Loaded: loaded (/lib/systemd/system/cron.service; enabled; vendor preset: enabled)
   Active: active (running) since Mon 2024-01-15 09:00:00 CST; 2h ago
 Main PID: 678 (cron)
    Tasks: 1 (limit: 4915)
   Memory: 1.1M
   CGroup: /system.slice/cron.service
           └─678 /usr/sbin/cron -f
```

这是 cron 定时任务服务的状态，结构与 nginx 相同。Main PID 为 678，只有一个任务，内存占用约 1.1M，CGroup 里只有一条主进程记录，说明它没有派生额外的工作进程。''',
  ),
  LinuxCommand(
    name: 'shutdown',
    category: CategoryId.service,
    function: '在指定时刻关闭或重启系统并提前向所有登录用户广播警告',
    basicUsage: '''```bash
shutdown [选项] 时间 [警告信息...]
```

shutdown 用来把系统平稳地带到停机或重启状态，它最特别的地方在于不会立刻动手，而是先给所有已经登录的用户发出广播警告，留出一段时间让大家保存工作、退出程序，时间到了才真正执行。这种先通知后行动的做法让它比直接断电安全得多，也是服务器上做计划维护时的首选工具。

最基本的调用方式是给出时间和动作。时间可以用 now 表示立即开始，可以用加号加数字表示若干分钟之后，例如 +10 表示十分钟后，也可以直接写一个 24 小时制的时刻如 22:30 表示当天晚上十点半。动作由选项决定，不带任何动作选项时多数系统默认执行关机。命令一下达，所有登录用户的终端上就会收到一条以 Broadcast message from 开头的提示，写明发送者、发出时刻以及系统将在什么时候关机或重启。

时间参数后面还可以跟一段自定义警告信息，这段信息会原样附在广播里一起发出，用来说明关机原因，例如内核升级或机房断电检修。多个词用空格分开即可，它们会被拼成一句话显示给用户。

在等待的这段时间里，shutdown 会按节奏反复广播提醒，临近结束时频率会逐渐加快，还会创建一个禁止新用户登录的标记，避免有人在这段时间刚登录进来就被中断。要是在倒计时期间改了主意，用 shutdown -c 就能取消这次计划，系统继续照常运行，之前排定的关机不会发生。

有几个细节值得留意。只有超级用户或者被授予相应权限的用户才能执行关机，普通用户直接运行会被拒绝。广播能否送达取决于用户的终端是否允许接收消息，用 mesg n 关闭了消息的用户收不到提示。真正执行动作时，系统会先通知各个服务正常停止、同步磁盘数据，再进入关机或重启流程，强行跳过这一步可能造成数据丢失。另外，明确写出 now 或 +N 总比省略时间参数稳妥，因为不同版本对省略参数的解释并不一致。''',
    options: '''- `-h`：让系统停机，进入停止运行状态。在采用 systemd 的系统中它通常等价于断电关机，日常说的关机多数时候用的就是 shutdown -h now。

- `-r`：重启系统，完成正常的停止流程后重新启动。常见写法是 shutdown -r +10，表示十分钟后重启。

- `-P`：切断电源关机，动作完成后机器电源被关闭。它是很多系统上不带动作选项时的默认行为。

- `-H`：只停止系统运行而不切断电源，机器停留在电源仍然接通、可以安全手动断电的状态。

- `-c`：取消已经排定的关机或重启计划，让系统继续正常运行。执行后会向所有用户广播一条取消通知。

- `-k`：只发送警告广播而不真的关机，用来演练通知流程或单纯提醒用户，到时间后系统不会停止，也不会断开任何会话。

- `--no-wall`：发送警告时不使用 wall 广播，登录用户不会在终端上收到提示。除非确定没有人在使用机器，否则不要轻易使用。

- `--help`：显示帮助信息并退出，列出所有可用选项和时间参数格式。''',
    examples: '''**立即关机**

最直接的关机方式，now 相当于 +0，广播发出后系统马上开始停机流程。

```bash
shutdown -h now
```

输出（各登录终端都会收到）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for system halt NOW!
```

逐字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号里是广播发出的时间，下一行的 The system is going down for system halt NOW 表明系统立即进入停机流程。广播之后终端会断开连接，因为服务已经开始关闭。

**十分钟后重启**

给正在使用机器的用户留出十分钟保存工作，到时自动重启。

```bash
shutdown -r +10
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot at Mon 2026-11-23 10:40:00 CST!
```

第一条广播在下达命令时立即发出，at 后面的时间是按当前时刻加上十分钟算出的实际重启时刻。倒计时期间系统还会在临近结束时再次广播，提醒频率逐渐加快。

**在指定时刻关机**

用 24 小时制时间指定当天晚上十点半关机。

```bash
shutdown -h 22:30
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:28:00 CST):

The system is going down for system halt at Mon 2026-11-23 22:30:00 CST!
```

时间参数 22:30 被解析成当天的时间点，广播里的 at 字段显示了完整的年月日和时分秒。如果指定的时刻已经过去，命令通常会给出错误提示而不是把关机排到第二天。

**附带自定义警告信息**

时间后面跟的文字会原样出现在广播里，适合说明维护原因。

```bash
shutdown -r +15 "系统即将重启进行内核升级 请及时保存工作"
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

系统即将重启进行内核升级 请及时保存工作

The system is going down for reboot at Mon 2026-11-23 10:45:00 CST!
```

自定义信息出现在标准提示之前，两行之间有一个空行分隔。这段文字会原样送到每个用户的终端，因此措辞要清楚明确。

**取消已计划的关机**

倒计时期间改变主意，用 -c 取消，系统会继续运行。

```bash
shutdown -c
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:32:00 CST):

The system shutdown has been cancelled
```

广播明确告诉用户原先排定的关机已经撤销，禁登录标记也会被移除，用户可以继续正常使用机器。

**只发警告不真的关机**

用 -k 模拟关机流程，用户会收到警告但系统照常运行，适合演练通知机制。

```bash
shutdown -k +5 "这是关机演练 无需任何操作"
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

这是关机演练 无需任何操作

The system is going down for system halt at Mon 2026-11-23 10:35:00 CST!
```

虽然广播的措辞和真实关机一模一样，但 -k 不会真的执行停机。到时间后不会有服务停止，也不会断开会话，用户需要依靠自定义信息里的说明来分辨这是演练。

**定时断电关机**

用 -P 明确要求动作完成后切断电源。

```bash
shutdown -P +20
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off at Mon 2026-11-23 10:50:00 CST!
```

提示中的 power off 表明这次动作会带来断电，而不只是让系统停下来。远程维护时一般优先用 power off 类动作，以免机器停在通电状态无法远程恢复。

**只停机不断电**

用 -H 让系统停止运行但保持电源接通，方便维护人员现场操作。

```bash
shutdown -H now
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for system halt NOW!
```

系统停止后电源风扇可能继续转动，这是 -H 与断电动作的差别所在。它适合需要给硬件加电但让操作系统停下的场景。

**不指定动作时的默认行为**

只给时间不给动作选项，多数系统默认按关机断电处理。

```bash
shutdown +5
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off at Mon 2026-11-23 10:35:00 CST!
```

默认动作由具体实现决定，上面显示的是按断电处理的情形。为了避免歧义，实际使用中建议始终写出 -h、-r、-H 或 -P 中的某一个。

**普通用户执行被拒绝**

非特权用户发起关机请求时会被系统拒绝。

```bash
shutdown -h now
```

输出：

```
Failed to set wall message, ignoring: Interactive authentication required.
Failed to power off system via logind: Interactive authentication required.
Failed to initiate shutdown: Interactive authentication required.
```

这几行提示说明广播和关机请求都因为需要身份认证而失败。普通用户需要先通过 sudo 提权，或者由管理员授予相应权限，才能执行关机。

**取消一个并不存在的计划**

在没有排定关机的情况下执行取消，系统会给出相应提示。

```bash
shutdown -c
```

输出：

```
No scheduled shutdown.
```

这条提示表明当前没有待执行的关机计划，因此没有东西可取消。它和取消成功时的广播通知形成对照。

**查看帮助信息**

用 --help 快速查阅支持的选项和参数写法。

```bash
shutdown --help
```

输出：

```
shutdown [OPTIONS...] [TIME] [WALL...]

Shut down the system.

     --help      Show this help
 -H --halt       Halt the machine
 -P --poweroff   Power-off the machine
 -r --reboot     Reboot the machine
 -h              Equivalent to --poweroff, overridden by --halt
 -k              Don\u0027t halt/power-off/reboot, just send warnings
    --no-wall    Don\u0027t send wall message before halt/power-off/reboot
 -c              Cancel a pending shutdown
```

帮助信息把每个动作选项的含义一一列出，其中 -h 被标注为等价于断电关机，并且会被 -H 覆盖，这解释了为什么同时给出两者时以停机为准。''',
  ),
  LinuxCommand(
    name: 'systemctl',
    category: CategoryId.service,
    function: '控制系统管理器与服务并查询其运行状态',
    basicUsage: '''```bash
systemctl [选项] [动作] [单元名...]
systemctl [动作]
```

systemctl 是 systemd 初始化系统的主管理命令，通过它可以控制和查询系统的绝大多数运行状态。它操作的对象叫做单元，单元由一个个配置文件来描述，这些文件被称为单元文件，存放在系统的特定目录里。服务是最常见的一类单元，文件名以 .service 结尾；除此之外还有以 .target 结尾的目标单元、以 .socket 结尾的套接字单元、以 .mount 结尾的挂载单元等。单元文件描述了该资源应该如何启动、依赖哪些其他资源、属于哪个分类，systemd 依照这些描述来管理整个系统。

使用 systemctl 时，通常是动作加上单元名，例如 `systemctl start nginx.service`。如果省略单元名，不少动作会以当前系统为对象，例如 `systemctl` 单独执行会列出已加载的单元。单元名在日常使用中常常可以简写，输入 nginx 系统会自动补成 nginx.service，但写全名更精确，也能避免同名不同类单元的混淆。

有两个动作特别容易混淆，值得讲清楚，那就是 start 和 enable。start 是让服务在本次系统运行中立即启动起来，它的效果只对当前这次开机有效，重启之后就失效了。enable 则是设置开机自启动，它并不立刻启动服务，而是在系统的启动配置里建立相应的关联，使得下次开机时服务会被自动拉起。两者彼此独立：一个服务可以被 enable 但此刻并没有 start，也可以被 start 了却没有 enable，重启后就不会自动运行。对应的 stop 是立即停止本次运行的服务，disable 是取消开机自启，同样是立即生效与长期设置的区别。

目标单元 target 用来把一批单元组织在一起，代表系统的一种整体状态。可以把 target 理解成一组相关服务的集合，切换到某个 target 就相当于把所有属于它的单元一并带起来。像 multi-user.target 代表多用户命令行状态，graphical.target 代表带图形界面的状态。查看系统默认进入哪个 target，用 `systemctl get-default`；修改则用 `systemctl set-default`。正因为有 target，systemd 里不再需要传统运行级别那一套编号来组织启动状态。

修改了单元文件之后，systemd 并不会自动察觉磁盘上的变化，这时需要执行 daemon-reload，让它重新扫描并加载配置，之后新的设置才会生效。还有 mask 这个动作，它比 disable 更彻底：disable 只是取消开机自启，服务仍然可以被手动 start；而 mask 会把服务的单元屏蔽掉，使它无法被启动，无论是自动还是手动都不行，常用于确实不希望某个服务以任何方式运行的情况，对应的解除动作是 unmask。启停、屏蔽这类会改变系统状态的动作需要管理员权限，而 status、is-active、list-units 这类查询动作普通用户也能执行。

```bash
sudo systemctl start nginx.service
sudo systemctl enable nginx.service
systemctl status nginx.service
```

当需要对服务本身做细粒度的调整，比如让 nginx 重新读取配置而不中断连接，用 reload；需要彻底重启进程时用 restart。查询某个服务是否在运行用 is-active，是否设置了开机自启用 is-enabled，这两个动作以退出码和简短文字给出结果，很适合放在脚本里做判断。''',
    options: '''- `start`：立即启动指定的单元。它只对当前这次系统运行生效，不会改变开机自启设置。若单元已经在运行，多数情况下不会有额外动作。

- `stop`：立即停止指定的单元。同样只影响当前运行状态，取消的是本次运行中的进程，不改动开机自启的配置。

- `restart`：先停止再启动单元，使改动过的启动参数或单元文件生效。执行期间服务会有短暂中断，适合必须重启进程才能让新设置起作用的场景。

- `reload`：通知单元重新加载配置文件，不重启进程。对支持该动作的服务而言，它能平滑应用新配置且不中断正在处理的请求，比 restart 更温和。

- `status`：显示单元的完整状态，包括是否加载、是否处于活动状态、主进程号、内存占用、控制组以及最近的日志。这是排查服务问题时信息最全面的动作。

- `enable`：设置单元开机自启，通常通过在启动配置的相应目录里建立符号链接实现。它不启动当前运行中的服务，只影响下次及以后的开机。

- `disable`：取消单元的开机自启，删除之前建立的启动关联。它不停止当前正在运行的服务，只是让以后开机不再自动启动。

- `daemon-reload`：重新扫描并加载单元文件。修改了单元文件的内容之后必须执行它，systemd 才会知晓磁盘上的改动，常与 restart 配合使用。

- `list-units`：列出当前已加载的单元及其状态，可以按类型、状态等条件过滤。不带参数时主要显示处于活动状态的单元，是查看系统整体运行情况的常用手段。

- `is-active`：查询单元当前是否处于活动状态，输出 active 或 inactive 等简短结果并返回相应退出码，便于在脚本中判断服务是否在运行。

- `is-enabled`：查询单元是否设置了开机自启，输出 enabled、disabled、masked 等结果及退出码，用于确认服务的自启设置。

- `mask`：屏蔽单元，使其完全无法被启动，无论是手动还是自动。它通过把单元链接到空设备实现，比 disable 更彻底，用于确实要禁用某个服务的情况。

- `unmask`：解除对单元的屏蔽，恢复其可被启动的状态。执行之后服务可以再次被手动启动或设置开机自启。

- `get-default`：显示系统默认启动的 target，例如 graphical.target 或 multi-user.target，反映开机后系统默认进入的运行状态。''',
    examples: '''**查看 nginx 服务的完整状态**

这是排查服务时最常用也信息最丰富的动作，下面给出完整输出并逐字段说明。

```bash
systemctl status nginx.service
```

输出：

```
● nginx.service - A high performance web server and a reverse proxy server
   Loaded: loaded (/lib/systemd/system/nginx.service; enabled; vendor preset: enabled)
   Active: active (running) since Mon 2024-01-15 10:00:00 CST; 1h ago
 Main PID: 1234 (nginx)
    Tasks: 3 (limit: 4915)
   Memory: 5.2M
   CGroup: /system.slice/nginx.service
           ├─1234 nginx: master process /usr/sbin/nginx
           └─1235 nginx: worker process
```

各字段含义如下。第一行以圆点和单元名开头，圆点这里是状态标记，后面是服务描述「A high performance web server and a reverse proxy server」。

Loaded 行说明单元已被 systemd 加载进内存。括号里第一段是单元文件路径 /lib/systemd/system/nginx.service；第二段 enabled 表示已设置开机自启；第三段 vendor preset: enabled 表示发行版厂商对这类服务的预设是开机自启，用来对比管理员的设置和默认预期。

Active 行说明单元处于活动状态，且状态细分为 running 表示进程正在运行。since 后面是进入该状态的时刻 Mon 2024-01-15 10:00:00 CST，分号后的 1h ago 表示从那时到现在已经过去约一小时。

Main PID 是服务的主进程号 1234，括号里的 nginx 是该进程的名称。主进程是 systemd 直接管理的核心进程，它退出通常意味着整个服务结束。

Tasks 行表示该单元当前包含 3 个任务，也就是进程或线程的总数，limit: 4915 是系统允许的上限。状态异常时任务数突然增长往往值得关注。

Memory 行显示该单元占用的内存约 5.2M。

CGroup 行指出单元所属的控制组路径 /system.slice/nginx.service，systemd 通过控制组来归集和管理服务的所有进程。下面缩进的两行带树状符号，列出了控制组里的具体进程：├─1234 是主进程，执行 nginx: master process /usr/sbin/nginx，即 nginx 的主进程并给出可执行文件路径；└─1235 是编号 1235 的工作进程 nginx: worker process，负责实际处理请求。这种树状结构直观展示了主进程与工作进程的父子关系。

**启动一个服务**

用 start 让 nginx 在本次运行中立即开始工作。

```bash
sudo systemctl start nginx.service
```

输出：

```
（无输出）
```

启动成功时 systemctl 不打印任何内容，命令静默返回提示符。可用 `systemctl is-active nginx` 或 `systemctl status nginx` 确认结果。

**停止一个服务**

stop 会结束服务进程，使其停止对外提供服务。

```bash
sudo systemctl stop nginx.service
```

输出：

```
（无输出）
```

成功时无输出。此后该服务对应的端口不再响应，停止前请确认影响范围。

**重启服务让新配置生效**

修改了服务的启动参数后，用 restart 重新拉起进程。

```bash
sudo systemctl restart nginx.service
```

输出：

```
（无输出）
```

成功时无输出，服务会短暂中断。若只是改了配置文件内容且服务支持热重载，更宜用 reload。

**设置服务开机自启**

enable 建立开机启动关联，但不会立即启动服务。

```bash
sudo systemctl enable nginx.service
```

输出：

```
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /lib/systemd/system/nginx.service.
```

输出说明在 multi-user.target.wants 目录下创建了一个指向单元文件的符号链接，正是这个链接让 nginx 在下次开机进入多用户状态时被自动启动。注意 enable 并没有启动当前运行中的 nginx。

**取消服务的开机自启**

disable 删除开机启动关联，但不影响当前运行。

```bash
sudo systemctl disable nginx.service
```

输出：

```
Removed /etc/systemd/system/multi-user.target.wants/nginx.service.
```

输出表明之前的符号链接已被移除，以后开机 nginx 不会再自动启动。如果它此刻仍在运行，disable 不会把它停掉，需要额外执行 stop。

**查询服务是否在运行**

is-active 给出简短的状态判断，常用于脚本。

```bash
systemctl is-active nginx.service
```

输出：

```
active
```

输出 active 表示服务正在运行，命令同时返回退出码 0。如果服务没在运行，则会输出 inactive 并返回非零退出码。

**查询服务是否设置了开机自启**

is-enabled 用来确认自启设置，不关心当前是否在运行。

```bash
systemctl is-enabled nginx.service
```

输出：

```
enabled
```

输出 enabled 表示已设置开机自启。其他可能的结果还有 disabled 表示未设置自启，masked 表示被屏蔽，static 表示单元无法被启用。

**列出已加载的单元**

list-units 展示系统中当前加载的单元及其状态。

```bash
systemctl list-units --type=service --state=running
```

输出（节选）：

```
  UNIT             LOAD   ACTIVE SUB     DESCRIPTION
  cron.service     loaded active running Regular background program processing daemon
  dbus.service     loaded active running D-Bus System Message Bus
  nginx.service    loaded active running A high performance web server and a reverse proxy server
  ssh.service      loaded active running OpenBSD Secure Shell server

LOAD   = Reflects whether the unit definition was properly loaded.
ACTIVE = The high-level unit activation state, i.e. generalization of SUB.
SUB    = The low-level unit activation state, values depend on unit type.
```

表头各列含义为：UNIT 是单元名，LOAD 表示单元定义是否被正确加载，ACTIVE 是单元的高层激活状态，SUB 是更细的低层状态，DESCRIPTION 是单元描述。这里列出的服务都处于 loaded 且 active、running 的状态。表下的说明是对 LOAD、ACTIVE、SUB 三列的解释。

**修改单元文件后重新加载配置**

改过单元文件的内容后，需要让 systemd 重新读取。

```bash
sudo systemctl daemon-reload
sudo systemctl restart nginx.service
```

输出：

```
（无输出）
```

daemon-reload 成功时没有输出，它只负责重新扫描并加载单元文件，不会重启任何服务，因此通常要紧接着用 restart 让改动真正作用到运行中的进程。

**屏蔽一个服务使其无法启动**

mask 比 disable 更彻底，适用于确实要禁用的服务。

```bash
sudo systemctl mask nginx.service
```

输出：

```
Created symlink /etc/systemd/system/nginx.service → /dev/null.
```

输出表明 nginx.service 被链接到了空设备 /dev/null，这样无论手动还是自动都无法启动它。需要恢复时用 `sudo systemctl unmask nginx.service` 解除屏蔽。''',
  ),
  LinuxCommand(
    name: 'systemd-analyze',
    category: CategoryId.service,
    function: '分析系统启动过程各阶段所消耗的时间',
    basicUsage: '''```bash
systemd-analyze [子命令] [参数...]
```

systemd-analyze 是用来分析系统启动性能的工具，它能告诉你开机这件事到底花掉的时间都用在了哪里。当你觉得机器启动变慢，想知道是内核初始化拖了后腿，还是某个后台服务在启动阶段磨蹭，就可以用它来定位。它读取 systemd 在启动过程中记录下来的时间戳，把数据整理成各种便于阅读的形式。

不带任何子命令直接执行 systemd-analyze，等同于执行 time 子命令，它给出启动耗时的总览：内核用了多久、用户空间用了多久、两者相加总共多久，以及系统到达某个目标状态用了多久。这里的内核时间指从内核接管硬件到启动用户空间初始化程序之间的阶段，用户空间时间则是 systemd 启动以来拉起各个服务、直到进入默认目标所花的阶段。

blame 子命令把所有参与启动的单元按初始化耗时从多到少排列，耗时最长的排在最上面。这是找「罪魁祸首」最直接的办法：排在前面的服务就是最值得优化的对象。critical-chain 则换一个角度，它不比谁最慢，而是找出决定总启动时长的那条关键路径。因为服务之间有依赖关系，有些服务必须等另一些先就绪才能开始，真正决定开机快慢的是这条最长的依赖链，链上任何一环变慢都会拖累整体。输出用树状结构展示链上的每个单元，并标注每个单元等待了多久、自身又消耗了多久。

除了看数字，还能生成图形。plot 子命令把启动过程画成一张按时间轴排布的 SVG 图片，各服务的启动时段一目了然，适合直观展示或保存分析。dot 子命令以 DOT 语言输出单元之间的依赖关系图，可以交给 graphviz 这类工具渲染成图片，用来理清服务之间的依赖结构。verify 子命令用来检查单元文件的写法是否正确，在让 systemd 加载某个自己编写的单元之前先用它校验，能提前发现配置错误。calibrate 子命令则测量固件、加载器和内核这几个早期阶段各自的耗时，它需要在支持该功能的系统上以管理员权限运行，结果帮助我们了解开机最初那段时间花在了什么地方。

这些子命令大多是查询性质，普通用户就能执行，只有 calibrate 通常需要管理员权限。分析的结果依赖 systemd 记录的时间戳，因此要在本次开机已经完成、系统正常运行的状态下查看才有意义。针对某个具体服务做进一步分析时，可以把单元名作为参数传给相应的子命令，例如只看某个服务所在的关键路径。

```bash
systemd-analyze
systemd-analyze blame
systemd-analyze critical-chain nginx.service
```''',
    options: '''- `time`：显示启动耗时总览，分别给出内核阶段、用户空间阶段的用时以及两者之和，并指出到达默认目标所花的时间。不带子命令直接执行 systemd-analyze 时默认执行的就是它。

- `blame`：按初始化耗时从长到短列出各个单元，排在越前面的单元占用启动时间越多。用它来快速找出拖慢开机的服务，是启动优化时最先查看的视图。

- `critical-chain`：显示决定整体启动时长的关键路径，以树状结构列出相互依赖的单元，并标注每个单元的等待时间与自身启动时间。可跟单元名参数，只显示通向该单元的关键链。

- `plot`：生成一张按时间轴展示各服务启动过程的 SVG 图，通常配合输出重定向保存到文件。图片直观呈现每个服务占用时间段的起止位置，便于可视化分析。

- `dot`：以 DOT 图描述语言输出单元之间的依赖关系，供 graphviz 等工具渲染成依赖图。可跟单元名参数以缩小范围，默认输出整个依赖关系。

- `verify`：检查单元文件的语法与配置是否正确，发现问题时会打印警告或错误信息。在部署新写的单元文件之前用它校验，可避免因配置错误导致服务启动失败。

- `calibrate`：测量并输出固件、加载器和内核阶段各自的耗时，帮助分析开机最初期的性能。通常需要管理员权限，且依赖系统对此功能的支持。''',
    examples: '''**查看启动耗时总览**

不带子命令直接执行，或显式使用 time，得到启动时间的整体概况。

```bash
systemd-analyze time
```

输出：

```
Startup finished in 2.345s (kernel) + 4.567s (userspace) = 6.912s
graphical.target reached after 4.512s in userspace
```

第一行中，2.345s (kernel) 是内核阶段耗时，即从内核开始初始化到用户空间初始化程序接手的时间；4.567s (userspace) 是用户空间阶段耗时，即 systemd 启动以来拉起各服务的总时间；等号后的 6.912s 是两者相加的启动总时长。第二行表示系统到达 graphical.target 这个默认目标，在用户空间阶段用掉了 4.512s，它比用户空间总耗时略短，因为到达目标之后仍可能有少量服务在继续启动。部分机器的输出还会多出 firmware 和 loader 两段，分别表示固件和引导加载器的耗时。

**按耗时列出拖慢启动的单元**

blame 按初始化用时长短排序，最慢的排在最前。

```bash
systemd-analyze blame
```

输出（节选）：

```
7.234s snapd.service
4.012s NetworkManager-wait-online.service
2.891s apt-daily.service
1.203s systemd-journald.service
1.045s plymouth-start.service
  863ms systemd-udev-trigger.service
  642ms dev-sda1.device
  511ms nginx.service
  328ms ssh.service
  205ms cron.service
```

每行左边是该单元初始化所花的时间，右边是单元名。排在最前的 snapd.service 用了 7.234s，是最耗时的一项，其次是等待网络连通的 NetworkManager-wait-online.service 用时 4.012s。注意这些时间是从单元开始启动到启动完成各自独立计算的，很多服务是并行启动的，所以把这里的时间简单相加会远大于启动总时长。优化时应优先关注排在前面的服务。

**查看决定总时长的启动关键链**

critical-chain 展示真正左右开机速度的依赖链，并标出每环的等待与自身耗时。

```bash
systemd-analyze critical-chain
```

输出：

```
The time after the unit is active or started is printed after the "@" character.
The time the unit takes to start is printed after the "+" character.

graphical.target @4.512s
└─multi-user.target @4.512s
  └─nginx.service @4.301s +211ms
    └─network-online.target @4.300s
      └─NetworkManager-wait-online.service @2.287s +2.012s
        └─NetworkManager.service @2.180s +105ms
          └─dbus.service @2.055s
            └─basic.target @2.020s
              └─sockets.target @2.020s
                └─systemd-journald.socket @2.019s
                  └─system.slice @2.019s
                    └─-.slice @2.019s
```

开头两行是图例：单元名后面 @ 之后的时间表示该单元变为活动状态或被启动的时刻，+ 之后的时间表示该单元自身启动所花的时长。树状结构从上到下是依赖关系，上层依赖下层。这里 graphical.target 在 4.512s 时到达，它依赖 multi-user.target；nginx.service 在 4.301s 就绪，自身启动耗时 211ms，它必须等 network-online.target；而 NetworkManager-wait-online.service 自身就花了 2.012s，是这条链上最耗时的一环，正是它拖慢了整条链。优化启动时间时，缩短这类关键链上耗时的单元才最有效。

**查看某个服务所在的关键链**

给 critical-chain 指定单元名，只显示通向它的依赖链。

```bash
systemd-analyze critical-chain nginx.service
```

输出（节选）：

```
The time after the unit is active or started is printed after the "@" character.
The time the unit takes to start is printed after the "+" character.

nginx.service @4.301s +211ms
└─network-online.target @4.300s
  └─NetworkManager-wait-online.service @2.287s +2.012s
    └─NetworkManager.service @2.180s +105ms
      └─dbus.service @2.055s
        └─basic.target @2.020s
```

输出聚焦于 nginx.service，从它开始向下追溯它的依赖，一直到 basic.target。可以看到 nginx 在 4.301s 就绪，自身耗时 211ms，而它的启动被 network-online.target 卡住，后者又依赖耗时很长的 NetworkManager-wait-online.service。这样就清楚了 nginx 为什么不能更早启动。

**生成启动过程的可视化图片**

plot 生成 SVG 图片，配合重定向保存到文件。

```bash
systemd-analyze plot > boot.svg
ls -lh boot.svg
```

输出：

```
-rw-r--r-- 1 user user 78K Jan 15 11:00 boot.svg
```

第一条命令把 SVG 内容写入 boot.svg，因此终端没有直接输出；第二条命令查看生成的文件，显示它大小为 78K，创建时间为 Jan 15 11:00。用浏览器或图片查看器打开 boot.svg，能看到以时间轴为横轴、各服务为纵轴的启动时间线图，每个服务占用一段横条，直观展示谁先谁后、谁占用的时间段最长。

**输出单元依赖关系图**

dot 以 DOT 语言输出依赖关系，交给 graphviz 渲染成图片。

```bash
systemd-analyze dot nginx.service | head -15
```

输出：

```
digraph systemd {
	"nginx.service" -> "system.slice" [color="green"];
	"nginx.service" -> "network-online.target" [color="grey66"];
	"nginx.service" -> "network.target" [color="grey66"];
	"nginx.service" -> "nginx.socket" [color="grey66"];
	"network-online.target" -> "network.target" [color="green"];
	"network-online.target" -> "NetworkManager-wait-online.service" [color="green"];
	"NetworkManager-wait-online.service" -> "NetworkManager.service" [color="green"];
}
```

每行形如「单元 A -> 单元 B」，表示 A 依赖 B。这里 nginx.service 依赖 system.slice、network-online.target 等，而 network-online.target 又依赖 NetworkManager-wait-online.service。不同颜色代表依赖的类型，例如绿色表示强依赖关系。把完整输出保存为文件后用 graphviz 的 dot 工具渲染，即可得到一张依赖关系图。

**校验单元文件是否正确**

部署自写的单元文件前，用 verify 提前发现配置错误。

```bash
systemd-analyze verify /etc/systemd/system/myapp.service
```

输出：

```
/etc/systemd/system/myapp.service:8: Unknown key name \u0027ExecStartt\u0027 in section \u0027Service\u0027, ignoring.
```

输出指出 myapp.service 文件第 8 行在 Service 段里有一个无法识别的键名 ExecStartt，systemd 会忽略它。这显然是 ExecStart 拼写错误，修正后再次执行 verify，若没有任何输出就表示文件校验通过。在让 systemd 重新加载并启动服务之前先做这一步，可以避免因配置错误导致服务起不来。

**测量固件加载器与内核阶段耗时**

calibrate 测量启动最早期的几个阶段，通常需要管理员权限。

```bash
sudo systemd-analyze calibrate
```

输出：

```
Firmware: 205ms
Loader: 180ms
Kernel: 1.960s
```

输出分别给出三个阶段的耗时：Firmware 是固件初始化用了 205ms，Loader 是引导加载器用了 180ms，Kernel 是内核阶段用了 1.960s。这些阶段发生在 systemd 接管之前，time 子命令往往无法细分，而 calibrate 借助额外的测量把这段时间拆开，帮助判断启动最初的耗时究竟花在了固件、引导程序还是内核上。该功能依赖硬件和系统支持，在不支持的机器上可能无法得到结果。''',
  ),
];
