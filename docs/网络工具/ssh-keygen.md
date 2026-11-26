# ssh-keygen

## 功能

生成查看转换与管理 SSH 密钥对

## 基本用法

```bash
ssh-keygen [-q] [-t 类型] [-b 位数] [-C 注释] [-f 文件] [-N 口令] [其他操作选项]
```

ssh-keygen 用来创建一对数学上相互关联的密钥，一个私钥必须妥善保存在本地，一个公钥可以安全地交给别人。生成时它会在终端上打印点阵进度，然后展示密钥的指纹和一幅由字符组成的随机图，最后把私钥和公钥分别写进两个文件。什么都不带直接运行时，它会依次询问保存位置与私钥口令，默认把 RSA 私钥存到 ~/.ssh/id_rsa，把对应的公钥存到 ~/.ssh/id_rsa.pub。如果 ~/.ssh 目录不存在，它会自动创建，但私钥文件的权限会设为只有自己可读写，公钥则可以被别人读取。

密钥类型通过 -t 指定，常用的是 rsa、ecdsa 和 ed25519。rsa 的兼容性最好，-b 可以指定 2048 或 4096 这样的位数；ecdsa 用椭圆曲线，-b 只能取曲线规定的 256、384、521 等有限值；ed25519 位数固定，不需要也不接受 -b 调整。注释用 -C 指定，它会被加在公钥文件的末尾，通常写成邮箱或用途说明，方便日后辨认这把钥匙属于谁、用在什么地方。想换掉默认的保存位置，用 -f 给出完整路径；想让生成过程不问口令，用 -N 后跟空字符串直接设定空口令，反过来也可以给私钥加一个口令，每次使用私钥时都要输入它，即使私钥文件被拿走也多一层保护。

密钥生成之后，日常操作主要围绕查看与转换展开。-l 读取密钥文件并显示指纹，加上 -v 会同时画出行随机图，方便人工肉眼比对两把钥匙是否一致；-E 可以切换指纹的哈希算法，常见的是默认的 SHA256 和兼容性更好的 MD5。-y 从私钥里推导出对应的公钥，在只有私钥文件时用它重建公钥。-e 把 OpenSSH 格式的公钥导出成 SECSH 格式，-i 则做相反的导入转换，在需要与某些非 OpenSSH 工具交换密钥时很有用。-q 让整个过程保持安静，只在脚本里需要静默生成时使用。

管理已知的远程主机密钥是它的另一项常见用途。每次连接一台新主机会把对方主机密钥记入 ~/.ssh/known_hosts，当远程主机重装系统后密钥发生变化，连接会给出警告，这时 -F 可以按主机名查找记录在哪一行，-R 可以把该主机的旧记录移除，移除之后原文件会被保留为 .old 备份。要修改已有私钥的口令，用 -p 指定私钥文件，再用 -P 给出旧口令、-N 给出新口令，整个过程不涉及重新生成密钥，公钥保持不变。

使用过程中有几个细节值得留意。私钥文件一旦丢失就无法恢复，只能重新生成一把并重新分发公钥；私钥的权限过于宽松会导致一些 SSH 实现拒绝使用它，因此不要把它改成所有人都可读。公钥文件的末尾注释可以自由修改而不影响密钥本身，但中间那段 base64 编码的密钥数据不能有任何改动，哪怕多一个空格也会让指纹改变。指纹是密钥的短小标识，比对指纹是确认两把公钥是否相同的可靠方式，而随机图只是给人看的辅助手段，安全性上以指纹为准。

## 常用选项

- `-t 类型`：指定要生成的密钥类型，可用 rsa、ecdsa、ecdsa-sk、ed25519、ed25519-sk 等。省略时的默认类型取决于 OpenSSH 版本，现代版本默认 ed25519，旧版本默认 rsa。

- `-b 位数`：指定密钥的位数，主要对 rsa 有效，常见取 2048 或 4096，位数越高越难被破解但生成和验证稍慢。对 ed25519 无效，因为它的位数是固定的。

- `-C 注释`：给密钥附加一段说明文字，写在公钥文件末尾。通常用邮箱或主机用途，方便在多把密钥中区分，注释不参与密钥运算，改动它不会影响指纹。

- `-f 文件`：指定密钥的保存路径，生成时会写入该文件以及同名加 .pub 后缀的公钥文件。省略时使用默认的 ~/.ssh/id_类型。

- `-N 口令`：直接设定新私钥的口令，脚本里常跟空字符串表示不设口令。交互式生成时这一项通过提示输入，写成选项可以避免停下来等待。

- `-P 旧口令`：指定已有的旧口令，主要用于 -p 修改口令或 -c 修改注释时验证身份。交互式操作会提示输入，给出该选项就能非交互执行。

