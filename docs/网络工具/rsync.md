# rsync

## 功能

本地与远程之间高效增量同步文件和目录

## 基本用法

```bash
rsync [选项] 源... 目标
rsync [选项] [user@]host:源... 目标
rsync [选项] 源... [user@]host:目标
```

rsync 是一个用于文件同步和复制的工具，最出名的能力是增量传输：它先比较两端文件的大小和修改时间，只有确实不同的文件才会被传输；对于内容只有小部分改动的大文件，它还能把差异部分拆出来只传改动块，而不是重传整个文件。因此首次同步之后再做同步，往往只花很少的时间和带宽，非常适合定时备份、镜像站点和目录镜像。

源和目标的写法都很灵活。本地路径直接写即可；远程路径用 `[user@]host:路径` 的单冒号形式，表示通过远程 shell（通常是 ssh）连接并在两端各启动一个 rsync 进程来协作；也可以用 `host::模块` 的双冒号形式或 rsync:// URL 直接连接 rsync 守护进程，后者由服务端的模块配置决定可访问范围。这意味着 rsync 既能做本地复制，也能把本地推到远端、从远端拉到本地，但不支持在两个不同的远程主机之间直接同步。远程同步时两端都必须安装 rsync，底层传输默认走 ssh，也可以用 -e 指定其他远程 shell 程序。

理解尾斜杠是正确使用 rsync 的关键。源路径写成 `src/`，表示复制目录里面的内容；写成 `src`，表示复制这个目录本身。例如 `rsync -a src/ dest` 会把 src 里的内容直接放到 dest 下面，而 `rsync -a src dest` 会在 dest 下面创建一个 src 目录再把内容放进去。目标路径加不加斜杠通常没有区别，但源路径的斜杠会改变结果目录结构，做镜像时务必先想清楚。

默认 rsync 是安静的，加上 -v 才会列出传输了哪些文件，加上 --progress 还能看到每个文件的实时进度。-a 归档模式是最常用的开关，它一次性打开递归复制并保留符号链接、权限、修改时间、属组和属主、设备与特殊文件，等于 -rlptgoD；但它并不包含硬链接 -H、ACL -A、扩展属性 -X，需要时得单独加。同步前强烈建议先用 -n 预演一遍，加上 -v 看清楚到底会传哪些文件、会删哪些文件，确认无误后再去掉 -n 真正执行。

删除类选项要格外谨慎。--delete 会让目标端删除源端已经不存在的文件，从而让两端严格一致，这是镜像场景的强大功能，但一旦源路径写错或源端刚好缺了文件，就会造成目标端数据丢失。正确做法是先用 -n --delete 预演，确认删除列表符合预期，必要时配合 --exclude 保护重要目录。类似地，--exclude 和 --include 可以按模式过滤文件，规则按出现顺序匹配，先匹配的规则生效，因此通常把 include 写在 exclude 前面。

## 常用选项

- `-a, --archive`：归档模式，等价于 -rlptgoD，即递归复制并保留符号链接、权限、修改时间、属组、属主、设备文件和特殊文件。它不包含 -H、-A、-X，需要保留硬链接、ACL 或扩展属性时要另外加上。注意使用 --files-from 时 -a 不再隐含 -r。

- `-v, --verbose`：增加输出详细程度。默认 rsync 静默；-v 显示传输的文件列表和简要统计，-vv 还会列出被跳过的文件，更多 v 主要用于调试。

- `-z, --compress`：在传输过程中压缩文件数据。配合 -a 使用非常常见，对文本和日志效果好，对已经压缩过的图片、压缩包收益很小。

- `-r, --recursive`：递归复制目录，把目录及子目录、文件一并同步。

- `-l, --links`：把符号链接复制为符号链接，而不是复制其指向的文件内容。

- `-p, --perms`：保留文件权限位。做镜像时需要目标端权限与源端一致。

- `-t, --times`：保留修改时间。这个选项很重要，因为 rsync 判断文件是否需要更新默认依赖大小和修改时间，不用它的话增量优化会失效，每次都要重新传输。

