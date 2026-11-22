# chage

## 功能

查看和设置用户密码与账户的时效信息

## 基本用法

```bash
chage [选项] 用户名
```

chage 用来查看和修改用户密码与账户的时效信息。它读取和写入的是影子文件 /etc/shadow 里的相关字段，这些字段记录了密码什么时候改过、多久之后过期、过期后如何处理以及账户本身什么时候失效。系统登录时正是依据这些信息来决定是否要求用户改密码、是否拒绝登录。所以 chage 实际上是让管理员能够控制密码生命周期的工具，比如规定密码多久必须换一次、到期前提前多少天提醒、账户在某个日期自动停用等。

用的是 -l 时，chage 把指定账户的时效信息以易读的形式列出来，一行一个字段，包含上次修改密码的日期、密码过期日期、密码不活动日期、账户过期日期，以及最小修改间隔天数、最大有效天数、过期警告天数。这里有个重要限制要理解：chage 只报告影子文件里记录的内容，如果账户信息来自 LDAP 或其他外部认证源，或者 /etc/passwd 里的密码字段为空，这些情况不会体现在 chage 的输出里；它也不会帮你检查影子文件和 passwd 文件之间的不一致，那种检查要用 pwck 来做。另外，普通用户虽然也能用 -l，但只能查看自己的信息，查看他人或修改任何时效字段都需要管理员权限。

不带任何选项直接执行 chage 加用户名时，命令进入交互模式，逐项列出当前值让你修改。每一项把现有值放在方括号里显示，直接回车表示保留原值，输入新值则更新该项，依次走完密码最小年龄、最大年龄、上次修改日期、警告天数、不活动天数、账户过期日期这几项。这种方式适合想一次看清并调整多个字段的场合。

修改单个字段时用对应的选项。-d 设置密码上次修改的日期，有一个特别的用法：把它设成 0，会强制用户在下一次登录时必须修改密码，这是新建账户或重置密码后常用的手段。-m 设置两次修改密码之间最少间隔的天数，设为 0 表示随时可改。-M 设置密码最多有效的天数，超过就必须更换。-W 设置密码到期前多少天开始警告用户。-I 设置密码过期后再过多少天账户被锁定，传入 -1 表示不做这种限制。-E 设置账户本身的过期日期，到期后账户不可访问，传入 -1 或空字符串可以取消。这些日期参数有两种写法：YYYY-MM-DD 格式，或者从 1970 年 1 月 1 日起算的天数，都按 UTC 解释。

还有两个辅助选项值得知道。-i 让输出的日期采用 YYYY-MM-DD 这种标准格式，方便阅读和脚本处理。除常规选项外，还可以用 -R 在指定的 chroot 目录里操作另一套系统的影子文件，-P 在指定目录树下修改配置文件。需要提醒的是，设置时效时必须保证各字段之间逻辑合理，比如警告天数应小于密码有效天数，否则提醒机制就失去意义；改完最好用 -l 复查一遍结果。

## 常用选项

- `-l`：列出账户的密码与时效信息，包含最近修改日期、密码过期日期、不活动日期、账户过期日期以及最小间隔天数、最大有效天数、警告天数。长选项形式为 --list，普通用户可用它查看自己的信息。

- `-d LAST_DAY`：设置密码最近一次修改的日期，格式为 YYYY-MM-DD 或自 1970-01-01 起算的天数。把它设为 0 会强制用户在下次登录时修改密码；设为 -1 或空字符串则清除该值并取消改密要求。

- `-m MIN_DAYS`：设置两次密码修改之间最少要间隔的天数。设为 0 表示用户可以随时修改密码。

- `-M MAX_DAYS`：设置密码有效的最大天数。当上次修改日期加上这个天数已经早于当前日期时，用户必须先改密码才能使用账户。传入 -1 表示取消密码有效期检查。

- `-W WARN_DAYS`：设置密码到期前多少天开始警告用户，也就是警告期的天数，需配合最大有效天数使用才有意义。

- `-I INACTIVE`：设置密码过期后到账户被锁定之间的不活动天数。超过这个天数用户将无法登录，必须找管理员恢复。传入 -1 表示取消不活动限制。注意这是大写字母 I。

- `-E EXPIRE_DATE`：设置账户的过期日期，格式为 YYYY-MM-DD 或自 1970-01-01 起算的天数。到期后账户不可访问，传入 -1 或空字符串可以取消账户过期设置。

- `-i`：让输出的日期采用 YYYY-MM-DD 格式显示，便于阅读和脚本解析。注意这是小写字母 i，与上一条的大写 I 作用完全不同。

- `-R CHROOT_DIR`：在指定的 chroot 目录里应用修改并使用其中的配置文件，只支持绝对路径。

- `-P PREFIX_DIR`：在指定目录树下的根文件系统里修改配置文件，不执行 chroot，主要用于准备交叉编译目标。

- `-h`：显示帮助信息后退出。

## 常用用法示例

**查看账户的时效详情**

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
chage -l zhangsan | grep 'Minimum number'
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
chage -l zhangsan | grep -E 'Maximum number|Password expires'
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
chage -l zhangsan | grep 'warning before'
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
chage -l zhangsan | grep 'Password inactive'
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
chage -l lisi | grep 'Account expires'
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
chage -l lisi | grep 'Account expires'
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

每一项方括号里是当前值，直接回车保留，输入新值则修改。这种一步步确认的方式适合一次检查并调整多个字段，改完可用 -l 复查结果。注意交互式修改同样需要管理员权限，普通用户执行会被拒绝。