- `-p`：修改已有私钥的口令，需要配合 -f 指定私钥文件，并用 -P 和 -N 给出旧口令与新口令。修改口令不会改变密钥本身，公钥保持不变。

- `-F 主机名`：在 known_hosts 文件中查找指定主机的密钥记录，会打印出匹配的主机名、算法和密钥内容以及所在行号。常用来确认某台主机的密钥是否被记录、记录在哪一行。

- `-R 主机名`：从 known_hosts 文件中删除指定主机的所有密钥记录。删除前会显示被移除记录的行号，原文件会被保留为同名的 .old 备份。

- `-l`：显示指定密钥文件的指纹，输出依次包含位数、指纹值、注释和密钥类型，默认使用 SHA256 哈希算法。

- `-v`：与 -l 配合显示密钥的随机图，用一幅字符画呈现指纹，方便人工快速比对两把公钥是否一致。

- `-E 算法`：指定指纹使用的哈希算法，常用 sha256 和 md5。旧系统或旧文档里的指纹多为 MD5 格式，比对时需要用它切换。

- `-y`：从私钥文件中读取并输出对应的公钥，输出为 OpenSSH 单行公钥格式。适用于私钥还在但公钥文件丢失的情况。

- `-e`：把 OpenSSH 格式的公钥导出为 SECSH 格式，输出以 BEGIN SSH2 PUBLIC KEY 开头的多行文本，供其他类型的 SSH 工具使用。

- `-i`：把 SECSH 格式的公钥转换回 OpenSSH 单行格式，是 -e 的逆操作，便于把外部工具提供的公钥导入到本机使用。

- `-q`：安静模式，生成密钥时不输出点阵进度、指纹和随机图。在脚本中批量生成密钥、不希望终端被无关信息打扰时使用。

## 常用用法示例

**交互式生成默认的 RSA 密钥对**

不带任何参数运行，按提示确认保存位置并设置口令，这里三次回车分别表示接受默认路径、输入空口令、再次确认空口令。

```bash
ssh-keygen -t rsa
```

输出：

```
Generating public/private rsa key pair.
Enter file in which to save the key (/home/user/.ssh/id_rsa): 
Created directory '/home/user/.ssh'.
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in /home/user/.ssh/id_rsa
Your public key has been saved in /home/user/.ssh/id_rsa.pub
The key fingerprint is:
SHA256:sk69gerWbXzjykFesc2dmNRX2PZimpoO61zBtPq3TvA user@localhost
The key's randomart image is:
+---[RSA 2048]----+
|               o.|
|             .. +|
|          o . ..o|
|         o B +oo.|
|      . S B =+o. |
|       B o +o    |
|     .+oB .oE    |
|    .+.o+O=..    |
|   oo .oB=++o.   |
+----[SHA256]-----+
```

输出分为几部分。identification saved 那一行是私钥路径，public key saved 那一行是公钥路径。fingerprint 一行里 SHA256 是哈希算法、冒号后面的一串字符是摘要值、user@localhost 是注释。随机图的边框标明算法 RSA 和位数 2048，底边标明指纹算法 SHA256，中间的字符画由指纹映射而来，只对肉眼比对有意义。

**指定类型位数注释和文件生成密钥**

把全部参数一次性写全，适合脚本里使用。-f 指定路径，-N 用空字符串表示不设口令，因此不会再询问任何问题。

```bash
ssh-keygen -t rsa -b 4096 -C "work@example.com" -f ~/.ssh/id_rsa_work -N ""
```

输出：

```
Generating public/private rsa key pair.
Your identification has been saved in /home/user/.ssh/id_rsa_work
Your public key has been saved in /home/user/.ssh/id_rsa_work.pub
The key fingerprint is:
SHA256:c8TQhY3H5k7mPzL9nV2xW1aB6dF4gR0sKjNuE7yQwIo work@example.com
The key's randomart image is:
+---[RSA 4096]----+
|        .+oo=.   |
|      .o o=X+o   |
|     o  o=*+=.   |
|    . .  +o+     |
|   .  .  S .     |
|  .  ...         |
| .    ..         |
|   .  ..         |
|    ..           |
+----[SHA256]-----+
```

这里 -b 4096 让 RSA 密钥长度提升到 4096 位，随机图边框中的 4096 也印证了这一点。注释 work@example.com 出现在指纹行末尾，并且会被写进公钥文件末尾。

**生成 ed25519 密钥**

ed25519 位数固定，不需要 -b，-C 仍可用来加注释，生成速度通常比 RSA 快很多。

```bash
ssh-keygen -t ed25519 -C "web@example.com" -f ~/.ssh/id_ed25519 -N ""
```

输出：