- `-g, --group`：保留文件所属组。

- `-o, --owner`：保留文件所有者，通常要求接收端以超级用户运行，普通用户使用时会忽略属主信息。

- `-D`：等价于同时启用 --devices 和 --specials，分别保留字符/块设备文件和特殊文件（如命名套接字、FIFO），一般也需要相应权限。

- `-H, --hard-links`：保留硬链接关系，让目标端原本互为硬链接的文件仍然共享同一个 inode。不在 -a 的范围内，需要时单独加。

- `-A, --acls`：保留 ACL，并隐含启用 --perms。文件系统和目标端必须支持 ACL 才能完整保留。

- `-X, --xattrs`：保留扩展属性，例如 SELinux 标签、capabilities 等。同样需要两端文件系统支持。

- `--delete`：删除目标目录中源端已经不存在的文件，使两端严格一致。功能强大但风险高，务必先用 -n --delete 预演，确认删除列表符合预期；它还有 --delete-before、--delete-during、--delete-delay、--delete-after 等变体控制删除时机。

- `--exclude=PATTERN`：排除匹配指定模式的文件或目录，使其不参与同步。可多次使用，模式支持通配符；规则按出现顺序匹配，先匹配者生效。

- `--include=PATTERN`：不排除匹配指定模式的文件，通常用来覆盖后面的 --exclude 规则，例如先 include 某个子目录再 exclude 整个目录。

- `-n, --dry-run`：预演模式，只显示会执行什么操作而不做任何实际更改。上线前用它配合 -v 确认文件列表和删除列表是最稳妥的习惯。

- `--checksum, -c`：改用校验和来判断文件是否需要传输，而不是默认的大小加修改时间。对大小相同但内容不同的文件更准确，代价是两端都要读取整个文件计算校验和，磁盘 I/O 会明显增加。它与传输完成后 rsync 自动做的整文件校验不是一回事。

- `--partial`：传输中断时保留已传完的部分文件，而不是删掉临时文件。下次同步可以从中断处继续，配合大文件尤其有用。

- `-P`：等价于 `--partial --progress`，既保留部分传输文件又显示进度，是断点续传场景的常用写法。

- `--bwlimit=RATE`：限制 socket 的 I/O 带宽，用于避免同步占满网络，例如在业务高峰期为其他服务让路。

- `--progress`：显示每个文件的传输进度，包括已传字节、百分比、速率、剩余时间和传输序号信息。

- `-e, --rsh=COMMAND`：指定使用的远程 shell 程序，默认是 ssh。远程 sshd 不在默认端口时可以写成 -e 'ssh -p 2222'，也可能用于指定其他传输程序。

- `-q, --quiet`：抑制非错误消息，适合 cron 等安静运行的场景；但与 -v 冲突。

- `-u, --update`：如果接收端的文件比源文件更新，则跳过不覆盖，避免把新文件改回旧版本。

- `-b, --backup`：覆盖或删除目标端已有文件前先做备份，备份名由 --suffix 指定（默认 ~），也可用 --backup-dir 指定单独目录。

- `-R, --relative`：使用命令行中给出的完整相对路径，在目标端保留中间的目录结构，而不是只同步最后的文件名。

- `-W, --whole-file`：整文件复制，不使用增量传输算法。在本地磁盘之间复制时 rsync 默认就整文件复制，因为比较块的开销反而更大。

- `-x, --one-file-system`：不跨越文件系统边界，避免把挂载进来的其他分区一起同步进去。

- `-h, --human-readable`：以人类可读的格式输出数字，例如 K、M、G。注意单独使用 -h 时 rsync 显示帮助，只有与其他选项合用时才表示人类可读。

- `--stats`：输出详细的传输统计信息，包括文件数量、总字节数和各类文件计数，便于事后核对。

- `-i, --itemize-changes`：用简洁的编码逐行显示每个文件的变化类型，适合精确了解哪些属性被更新。

