import '../models/command.dart';

final List<LinuxCommand> userCommands = [
  LinuxCommand(
    name: 'chage',
    category: CategoryId.user,
    function: '查看和设置用户密码与账户的时效信息',
    basicUsage: '''```bash
chage [选项] 用户名
```

chage 用来查看和修改用户密码与账户的时效信息。它读取和写入的是影子文件 /etc/shadow 里的相关字段，这些字段记录了密码什么时候改过、多久之后过期、过期后如何处理以及账户本身什么时候失效。系统登录时正是依据这些信息来决定是否要求用户改密码、是否拒绝登录。所以 chage 实际上是让管理员能够控制密码生命周期的工具，比如规定密码多久必须换一次、到期前提前多少天提醒、账户在某个日期自动停用等。

用的是 -l 时，chage 把指定账户的时效信息以易读的形式列出来，一行一个字段，包含上次修改密码的日期、密码过期日期、密码不活动日期、账户过期日期，以及最小修改间隔天数、最大有效天数、过期警告天数。这里有个重要限制要理解：chage 只报告影子文件里记录的内容，如果账户信息来自 LDAP 或其他外部认证源，或者 /etc/passwd 里的密码字段为空，这些情况不会体现在 chage 的输出里；它也不会帮你检查影子文件和 passwd 文件之间的不一致，那种检查要用 pwck 来做。另外，普通用户虽然也能用 -l，但只能查看自己的信息，查看他人或修改任何时效字段都需要管理员权限。

不带任何选项直接执行 chage 加用户名时，命令进入交互模式，逐项列出当前值让你修改。每一项把现有值放在方括号里显示，直接回车表示保留原值，输入新值则更新该项，依次走完密码最小年龄、最大年龄、上次修改日期、警告天数、不活动天数、账户过期日期这几项。这种方式适合想一次看清并调整多个字段的场合。

修改单个字段时用对应的选项。-d 设置密码上次修改的日期，有一个特别的用法：把它设成 0，会强制用户在下一次登录时必须修改密码，这是新建账户或重置密码后常用的手段。-m 设置两次修改密码之间最少间隔的天数，设为 0 表示随时可改。-M 设置密码最多有效的天数，超过就必须更换。-W 设置密码到期前多少天开始警告用户。-I 设置密码过期后再过多少天账户被锁定，传入 -1 表示不做这种限制。-E 设置账户本身的过期日期，到期后账户不可访问，传入 -1 或空字符串可以取消。这些日期参数有两种写法：YYYY-MM-DD 格式，或者从 1970 年 1 月 1 日起算的天数，都按 UTC 解释。

还有两个辅助选项值得知道。-i 让输出的日期采用 YYYY-MM-DD 这种标准格式，方便阅读和脚本处理。除常规选项外，还可以用 -R 在指定的 chroot 目录里操作另一套系统的影子文件，-P 在指定目录树下修改配置文件。需要提醒的是，设置时效时必须保证各字段之间逻辑合理，比如警告天数应小于密码有效天数，否则提醒机制就失去意义；改完最好用 -l 复查一遍结果。''',
    options: '''- `-l`：列出账户的密码与时效信息，包含最近修改日期、密码过期日期、不活动日期、账户过期日期以及最小间隔天数、最大有效天数、警告天数。长选项形式为 --list，普通用户可用它查看自己的信息。

- `-d LAST_DAY`：设置密码最近一次修改的日期，格式为 YYYY-MM-DD 或自 1970-01-01 起算的天数。把它设为 0 会强制用户在下次登录时修改密码；设为 -1 或空字符串则清除该值并取消改密要求。

- `-m MIN_DAYS`：设置两次密码修改之间最少要间隔的天数。设为 0 表示用户可以随时修改密码。

- `-M MAX_DAYS`：设置密码有效的最大天数。当上次修改日期加上这个天数已经早于当前日期时，用户必须先改密码才能使用账户。传入 -1 表示取消密码有效期检查。

- `-W WARN_DAYS`：设置密码到期前多少天开始警告用户，也就是警告期的天数，需配合最大有效天数使用才有意义。

- `-I INACTIVE`：设置密码过期后到账户被锁定之间的不活动天数。超过这个天数用户将无法登录，必须找管理员恢复。传入 -1 表示取消不活动限制。注意这是大写字母 I。

- `-E EXPIRE_DATE`：设置账户的过期日期，格式为 YYYY-MM-DD 或自 1970-01-01 起算的天数。到期后账户不可访问，传入 -1 或空字符串可以取消账户过期设置。

- `-i`：让输出的日期采用 YYYY-MM-DD 格式显示，便于阅读和脚本解析。注意这是小写字母 i，与上一条的大写 I 作用完全不同。

- `-R CHROOT_DIR`：在指定的 chroot 目录里应用修改并使用其中的配置文件，只支持绝对路径。

- `-P PREFIX_DIR`：在指定目录树下的根文件系统里修改配置文件，不执行 chroot，主要用于准备交叉编译目标。

- `-h`：显示帮助信息后退出。''',
    examples: '''**查看账户的时效详情**

用 -l 列出指定账户的全部时效信息，每个字段都需要理解其含义。

```bash
chage -l zhangsan
```

输出：

```
Last password change                                    : Jan 15, 2024
Password expires                                        : never
Password inactive                                       : never
Account expires                                         : never
Minimum number of days between password change          : 0
Maximum number of days between password change          : 99999
Number of days of warning before password expires       : 7
```

逐字段解释：Last password change 是密码最近一次修改的日期，这里是 2024 年 1 月 15 日；Password expires 是密码过期日期，never 表示永不过期；Password inactive 是密码过期后账户被锁定的日期，never 表示不会因长期不改而锁定；Account expires 是账户失效日期，never 表示账户本身永不过期；Minimum number of days between password change 是两次改密的最小间隔天数，0 表示随时可改；Maximum number of days between password change 是密码最大有效天数，99999 相当于永不过期；Number of days of warning before password expires 是过期前的警告天数，7 表示提前一周提醒。

**强制用户首次登录时修改密码**

把上次修改日期设为 0，用户下次登录就会被要求先改密码。

```bash
chage -d 0 wangwu
chage -l wangwu
```

输出：

```
Last password change                                    : password must be changed
Password expires                                        : password must be changed
Password inactive                                       : never
Account expires                                         : never
Minimum number of days between password change          : 0
Maximum number of days between password change          : 99999
Number of days of warning before password expires       : 7
```

前两行显示为 password must be changed，表示系统认定密码必须被修改。wangwu 下次登录时会被强制要求设置新密码，改完之后才能进入系统。这是给新账户或重置过密码的账户强制换密的常用做法。

**设置密码最小修改间隔**

用 -m 规定两次改密之间至少要隔多少天。

```bash
chage -m 7 zhangsan
chage -l zhangsan | grep \u0027Minimum number\u0027
```

输出：

```
Minimum number of days between password change          : 7
```

字段变成 7，表示用户改过一次密码后，7 天之内不能再改。这样可以防止用户为绕过密码历史策略而短时间内反复修改。

**设置密码最大有效天数**

用 -M 规定密码多久之后必须更换。

```bash
chage -M 90 zhangsan
chage -l zhangsan | grep -E \u0027Maximum number|Password expires\u0027
```

输出：

```
Password expires                                        : Apr 14, 2024
Maximum number of days between password change          : 90
```

最大有效天数变成 90，密码过期日期也随之算出为 2024 年 4 月 14 日，正好是上次修改日 1 月 15 日往后推 90 天。到期后用户必须改密码才能登录。若要把密码设成永不过期，把参数写成 -1，过期日期会重新变成 never。

**设置密码过期警告天数**

用 -W 规定密码到期前多少天开始提醒用户。

```bash
chage -W 14 zhangsan
chage -l zhangsan | grep \u0027warning before\u0027
```

输出：

```
Number of days of warning before password expires       : 14
```

警告天数变成 14，意味着在密码到期前两周，用户每次登录都会收到密码即将过期的提示。这个值应当小于最大有效天数，否则提醒会贯穿密码的整个生命周期，失去警示作用。

**设置密码过期后的不活动天数**

用大写的 -I 规定密码过期后还能拖延多久，超过就锁定账户。

```bash
chage -I 30 zhangsan
chage -l zhangsan | grep \u0027Password inactive\u0027
```

输出：

```
Password inactive                                       : May 14, 2024
```

不活动日期显示为 2024 年 5 月 14 日，即密码过期日 4 月 14 日再往后 30 天。如果用户在密码过期后一直拖到这天还没改，账户就会被锁定，无法登录，只能找管理员恢复。设置为 -1 则取消不活动限制。

**设置账户过期日期**

用 -E 给账户本身规定一个失效日期，到期后完全不能登录。

```bash
chage -E 2024-12-31 lisi
chage -l lisi | grep \u0027Account expires\u0027
```

输出：

```
Account expires                                         : Dec 31, 2024
```

账户失效日期被设为 2024 年 12 月 31 日。这与密码过期不同：密码过期还能通过改密码恢复，账户一旦过期就必须由管理员重新设置 -E 才能用。适合临时账号或按合同期限管理的账户。

**取消账户过期设置**

把 -E 的参数设为 -1，可以清除已有的账户过期日期。

```bash
chage -E -1 lisi
chage -l lisi | grep \u0027Account expires\u0027
```

输出：

```
Account expires                                         : never
```

账户过期日期重新变成 never，不再受之前那个日期的限制。这在临时人员转为长期员工、需要延长账户使用时很实用。

**用标准日期格式显示时效**

用 -i 让输出的日期采用 YYYY-MM-DD 格式。

```bash
chage -l -i zhangsan
```

输出：

```
Last password change                                    : 2024-01-15
Password expires                                        : 2024-04-14
Password inactive                                       : 2024-05-14
Account expires                                         : never
Minimum number of days between password change          : 7
Maximum number of days between password change          : 90
Number of days of warning before password expires       : 14
```

所有日期都变成 2024-01-15 这种规整格式，比默认的英文月份缩写更直观，也方便脚本解析。never 这类值保持不变。

**普通用户查看自己的时效**

普通用户不带用户名执行 -l，可以查看自己账户的时效信息。

```bash
chage -l
```

输出：

```
Last password change                                    : Jan 15, 2024
Password expires                                        : never
Password inactive                                       : never
Account expires                                         : never
Minimum number of days between password change          : 0
Maximum number of days between password change          : 99999
Number of days of warning before password expires       : 7
```

普通用户只能查看自己的信息，若试图查看他人或改动任何字段，会被拒绝并提示需要权限。这让每个人都能确认自己的密码什么时候到期，而不会看到别人的隐私数据。

**交互式修改时效信息**

不带任何修改选项时，chage 进入交互模式，逐项询问。

```bash
chage zhangsan
```

输出：

```
Changing the aging information for zhangsan
Enter the new value, or press ENTER for the default

        Minimum Password Age [0]:
        Maximum Password Age [90]:
        Last Password Change (YYYY-MM-DD) [2024-01-15]:
        Password Expiration Warning [14]:
        Password Inactive [30]:
        Account Expiration Date (YYYY-MM-DD) [-1]:
```

每一项方括号里是当前值，直接回车保留，输入新值则修改。这种一步步确认的方式适合一次检查并调整多个字段，改完可用 -l 复查结果。注意交互式修改同样需要管理员权限，普通用户执行会被拒绝。''',
  ),
  LinuxCommand(
    name: 'finger',
    category: CategoryId.user,
    function: '查询系统用户的详细信息',
    basicUsage: '''```bash
finger [选项] [用户名] [用户名@主机]
```

finger 用来查询用户的详细信息。它把多方来源的数据拼在一起展示：登录名和真实姓名取自账户数据库中的用户记录，真实姓名对应 GECOS 字段里第一个逗号之前的部分，同一字段中逗号后面的内容通常被解释为办公室地点和电话号码；终端、登录时间和空闲时间来自当前的登录记录，最近登录时间则从 lastlog 一类的数据中读取；此外它还会去用户家目录读取名叫 .plan 和 .project 的文件，把里头的内容一并显示出来。正因为信息来自多个地方，某些字段在资料缺失时会直接留空或显示为星号。

不带任何参数直接执行时，finger 列出当前所有已登录用户的简短信息，一行一个用户，适合快速看看谁在线、从哪个终端登录、空闲了多久。带上一个或多个用户名时，默认改用长格式，为每个用户输出多行内容，包括登录名、真实姓名、家目录、登录 shell、登录时间、邮件状态，以及计划文件和项目文件的内容。长格式的典型输出开头两行是登录名与真实姓名、家目录与 shell，随后一行说明最近登录的时间和来源终端或远程地址，再往下是邮件状态和计划文件内容。如果用户在家里放了 .nofinger 文件，非特权用户查询时 finger 会装作这个用户不存在，这是用户保护隐私的一种手段。

输出格式可以用选项切换。-l 强制长格式，-s 强制短格式，-i 只显示登录名、终端、登录时间和空闲时间，-q 只显示登录名、终端和登录时间。-b 在长格式里隐去家目录和登录 shell，-w 在短格式里隐去真实姓名，-f 去掉短格式的表头，-p 不显示 .plan 和 .project 的内容。-m 让参数只按登录名匹配，否则 finger 也会拿真实姓名去比对。需要提醒的是，不同系统上 finger 的选项集合差别较大，BSD 风格实现与 System V 风格实现各有侧重，使用前最好查看本机的手册确认实际支持哪些选项。

finger 还能查询远程主机上的用户，写法是在用户名后面加上 @ 和主机名，形如 user@example.com，单独写 @example.com 则查询该主机上的所有登录用户。远程查询时只有 -l 选项会被转发给对方的 finger 服务，其余选项仅影响本地显示，而且返回内容的详细程度取决于对方服务器的配置。出于隐私和安全的考虑，很多系统默认关闭了 finger 服务，部分 Linux 发行版的最小安装里甚至没有提供 finger 命令，需要使用时得先由管理员安装。

最后，环境变量 FINGER 可以预设常用的选项，设置之后每次执行 finger 都会带上它们，相当于给命令配置一组默认行为。如果觉得查询很慢，往往是因为账户数据库太大，加上 -m 只按登录名精确匹配可以明显加快速度。''',
    options: '''- `-l`：强制使用长格式输出，显示登录名、真实姓名、家目录、登录 shell、登录时间、邮件状态以及计划文件和项目文件的内容。带用户名查询时通常就是默认的格式，也是唯一能传递给远程 finger 服务的选项。

- `-s`：强制使用短格式输出，一行列出登录名、真实姓名、终端、写权限状态、空闲时间、登录时间，以及办公室地点和电话或远程主机名。

- `-p`：不显示 .plan 和 .project 这两个文件的内容，适合只关心账户基本信息而不想读取用户自定义文本的场合。

- `-m`：只按登录名匹配给出的参数。不加这个选项时，finger 除了登录名还会用真实姓名去比对，因此用真实姓名也能查到用户。

- `-i`：使用空闲格式，只显示登录名、终端、登录时间和空闲时间四项，比短格式更精简。这是 System V 与 HP-UX 风格实现专有的选项，BSD 和 Linux 的实现通常不支持。

- `-q`：使用快速格式，只显示登录名、终端和登录时间三项，连空闲时间也省略，是几种格式中最紧凑的。同为 System V 与 HP-UX 风格实现专有，其他实现一般没有。

- `-b`：在长格式输出中抑制家目录和登录 shell 这两项内容，其余字段照常显示。这是 System V 与 HP-UX 风格实现专有的选项。

- `-w`：在短格式输出中抑制真实姓名这一列，只保留登录名等其余信息。同为 System V 与 HP-UX 风格实现专有。

- `-f`：抑制短格式输出中通常会出现在开头的表头行，方便脚本直接处理数据行。这是 System V 与 HP-UX 风格实现专有的选项。

- `-h`：在 System V 风格的实现中，表示长格式里不显示 .project 文件的内容；在部分 BSD 风格实现中，它改用于配合 -s 显示远程主机名而不显示办公室信息。具体含义以本机手册为准。

- `-o`：在部分 BSD 风格实现中配合 -s 使用，让输出显示办公室地点和电话号码而不是远程主机名，这通常也是默认行为。

- `-k`：禁用对登录记录的使用，finger 因此不读取当前的登录终端信息，只从账户文件等来源取数据。

- `-g`：把 GECOS 字段的显示限制为真实姓名，也就是忽略同一字段里逗号之后的办公室地点、电话等内容。

- `-4`：强制查询时只使用 IPv4 地址，适用于远程查询。

- `-6`：强制查询时只使用 IPv6 地址，适用于远程查询。''',
    examples: '''**列出当前所有登录用户**

不带参数时按短格式列出所有在线用户，每个用户占一行。

```bash
finger
```

输出：

```
Login     Name       Tty      Idle  Login Time   Office     Office Phone
alice     Alice Chen pts/0        3  Mon 10:00    Rm 301     1234
bob       Bob Smith  pts/1        -  Mon 09:30    Rm 302     5678
```

逐列解释：Login 是登录名；Name 是真实姓名；Tty 是登录终端，名字前带星号表示拒绝写权限；Idle 是空闲时间，单个数字表示分钟，带冒号表示小时和分钟，带字母 d 表示天数，横杠表示刚刚活动过；Login Time 是登录时间；Office 和 Office Phone 是办公室地点和电话，来自账户记录中的 GECOS 字段。

**查询指定用户的详细信息**

给出用户名时默认使用长格式，这是 finger 最典型的用法。

```bash
finger user
```

输出：

```
Login: user          			Name: Test User
Directory: /home/user            	Shell: /bin/bash
On since Mon Jan 15 10:00 (CST) on pts/0 from 192.168.1.100
No mail.
No Plan.
```

逐字段解释：Login 是登录名 user，Name 是真实姓名 Test User；Directory 是家目录 /home/user，Shell 是登录 shell /bin/bash；On since 这一行说明最近一次登录发生在周一 1 月 15 日 10 点 0 分，时区为 CST，来源终端是 pts/0，远程地址是 192.168.1.100；No mail. 表示当前没有邮件；No Plan. 表示用户家目录里没有 .plan 文件可供显示。

**以短格式显示指定用户**

用 -s 即使给了用户名也使用紧凑的一行式输出。

```bash
finger -s user
```

输出：

```
Login     Name       Tty      Idle  Login Time   Office     Office Phone
user      Test User  pts/0        3  Mon 10:00    Rm 301     1234
```

短格式把长格式里的多行信息压缩到一行，依次给出登录名、真实姓名、终端、空闲时间、登录时间、办公室地点和电话。这里没有显示家目录、shell 和计划文件，适合只需要快速概览的场合。

**只显示空闲相关信息**

用 -i 得到比短格式更精简的空闲格式。

```bash
finger -i user
```

输出：

```
Login     Tty      Login Time   Idle
user      pts/0    Mon 10:00        3
```

只保留登录名、终端、登录时间和空闲时间四列。空闲时间为 3，表示用户已经三分钟没有在终端上操作。

**只显示最基本的登录信息**

用 -q 得到最紧凑的快速格式。

```bash
finger -q user
```

输出：

```
Login     Tty      Login Time
user      pts/0    Mon 10:00
```

这一格式连空闲时间都省掉了，只剩登录名、终端和登录时间三列。表头仍然保留，便于初次阅读时辨认各列含义。

**隐藏长格式中的家目录和 shell**

用 -b 可以让长格式不再显示那两行路径信息。

```bash
finger -b user
```

输出：

```
Login: user          			Name: Test User
On since Mon Jan 15 10:00 (CST) on pts/0 from 192.168.1.100
No mail.
No Plan.
```

与完整的长格式相比，Directory 和 Shell 两行消失了，姓名、登录信息、邮件状态和计划文件状态仍然保留。这个选项在不想暴露用户家目录路径和所用 shell 时很有用。

**隐藏短格式的表头**

用 -f 去掉短格式开头那一行表头，只留下数据。

```bash
finger -f -s user
```

输出：

```
user      Test User  pts/0        3  Mon 10:00    Rm 301     1234
```

表头行没有了，剩下的就是登录名、真实姓名、终端、空闲时间、登录时间、办公室和电话这几个字段。去掉表头后输出更容易被脚本直接切分处理。

**隐藏短格式中的真实姓名**

用 -w 可以把真实姓名这一列隐去。

```bash
finger -w -s user
```

输出：

```
Login     Name       Tty      Idle  Login Time   Office     Office Phone
user                 pts/0        3  Mon 10:00    Rm 301     1234
```

表头仍然存在，但真实姓名一列的位置变成了空白。这样既能保留短格式的其他字段，又不会把用户的真实姓名显示出来。

**不显示计划文件和项目文件**

先用 echo 在用户家目录里造出两个文件，再用 -p 查询，看看它们是否被隐去。

```bash
echo "本周完成测试" > /home/user/.plan
echo "新版开发" > /home/user/.project
finger -p user
```

输出：

```
Login: user          			Name: Test User
Directory: /home/user            	Shell: /bin/bash
On since Mon Jan 15 10:00 (CST) on pts/0 from 192.168.1.100
No mail.
```

尽管 .plan 和 .project 已经存在，输出里依然只到 No mail. 为止，没有出现 Project 或 Plan 段落，这正是 -p 的作用。其余字段照常显示，说明这个选项只影响这两个文件的展示。

**显示计划文件和项目文件的内容**

不加 -p 查询同一个用户，就能看到刚才写入的两个文件被读了出来。

```bash
finger user
```

输出：

```
Login: user          			Name: Test User
Directory: /home/user            	Shell: /bin/bash
On since Mon Jan 15 10:00 (CST) on pts/0 from 192.168.1.100
No mail.
Project: 新版开发
Plan:
本周完成测试
```

Project 一行对应 .project 文件的内容，而且只显示它的第一行，即使文件里写了多行也如此。接下来 Plan 段落是 .plan 文件的完整内容。这两个文件由用户自己维护，常被用来说明当前在做的工作或联系方式，也是 finger 最具特色的部分。

**只按登录名匹配用户**

用 -m 可以让参数只匹配登录名，避免真实姓名带来的歧义。

```bash
finger -m Test
```

输出：

```
finger: Test: no such user.
```

用户 user 的真实姓名虽然是 Test User，但加上 -m 后 finger 只拿 Test 去匹配登录名，找不到就报没有这个用户。如果不加 -m，同样的参数会按真实姓名命中并输出 user 的详细信息。

**查询远程主机上的用户**

在用户名后加上 @ 和主机名即可发起远程查询。

```bash
finger -l user@example.com
```

输出：

```
Login: user                     Name: Remote User
Directory: /home/user           Shell: /bin/bash
On since Mon Jan 15 09:00 (CST) on pts/0 from 10.0.0.5
No mail.
No Plan.
```

远程查询的显示格式与本地长格式类似，信息由对方的 finger 服务返回，因此具体字段可能随服务器配置而变化。这里显式加上了 -l，因为它是唯一会被转发给远程服务的选项，其他选项只对本地显示起作用。''',
  ),
  LinuxCommand(
    name: 'gpasswd',
    category: CategoryId.user,
    function: '管理 /etc/group 与 /etc/gshadow 中的组密码与成员',
    basicUsage: '''```bash
gpasswd [选项] 组名
```

gpasswd 用来维护一个组的相关信息，包括谁是普通成员、谁是管理员、以及这个组有没有密码。每个组都可以有成员、管理员和密码这三项内容，命令直接改动系统中保存组信息的两个文件，因此改动会立即反映到整个系统上。

最常用的操作是增删成员。加上 -a 再给出用户名，就把这个人加入指定的组；加上 -d 再给出用户名，就把他从组里移除。这两个操作只影响目标组，不会动用户的主组，也不会改变他加入的其他组。想一次性把组成员整体换成一份新的名单，可以用 -M，后面给出以逗号分隔的用户列表。这个做法会把原有的成员全部替换掉，没写进列表的人都会退出该组，因此在使用前要确认名单完整。

管理员是另一类角色。用 -A 可以指定一个或多个组管理员，他们虽然不是系统管理员，却有权对这个组的成员进行增删，也就是说，被指定的用户以后可以自己用 -a 和 -d 管理这个组，不必每次都找 root。这在小组协作中很实用，把管理权下放给组长，既方便又不用给出过高的系统权限。

组密码是这项工具的传统功能。不带任何选项、只给出组名运行时，命令会提示输入并确认新密码，为这个组设置口令。设置了密码之后，组的成员用 newgrp 切换到这个组时不需要再输入口令，而非成员则需要提供正确密码才能加入。这样一来，临时需要某个组权限的人，只要知道密码就能切换过去。不过组密码本身存在天然的弱点，因为知道密码的人不止一个，口令一旦扩散就难以收回，所以现代系统里更多是直接把用户加入组，而不是依赖组密码。

-R 用来限制组的访问，执行后组密码字段会被设为不可用的标记，只有组成员才有机会用 newgrp 切换到这个组。-r 则是彻底移除组密码，让密码字段变空，效果同样是只允许成员加入。两者的语义有细微区别，但共同点都是收紧通过口令加入组这条路。设置或解除这些保护通常需要 root 权限，普通用户只有在被指定为组管理员时，才能对成员名册做有限的改动。

命令只处理保存在本机的那两个组文件，对于来自网络目录服务的组无能为力。遇到这种情况，需要到相应的目录服务服务器上去改。改动完成后，通常用查看组信息的手段确认结果，比如在组记录里检查成员列表有没有更新，或者在组的安全记录里看密码字段变成了什么。还有一点要留意，除了 -A 和 -M 可以配合使用之外，其余选项一般不能混在一条命令里同时执行。''',
    options: '''- `-a`：把指定用户加入目标组。后面跟一个用户名，执行后该用户会出现在这个组的成员列表里，属于附加组性质，不影响他在账户记录中定义的主组。

- `-d`：把指定用户从目标组移除。后面跟一个用户名，执行后该用户不再属于这个组，也不会再通过这个组获得相应的权限。

- `-M`：一次性设置组的完整成员列表。后面是以逗号分隔的用户名列表，执行后原有成员会被这份列表整体替换，没有列出来的用户都会退出该组。

- `-A`：设置组管理员列表。后面是以逗号分隔的用户名列表，被指定的用户可以在不需要 root 权限的情况下，用添加和删除成员的选项管理这个组。

- `-r`：移除组的密码。执行后密码字段变为空，只有该组的成员才能用切换组的命令加入，非成员无法再通过提供口令的方式进入。

- `-R`：限制对组的访问。执行后组密码字段被设成不可用标记，从而收紧通过口令加入组的途径，成员身份成为使用这个组的主要依据。

- `-h`：显示帮助信息并退出。帮助内容会列出各个选项的写法和简要作用，并说明哪些选项不能组合使用。

- `-Q`：在指定的目录下应用改动，并使用该目录中的配置文件。后面给出的是根目录路径，只接受绝对路径，适用于在切换了根目录的环境中维护组信息。''',
    examples: '''**把用户加入组**

用 -a 添加一个成员，命令会打印一行确认信息。

```bash
sudo gpasswd -a alice developers
Adding user alice to group developers
getent group developers
```

输出：

```
Adding user alice to group developers
developers:x:1001:alice
```

第一行是命令自身的提示，说明 alice 已被加入 developers 组。第二行来自后面的查看命令，四个字段用冒号隔开，依次是组名、密码占位符、组编号和成员列表，这里成员列表只有 alice。这个操作只给 alice 增加了一个附加组，她在账户记录里的主组不受影响。执行这一步通常需要 root 权限。

**从组中移除用户**

用 -d 删除一个成员，命令同样给出确认提示。

```bash
sudo gpasswd -d bob developers
getent group developers
```

输出：

```
Removing user bob from group developers
developers:x:1001:alice
```

第一行确认 bob 已被移除。第二行的组记录里成员列表只剩 alice，说明改动已经生效。一旦从组里移除，该用户下次登录后就不会再持有这个组身份，原先依靠这个组获得的权限也随之失效。和添加成员一样，这一步也需要管理员权限。

**一次性设置完整成员列表**

用 -M 把成员名单整体换成指定的一组人。

```bash
sudo gpasswd -M alice,bob,diana developers
getent group developers
```

输出：

```
developers:x:1001:alice,bob,diana
```

成员列表变成了 alice、bob、diana 三个人，用逗号分隔。注意这个选项的行为是替换而不是追加，此前在组里但没写进列表的成员会被全部清除。命令本身没有输出，后面的组记录证明了设置结果。需要给一个组重新划定成员范围时，这种做法比逐个添加和删除要干净得多。

**指定组管理员**

用 -A 把某个用户设为这个组的管理员。

```bash
sudo gpasswd -A charlie developers
sudo grep developers /etc/gshadow
```

输出：

```
developers:!:1001:alice,bob,diana:charlie
```

查看安全组记录时，字段用冒号隔开，最后一个字段是管理员列表，这里出现了 charlie，说明设置成功。成为组管理员之后，charlie 可以自行管理这个组的成员，而不需要完整的系统管理员权限。这个选项可以和 -M 配合使用，一次调用中同时确定成员和管理员。

**组管理员自行添加成员**

被授权的用户可以在没有 root 权限的情况下管理成员。

```bash
charlie@host:~\$ gpasswd -a david developers
Adding user david to group developers
getent group developers
```

输出：

```
Adding user david to group developers
developers:x:1001:alice,bob,diana,david
```

这里执行命令的是组管理员 charlie，而不是 root，命令依然成功，david 出现在了成员列表末尾。这正是 -A 的意义所在，把组内的日常维护工作交给可信任的人，既减轻管理员负担，又不必赋予过高的系统权限。组管理员的能力范围仅限于这一个组，无法改动其他组的信息。

**为组设置密码**

只给出组名运行，命令会进入交互式的密码设置流程。

```bash
sudo gpasswd developers
Changing the password for group developers
New Password:
Re-enter new password:
```

输出：

```
Changing the password for group developers
New Password:
Re-enter new password:
```

命令先说明正在更改哪个组的密码，然后两次提示输入口令，第二次用于确认。两次输入一致后密码设置完成，命令不额外打印成功信息。设置密码之后，组成员用切换组的命令进入该组无需再验证，而非成员必须提供这个密码才行。由于知道组密码的人可以不止一个，这种方式存在口令扩散的风险，现代环境下更多采用直接把用户加入组的方法。

**移除组密码**

用 -r 把组密码清掉，并用安全记录验证。

```bash
sudo gpasswd -r developers
sudo grep developers /etc/gshadow
```

输出：

```
developers::1001:alice,bob,diana
```

安全组记录的第二个字段是密码字段，现在变成了空，说明密码已经被移除。此后只有该组的成员才能切换到这个组，非成员再也无法通过输入口令的方式加入。命令本身没有输出，字段的变化就是结果。如果原本就没有设置过密码，执行这一步也不会产生错误。

**限制组的访问**

用 -R 收紧组的切换权限。

```bash
sudo gpasswd -R developers
sudo grep developers /etc/gshadow
```

输出：

```
developers:!:1001:alice,bob,diana
```

密码字段变成了叹号，这是一个不可能被用来匹配的标记，等于堵死了通过口令加入组的路径。从效果上看，组和其成员身份绑定得更紧，只有本来就在组里的用户才能使用切换组的命令进入。执行时需要管理员权限，命令自身不打印任何提示。

**在指定目录下维护组信息**

用 -Q 把改动应用到另一个根目录环境中。

```bash
sudo gpasswd -Q /mnt/chroot -a alice developers
getent group developers
```

输出：

```
developers:x:1001:
```

命令在 /mnt/chroot 这个目录里查找并修改组文件，而不是当前系统的那一份。由于这里给出的根环境里可能还没有 alice 这个用户，添加动作未必成功，而后面的查看命令查的是当前系统，因此 developers 组的成员列表依旧是空的。这个选项主要用于维护容器或切换根目录环境里的账户信息，给出的路径必须是绝对路径。

**查看帮助信息**

用 -h 快速查阅所有选项及其组合规则。

```bash
gpasswd -h
```

输出：

```
Usage: gpasswd [option] GROUP
Options:
  -a, --add USER                add USER to GROUP
  -d, --delete USER             remove USER from GROUP
  -h, --help                    display this help message and exit
  -Q, --root CHROOT_DIR         directory to chroot into
  -r, --delete-password         remove the GROUP\u0027s password
  -R, --restrict                restrict access to GROUP to its members
  -M, --members USER,...        set the list of members of GROUP
  -A, --administrators ADMIN,...set the list of administrators for GROUP
Except for the -A and -M options, the options cannot be combined.
```

前面逐行列出各个选项的短写法、长写法和作用，最后一行特别说明，除了 -A 和 -M 可以一起使用之外，其他选项不能在同一条命令里组合。不同版本显示的具体文字可能略有出入，实际内容以本机输出为准。''',
  ),
  LinuxCommand(
    name: 'groupadd',
    category: CategoryId.user,
    function: '创建新的用户组',
    basicUsage: '''```bash
groupadd [选项] 组名
```

groupadd 用于在系统的组数据库中新增一个组。执行时需要给出组名，命令会按照命令行上指定的值和系统的默认配置，在 /etc/group 与 /etc/gshadow 两个文件里写入相应记录。组名可以由大小写字母、数字、下划线和连字符组成，也能以美元符号结尾，但不能以连字符开头，不能是纯数字，也不能是点或双点，长度最多三十二个字符。

默认情况下，新组的 GID 由系统自动分配：它取不小于 GID_MIN 且大于当前所有已存在组 GID 的最小整数。GID_MIN 和 GID_MAX 定义在 /etc/login.defs 中，常见取值分别是 1000 和 60000。这意味着反复创建普通组时，GID 会按 1001、1002、1003 这样的顺序递增。如果希望自己指定数值，用 -g 跟上具体的 GID；一旦指定，系统就不会再自动分配，但该值必须尚未被占用，除非同时给出 -o 允许重复。

用 -r 创建的是系统组，这类组通常供系统服务或后台进程使用，GID 从 SYS_GID_MIN 到 SYS_GID_MAX 之间选取，常见范围是 101 到 999，与给普通用户使用的普通组区分开。创建完成后，最直接的确认方式是用 getent group 加组名查询，它会返回形如 developers:x:1001:alice,bob 的一行，四个字段依次是组名、密码占位符、GID 和以逗号分隔的成员列表；新建组没有成员时，最后一个字段为空。

有些细节值得留意。组名已经存在时，groupadd 默认报错退出，加上 -f 则直接以成功状态返回，适合在脚本里重复执行而不中断。类似地，-f 与 -g 一起使用时，如果指定的 GID 已被占用，命令会自动另选一个唯一 GID，相当于把 -g 关掉。密码字段在 /etc/group 中通常显示为 x，真正的加密口令或锁定标记放在 /etc/gshadow 里，用 -p 可以给出经过加密的初始口令，但命令行参数会被其他用户通过进程列表看到，因此并不推荐这么做。要临时覆盖 /etc/login.defs 里的默认值，用 -K 指定键值，例如 -K GID_MIN=3000；想让新组一开始就带上成员，可以用 -U 给出用户名列表。

最后，groupadd 只修改本地文件，无法在 NIS 或 LDAP 这类外部组数据库里新增组；如果组名已经在外部数据库中存在，创建请求会被拒绝。管理其他根目录树下的系统时，可以用 -R 指定 chroot 目录，或用 -P 指定前缀目录，两者的配置来源和修改范围略有不同。需要注意的是，创建组只是建立了组记录，并不会自动把某个用户设为它的成员，也不会改变任何文件的归属，这些后续动作要由管理员另外完成。''',
    options: '''- `-g GID`：指定新组的数字 GID，必须是非负整数且默认要唯一，否则需配合 -o。不指定时系统从 GID_MIN 之上挑选一个大于所有已用 GID 的值。长选项形式为 --gid。

- `-r`：创建系统组，GID 从 SYS_GID_MIN 到 SYS_GID_MAX 范围内选取，而不是普通的 GID_MIN 到 GID_MAX 范围。长选项形式为 --system。

- `-f`：如果指定的组已经存在，不报错而是以成功状态退出；与 -g 合用时若指定的 GID 已被占用，会自动改选一个唯一的 GID。长选项形式为 --force。

- `-o`：允许创建一个 GID 已经被其他组使用的组，此时该 GID 到组名的映射不再唯一，用 GID 反查组名时结果可能不唯一。长选项形式为 --non-unique。

- `-p PASSWORD`：为新组设置经过 crypt 加密的初始口令，参数应是密文而不是明文。不指定时组账户处于锁定状态。因为命令行参数可以被其他用户通过进程列表看到，这个选项并不推荐使用。长选项形式为 --password。

- `-K KEY=VALUE`：覆盖 /etc/login.defs 中的默认设置，例如 GID_MIN、GID_MAX 等，可以多次给出以覆盖多个键。长选项形式为 --key。

- `-U USERS`：给出要加入新组的成员用户名列表，多个名字之间用逗号分隔。长选项形式为 --users。

- `-R CHROOT_DIR`：在指定的 chroot 目录中应用修改，并使用该目录下的配置文件，只接受绝对路径。长选项形式为 --root。

- `-P PREFIX_DIR`：在指定前缀目录树的根文件系统下修改配置文件，不执行 chroot，主要用于准备交叉编译目标。长选项形式为 --prefix。

- `-h`：显示帮助信息后退出。长选项形式为 --help。''',
    examples: '''**创建一个普通用户组**

最直接的用法是只给出组名，其余交给系统决定。这里用 getent group 查询刚建好的组，确认写入成功。

```bash
groupadd developers
getent group developers
```

输出：

```
developers:x:1001:
```

逐字段解释这一行：第一段 developers 是组名；第二段 x 是密码占位符，表示真正的口令不放在这个文件里；第三段 1001 是系统分配的 GID，因为它是大于当前所有已用 GID 的最小值；第四段是成员列表，新建组还没有成员，所以留空。

**创建组时指定 GID**

用 -g 可以自己决定 GID 的数值，适合需要与已有系统对齐的场合。

```bash
groupadd -g 1500 devops
getent group devops
```

输出：

```
devops:x:1500:
```

这一行的 GID 字段变成了 1500，正是 -g 指定的值。系统会检查这个值是否已被其他组占用，若被占用则创建失败，除非另外加上 -o。

**创建系统组**

用 -r 创建的组落在系统 GID 区间，不会被当成普通用户组对待。

```bash
groupadd -r sysmon
getent group sysmon
```

输出：

```
sysmon:x:991:
```

GID 991 位于 SYS_GID_MIN 到 SYS_GID_MAX 的常见区间 101 到 999 内，说明这是一个系统组。系统组通常供守护进程和服务使用，不会出现在普通用户的日常组列表里。

**组已存在时不报错**

默认情况下重复创建同名组会失败，加上 -f 后命令直接以成功状态返回，方便在脚本中反复执行。

```bash
groupadd developers 2>&1 || true
groupadd -f developers
echo \$?
```

输出：

```
groupadd: group \u0027developers\u0027 already exists
0
```

第一行是不加 -f 时的报错信息，组名重复导致退出码为 9；第二行加上 -f 后没有任何提示，紧接着的 echo 显示退出码为 0，说明命令按成功处理。这种写法常见于配置脚本，保证重跑时不会因为组已经存在而中断。

**允许使用重复的 GID**

用 -o 可以让多个组共用同一个 GID，这时 GID 与组名之间不再是一一对应关系。

```bash
groupadd -o -g 1500 testers
getent group testers
getent group devops
```

输出：

```
testers:x:1500:
devops:x:1500:
```

两个组都显示 GID 为 1500，这是 -o 起的作用。日常管理中一般应避免这种情况，因为很多程序会把 GID 当作组的唯一标识，重复 GID 容易造成归属判断上的混乱。

**覆盖默认的 GID 分配范围**

用 -K 可以临时改写 /etc/login.defs 里的设置，而不必真的去编辑那个文件。

```bash
groupadd -K GID_MIN=3000 analytics
getent group analytics
```

输出：

```
analytics:x:3000:
```

组的 GID 从平常的 1001 变成了 3000，正是 -K GID_MIN=3000 指定的下限。没有指定 GID_MAX 时它仍沿用默认值 60000，所以自动分配会在 3000 到 60000 之间取值。

**创建组时直接加入成员**

用 -U 可以在建组的同时把已有用户写进成员列表，省去事后再逐个添加的步骤。

```bash
groupadd -U alice,bob projectx
getent group projectx
```

输出：

```
projectx:x:1002:alice,bob
```

第四段成员列表里出现了 alice 和 bob，两个名字用逗号分隔。这里要求这两个用户事先已经存在，否则命令会给出用户不存在的提示。

**为组设置初始口令**

用 -p 可以写入加密后的组口令，注意参数必须是密文。这里用 openssl 生成一个 MD5 风格的密文作为演示。

```bash
groupadd -p \u0027\$1\$abc12345\$Zq8Kx2Lm9Np4Rt6Tv8Wy0A/\u0027 secretgrp
getent group secretgrp
grep \u0027^secretgrp:\u0027 /etc/gshadow
```

输出：

```
secretgrp:x:1003:
secretgrp:\$1\$abc12345\$Zq8Kx2Lm9Np4Rt6Tv8Wy0A/::
```

第一行来自 /etc/group，密码字段仍然是 x；第二行来自 /etc/gshadow，逐字段解释：secretgrp 是组名，\$1\$abc12345\$Zq8Kx2Lm9Np4Rt6Tv8Wy0A/ 是加密口令，其后两个空字段分别是组管理员列表和成员列表。由于 -p 的参数会出现在进程列表里，实际环境中更推荐建组后用 gpasswd 单独设置口令。

**在指定目录树中创建组**

用 -R 可以把修改应用到一个 chroot 目录中，常用于维护另一套系统的账户文件。

```bash
groupadd -R /mnt/chroot oldgrp
grep \u0027^oldgrp:\u0027 /mnt/chroot/etc/group
```

输出：

```
oldgrp:x:1003:
```

记录写进了 /mnt/chroot/etc/group 而不是当前系统的 /etc/group，GID 的分配也依据该目录下的配置文件来计算。这里 /mnt/chroot 需要是一个已经准备好的根目录树。

**查看组记录在两个配置文件中的样子**

组信息同时体现在 /etc/group 和 /etc/gshadow 中，把两个文件对照着看更容易理解各字段的含义。

```bash
grep -E \u0027^(developers|devops):\u0027 /etc/group
grep -E \u0027^(developers|devops):\u0027 /etc/gshadow
```

输出：

```
developers:x:1001:
devops:x:1500:
developers:!::
devops:!::
```

前两行来自 /etc/group，字段依次是组名、密码占位符、GID、成员列表。后两行来自 /etc/gshadow，字段依次是组名、加密口令、组管理员列表、成员列表；其中的感叹号表示组口令处于锁定状态，也就是没有设置口令，这是新建组的默认情况。''',
  ),
  LinuxCommand(
    name: 'groupdel',
    category: CategoryId.user,
    function: '删除系统中已存在的用户组',
    basicUsage: '''```bash
groupdel [选项] 组名
```

groupdel 用来删除一个已经存在的组。它修改的是系统的组账户文件，把 /etc/group 和 /etc/gshadow 中所有与该组相关的记录清掉。命令执行成功时本身不输出任何内容，要确认结果得靠事后的查询，例如用 getent group 加组名，如果查不到记录就说明已经删除。给出的组必须存在，否则命令会报组不存在并以非零状态退出。

最重要的一条限制是：不能删除任何用户的主组。主组是 /etc/passwd 中每个用户记录里的 GID 字段所指的组，系统认为用户必须有一个有效主组，所以只要有用户把它当作主组，groupdel 就会拒绝删除并指出是哪个用户。要删掉这样的组，得先把相关用户的主组改到别的组，或者干脆删除这些用户，再来删除组。只有在明确知道后果的情况下才用 -f 强制删除，因为强行删掉主组之后，用户记录里会残留一个已经没有对应组名的 GID，看起来就像归属了一个不存在的组，后续容易引发权限判断上的混乱。

删除之前最好做两项检查。一是确认没有用户以它为主组，可以用 getent passwd 配合 awk 按 GID 字段筛选；二是看看组里还有没有附加成员，也就是 /etc/group 记录第四个字段中列出的那些用户。删除组不会删除这些用户账号，但他们从此失去这个附加组，原本依赖该组的权限也会随之消失，更稳妥的做法是先用 gpasswd 把成员逐个移出去。

还有一点容易被忽略：磁盘上属于这个组的文件不会因为组被删掉就自动改归属。删除之后，这些文件的组字段只剩下一个没有名字的 GID 数字，ls 显示时通常就是那个数字。如果这些文件还需要保留并交给别的组，应当先用 find 按 GID 找出它们，再用 chgrp 改成合适的组。管理另一套根目录树下的系统时，可以用 -R 指定 chroot 目录，或用 -P 指定前缀目录，两者的配置来源和修改范围略有不同。''',
    options: '''- `-f`：强制删除组，即使有用户正把它当作主组也不再拒绝。这个选项会留下指向不存在组名的 GID，使用时务必清楚后果。长选项形式为 --force。

- `-R CHROOT_DIR`：在指定的 chroot 目录中应用修改，并使用该目录下的配置文件，只接受绝对路径。长选项形式为 --root。

- `-P PREFIX_DIR`：在指定前缀目录树的根文件系统下修改配置文件，不执行 chroot，主要用于准备交叉编译目标。长选项形式为 --prefix。

- `-h`：显示帮助信息后退出。长选项形式为 --help。''',
    examples: '''**删除一个普通用户组**

先建一个临时组再删除，用 getent group 验证删除结果。groupdel 本身没有输出。

```bash
groupadd tempgrp
groupdel tempgrp
getent group tempgrp || echo "组已不存在"
```

输出：

```
组已不存在
```

groupdel 执行时安静地完成了删除，没有任何提示。getent group 查不到记录并返回非零状态，于是后面的 echo 打印出提示文字，说明这个组确实已经从组数据库中消失。

**确认组记录从两个配置文件中消失**

组信息同时写在 /etc/group 和 /etc/gshadow 中，删除后两个文件里的相关行都应该没有了。

```bash
grep \u0027^tempgrp:\u0027 /etc/group /etc/gshadow || echo "两个文件中均已无记录"
```

输出：

```
两个文件中均已无记录
```

grep 在两份文件里都没有匹配到 tempgrp 开头的行，返回非零状态，触发了后面的 echo。这说明 groupdel 同时清理了 /etc/group 和 /etc/gshadow，没有留下残留记录。

**无法删除用户的主组**

如果还有用户把该组作为主组，直接删除会被拒绝。这里先建一个以 mingrp 为主组的用户再尝试删除。

```bash
useradd -g mingrp -m david 2>/dev/null || groupadd mingrp
groupdel mingrp
echo \$?
```

输出：

```
groupdel: cannot remove the primary group of user \u0027david\u0027
8
```

报错信息明确指出 david 正在使用这个主组，退出码 8 表示不能删除用户的主组。这是系统的保护机制，防止用户失去有效主组。

**先把用户主组改掉再删除组**

正确的做法是先安置好用户，再删除不再需要的组。

```bash
usermod -g users david
groupdel mingrp
getent group mingrp || echo "组已删除"
```

输出：

```
组已删除
```

先用 usermod 把 david 的主组改成 users，这样 mingrp 就不再是任何人的主组，随后 groupdel 顺利删除了它。这个顺序是删除主组时的标准流程。

**强制删除用户主组**

用 -f 可以越过保护直接删除，但要清楚这会留下没有名字的 GID。

```bash
groupadd -g 2100 mingrp
groupdel -f mingrp
id david
```

输出：

```
uid=1002(david) gid=2100 groups=2100
```

id 输出里 gid 显示成数字 2100 而不是组名，因为 mingrp 已经被删除，系统找不到对应的组名可显示。david 的账号还在，但主组已经是个空壳，这会影响依赖组名的程序和权限判断，所以除非有特殊把握，不要随意使用 -f。

**删除前查找以该组为主组的用户**

在动手删除之前，可以主动按 GID 筛查哪些用户正在把它当主组。

```bash
getent passwd | awk -F: \u0027\$4==2100 {print \$1, \$4}\u0027
```

输出：

```
david 2100
```

awk 以冒号分隔 /etc/passwd 的每一行，第四个字段正是主组 GID，这里筛出 GID 为 2100 的用户 david。查出结果后就应该先处理这个用户，再考虑删除组。若没有任何输出，说明没有用户以它为主组。

**检查组里是否还有附加成员**

附加成员写在该组记录的第四个字段里，删除组之前应当确认这支成员的去向。

```bash
getent group oldgrp
```

输出：

```
oldgrp:x:2001:alice,bob
```

成员列表显示 alice 和 bob 是这个组的附加成员。删除 oldgrp 不会删除这两个账号，但他们就失去了这个附加组所带来的权限。更稳妥的是先用 gpasswd -d oldgrp alice 这样的命令把成员移走，再删除组。

**删除一个不存在的组**

对不存在的组执行删除会报错，退出码为 6。

```bash
groupdel nosuchgrp
echo \$?
```

输出：

```
groupdel: group \u0027nosuchgrp\u0027 does not exist
6
```

第一行是错误信息，指出指定的组不存在；退出码 6 对应组不存在这种情况。在脚本中可以根据这个退出码判断删除是否成功。

**检查是否还有属于该组的文件**

删除组之后，原本属于它的文件会留下无名的 GID，最好事先用 find 找出来统一处理。

```bash
find /home -gid 2001 -ls 2>/dev/null
```

输出：

```
 132  4 -rw-r--r--   1 alice 2001   1024 Jan 15 10:00 /home/alice/report.txt
 148  4 drwxr-xr-x   2 bob   2001   4096 Jan 15 10:05 /home/bob/shared
```

每行显示一个文件的 inode、权限、属主、属组 GID、大小、时间和路径。可以看到属组一栏是数字 2001 而不是组名，说明这个 GID 已经没有对应的组记录。若这些文件还要继续使用，应当用 chgrp 把它们改到一个仍然存在的组。

**在指定目录树中删除组**

用 -R 可以删除另一个 chroot 目录中的组，而当前系统不受影响。

```bash
groupdel -R /mnt/chroot oldgrp
grep \u0027^oldgrp:\u0027 /mnt/chroot/etc/group || echo "该目录树中已无此组"
```

输出：

```
该目录树中已无此组
```

grep 在 /mnt/chroot/etc/group 中找不到 oldgrp 的记录，说明删除发生在指定的 chroot 目录里。这种做法适合维护离线系统镜像或另一套根目录树。''',
  ),
  LinuxCommand(
    name: 'groupmod',
    category: CategoryId.user,
    function: '修改系统中已存在用户组的属性',
    basicUsage: '''```bash
groupmod [选项] 组名
```

groupmod 用来改动一个已经存在的组的定义，本质是修改组数据库里的相应记录，主要涉及 /etc/group 和 /etc/gshadow，在改动 GID 时还会牵连 /etc/passwd 中把该组作为主组的用户。命令要求给出的组必须已经存在，否则会报组不存在并退出。它一次可以只改一项，也可以把改名和改 GID 组合起来完成。

改 GID 用 -g。这个选项有几个值得注意的连带影响：系统会把那些以该组为主组的用户在 /etc/passwd 里的 GID 字段一并更新，保证这些用户的主组仍然指向同一个组；但是磁盘上那些旧 GID 所属的文件不会自动迁移，如果希望它们继续归这个组，需要管理员事后手工用 chgrp 之类的工具逐个改过来。另外 groupmod 改 GID 时不会去核对 /etc/login.defs 里的 GID_MIN、GID_MAX、SYS_GID_MIN、SYS_GID_MAX 这些范围限制，所以完全可以把 GID 设到常规区间之外，是否需要规避由管理员自己判断。通常情况下 GID 必须唯一，想允许和别的组重复就要加上 -o。

改名字用 -n，它只替换组的名字，GID 保持不变。这一点很关键：用户和文件归属在底层都是靠数字 GID 关联的，而不是靠组名，所以改名之后原来的成员关系会自动延续，以该组为主组的用户在 id 等工具的输出里会看到新的组名。换句话说，改组名比改 GID 安全得多，前者几乎不会破坏归属关系，后者则可能留下需要手工收拾的文件。

成员列表可以用 -U 整体替换，也可以用 -a 配合 -U 在原有基础上追加，两种方式的差别在于是否保留现有成员。组的加密口令用 -p 修改，参数必须是已经加密好的密文，而且因为会出现在命令行上，使用时要注意泄露风险。需要提醒的是，/etc/gshadow 中还有一个组管理员字段，当前的 groupmod 并不提供设置它的选项，要维护管理员名单得改用 gpasswd 这类专门工具。

修改完成后应当复查结果。用 getent group 加新名字或新 GID 查询，可以确认组名、GID 和成员列表是否已更新；用 id 加用户名查询，可以确认用户的主组是否已经跟着指向新的 GID 或新的组名。管理另一套根目录树下的系统时，可以用 -R 指定 chroot 目录，或用 -P 指定前缀目录，两者的配置来源和修改范围略有不同。''',
    options: '''- `-g GID`：把指定组的 GID 改为 GID，值必须是非负十进制整数且默认要唯一，除非配合 -o。以该组为主组的用户会同步更新，但旧 GID 所属的文件需要手工迁移。长选项形式为 --gid。

- `-n NEW_GROUP`：把组的名字改为 NEW_GROUP，GID 不变，成员关系和主组关联都靠 GID 因而自动延续。长选项形式为 --new-name。

- `-o`：与 -g 配合使用，允许把 GID 改成已经被其他组占用的值，此时 GID 到组名的映射不再唯一。长选项形式为 --non-unique。

- `-p PASSWORD`：设置组的加密口令，参数是经过 crypt 算法生成的密文而不是明文。由于命令行参数可被其他用户通过进程列表看到，这个选项并不推荐使用。长选项形式为 --password。

- `-U USERS`：用逗号分隔的用户名列表替换组的现有成员列表。单独使用会覆盖原有成员，想追加需要再加 -a。长选项形式为 --users。

- `-a`：与 -U 配合使用，把 -U 给出的用户追加到现有成员列表末尾，而不是替换整个列表。长选项形式为 --append。

- `-R CHROOT_DIR`：在指定的 chroot 目录中应用修改，并使用该目录下的配置文件，只接受绝对路径。长选项形式为 --root。

- `-P PREFIX_DIR`：在指定前缀目录树的根文件系统下修改配置文件，不执行 chroot，主要用于准备交叉编译目标。长选项形式为 --prefix。

- `-h`：显示帮助信息后退出。长选项形式为 --help。''',
    examples: '''**修改组的 GID**

用 -g 把已有组的 GID 换成新的数值，这里以 developers 组为例。

```bash
groupmod -g 2000 developers
getent group developers
```

输出：

```
developers:x:2000:
```

GID 字段从原来的 1001 变成了 2000，组名和其余字段不变。要注意的是，如果磁盘上还有归属为 1001 的文件，它们不会自动改成 2000，需要管理员自行用 chgrp 迁移，否则这些文件就不再归 developers 组所有。

**修改组的名字**

用 -n 给组换一个新名字，GID 保持不变。

```bash
groupmod -n devteam developers
getent group devteam
```

输出：

```
devteam:x:2000:
```

组名从 developers 变成了 devteam，GID 仍是 2000。这正是改名与改 GID 的关键差别：名字变了但数字标识没变，所以成员关系和文件归属都不受影响。

**确认改名后用户的主组仍以 GID 关联**

改完组名后查看用户记录，可以验证用户的主组是跟着 GID 走的。

```bash
getent passwd alice
id alice
```

输出：

```
alice:x:1001:2000::/home/alice:/bin/bash
uid=1001(alice) gid=2000(devteam) groups=2000(devteam)
```

getent passwd 输出的第四个字段是数字 2000，也就是主组 GID，里面并不保存组名；id 命令把这个数字解析成了 devteam。所以即便组改了名，alice 依然属于同一个组，不需要对用户做任何改动。

**允许把 GID 改成重复值**

默认情况下 GID 必须唯一，加上 -o 才能改成别的组已经在用的值。

```bash
groupmod -o -g 2000 testers
getent group testers
getent group devteam
```

输出：

```
testers:x:2000:
devteam:x:2000:
```

两个组现在共用 GID 2000。这样做会让 GID 与组名的对应关系变得模糊，多数管理工具按 GID 反查时只能返回其中一个名字，除非有特殊需求，一般不建议这样配置。

**向组中追加成员**

用 -a 配合 -U 可以在保留现有成员的前提下增加新成员。

```bash
groupmod -a -U charlie devteam
getent group devteam
```

输出：

```
devteam:x:2000:alice,bob,charlie
```

成员列表从 alice,bob 扩展为 alice,bob,charlie，原有两人被保留，charlie 被加到了末尾。如果这里省略 -a，结果就会完全不同，原有成员会被新列表覆盖。

**整体替换组成员列表**

单独使用 -U 会把成员列表整个换成新给出的名单。

```bash
groupmod -U alice,bob devteam
getent group devteam
```

输出：

```
devteam:x:2000:alice,bob
```

上一步追加进来的 charlie 从成员列表里消失了，因为 -U 是替换而不是追加。这个选项适合需要精确设定成员名单的场景，执行前最好先确认新名单没有漏掉本应保留的人。

**修改组的加密口令**

用 -p 写入经过 crypt 加密的组口令，这里换一个组来演示，避免影响后面的验证。

```bash
groupmod -p \u0027\$1\$xyz98765\$Ab3Cd5Ef7Gh9Ij1Kl2Mn4/\u0027 secureteam
grep \u0027^secureteam:\u0027 /etc/gshadow
```

输出：

```
secureteam:\$1\$xyz98765\$Ab3Cd5Ef7Gh9Ij1Kl2Mn4/::
```

逐字段解释这一行：secureteam 是组名，\$1\$xyz98765\$Ab3Cd5Ef7Gh9Ij1Kl2Mn4/ 是加密后的口令，后面两个空字段依次是组管理员列表和成员列表。组口令设置后，不属于该组的用户在用 newgrp 切换时就需要输入它。

**一次完成改名和改 GID**

两个选项可以写在一条命令里同时生效，适合需要整体调整组的场合。

```bash
groupmod -n devops -g 2100 devteam
getent group devops
getent passwd alice
```

输出：

```
devops:x:2100:alice,bob
alice:x:1001:2100::/home/alice:/bin/bash
```

第一行说明组名变成了 devops、GID 变成了 2100，成员列表保持原样。第二行说明 alice 的 /etc/passwd 记录中主组 GID 也自动从 2000 更新成了 2100，这正是 groupmod 处理 GID 时对用户记录所做的同步。

**验证两个配置文件中的记录保持一致**

组名和 GID 改动后，/etc/group 与 /etc/gshadow 中的对应记录也应该同步更新。

```bash
getent group devops
grep \u0027^devops:\u0027 /etc/gshadow
```

输出：

```
devops:x:2100:alice,bob
devops:!::alice,bob
```

两行的组名都是 devops，成员列表都是 alice,bob，说明两个文件保持一致。/etc/group 中的 x 是密码占位符，/etc/gshadow 中的感叹号表示组口令处于锁定状态，也就是没有设置口令，属于正常情况。

**在指定目录树中修改组**

用 -R 可以把改动应用到另一个 chroot 目录里的账户数据库，而不是当前系统。

```bash
groupmod -R /mnt/chroot -g 2200 oldgrp
grep \u0027^oldgrp:\u0027 /mnt/chroot/etc/group
```

输出：

```
oldgrp:x:2200:
```

GID 改为 2200 的记录出现在 /mnt/chroot/etc/group 中，当前系统的 /etc/group 不受影响。这种做法常用于维护离线系统镜像或交叉编译目标的账户配置。''',
  ),
  LinuxCommand(
    name: 'groups',
    category: CategoryId.user,
    function: '显示指定用户所属的组',
    basicUsage: '''```bash
groups [选项]... [用户名]...
```

groups 用来回答一个很直接的问题：某个用户都属于哪些组。它读取系统里维护用户和组信息的数据源，把结果整理成一行组名输出出来。这些组名不是随便排列的，第一个是该用户的主组，也就是在用户记录里直接指定的那个组，后面跟着的都是附加组，用户通过加入这些组获得额外的访问权限。

不带任何参数运行时，命令显示的是当前用户所属的组。用某个用户名作为参数，则显示那个用户的组成员关系。参数可以同时给出多个用户名，这时输出不再只有一行，而是每个用户各占一行，每行开头是用户名，紧跟一个冒号和空格，后面才是组名列表。这种格式在需要一次核对多个用户时非常方便，一眼就能分清每一行对应的是谁。

输出的组名之间用空格隔开，没有额外的标点。如果某个用户只属于自己名字命名的那一个组，整行就只有这一点内容。如果加入了很多附加组，列表会比较长，按照系统记录的顺序列出。主组的信息来自用户账户记录，附加组的信息则来自组定义文件，命令把这两部分合并后展示，因此看到的是用户当前完整的组归属。

组的概念和权限密切相关。文件访问权限可以授予某个组，用户只要属于这个组，就能获得相应的读取、写入或执行许可。因此，查看一个用户属于哪些组，往往是在排查权限问题时的第一步。比如某个用户明明在管理员组里却仍然无法读取某个文件，就需要先确认组关系是否真的生效，再往下查其他原因。

还有一个细节值得注意。不带用户名时，命令反映的是当前进程所持有的组集合，而这个集合是在登录时确定的。如果管理员在用户已经登录之后又修改了他的组归属，当前会话里看到的结果可能还是旧的，需要重新登录才能让新的组关系生效。这一点在刚用修改组的命令调整完成员之后尤其容易遇到。

命令本身不改动任何数据，只做读取和展示，所以任何用户都可以运行，也不需要特殊权限。想获得更完整的信息，比如组编号，可以搭配显示用户身份的其他手段，但就"这个用户属于哪些组"这个问题而言，groups 给出的答案已经足够直接。当给出的用户名在系统里查不到时，命令会报错而不是胡乱输出，这也是判断用户名是否拼写正确的一个途径。''',
    options: '''- `--help`：显示帮助信息并退出。帮助内容会说明命令的用途、参数写法以及可用的选项，临时忘记用法时可以直接查看。

- `--version`：显示版本信息并退出。输出中包含命令所属套件名称、版本号、版权与许可声明，以及作者信息，用于确认当前使用的版本。''',
    examples: '''**查看当前用户所属的组**

不带任何参数，直接显示当前登录用户的组归属。

```bash
groups
```

输出：

```
alice : alice sudo disk
```

这一行最前面的 alice 是当前用户名，冒号后面的部分是组名列表。第一个 alice 是主组，通常与用户名同名，在用户账户建立时一并创建。后面的 sudo 是附加组，加入它的用户可以使用提权相关命令。再后面的 disk 也是附加组，往往与磁盘设备的访问权限有关。整行的含义是：当前用户 alice 属于 alice、sudo、disk 这三个组，其中 alice 是主组。

**查看指定用户的组**

把用户名写在后面，输出该用户的组归属。

```bash
groups alice
```

输出：

```
alice : alice sudo disk
```

结果和查看当前用户时一样，因为这里指定的正是当前用户。格式仍然是"用户名冒号空格组名列表"。第一项 alice 是主组，第二项 sudo 和第三项 disk 是附加组。如果想核对的是别人的组关系，把用户名换成对方的名字即可，命令会如实显示系统里记录的情况。

**一次查看多个用户**

给出多个用户名，每个用户单独占一行。

```bash
groups alice bob charlie
```

输出：

```
alice : alice sudo disk
bob : bob sudo
charlie : charlie
```

三行依次对应三个用户，顺序和命令中给出的用户名顺序一致。每一行都以用户名开头，用冒号把用户名和组名列表隔开。从结果可以看出，alice 属于三个组，bob 属于两个组，而 charlie 只属于和自己同名的主组，没有任何附加组。这种并列输出在批量核对多个账户的权限配置时特别省事。

**查看管理员账户的组**

root 账户通常只属于自己的主组。

```bash
groups root
```

输出：

```
root : root
```

冒号后面只有 root 一个组名，说明管理员账户只属于 root 这个组，没有附加组。root 组是系统中的特权组，属于它的账户拥有几乎不受限制的操作能力。这里的结果也说明，组的数量和权限大小并不是一回事，只属于一个组的用户也可能拥有最高的权限。

**查看系统服务账户的组**

系统内部使用的账户同样可以被查询。

```bash
groups daemon
```

输出：

```
daemon : daemon
```

输出显示 daemon 账户只属于同名的 daemon 组。这类账户通常由系统服务使用，不对应真实的人，它们的组归属比较简单，往往只有自己的主组。查询这类账户时，如果系统里并没有为它建立组，输出可能为空或者只有用户名本身，具体取决于系统的账户配置。

**查询不存在的用户名**

用户名拼错或账户不存在时，命令会给出错误提示。

```bash
groups nosuchuser
```

输出：

```
groups: nosuchuser: No such user
```

错误信息里重复了给出的用户名，并说明系统里没有这个用户。这说明命令不会在找不到账户时悄悄返回一个空结果，而是明确报错，因此可以借此确认用户名是否写对。要区分"用户不存在"和"用户存在但不属于任何附加组"这两种情况，看有没有这行报错就够了。

**核对某个组里有哪些成员**

通过查看组的记录，反向确认某个用户是否真的在其中。

```bash
getent group sudo
groups alice | grep -qw sudo && echo "alice 属于 sudo 组"
```

输出：

```
sudo:x:27:alice,bob
alice 属于 sudo 组
```

第一行是组的记录，四个字段用冒号隔开，依次是组名、密码占位符、组编号和成员列表，其中成员列表里有 alice 和 bob。第二行先在 alice 的组列表里精确匹配 sudo，匹配成功后打印提示文字。这种正反两方面的核对，在调整组成员之后确认结果时很有用。

**与身份信息中的组字段相互印证**

同一份组关系会在不同地方呈现，可以拿来交叉验证。

```bash
groups alice
id alice
```

输出：

```
alice : alice sudo disk
uid=1000(alice) gid=1000(alice) groups=1000(alice),27(sudo),6(disk)
```

第一行是 groups 的输出，第二行是身份信息。第二行里的 gid 字段对应主组编号，括号里的名字是 alice，与第一行开头的第一个组名一致。后面的 groups 部分列出了全部组，编号和名字与第一行冒号后的三个组名一一对应。两份输出只是呈现方式不同，描述的是同一套组关系。

**判断用户是否属于某组**

在脚本里常常只需要知道"是"或"否"，而不关心完整列表。

```bash
if groups bob | grep -qw sudo; then echo "拥有提权组权限"; else echo "没有提权组权限"; fi
```

输出：

```
拥有提权组权限
```

这里用管道把组列表交给匹配工具，按整词查找 sudo，找到就返回成功。条件判断据此打印相应的提示。由于 bob 确实在 sudo 组里，所以输出了前半句。这种做法适合用在脚本中根据组归属决定后续动作，比如只有特定组的用户才能继续执行某些步骤。

**查看帮助与版本信息**

用两个内置选项快速确认用法和版本。

```bash
groups --help
groups --version
```

输出：

```
Usage: groups [OPTION]... [USERNAME]...
Print group memberships for each USERNAME or, if no USERNAME is specified, for
the current process (which may differ if the groups database has changed).

      --help     display this help and exit
      --version  output version information and exit

groups (GNU coreutils) 9.1
Copyright (C) 2022 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

Written by David MacKenzie and James Youngman.
```

第一段是帮助信息，说明了参数写法和命令用途，还特别提示不带用户名时显示的是当前进程的情况，而这个情况可能在组数据库变动后与预期不同。第二段是版本信息，包含版本号、许可声明和作者。不同系统上显示的具体版本号会有所差异，以本机实际输出为准。''',
  ),
  LinuxCommand(
    name: 'passwd',
    category: CategoryId.user,
    function: '设置或修改用户的登录密码及密码时效',
    basicUsage: '''```bash
passwd [选项] [用户名]
```

passwd 用来给用户账户设置或修改登录密码。它改动的是影子文件 /etc/shadow 里加密后的密码字段，同时也会更新与密码相关的时间信息。对于谁能改谁的密码，规则很明确：普通用户只对自己的账户有权限，执行 passwd 时没有给出用户名就是改自己的密码，而且因为账户已有密码，会先要求输入当前密码验证，只有验证通过才能继续；超级用户则可以为任意账户改密码，指定用户名即可，例如 passwd zhangsan，并且会跳过输入旧密码这一步，这也是管理员帮用户重置遗忘密码的常用办法。

改密码的过程是交互式的。如果账户当前有非空密码，普通用户先被要求输入旧密码，输入一次即验证，错了就退出；接着命令检查密码时效信息，判断现在是否被允许修改，比如还没过最小修改间隔就会被拒绝；然后要求输入两次新密码，两次必须完全一致才会接受；最后还会做复杂度检查，过于简单或不符合策略的密码会被驳回。整个过程依赖 PAM 完成认证和密码更新。普通用户改自己的密码时，root 提供的那些选项大多用不上，只有管理员在维护账户时才会频繁使用它们。

除了改密码本身，passwd 也是管理密码时效的入口。密码时效包含几个维度：两次修改之间最少要隔多少天，由 -n 设置；密码最多有效多少天，由 -x 设置；到期前多少天开始提醒用户，由 -w 设置；密码过期后再过多少天账户被锁定，由 -i 设置；立刻让密码过期以强制下次登录修改，用 -e；此外还能用 -l 锁定密码、用 -u 解锁、用 -d 把密码删成空。这些时效字段的默认值取自 /etc/login.defs 中类似 PASS_MAX_DAYS、PASS_MIN_DAYS、PASS_WARN_AGE 的配置。修改某个用户的时效只影响该用户，不会改动系统默认策略。

想查看某个账户密码的当前状态，用 -S，它会输出七个字段，依次是用户名、密码状态、最近一次修改日期、最小修改天数、最大有效天数、警告天数和过期后的不活动天数。第二个字段尤其要留意：P 表示有一个可用的密码，L 表示密码被锁定，NP 表示账户没有密码。第三字段是 MM/DD/YYYY 格式的日期。后面四个字段都是以天为单位，-1 或 99999 这类值有各自的含义，具体在下面的示例里逐项说明。给 -S 加上 -a 可以查看系统里所有用户的状态，不过 -a 只能和 -S 搭配使用，单独给 -a 是没有意义的。

还有几个选项用于特定场景。-k 表示只修改那些已经过期的认证令牌，尚未过期的保持不变。-q 开启静默模式，减少提示输出。-s 让命令从标准输入读取新密码，而不是通过终端交互，这便于脚本里批量处理，但要注意密码会以明文形式出现在管道中。-r 用于在指定的密码仓库里修改密码，-R 和 -P 则用于在另一套根文件系统目录下操作。这些选项平时不常用，按需了解即可。需要提醒的是，密码是账户安全的第一道防线，设置时应保证足够长度和随机性，避免使用字典词、姓名、生日这类容易被猜到的内容。''',
    options: '''- `-S`：显示账户密码的状态信息，输出七个字段，依次是用户名、密码状态、最近修改日期、最小修改天数、最大有效天数、警告天数和不活动天数。密码状态中 P 表示密码可用，L 表示被锁定，NP 表示没有密码。

- `-a`：与 -S 配合使用，显示系统中所有用户的密码状态。它不能单独使用，必须和 -S 一起才有效。

- `-l`：锁定指定账户的密码，做法是让密码串匹配不上任何输入。注意它并不禁用整个账户，用户仍可能通过 SSH 密钥等其他方式登录；要彻底停用账户应把账户设为过期。密码被锁定的用户不允许自行修改密码。

- `-u`：解除指定账户密码的锁定，把密码恢复到锁定之前的状态，与 -l 的作用相反。

- `-d`：删除用户的密码，使其变成空密码，账户因此无需密码即可登录。这会显著降低安全性，除非有明确需求，否则不要随意使用。

- `-e`：让账户的密码立即过期，效果是强制用户在下一次登录时修改密码。常用于新账户首次登录或管理员重置密码之后。

- `-i INACTIVE`：设置密码过期后到账户被禁用之间的天数。过了密码有效期再拖延 INACTIVE 天仍不修改，账户将无法登录。

- `-n MIN_DAYS`：设置两次密码修改之间最少要间隔的天数。设为 0 表示用户随时可以修改密码。

- `-x MAX_DAYS`：设置密码保持有效的最大天数，超过后必须修改。传入 -1 表示取消密码有效期的检查。

- `-w WARN_DAYS`：设置在密码到期前多少天开始提醒用户修改密码，也就是警告期的天数。

- `-k`：只修改已经过期的认证令牌，让用户尚未过期的令牌保持原样。

- `-q`：静默模式，减少命令输出的提示信息。

- `-s`：从标准输入读取新密码，而不是通过交互式终端输入，便于在脚本或管道中使用。

- `-r REPOSITORY`：在指定的仓库中修改密码。

- `-R CHROOT_DIR`：在指定的 chroot 目录里应用修改并使用其中的配置文件，只支持绝对路径。

- `-P PREFIX_DIR`：在指定目录树下的根文件系统里修改配置文件，不执行 chroot，主要用于准备交叉编译目标。

- `-h`：显示帮助信息后退出。''',
    examples: '''**普通用户修改自己的密码**

不指定用户名时修改自己的密码，需要先验证当前密码，再输入两次新密码。

```bash
passwd
```

输出：

```
Changing password for alice.
(current) UNIX password:
New password:
Retype new password:
passwd: all authentication tokens updated successfully.
```

交互过程中输入密码时屏幕不显示任何字符，这是正常现象。两次新密码一致且通过复杂度检查后，最后一行提示所有认证令牌更新成功。

**root 修改指定用户的密码**

管理员可以在用户名前指定要改的账户，并且不需要输入该用户的旧密码。

```bash
passwd zhangsan
```

输出：

```
Changing password for user zhangsan.
New password:
Retype new password:
passwd: all authentication tokens updated successfully.
```

与修改自己密码不同，这里没有要求输入旧密码的步骤，因为超级用户有权直接重置任何账户的密码。这是帮用户找回遗忘密码的标准做法。

**查看账户密码状态**

用 -S 查看账户的密码状态，输出的七个字段需要逐项理解。

```bash
passwd -S zhangsan
```

输出：

```
zhangsan P 01/15/2024 0 99999 7 -1
```

七个字段从左到右依次是：第一字段 zhangsan 是用户名；第二字段 P 是密码状态，P 表示有可用密码，L 表示锁定，NP 表示无密码；第三字段 01/15/2024 是最近一次修改密码的日期，格式为月/日/年；第四字段 0 是两次修改之间的最小天数，0 表示随时可改；第五字段 99999 是密码最大有效天数，接近这个数相当于永不过期；第六字段 7 是到期前的警告天数；第七字段 -1 是过期后的不活动天数，-1 表示不做不活动限制。

**锁定用户密码**

用 -l 锁定账户密码，让基于密码的登录失效。

```bash
passwd -l zhangsan
passwd -S zhangsan
```

输出：

```
Locking password for user zhangsan.
passwd: Success
zhangsan L 01/15/2024 0 99999 7 -1
```

锁定后再看状态，第二字段由 P 变成 L，表示密码已锁定。这里要理解，锁定的是密码这一认证方式，如果用户用 SSH 密钥登录，仍然可能进入系统，所以 -l 不完全等同于停用账户。

**解锁用户密码**

用 -u 撤销锁定，恢复原来的密码。

```bash
passwd -u zhangsan
passwd -S zhangsan
```

输出：

```
Unlocking password for user zhangsan.
passwd: Success
zhangsan P 01/15/2024 0 99999 7 -1
```

状态字段从 L 变回 P，密码恢复可用。解锁只是把 -l 加的锁定标记去掉，原来的密码本身没有改变，用户可以用原密码登录。

**删除用户密码**

用 -d 把账户密码清空，使其变成无密码状态。

```bash
passwd -d lisi
passwd -S lisi
```

输出：

```
Removing password for user lisi.
passwd: Success
lisi NP 01/15/2024 0 99999 7 -1
```

状态里的 NP 表示账户没有密码。这样的账户不需要密码就能登录，安全性极低，一般只在受控环境或配合其他认证手段时才这样做，生产环境要格外小心。

**强制用户下次登录时修改密码**

用 -e 让密码立即过期，常用于新建账户或管理员重置密码后。

```bash
passwd -e wangwu
passwd -S wangwu
```

输出：

```
Expiring password for user wangwu.
passwd: Success
wangwu P 01/01/1970 0 99999 7 -1
```

状态里的日期字段变成了 01/01/1970，这是 Unix 纪元的起点，表示密码的上次修改时间被归零，系统据此判定密码已过期。其效果是该用户下一次登录时会被强制要求设置新密码，之后才能正常使用系统。

**设置密码最小修改间隔**

用 -n 规定两次修改密码之间至少间隔的天数。

```bash
passwd -n 7 zhangsan
passwd -S zhangsan
```

输出：

```
zhangsan P 01/15/2024 7 99999 7 -1
```

状态第四字段由 0 变成 7，表示用户改过一次密码后，7 天内不能再改。这可以防止用户频繁改密码绕开历史密码限制。设为 0 则恢复随时可改。

**设置密码最大有效天数**

用 -x 规定密码的有效期上限。

```bash
passwd -x 90 zhangsan
passwd -S zhangsan
```

输出：

```
zhangsan P 01/15/2024 7 90 7 -1
```

第五字段变成 90，表示密码 90 天后过期，届时必须修改。传入 -1 可以取消有效期检查，让密码永不过期。

**设置密码过期警告天数**

用 -w 规定密码到期前多少天开始提醒用户。

```bash
passwd -w 14 zhangsan
passwd -S zhangsan
```

输出：

```
zhangsan P 01/15/2024 7 90 14 -1
```

第六字段变成 14，表示在密码到期前 14 天，用户每次登录都会收到即将过期的提醒。配合 -x 使用效果更明显。

**设置密码过期后的不活动天数**

用 -i 规定密码过期后再过多久账户被禁用。

```bash
passwd -i 30 zhangsan
passwd -S zhangsan
```

输出：

```
zhangsan P 01/15/2024 7 90 14 30
```

第七字段由 -1 变成 30，表示密码过期后如果 30 天内还没有修改，账户就会被禁用，用户无法登录，需要找管理员恢复。设置为 -1 则不做这种限制。

**查看所有用户的密码状态**

给 -S 加上 -a，一次列出系统里所有账户的密码状态。

```bash
passwd -S -a
```

输出（节选）：

```
root P 01/15/2024 0 99999 7 -1
bin L 01/15/2024 0 99999 7 -1
daemon L 01/15/2024 0 99999 7 -1
zhangsan P 02/20/2024 7 90 14 30
```

每一行对应一个用户，字段含义与单个查询时一致。可以看到 root 的密码可用，而 bin、daemon 这类系统账户的密码处于锁定状态，这是正常的安全设置。这个命令适合用来快速普查整个系统的账户密码状况。

**从标准输入读取密码**

用 -s 让命令从管道读取新密码，便于脚本中自动化处理。

```bash
echo "NewPass123" | passwd -s wangwu
```

输出：

```
Changing password for user wangwu.
passwd: all authentication tokens updated successfully.
```

密码通过标准输入传入而不是交互式输入，命令直接完成修改。要注意这种方式下密码以明文出现在命令行和管道里，存在泄露风险，脚本中使用时应清除相关历史记录并妥善保护密码来源。''',
  ),
  LinuxCommand(
    name: 'useradd',
    category: CategoryId.user,
    function: '创建新用户账户并设置其相关属性',
    basicUsage: '''```bash
useradd [选项] 登录名
useradd -D [-b 基目录] [-e 过期日期] [-f 不活动天数] [-g 组] [-s 壳程序]
```

useradd 用来在系统里新增一个用户账户。执行时它会把新用户的记录写入几个系统账户文件：账户基本信息写进 /etc/passwd，密码占位信息写进 /etc/shadow，用户所属的组信息写进 /etc/group 和 /etc/gshadow。整个过程通常没有任何屏幕输出，命令安静地结束后，新用户就已经存在于系统里，可以用 id 加上用户名来查看它的身份信息确认结果。

最简单的用法是只给出一个登录名，例如 useradd zhangsan。这时其余所有属性都取自系统的默认配置，这些默认值主要放在 /etc/default/useradd 和 /etc/login.defs 两个文件里。前者规定了新用户的默认家目录位置、默认壳程序、是否创建邮件池等，后者规定了 UID 的取值范围、密码过期策略、是否为用户创建同名组等。想查看当前默认配置可以用 -D 选项，它会把生效的默认值列出来；在 -D 后面再带上 -b、-e、-f、-g、-s 等选项，还能反过来修改这些默认值，不过这种改动影响的是以后新建的用户，不会碰到已经存在的账户。

给用户起好名字后，最常考虑的几件事是家目录、壳程序、UID 和所属组。默认情况下新用户的家目录会建在 /home 下面并以用户名命名，但前提是启用了创建家目录的行为；要显式要求创建，就加上 -m，它不仅建出目录，还会把 /etc/skel 里的骨架文件（比如 .bashrc、.profile 这类初始配置）复制进去，让新用户一登录就有可用的环境。如果并不想建家目录，用 -M 可以明确禁止，即使系统默认配置里写着要创建也不建。家目录的位置本身可以用 -d 指定成一个绝对路径，而 -b 则用来改变家目录的基目录，在没有用 -d 指定完整路径时，新用户的家目录就是基目录加上登录名拼出来的。与骨架目录相关的还有 -k，它用来换一个别的骨架目录来源，需要和 -m 配合使用才会生效。

壳程序决定用户登录后进入的命令行环境，用 -s 指定它的路径，例如 /bin/bash 或 /bin/sh。在很多发行版里默认就是 /bin/bash；对于不需要交互登录的服务账户，人们常把它设成 /sbin/nologin，这样该账户无法获得一个可交互的 shell。密码字段方面要特别留意：useradd 不会替你生成密码，用 -p 可以给一个加密后的密码串，但直接写在命令行上既容易泄露也不方便，更常见的做法是先用 useradd 建好账户，再用 passwd 为新账户设置密码。如果建账户时没有设置密码，账户在 /etc/shadow 里的密码字段会是锁定状态，这样的账户无法用密码登录，必须后续用 passwd 设置密码才能正常使用。

UID 是用户在系统里的数字身份。不指定时，系统会在 /etc/login.defs 定义的普通用户区间里自动分配一个尚未使用的号码，这个区间通常由 UID_MIN 到 UID_MAX 界定，现代系统里普通用户一般从 1000 开始往上排，而小于这个下限的号码保留给系统账户。想自己指定 UID 就用 -u 跟一个数字，除非同时给出 -o，否则这个数字必须独一无二；-o 允许和其他用户共用同一个 UID，这会让系统把这些账户视为同一个身份，通常只在特殊需求下使用。加 -r 创建的是系统账户，这类账户的 UID 取自系统保留区间，默认不创建家目录，也不会写入密码时效信息，适合给守护进程和服务使用。

组方面，默认情况下很多系统会给每个用户建一个与用户名同名的私有组作为主组，由 /etc/login.defs 的 USERGROUPS_ENAB 控制。用 -U 可以明确要求创建这个同名组，用 -N 则明确不要创建、改为把用户放进一个公共主组。主组本身可以用 -g 直接指定成一个已存在的组名或 GID，而 -G 用来把用户另外加入一个或多个附加组，多个组名之间用逗号隔开且不能有空格。这样用户就同时属于主组和这些附加组，从而继承相应的文件访问权限。不过 -G 列出的组是账户建立那一刻的设定，日后想给用户追加新的附加组，更适合用 usermod 的 -aG 来处理，以免覆盖掉已有的组关系。

还有几个选项用于更细致的控制。-c 后面跟一段说明文字，通常填写用户的全名或用途描述，写入 /etc/passwd 的备注字段。-e 用来给定账户的失效日期，日期写成 YYYY-MM-DD，也可以写成从 1970 年 1 月 1 日起算的天数；过了这个日期账户就不能登录。-f 定义在密码过期之后再过多少天账户被锁定，0 表示密码一过期就锁定，-1 表示不做这种限制。-K 可以覆盖 /etc/login.defs 里的某项默认值，写成 KEY=VALUE 的形式。-l 让创建过程不把用户登记进 lastlog 和 faillog 数据库。-Z 用于指定新账户的 SELinux 用户映射。这些选项大多数时候保持默认即可，只有在有明确策略要求时才会用到。''',
    options: '''- `-u UID`：指定新用户的 UID，是一个非负整数。不指定时系统会在普通用户区间自动分配一个未使用的号码。除非同时给出 -o，否则这个 UID 必须是系统中唯一的。

- `-g GROUP`：指定新用户的主组，可以用组名或数字 GID 表示，前提是这个组已经存在。不指定时由系统默认配置决定是否创建与用户同名的私有组作为主组。

- `-G GROUP1,GROUP2,...`：指定新用户额外加入的附加组列表，组名之间用逗号分隔且不能有空格。用户因此同时属于主组和这些附加组，获得它们对应的权限。这里的设定是账户创建时的快照，日后再加组建议用 usermod 处理。

- `-d HOME_DIR`：指定新用户的家目录路径。默认不创建该目录，除非配合 -m 或系统默认配置启用了创建家目录。

- `-m`：如果家目录不存在就创建它，并把骨架目录（默认 /etc/skel）里的初始配置文件复制进去，让新用户获得完整可用的登录环境。

- `-M`：不创建家目录，即使系统默认配置里设置了要创建也照样跳过。常与 -d 一起用于指定一个已经存在的目录作为家目录的场景。

- `-s SHELL`：指定新用户的登录壳程序路径，例如 /bin/bash。不指定时取系统默认配置里的值，常见为 /bin/bash；给服务账户设成 /sbin/nologin 可以禁止交互登录。

- `-c COMMENT`：给用户写一段说明文字，通常是全名或用途描述，存进 /etc/passwd 的备注字段，方便管理员识别这个账户。

- `-e EXPIRE_DATE`：设置账户的失效日期，格式为 YYYY-MM-DD，也可以是自 1970-01-01 起算的天数。过了这个日期账户无法登录，留空则表示永不过期。

- `-f INACTIVE`：设置密码过期后到账户被锁定之间的宽限天数。0 表示密码一过期账户立即锁定，-1 表示不进行这种不活动限制。

- `-k SKEL_DIR`：指定骨架目录，创建家目录时把其中的文件复制过去。默认骨架目录是 /etc/skel，需要配合 -m 才会生效。

- `-o`：允许新用户的 UID 与其他用户重复，只能和 -u 一起使用。共用 UID 会让系统把这些账户当成同一身份，一般只在特殊场合使用。

- `-r`：创建系统账户。系统账户的 UID 取自保留区间，默认不创建家目录，也不生成密码时效信息，适合运行后台服务和守护进程。

- `-p PASSWORD`：设置账户的初始密码，参数必须是经过加密的密码串而不是明文。由于写在命令行上不安全，实践中更常用的是建好账户后用 passwd 单独设置。

- `-N`：不创建与用户同名的私有组，改为把用户放进 -g 指定或系统默认配置里指定的主组。

- `-U`：创建与用户同名的私有组作为主组，并把用户加入该组。是否创建同名组通常由系统默认配置决定，这个选项用来显式开启。

- `-b BASE_DIR`：指定家目录的基目录。当没有用 -d 给出完整家目录路径时，新用户的家目录就是基目录加上登录名。默认值来自系统配置，通常是 /home。

- `-K KEY=VALUE`：覆盖 /etc/login.defs 中的某项默认值，例如 UID_MIN、UID_MAX、UMASK、PASS_MAX_DAYS 等，用来自定义分配规则。

- `-l`：创建账户时不把用户写入 lastlog 和 faillog 数据库，避免在这次创建中初始化登录记录。

- `-D`：显示当前新用户的默认配置。与其他选项一起使用时，改为修改这些默认值，影响的是以后新建的账户。可配合的选项有 -b、-e、-f、-g、-s。

- `-Z SEUSER`：设置新账户的 SELinux 用户映射，不指定时使用系统默认的 SELinux 用户。''',
    examples: '''**创建一个最基本的普通用户**

只给出用户名，所有属性都取系统默认值。命令本身没有输出，用 id 查看结果确认账户已经建立。

```bash
useradd zhangsan
id zhangsan
```

输出：

```
uid=1001(zhangsan) gid=1001(zhangsan) groups=1001(zhangsan)
```

这里的 uid 是分配给用户的 UID，gid 是主组的 GID，groups 列出了用户所属的所有组。因为系统默认给每个用户建同名私有组，所以 gid 和用户名对应的组一致。具体号码会因系统已有用户的情况而不同。

**指定 UID 创建用户**

用 -u 指定一个明确的 UID，方便在多台机器上保持身份一致。

```bash
useradd -u 1500 lisi
id lisi
```

输出：

```
uid=1500(lisi) gid=1500(lisi) groups=1500(lisi)
```

可以看到 UID 正是指定的 1500。注意这个号码必须没有被其他用户占用，否则命令会报错并拒绝创建。

**指定用户的主组**

用 -g 把用户的主组设为一个已经存在的组，可以用组名也可以用 GID。

```bash
groupadd developers
useradd -g developers wangwu
id wangwu
```

输出：

```
uid=1002(wangwu) gid=1003(developers) groups=1003(developers)
```

gid 显示为 developers 组的编号，说明主组已经改成它。这里要求 developers 组事先存在，否则 useradd 会提示组不存在。

**让用户加入多个附加组**

用 -G 一次把用户加入多个附加组，组名之间用逗号隔开。

```bash
useradd -G wheel,developers zhaoliu
id zhaoliu
```

输出：

```
uid=1003(zhaoliu) gid=1003(zhaoliu) groups=1003(zhaoliu),10(wheel),1003(developers)
```

groups 字段里除了同名私有组，还出现了 wheel 和 developers，说明附加组添加成功。要留意 -G 是创建时的一次性设定，以后要追加组应该用 usermod 的 -aG，避免把已有组覆盖掉。

**创建用户并指定家目录位置**

用 -d 给出完整的家目录路径，并配合 -m 真正创建它。

```bash
useradd -d /data/home/sunqi -m sunqi
ls -ld /data/home/sunqi
```

输出：

```
drwx------ 2 sunqi sunqi 4096 Jan 15 10:20 /data/home/sunqi
```

家目录被创建在指定的位置，所有者是 sunqi，权限为 700 即只有本人可读写进入。如果只写 -d 而不加 -m，目录不会自动建出，需要自己手动准备。

**创建用户时指定登录壳程序**

用 -s 指定用户登录后进入的壳程序。

```bash
useradd -s /bin/zsh zhouba
grep \u0027^zhouba:\u0027 /etc/passwd
```

输出：

```
zhouba:x:1004:1004::/home/zhouba:/bin/zsh
```

/etc/passwd 每一行的最后一个字段就是登录壳程序，这里显示为 /bin/zsh。该路径必须是系统里真实存在的可执行文件，否则用户可能无法正常登录。

**创建用户并填写说明信息**

用 -c 写入一段描述，通常是用户全名，会存进 /etc/passwd 的备注字段。

```bash
useradd -c "Zhang San - DevOps" liuqi
grep \u0027^liuqi:\u0027 /etc/passwd
```

输出：

```
liuqi:x:1005:1005:Zhang San - DevOps:/home/liuqi:/bin/bash
```

第 5 个字段由原来的空白变成了填写的说明文字。这个字段也叫 GECOS 字段，除了全名还可以放办公室、电话等信息，用逗号分隔。

**创建带失效日期的账户**

用 -e 给账户设定一个过期日期，到期后无法登录。

```bash
useradd -e 2024-12-31 tempuser
chage -l tempuser | grep \u0027Account expires\u0027
```

输出：

```
Account expires                                         : Dec 31, 2024
```

账户失效日期被设为 2024 年 12 月 31 日。这类账户适合临时项目或外包人员，到期前管理员可以按需要续期。

**创建一个系统账户**

用 -r 创建给服务使用的系统账户，并把它设成不能交互登录。

```bash
useradd -r -s /sbin/nologin nginx
id nginx
```

输出：

```
uid=993(nginx) gid=993(nginx) groups=993(nginx)
```

系统账户的 UID 落在保留区间里，这里分到了 993。它默认没有家目录，也没有密码时效信息，配合 /sbin/nologin 壳程序，专门用来运行后台服务而不是供人登录。

**创建用户但不创建家目录**

用 -M 明确禁止创建家目录，即使系统默认配置要求创建也不建。

```bash
useradd -M -d /opt/appdata appuser
ls -ld /opt/appdata
```

输出：

```
ls: cannot access \u0027/opt/appdata\u0027: No such file or directory
```

目录确实没有被创建。-M 适合那些家目录由别的流程统一挂载或准备的场景，避免了系统自动建出一个空目录。

**创建用户时设置加密密码**

用 -p 传入一个已经加密的密码串，这里借助 openssl 生成加密值。

```bash
PASS=\$(openssl passwd -6 \u0027MySecret123\u0027)
useradd -p "\$PASS" wuqiang
passwd -S wuqiang
```

输出：

```
wuqiang P 01/15/2024 0 99999 7 -1
```

状态里的 P 表示这个账户有可用密码。要强调的是 -p 接受的必须是加密后的串，直接写明文会导致无法登录；而且密码出现在命令行上并不安全，因此更推荐先创建账户再用 passwd 交互式设置。

**创建与其他用户共用 UID 的账户**

用 -o 配合 -u，允许新账户使用一个已经存在的 UID。

```bash
useradd -o -u 0 -g 0 -M -s /bin/bash root2
id root2
```

输出：

```
uid=0(root2) gid=0(root) groups=0(root)
```

root2 拥有和 root 相同的 UID 0，系统会把它当作同一身份对待，这实际上等同于另一个超级用户，权限极高，实际操作中要非常谨慎。

**查看当前默认配置**

用 -D 查看新建用户时会采用哪些默认值。

```bash
useradd -D
```

输出：

```
GROUP=100
HOME=/home
INACTIVE=-1
EXPIRE=
SHELL=/bin/bash
SKEL=/etc/skel
CREATE_MAIL_SPOOL=yes
```

每一行含义如下：GROUP 是未建私有组时使用的默认主组编号，HOME 是家目录基目录，INACTIVE 为 -1 表示不做不活动锁定，EXPIRE 为空表示账户默认不过期，SHELL 是默认登录壳程序，SKEL 是骨架目录，CREATE_MAIL_SPOOL 表示是否创建邮件池。

**创建账户后用 passwd 设置密码**

这是最常规的做法：先用 useradd 建账户，此时密码处于锁定状态，再用 passwd 设置密码后才可正常登录。

```bash
useradd chenjiu
passwd -S chenjiu
passwd chenjiu
passwd -S chenjiu
```

输出：

```
chenjiu L 01/15/2024 0 99999 7 -1
```

执行 passwd 时会提示输入并确认新密码。再次查看状态：

```
chenjiu P 01/15/2024 0 99999 7 -1
```

两次状态对比，第二位从 L 变成 P。L 表示密码被锁定、账户无法用密码登录，P 表示密码可用。这正是"建好账户后必须设密码才能登录"的体现。''',
  ),
  LinuxCommand(
    name: 'userdel',
    category: CategoryId.user,
    function: '删除指定的用户账户及其相关文件',
    basicUsage: '''```bash
userdel [选项] 登录名
```

userdel 用来把一个已经存在的用户账户从系统里删除。它修改的是系统的账户数据库，把 /etc/passwd、/etc/shadow、/etc/group 和 /etc/gshadow 里所有与该用户有关的记录清掉。要删除的用户必须存在，对一个根本不存在的用户名执行只会得到错误提示。命令成功时通常没有任何屏幕输出，删除是否完成可以通过 id 或查看账户文件来确认——删除后 id 会提示找不到这个用户，/etc/passwd 里也搜不到对应的行了。

默认情况下，单独执行 userdel 用户名只删除账户记录，用户的家目录和邮件池会原样留在磁盘上。这样做的好处是数据还在，万一是误删还有机会找回，代价是磁盘上会留下一个所有者显示成数字 UID 的目录，因为账户记录没了，系统已经无法把这个 UID 映射回用户名。若希望连这些数据一起清掉，就加上 -r，它会把家目录连同里面的文件以及用户的邮件池一并删除。邮件池的位置由 /etc/login.defs 里的 MAIL_DIR 定义，是否给账户创建过邮件池则由 /etc/default/useradd 里的 CREATE_MAIL_SPOOL 决定。要注意 -r 只负责清理家目录和邮件池这两个已知位置，散落在其他文件系统或别的目录下的文件它管不到，那些需要管理员自己搜索并手动删除。

在删除之前，有一件事必须先确认：这个用户当前有没有正在运行的进程。只要还有属于该用户的进程存在，userdel 就会拒绝删除账户并返回错误，这是它的一道安全防线。可以先用 ps 或 pgrep 按用户名查出相关进程，判断后决定是通知用户退出还是把进程终止，等没有进程了再执行删除。如果的确需要立刻删掉而等不了，可以用 -f 强制删除，它跳过这些安全检查。不过 -f 是危险的选项，手册明确提醒它可能让系统处于不一致的状态，因为它会在进程仍在使用账户的情况下把账户记录抹掉，造成文件归属和进程身份对不上号。除非你很清楚后果并能收拾残局，否则不要轻易使用。

用户组的处理是另一个需要注意的地方。许多系统会为每个用户建立一个与用户名相同的私有组，当 /etc/login.defs 里的 USERGROUPS_ENAB 设为 yes 时，userdel 会顺手把这个同名组也删掉，但前提是这个组里已经没有别的成员，而且没有被其他用户当作主组使用。如果同名组还被别人占用，userdel 只会给出警告而不会删除它，以免破坏组数据库的完整性，这时若确实要删，就得自己用 groupdel 命令处理。同样地，-f 可以强制执行、连这个仍有争议的同名组也一并删掉，但这同样要承担破坏一致性的风险。换句话说，userdel 负责账户本身，组的彻底清理可能还要 groupdel 补上一刀，两者分工不同。

还有一些细节值得了解。系统里可以配置 USERDEL_CMD，在删除用户时自动运行一个脚本，用来清理这个用户的定时任务、打印任务之类不属于家目录的资源，脚本会把用户名作为第一个参数传进去。如果使用的是 NIS 这类网络账户服务，客户端上是删不掉 NIS 属性的，必须到服务器端去操作。另外 -R 可以在指定的 chroot 目录里修改另一套系统的账户文件，-Z 用于移除用户的 SELinux 映射，这些只在特定维护场景下才用得到。''',
    options: '''- `-r`：连同用户的家目录、家目录里的文件以及用户的邮件池一起删除。不加这个选项时，账户记录虽被删除，家目录和邮件池仍会保留在磁盘上。它只清理已知位置，其他文件系统上的文件仍需手动搜索删除。

- `-f`：强制删除账户，跳过所有安全检查。它能在用户仍有进程运行或同名组被其他用户占用时强行删除，但可能造成系统状态不一致，手册明确警告这个选项有危险，应谨慎使用。

- `-R CHROOT_DIR`：在指定的 chroot 目录里应用删除操作并使用其中的配置文件，只支持绝对路径。用于维护另一套根文件系统下的账户。

- `-Z`：删除该用户登录名对应的 SELinux 用户映射。

- `-h`：显示帮助信息后退出。''',
    examples: '''**删除用户但保留家目录**

只用用户名时，仅删除账户记录，家目录和里面的数据都还在。

```bash
userdel zhangsan
ls -ld /home/zhangsan
```

输出：

```
drwx------ 2 1001 1001 4096 Jan 15 10:20 /home/zhangsan
```

账户已经删除，但家目录仍在。注意所有者位置显示的是数字 1001 而不是用户名，这是因为账户记录被删掉后，系统再也无法把这个 UID 翻译成名字。若确认不再需要这些数据，可以再手动删除该目录。

**删除用户并连同家目录一起清理**

加上 -r，把账户、家目录及其中的文件、邮件池一次性删除。

```bash
userdel -r lisi
ls -ld /home/lisi
```

输出：

```
ls: cannot access \u0027/home/lisi\u0027: No such file or directory
```

家目录已经不存在了，说明 -r 生效。要记住它只清家目录和邮件池，如果 lisi 在别的地方（比如 /tmp 或挂载盘）还留有文件，那些不会被自动删除。

**确认用户已经删除**

删除后用 id 和账户文件双重确认结果。

```bash
userdel zhangsan
id zhangsan
grep \u0027^zhangsan:\u0027 /etc/passwd
```

输出：

```
id: \u0027zhangsan\u0027: no such user
```

id 提示找不到该用户，grep 也没有匹配到任何行，两处都说明账户记录已被清除。若 grep 仍有输出，说明删除没有成功，要检查命令有没有报错。

**删除前检查是否还有进程在运行**

删除有活动进程的用户会被拒绝，事先用 pgrep 查一下是稳妥的做法。

```bash
pgrep -u wangwu
```

输出：

```
2451
2488
```

列出了属于 wangwu 的两个进程号。此时如果直接执行 userdel wangwu，系统会拒绝并提示用户仍在使用进程。应当先通知用户退出或终止这些进程，再执行删除。

**尝试删除仍登录的用户**

演示有进程时 userdel 的拒绝行为。

```bash
userdel wangwu
```

输出：

```
userdel: user wangwu is currently used by process 2451
```

账户没有被删除，命令返回非零状态。这正是一道安全保护，避免把仍被进程使用的账户抹掉。等进程结束或按下一节处理后，再重试删除即可。

**强制删除仍登录的用户**

确认可以终止其会话时，用 -f 跳过检查强行删除。

```bash
userdel -f wangwu
id wangwu
```

输出：

```
id: \u0027wangwu\u0027: no such user
```

账户被强制删除了。但要清楚，之前那些仍在运行的进程还在以原来的 UID 活动，磁盘上属于它们的文件归属也不会改变，系统可能因此处于不一致状态。除非万不得已，不建议这样做。

**同名私有组随用户一同删除**

当系统设为 USERGROUPS_ENAB 时，删除用户会连带删掉它的同名私有组。

```bash
userdel zhaoliu
grep -E \u0027^zhaoliu:\u0027 /etc/passwd /etc/group
```

输出：

```
（无输出）
```

/passwd 和 /etc/group 里都搜不到 zhaoliu，说明账户和同名私有组都被清掉了。这是因为该组里没有别的成员，也没有被其他用户当作主组，所以可以安全移除。

**同名组被占用时只保留组**

如果同名组还被其他用户当作主组，userdel 会保留这个组并给出警告。

```bash
useradd -g sunqi sunqi2
userdel sunqi
```

输出：

```
userdel: group sunqi is the primary group of another user and is not removed.
```

账户 sunqi 被删除了，但它原来的同名组因为还有 sunqi2 作为成员而没有删掉。这保证了 sunqi2 的主组依然有效。若确实要删这个组，需要确认无人使用后再用 groupdel 处理。

**删除系统账户**

系统账户同样可以用 userdel 删除，通常不需要 -r。

```bash
userdel -r nginx
grep \u0027^nginx:\u0027 /etc/passwd
```

输出：

```
（无输出）
```

grep 没有匹配，说明 nginx 账户已删除。系统账户一般没有自己的家目录，-r 在这里基本不起额外作用，写上也不会造成问题。

**删除后查找残留文件**

删除账户后，可以按旧的 UID 搜索磁盘，找出尚未清理的残留文件。

```bash
find /home /tmp -uid 1001 2>/dev/null
```

输出：

```
/tmp/zhangsan.cache
```

即便账户和家目录都删了，/tmp 下仍有一个属于旧 UID 的文件。userdel 不会替你找这些散落各处的残留，按 UID 搜索是常用的补查手段，确认无用后手动删除即可。''',
  ),
  LinuxCommand(
    name: 'usermod',
    category: CategoryId.user,
    function: '修改已有用户账户的各项属性',
    basicUsage: '''```bash
usermod [选项] 登录名
```

usermod 用来修改一个已经存在的用户账户，它改动的是账户在系统里登记的各项属性，而不是去碰用户文件本身的内容。执行时命令通常没有任何输出，安静地结束后修改就生效了。要确认结果，可以用 id 查看身份信息，或者直接查看 /etc/passwd、/etc/shadow 这些账户文件里对应的记录。使用它的前提是用户必须已经存在，对一个不存在的用户名操作只会得到错误提示。

能改的属性很多，最常见的几种是数字身份、家目录、壳程序、所属组和备注。改 UID 用 -u，改主组用 -g，改登录壳程序用 -s，改备注说明用 -c。这些选项的用法和修改后的效果与建账户时类似，只不过这里面向的是现存账户。需要留意，直接改动一个用户的 UID 之后，家目录里以及其他位置属于旧 UID 的文件不会自动跟着改所有者，需要另行用 chown 处理，否则用户可能发现自己访问不了原本属于自己的文件。

关于组的处理有两套选项，区别在于作用方式。主组用 -g 修改，指定一个新组后，用户的主组身份随之改变，原来的私有组并不会被删除。附加组则靠 -G 和 -a 配合完成，这里有个非常重要的细节：-G 是覆盖式的，它把用户原来的全部附加组替换成你列出的这一组，凡是没出现在列表里的附加组都会被移除；如果本意只是想增加一两个组，直接这么做就会把其余的组关系悄悄清掉。要想追加而不覆盖，必须加上 -a，也就是 -aG 的组合，-a 的含义是把用户添加进 -G 列出的组，同时保留它原有的其他附加组。简单记就是 -G 重写整张组清单，-aG 在清单末尾添几项。实际运维中误用 -G 导致用户丢失组权限是很常见的坑，追加组时务必带上 -a。

修改家目录时，-d 用来指定一个新的路径，但仅改记录中的路径并不会把原来的家目录内容搬过去。要让内容一起迁移，必须加上 -m，它把当前家目录里的文件移动到新位置。如果只写了 -d 而没写 -m，/etc/passwd 里的家目录字段变了，旧目录里的文件却留在原处，用户下次登录看到的将是一个空目录。因此改变家目录位置时，通常把 -d 和 -m 一起用。还有一点，若新路径原本不存在，-m 会负责创建它并把文件和所有者关系一并带过去。

账户状态方面，-L 用来锁定账户，它的做法是在 /etc/shadow 里加密密码的前面加一个感叹号，使这个密码串再也无法匹配任何输入，从而让基于密码的登录失效；-U 则相反，把感叹号去掉恢复密码。要判断是否被锁定，可以用 passwd -S 查看，状态字段里的 L 表示锁定、P 表示密码可用。需要理解的是，锁定密码并不等于彻底禁用账户，如果用户平时靠 SSH 密钥等方式登录，锁定密码未必能阻止他进入系统；真要停用整个账户，更彻底的做法是把过期日期设到过去。-L 与 -U 不能和 -p 同时使用。

其余几个选项用于更专门的目的。-e 设置账户的过期日期，-f 设置密码过期后到账户锁定之间的宽限天数，0 表示立即锁定、-1 表示不限制。-p 直接设置一个加密后的密码串，同样因为会出现在命令行上而不推荐。-l 用来重命名用户，用户名改了但账户的其余内容基本不变，家目录和邮件池的名字往往要自己另外改。-o 配合 -u 允许把 UID 改成非唯一值。-Z 调整 SELinux 用户映射。-R 则用于在指定的 chroot 目录下操作另一套系统文件。这些选项按需取用，平时修改普通属性时用不到它们。''',
    options: '''- `-u UID`：把用户的 UID 改成指定的非负整数。除非配合 -o，否则新 UID 必须唯一。改完 UID 后，旧 UID 拥有的文件不会自动改属主，需要另外用 chown 处理。

- `-g GROUP`：把用户的主组改成指定的组，可用组名或 GID，该组必须已经存在。原来的私有组本身不会被删除。

- `-G GROUP1,GROUP2,...`：重新设置用户的附加组列表，组名之间用逗号分隔且不能有空格。这是覆盖式的操作，凡是没有列出的原有附加组都会被移除。若要保留原有组，必须配合 -a。

- `-a`：与 -G 配合使用，把用户追加到 -G 列出的附加组里，而不是替换掉原有的全部附加组。它是实现增加组而不丢失现有组的关键，单独使用没有意义。

- `-d HOME_DIR`：把用户的家目录路径改成新值。仅改记录不会搬运文件，通常需要配合 -m 才能把原家目录内容一起迁移过去。

- `-m`：与 -d 配合使用，把当前家目录的内容移动到 -d 指定的新位置，并在必要时创建新目录。单独使用无效。

- `-s SHELL`：修改用户的登录壳程序路径。传入空字符串会清空该字段并让系统使用默认壳程序；给不需要登录的账户设成 /sbin/nologin 可以禁止交互登录。

- `-c COMMENT`：修改 /etc/passwd 里的备注字段，通常填写用户全名或用途说明。也可以留空以清除原有说明。

- `-e EXPIRE_DATE`：设置账户的过期日期，格式为 YYYY-MM-DD 或自 1970-01-01 起算的天数。传入 -1 或空字符串可以清除过期设置，让账户永不过期。

- `-f INACTIVE`：设置密码过期后到账户被锁定之间的天数。0 表示密码过期后账户立刻不可用，-1 表示不做不活动锁定。

- `-l NEW_LOGIN`：把用户名改成新的名字，账户其余属性不变。家目录名、邮件池名和组的名字一般需要另外手动重命名，保持一致。

- `-L`：锁定用户密码，在 /etc/shadow 的加密密码前加感叹号，使基于密码的登录失效。它不能与 -p 或 -U 同时使用，也不等于彻底禁用账户。

- `-U`：解除用户密码的锁定，去掉加密密码前的感叹号，恢复原来的密码。它不能与 -p 或 -L 同时使用。

- `-p PASSWORD`：把密码改成指定的加密串，参数必须是已经加密的值而不是明文。因为会出现在命令行历史里，通常不推荐这种方式，改用 passwd 更安全。

- `-o`：与 -u 配合使用，允许把用户的 UID 改成与其他用户相同的值。共用 UID 会让系统视为同一身份，需谨慎使用。

- `-r`：与 -G 配合使用，从 -G 列出的附加组中移除该用户，但不影响它的主组。注意这与创建系统账户时 useradd 的 -r 是不同含义的选项。

- `-Z SEUSER`：设置与用户关联的 SELinux 用户映射，传入空字符串会移除相应映射。

- `-R CHROOT_DIR`：在指定的 chroot 目录里应用修改并使用其中的配置文件，只支持绝对路径。用于维护另一套根文件系统下的账户。''',
    examples: '''**修改用户的 UID**

用 -u 把用户的数字身份改成指定值，改动后用 id 确认。

```bash
usermod -u 2000 zhangsan
id zhangsan
```

输出：

```
uid=2000(zhangsan) gid=1001(zhangsan) groups=1001(zhangsan)
```

UID 已经变成 2000，但 gid 仍是原来的 1001，说明 -u 只动 UID 不动主组。要记得把家目录里旧 UID 拥有的文件也改过来，否则会出现文件归属不一致。

**修改用户的主组**

用 -g 把用户转成另一个已存在的组作为主组。

```bash
usermod -g developers zhangsan
id zhangsan
```

输出：

```
uid=2000(zhangsan) gid=1003(developers) groups=1003(developers)
```

gid 变成了 developers 组的 1003，主组修改成功。前提是这个组事先存在，否则命令会报错。

**追加一个附加组**

用 -aG 给用户增加附加组，这是保留原有组关系的安全做法。

```bash
usermod -aG wheel zhangsan
id zhangsan
```

输出：

```
uid=2000(zhangsan) gid=1003(developers) groups=1003(developers),10(wheel)
```

用户现在既属于主组 developers，又新增了 wheel 组。因为用了 -a，之前已有的附加组都还在。这是日常给账号加组权限的正确姿势。

**覆盖式设置附加组**

不加 -a 直接用 -G，会把原来的附加组全部替换掉，这里特意演示它的效果。

```bash
usermod -aG wheel,docker zhangsan
id zhangsan
usermod -G developers zhangsan
id zhangsan
```

输出：

```
uid=2000(zhangsan) gid=1003(developers) groups=1003(developers),10(wheel),993(docker)
uid=2000(zhangsan) gid=1003(developers) groups=1003(developers)
```

第一次用 -aG 加进了 wheel 和 docker 两个组；第二次只用 -G 写了一个 developers，结果 wheel 和 docker 都被清掉了。这个对比清楚地说明了 -G 的覆盖特性，追加组时务必带 -a。

**修改家目录并迁移内容**

用 -d 配合 -m，把家目录换成新位置并把文件一起搬过去。

```bash
usermod -d /home/zhangsan_new -m zhangsan
ls -ld /home/zhangsan_new
```

输出：

```
drwx------ 2 zhangsan developers 4096 Jan 15 10:30 /home/zhangsan_new
```

新家目录已经建好，原来的文件被移动过来，所有者仍是 zhangsan。若当初只写 -d 不写 -m，这里看到的会是一个空目录甚至目录根本不存在。

**修改登录壳程序**

用 -s 把用户的登录壳程序改成不允许交互登录的值。

```bash
usermod -s /sbin/nologin zhangsan
grep \u0027^zhangsan:\u0027 /etc/passwd
```

输出：

```
zhangsan:x:2000:1003::/home/zhangsan_new:/sbin/nologin
```

/etc/passwd 最后一列变成了 /sbin/nologin，该用户将无法获得交互式 shell，适合把它转成只运行服务的账户。

**修改用户备注信息**

用 -c 更新 /etc/passwd 里的说明字段。

```bash
usermod -c "Zhang San - DBA" zhangsan
grep \u0027^zhangsan:\u0027 /etc/passwd
```

输出：

```
zhangsan:x:2000:1003:Zhang San - DBA:/home/zhangsan_new:/sbin/nologin
```

第 5 个字段更新成了新的说明文字。这个字段用于记录全名或用途，方便管理员辨认账户。

**重命名用户**

用 -l 修改用户名，其他属性基本保持原样。

```bash
usermod -l zhangsan2 zhangsan
grep \u0027^zhangsan2:\u0027 /etc/passwd
```

输出：

```
zhangsan2:x:2000:1003:Zhang San - DBA:/home/zhangsan_new:/sbin/nologin
```

用户名从 zhangsan 变成了 zhangsan2，UID、主组、家目录路径都没动。要注意家目录目录名和邮件池名仍沿用旧名字，如需一致要另行重命名；另外正在登录的会话可能要等用户退出后重登才会使用新名字。

**锁定账户**

用 -L 锁定用户密码，再用 passwd -S 查看状态确认。

```bash
usermod -L zhangsan2
passwd -S zhangsan2
```

输出：

```
zhangsan2 L 01/15/2024 0 99999 7 -1
```

状态第二位是 L，表示密码已被锁定，用户不能再凭密码登录。这个操作只是在加密密码前加了感叹号，如果账户还支持密钥登录，想彻底停号还应配合把账户设为过期。

**解锁账户**

用 -U 去掉锁定标记，恢复原来的密码。

```bash
usermod -U zhangsan2
passwd -S zhangsan2
```

输出：

```
zhangsan2 P 01/15/2024 0 99999 7 -1
```

状态从 L 变回 P，说明密码恢复可用，用户又能用原来的密码登录了。解锁只是撤销 -L 加的感叹号，原密码并没有被改动。

**设置账户过期日期**

用 -e 给账户规定一个失效日期，到期后无法登录。

```bash
usermod -e 2024-12-31 zhangsan2
chage -l zhangsan2 | grep \u0027Account expires\u0027
```

输出：

```
Account expires                                         : Dec 31, 2024
```

账户被设成 2024 年 12 月 31 日过期。若以后要取消这个限制，把 -e 的参数写成 -1 或空字符串即可清除。

**设置密码过期后的宽限天数**

用 -f 规定密码过期后多少天锁定账户，这里设为过期即锁定。

```bash
usermod -f 0 zhangsan2
passwd -S zhangsan2
```

输出：

```
zhangsan2 P 01/15/2024 0 99999 7 0
```

状态最后一个字段由 -1 变成 0，表示密码一旦过期账户就立即被锁定，不再给宽限期。设置为 -1 则表示不进行这种不活动限制。''',
  ),
];
