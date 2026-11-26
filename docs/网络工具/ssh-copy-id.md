# ssh-copy-id

## 功能

把本地公钥安装到远程主机实现免密登录

## 基本用法

```bash
ssh-copy-id [-i 公钥文件] [-p 端口] [-o ssh选项] [用户@]主机名
```

ssh-copy-id 做的事情可以用一句话概括：把本机的公钥送到远程主机，追加进那个账户的授权密钥列表。它先在本机查找公钥，默认自动挑选 ~/.ssh 目录下最近修改过的 id*.pub 文件并排除证书公钥，然后用账号密码登录远程主机，把公钥内容接到远程用户家目录下的 .ssh/authorized_keys 文件末尾。如果远程的 .ssh 目录或授权文件不存在，脚本会创建它们并设置合适的权限。整个过程只搬运公钥，私钥始终留在本机，不会上传到任何地方。

要安装指定的公钥，用 -i 给出公钥文件路径。当远程主机的 SSH 服务不在默认端口上，用 -p 指定端口号，脚本会把端口传给内部的登录过程。需要给登录过程附加额外设置时用 -o，比如缩短连接超时、临时放宽主机密钥检查、指定跳转机，这些选项原本是 SSH 客户端认识的写法，这里原样转交。要登录的用户和主机名写在最后，省略用户名时脚本使用本机当前用户名。

脚本在复制之前会先登录一次，检查哪些公钥已经安装过，避免重复写入相同的行。如果确定要无条件写入，可以用 -f 跳过这一步检查。只想知道会发生什么而不真正改动远程文件时，用 -n 预演，它会列出本来要添加的公钥而不执行复制。某些远程主机只允许 sftp 不允许执行命令，这时 -s 让脚本改用 sftp 的方式放置授权文件。较新的版本还可以用 -t 指定远程授权文件的路径，用 -F 指定要使用的 SSH 配置文件。

安装完成后，脚本会打印成功添加了多少把钥匙，并提示你用相应的用户名和主机名登录一次做验证。此时再用密码登录就不再需要，因为远程主机已经认得你的公钥，本地私钥会对登录请求签名，远程用授权文件里的公钥验证签名即可。如果登录时仍然要求密码，先确认用的私钥与刚安装的公钥确实是一对，再确认远程用户的家目录、.ssh 目录和 authorized_keys 文件的权限没有被设置得过于宽松，权限过宽时一些 SSH 服务会直接忽略授权文件。

## 常用选项

- `-i 公钥文件`：指定要安装的公钥文件，省略时脚本会自动挑选家目录下 ~/.ssh 中最近修改过的 id*.pub 文件，并排除证书类型的公钥。用其他类型或自定路径的密钥时必须给出这个选项，脚本会根据公钥路径推断对应的私钥位置。

- `-p 端口`：指定远程主机 SSH 服务的端口，用于服务跑在非默认端口的场景。该端口会被传给内部的登录过程，提示信息里也会带上。

- `-f`：强制模式，跳过检查远程是否已有相同公钥的步骤，直接把公钥写入授权文件。适合明确知道要重装、或者远程账户不允许执行检查命令的情况，但可能产生重复的条目。

- `-n`：预演模式，只列出本来要安装的公钥，不真正修改远程文件。用于在正式安装前确认选中的公钥是否正确。

- `-s`：使用 sftp 方式安装，而不是在远程执行命令。适用于远程账户只允许 sftp 的环境。

- `-o ssh选项`：把一个 SSH 客户端选项原样传给内部的登录过程，可以重复多次。常见的有 ConnectTimeout、StrictHostKeyChecking、ProxyJump 等。

- `-F 配置文件`：指定要使用的 SSH 客户端配置文件，里面可以定义主机别名、端口、用户等设置。

- `-t 目标路径`：指定远程主机上授权密钥文件的路径，省略时为目标用户家目录下的 .ssh/authorized_keys。远程 SSH 服务使用非标准配置时需要它。

- `-h`：打印简短的帮助信息并退出，列出该脚本支持的选项。-? 与它等效。

## 常用用法示例

**安装默认公钥到远程主机**

最简单也是最常见的用法，把 ~/.ssh/id_rsa.pub 安装到远程账户，中途会要求输入一次该账户的密码。