- `-f, --filter=RULE`：指定过滤规则，比 exclude/include 更通用，可以对不同方向的文件设置不同规则。

- `--files-from=FILE`：从指定文件读取要同步的文件列表，配合 -r 或 -a 使用；此时 -a 不隐含递归，需要显式加 -r。

- `--existing`：只更新目标端已经存在的文件，不创建接收端不存在的新文件。

- `--ignore-existing`：跳过目标端已有的文件，只传新文件。

- `--size-only`：只按文件大小判断是否更新，忽略修改时间。适合时间戳不可靠但大小可信的场景。

- `--ignore-times`：不依赖大小和时间检查，把所有文件都重新传输，用于强制刷新。

- `--exclude-from=FILE`：从文件读取排除规则列表，规则较多时比写多个 --exclude 更清晰。

- `--include-from=FILE`：从文件读取包含规则列表，与 --exclude-from 搭配使用。

- `--max-size=SIZE` / `--min-size=SIZE`：只传输不超过或不小于指定大小的文件，用于按体积筛选。

- `--backup-dir=DIR`：把备份文件放到指定目录，常配合 --delete 使用，以便恢复被误删的文件。

- `--suffix=SUFFIX`：指定备份文件的后缀，默认是一个波浪号。

- `--port=PORT`：连接 rsync 守护进程时指定端口，默认 873。

- `--password-file=FILE`：从文件读取守护进程的认证密码，便于脚本中免交互认证；该文件权限应设为 600。

- `--list-only`：只列出源端文件而不传输。只给一个源参数且不给目标时，rsync 默认也会列出文件。

- `-m, --prune-empty-dirs`：过滤后删除目标端的空目录，避免留下大量空目录。

- `-B, --block-size=SIZE`：指定增量校验使用的块大小，通常不用调整，特殊场景才需要。

- `--numeric-ids`：传输属主和属组时用数字 ID 而不是名称映射，适合两端用户名不一致的环境。

- `--omit-dir-times`：不保留目录的修改时间，可避免每次同步都更新目标端所有目录时间戳。

## 常用用法示例

**把本地目录同步到远程主机并查看进度**

最经典的用法，用 -a 保留属性、-v 列出文件、-z 压缩传输、--progress 显示进度。

```bash
rsync -avz --progress project/ alice@192.168.1.10:/home/alice/project/
```

输出：

```
sending incremental file list
project/
project/main.c
          2,048 100%    2.00MB/s    0:00:00 (xfr#1, to-chk=2/4)
project/README.md
            532 100%  519.53KB/s    0:00:00 (xfr#2, to-chk=1/4)
project/src/util.c
         15,360 100%    3.66MB/s    0:00:00 (xfr#3, to-chk=0/4)

sent 3,418,432 bytes  received 78 bytes  1.37Mbytes/sec
total size is 3,414,300  speedup is 1.00
```

逐字段解释：`sending incremental file list` 表示开始发送需要同步的文件清单；接下来几行是文件列表，包含目录本身和三个文件；每个文件下面的进度行依次是已传输字节数（如 2,048）、完成百分比、当前速率、预计剩余时间，括号里 xfr#1 是本次会话中的传输序号，to-chk=2/4 表示还有 2 个文件待检查、总共 4 个对象。`sent 3,418,432 bytes` 是实际发出的字节数（含协议开销），`received 78 bytes` 是从对端收到的字节数，`1.37Mbytes/sec` 是综合两者算出的平均速率。`total size is 3,414,300` 是同步文件的总大小，`speedup is 1.00` 是加速比，等于总大小除以实际传输总量；这里接近 1 说明压缩没有带来收益（这些文件本来就小或不可压缩），若传大文本文件该值会明显大于 1。

**从远程主机拉取文件到本地**

把远程写在源位置即可下载，用法与上传对称。

```bash
rsync -avz alice@192.168.1.10:/var/log/app.log ./backup/
```

输出：

```
receiving incremental file list
app.log

sent 43 bytes  received 1,024,008 bytes  204.81Kbytes/sec
total size is 1,023,744  speedup is 1.00
```