```
Generating public/private ed25519 key pair.
Your identification has been saved in /home/user/.ssh/id_ed25519
Your public key has been saved in /home/user/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:FBIYIkLO5IaU06It+dJdbDRHMVu33uOJ7nfZw2qdemc web@example.com
The key's randomart image is:
+--[ED25519 256]--+
|+++ .ooo=.. .    |
|O= o. o..= . .   |
|oBo  o oo   .    |
|= .   +.   . .   |
| + . o  S   . o  |
|. o .        o o |
| .          . = +|
|           . ..BE|
|           .+++oo|
+----[SHA256]-----+
```

随机图边框显示 ED25519 256，说明这是 256 位的 ed25519 密钥。因为没有指定 -b，即使加上 -b 参数也不会改变这个位数。

**查看公钥文件的内容**

公钥文件只有一行，由算法名、一长串 base64 编码的密钥数据和末尾注释三部分组成。

```bash
cat ~/.ssh/id_rsa.pub
```

输出：

```
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x demo@example.com
```

开头 ssh-rsa 是算法标识，中间那段可以安全复制给任何人，末尾 demo@example.com 是注释。复制公钥时应当整行复制，中间不要换行或插入空格。

**查看密钥指纹与随机图**

-l 显示指纹，-v 追加随机图，这是核对两把公钥是否一致的最常用方式。

```bash
ssh-keygen -lv -f ~/.ssh/id_rsa.pub
```

输出：

```
2048 SHA256:sk69gerWbXzjykFesc2dmNRX2PZimpoO61zBtPq3TvA demo@example.com (RSA)
+---[RSA 2048]----+
|               o.|
|             .. +|
|          o . ..o|
|         o B +oo.|
|      . S B =+o. |
|       B o +o    |
|     .+oB .oE    |
|    .+.o+O=..    |
|   oo .oB=++o.   |
+----[SHA256]-----+
```

第一行的四个字段依次是密钥位数 2048、SHA256 指纹、注释 demo@example.com 和密钥类型 RSA。随机图让指纹有了可视形态，把两台机器上的输出并排一看就能判断是否相同。

**从私钥导出公钥**

当公钥文件丢失而私钥还在时，用 -y 从私钥重新推导出公钥。

```bash
ssh-keygen -y -f ~/.ssh/id_rsa
```

输出：

```
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x
```

输出是标准 OpenSSH 单行公钥格式，与原公钥文件的区别只是末尾少了注释。要覆盖原公钥文件，可以用重定向把输出写回 ~/.ssh/id_rsa.pub。

**修改已有私钥的口令**

-p 配合 -f 指定私钥，-P 给出旧口令，-N 给出新口令，密钥本身不变。

```bash
ssh-keygen -p -f ~/.ssh/id_rsa -P "oldpass" -N "newpass"
```

输出：

```
Key has comment 'demo@example.com'
Your identification has been saved with the new passphrase.
```

第一行回显密钥的注释，第二行确认口令已经更新。因为公钥没有变化，已经安装到远端的公钥无需重新分发，以后使用私钥时改用新口令即可。

**导出与导入 SECSH 格式公钥**

-e 把公钥转成 SECSH 多行格式，-i 把它转回 OpenSSH 单行格式。

```bash
ssh-keygen -e -f ~/.ssh/id_rsa.pub
ssh-keygen -i -f key_secsh.pub
```

输出：

```
---- BEGIN SSH2 PUBLIC KEY ----
Comment: "2048-bit RSA, converted by user@host from OpenSSH"
AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x
---- END SSH2 PUBLIC KEY ----
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x
```

前半段是导出结果，以 BEGIN 与 END 两行包裹，注释单独占一行；后半段是导入结果，重新变成以 ssh-rsa 开头的单行。两次转换不改变密钥数据本身，用 -l 检查会得到相同的指纹。

**查找 known_hosts 中的主机密钥**

-F 按主机名检索已知主机文件，输出中带 # 的一行说明命中位置。

```bash
ssh-keygen -F example.com
```

输出：

```
# Host example.com found: line 1 
example.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGk9xQ2vB7nLp0WtYzR4sM8cJ1dH6fU3aKq9eZ5nR7 example.com
```

第一行指出记录在 known_hosts 的第 1 行，第二行是完整记录，字段依次为主机名、算法 ed25519 和公钥数据。如果主机用了非默认端口，检索时方括号形式如 [example.com]:2222。

**移除 known_hosts 中的旧主机密钥**

远程主机重装后密钥变化，先用 -R 清掉旧记录，下次连接会重新登记新密钥。

```bash
ssh-keygen -R example.com
```

输出：

```
# Host example.com found: line 1
/home/user/.ssh/known_hosts updated.
Original contents retained as /home/user/.ssh/known_hosts.old
```

第一行说明被删记录的位置，第二行确认文件已更新，第三行说明原内容被保留在 .old 备份里。如果担心误删，可以先查看备份文件再决定是否恢复。
