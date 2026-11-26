# gpasswd

## 功能

管理 /etc/group 与 /etc/gshadow 中的组密码与成员

## 基本用法

```bash
gpasswd [选项] 组名
```

gpasswd 用来维护一个组的相关信息，包括谁是普通成员、谁是管理员、以及这个组有没有密码。每个组都可以有成员、管理员和密码这三项内容，命令直接改动系统中保存组信息的两个文件，因此改动会立即反映到整个系统上。

最常用的操作是增删成员。加上 -a 再给出用户名，就把这个人加入指定的组；加上 -d 再给出用户名，就把他从组里移除。这两个操作只影响目标组，不会动用户的主组，也不会改变他加入的其他组。想一次性把组成员整体换成一份新的名单，可以用 -M，后面给出以逗号分隔的用户列表。这个做法会把原有的成员全部替换掉，没写进列表的人都会退出该组，因此在使用前要确认名单完整。

管理员是另一类角色。用 -A 可以指定一个或多个组管理员，他们虽然不是系统管理员，却有权对这个组的成员进行增删，也就是说，被指定的用户以后可以自己用 -a 和 -d 管理这个组，不必每次都找 root。这在小组协作中很实用，把管理权下放给组长，既方便又不用给出过高的系统权限。

组密码是这项工具的传统功能。不带任何选项、只给出组名运行时，命令会提示输入并确认新密码，为这个组设置口令。设置了密码之后，组的成员用 newgrp 切换到这个组时不需要再输入口令，而非成员则需要提供正确密码才能加入。这样一来，临时需要某个组权限的人，只要知道密码就能切换过去。不过组密码本身存在天然的弱点，因为知道密码的人不止一个，口令一旦扩散就难以收回，所以现代系统里更多是直接把用户加入组，而不是依赖组密码。

-R 用来限制组的访问，执行后组密码字段会被设为不可用的标记，只有组成员才有机会用 newgrp 切换到这个组。-r 则是彻底移除组密码，让密码字段变空，效果同样是只允许成员加入。两者的语义有细微区别，但共同点都是收紧通过口令加入组这条路。设置或解除这些保护通常需要 root 权限，普通用户只有在被指定为组管理员时，才能对成员名册做有限的改动。

命令只处理保存在本机的那两个组文件，对于来自网络目录服务的组无能为力。遇到这种情况，需要到相应的目录服务服务器上去改。改动完成后，通常用查看组信息的手段确认结果，比如在组记录里检查成员列表有没有更新，或者在组的安全记录里看密码字段变成了什么。还有一点要留意，除了 -A 和 -M 可以配合使用之外，其余选项一般不能混在一条命令里同时执行。

## 常用选项

- `-a`：把指定用户加入目标组。后面跟一个用户名，执行后该用户会出现在这个组的成员列表里，属于附加组性质，不影响他在账户记录中定义的主组。

- `-d`：把指定用户从目标组移除。后面跟一个用户名，执行后该用户不再属于这个组，也不会再通过这个组获得相应的权限。

- `-M`：一次性设置组的完整成员列表。后面是以逗号分隔的用户名列表，执行后原有成员会被这份列表整体替换，没有列出来的用户都会退出该组。

- `-A`：设置组管理员列表。后面是以逗号分隔的用户名列表，被指定的用户可以在不需要 root 权限的情况下，用添加和删除成员的选项管理这个组。

- `-r`：移除组的密码。执行后密码字段变为空，只有该组的成员才能用切换组的命令加入，非成员无法再通过提供口令的方式进入。

- `-R`：限制对组的访问。执行后组密码字段被设成不可用标记，从而收紧通过口令加入组的途径，成员身份成为使用这个组的主要依据。

- `-h`：显示帮助信息并退出。帮助内容会列出各个选项的写法和简要作用，并说明哪些选项不能组合使用。

- `-Q`：在指定的目录下应用改动，并使用该目录中的配置文件。后面给出的是根目录路径，只接受绝对路径，适用于在切换了根目录的环境中维护组信息。

## 常用用法示例

**把用户加入组**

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
charlie@host:~$ gpasswd -a david developers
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
  -r, --delete-password         remove the GROUP's password
  -R, --restrict                restrict access to GROUP to its members
  -M, --members USER,...        set the list of members of GROUP
  -A, --administrators ADMIN,...set the list of administrators for GROUP
Except for the -A and -M options, the options cannot be combined.
```

前面逐行列出各个选项的短写法、长写法和作用，最后一行特别说明，除了 -A 和 -M 可以一起使用之外，其他选项不能在同一条命令里组合。不同版本显示的具体文字可能略有出入，实际内容以本机输出为准。