`receiving incremental file list` 表明本机是接收方；`sent 43 bytes` 只是一些协议控制信息，`received 1,024,008 bytes` 才是真正收到的文件数据。目录 ./backup/ 必须已经存在，否则 rsync 会报错。

**先预演再真正同步**

用 -n 看清楚会做什么，确认无误后再执行，这是最安全的工作习惯。

```bash
rsync -avn --delete project/ alice@host:/home/alice/project/
```

输出（节选）：

```
sending incremental file list
deleting obsolete.tmp
main.c

sent 128 bytes  received 24 bytes  304.00 bytes/sec
total size is 15,360  speedup is 101.06
```

`deleting obsolete.tmp` 就是预演告诉你会被删除的文件，`main.c` 是会被传输的文件。此时磁盘并未真正改变，确认这个删除列表可接受后再去掉 -n 执行。

**用 --delete 做严格镜像**

--delete 让目标端与源端完全一致，源端没有的文件会被删掉。

```bash
rsync -avz --delete /data/www/ alice@backup:/data/www/
```

警告：--delete 是破坏性操作，一旦源路径写错或源端数据不完整，目标端文件会被不可逆地删除。永远先用 -n --delete 预演；对重要数据可以配合 --backup --backup-dir=/backup 把被删文件先备份下来。

**理解尾斜杠带来的目录结构差异**

源路径末尾有没有斜杠，决定了复制的是目录内容还是目录本身。

```bash
rsync -av src/ dest/    # 把 src 里的内容放到 dest 下面
rsync -av src  dest/    # 在 dest 下面创建 src 目录，再把内容放进去
```

第一条执行后 dest 下直接是 src 里的文件；第二条执行后是 dest/src/文件。做备份时两者选出的结构不同，恢复路径也随之不同，务必按需要选择。目标路径的尾斜杠一般不改变语义，但保持书写一致可以减少误解。

**排除不需要同步的文件**

用 --exclude 按模式过滤，可以多次指定，支持通配符。

```bash
rsync -avz --exclude='*.log' --exclude='tmp/' project/ alice@host:/home/alice/project/
```

输出（节选）：

```
sending incremental file list
./
main.c
README.md
```

所有 .log 文件和 tmp 目录及其内容都被跳过。若只是想排除 git 仓库的元数据，可以写 --exclude='.git/'；排除规则较多时改用 --exclude-from=文件 更清晰。

**用 include 覆盖 exclude 精确控制**

规则按顺序匹配、先匹配者生效，所以 include 要写在 exclude 前面。

```bash
rsync -avz --include='*/' --include='*.conf' --exclude='*' /etc/app/ alice@host:/backup/app/
```

这里先 include 所有目录以允许递归进入，再 include 所有 .conf 文件，最后用 --exclude='*' 排除其余一切。如果顺序写反，--exclude='*' 会先把所有东西排除掉，include 就永远不会有匹配机会。

**保留硬链接、ACL 和扩展属性**

-a 不包含 -H、-A、-X，完整备份时要单独加上。

```bash
rsync -aHAXz source/ alice@host:/backup/source/
```

-H 保留硬链接关系，-A 保留 ACL 并隐含保留权限，-X 保留扩展属性如 SELinux 标签。这些选项要求两端文件系统和服务端配置都支持相应特性，否则可能被忽略或报错；普通文件同步通常不需要，用在系统级备份中才常见。

**限速同步避免占满带宽**

用 --bwlimit 限制传输速率，单位是 KB/s。

```bash
rsync -avz --bwlimit=1024 bigfile.iso alice@host:/data/
```

这里把速率限制在约 1 MB/s，适合在业务高峰期为其他服务让路。配合 --progress 可以看到速率确实被压在限制附近。

**用 --checksum 精确判断文件差异**

当两端文件大小和修改时间碰巧相同但内容不同时，用 -c 改用校验和判断。

```bash
rsync -avzc project/ alice@host:/home/alice/project/
```