```bash
ssh-copy-id user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh 'user@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

开头的三行 INFO 依次说明选取的公钥文件、正在登录检查已有密钥、有多少把钥匙待安装。password 一行是远程主机在索要账户密码，仅此一次。Number of key(s) added: 1 表示成功添加了一把公钥。最后的提示告诉你可以用给出的命令登录验证，并检查授权文件里是否只有你期望的公钥。

**安装指定的公钥文件**

当默认公钥不是想用的那把，或者密钥放在非标准路径时，用 -i 明确指定。

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh -i /home/user/.ssh/id_ed25519 'user@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

Source of key(s) 一行反映了 -i 指定的路径。最后的登录提示里带上了 -i 和私钥路径，提醒以后验证时要使用这把私钥；若这把私钥放在默认位置，直接登录即可。

**连接到非默认端口的 SSH 服务**

远程 SSH 服务监听在 2222 端口时，用 -p 指定，否则脚本会连默认端口而失败。

```bash
ssh-copy-id -p 2222 user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh -p 2222 'user@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

最后的提示命令里出现了 -p 2222，说明端口信息被正确传递，以后登录也要带上同样的端口。

**传递额外的 SSH 选项**

用 -o 可以把客户端选项交给登录过程，这里限制连接超时并临时跳过主机密钥确认。

```bash
ssh-copy-id -o ConnectTimeout=10 -o StrictHostKeyChecking=no user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no 'user@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

-o 可以重复多次，每个后面跟一个选项。StrictHostKeyChecking=no 会跳过主机身份确认，只适合一次性自动化场景，日常使用不建议长期关闭，以免失去对中间人攻击的防护。

**强制安装公钥**

-f 跳过已有的公钥检查，直接追加写入，适合远程账户权限受限、无法执行检查命令的情况。

```bash
ssh-copy-id -f -i ~/.ssh/id_rsa.pub user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
user@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh 'user@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

与常规流程相比，这里少了 attempting to log in 那一行检查信息，说明脚本没有事先比对已有密钥。副作用是远程授权文件里可能出现完全相同的两行，虽然不影响登录，但会让文件变得杂乱。

**预演安装过程**

-n 只展示将要安装的内容，不改动远程主机，适合正式执行前做确认。

```bash
ssh-copy-id -n -i ~/.ssh/id_ed25519.pub user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10's password: 
=-=-=-=-=-=-=-=
Would have added the following key(s):

ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGk9xQ2vB7nLp0WtYzR4sM8cJ1dH6fU3aKq9eZ5nR7 user@host
=-=-=-=-=-=-=-=
```

Would have added the following key(s) 下面列出的就是将被追加的公钥全文，两段等号之间是预演输出的边界。远端文件没有被修改，可以把这里的公钥内容与本地文件核对，确认无误后再去掉 -n 正式执行。

**在只允许 sftp 的主机上安装**

远程账户被限制为只能使用 sftp 时，-s 让脚本改用 sftp 协议放置授权文件。

```bash
ssh-copy-id -s user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "sftp 'user@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

最后的提示命令变成了 sftp 而不是 ssh，反映这次安装走的是 sftp 通道。这种方式不依赖远程执行 shell 命令，适合受限制的账户。

**查看远程已安装的授权密钥**

安装后登录远程主机，查看授权文件确认公钥确实被写进去了。

```bash
ssh user@192.168.1.10 'cat ~/.ssh/authorized_keys'
```

输出：

```
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x demo@example.com
```

文件里一行就是一把被授权的公钥，字段依次为算法标识、密钥数据和注释。这里的注释 demo@example.com 应当与本地公钥文件末尾一致，若发现多余的公钥，应手动删除对应行以免带来安全隐患。

**验证免密登录**

安装成功后重新登录一次，远程直接返回命令结果而不再询问密码，说明公钥认证生效。

```bash
ssh user@192.168.1.10 'hostname; whoami'
```

输出：

```
web-server-01
user
```

第一行是远程主机名，第二行是登录后的用户名。整个过程中没有出现 password 提示，证明免密登录配置成功。如果仍然提示输入密码，多半是本地使用的私钥与安装的公钥不是一对，或者远程授权文件权限过宽被 SSH 服务忽略。

**为不同用户安装公钥**

把公钥安装到远程的另一个账户，例如管理员账户，只需在目标位置换一个用户名。

```bash
ssh-copy-id -i ~/.ssh/id_rsa.pub admin@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
admin@192.168.1.10's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh 'admin@192.168.1.10'"
and check to make sure that only the key(s) you wanted were added.
```

公钥被写入的是 admin 用户家目录下的授权文件，因此只对 admin 这个账户生效。用其他账户登录时仍需各自的授权配置，密码提示中的用户名也随之变成了 admin。