-c 会让两端读取整个文件计算校验和，对大文件和大目录会显著增加磁盘 I/O，只在确实怀疑时间戳不可信时使用。它改变的是"是否需要传输"的判断方式，与 rsync 传输完成后自动做的完整性校验是两回事。

**断点续传保留部分传输文件**

用 -P 同时获得部分文件保留和进度显示，适合传输容易中断的大文件。

```bash
rsync -avz -P large-dump.sql alice@host:/data/
```

输出（节选）：

```
large-dump.sql
     45,891,072  45%   12.30MB/s    0:01:42

sent 45,895,116 bytes  received 31 bytes  12.29Mbytes/sec
```

中途按 Ctrl+C 中断后，目标端会保留已传的部分文件而不是删除它；下次执行同样的命令，rsync 会从断点继续，而不是从头再传。若想中断后完全重传，不要用 -P 或 --partial。

**指定非默认 SSH 端口进行远程同步**

用 -e 给 ssh 传端口参数，远程同步即可走自定义端口。

```bash
rsync -avz -e 'ssh -p 2222' project/ alice@192.168.1.10:/home/alice/project/
```

-e 后面的命令要用引号包住，这样 -p 2222 作为参数传给 ssh 而不是被 rsync 解释。若配置了 ~/.ssh/config 别名，也可以直接 rsync -avz project/ alias:/path/ 而省去 -e。

**同步到 rsync 守护进程模块**

目标用双冒号加模块名时，rsync 直接连守护进程而不是走 ssh。

```bash
rsync -avz /data/www/ alice@backup.example.com::www/
```

双冒号形式对应服务端配置的模块，可访问的路径和权限由服务端 rsyncd.conf 决定，默认端口 873，需要时用 --port 修改。若守护进程设了密码，可用 --password-file 指定密码文件以实现免交互。

**只同步更新过的文件**

用 -u 保护目标端较新的文件不被旧版本覆盖，用 --existing 只更新已有文件。

```bash
rsync -avzu project/ alice@host:/home/alice/project/
rsync -avz --existing newfiles/ alice@host:/home/alice/project/
```

第一条中目标端比源端新的文件会被跳过；第二条只更新目标端已经存在的文件，不会创建新文件。两者都适合双向编辑后谨慎回写的场景。

**列出远程文件而不传输**

只给一个源参数时 rsync 默认列出文件，也可用 --list-only 明确表示。

```bash
rsync --list-only alice@host:/var/log/
```

输出：

```
drwxr-xr-x          4,096 2026/11/22 10:30:12 .
-rw-r--r--        142,000 2026/11/21 23:59:01 access.log
-rw-r--r--         38,120 2026/11/22 09:15:44 error.log
```

每行依次是权限、大小、修改时间和文件名。这可以在真正同步前先确认远端有哪些文件，避免误操作。

**备份被 --delete 删除的文件**

用 --backup 加 --backup-dir 把即将被删或覆盖的文件存到单独目录。

```bash
rsync -avz --delete --backup --backup-dir=/backup/2026-11-22 --suffix=.bak \
    /data/www/ alice@host:/data/www/
```

目标端被删的文件会以 .bak 后缀移到 /backup/2026-11-22 下，按日期分目录保留便于回滚。这是给 --delete 加的一道安全网，重要数据同步建议采用。

**输出详细统计便于核对**

用 --stats 查看传输的文件数和字节数，适合写入日志做审计。

```bash
rsync -avz --stats project/ alice@host:/home/alice/project/
```

输出（节选）：

```
Number of files: 4 (reg: 3, dir: 1)
Number of created files: 0
Total file size: 17,940 bytes
Total transferred file size: 15,940 bytes
Literal data: 15,940 bytes
Matched data: 0 bytes
```

这里 Total file size 是同步范围内文件的总大小，Total transferred file size 是实际传输的文件数据大小，Matched data 表示通过增量算法在本地匹配上、无需传输的部分。若增量生效，Matched data 会明显大于零。
