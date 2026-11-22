# mount

## 功能

把文件系统挂载到目录树中的指定挂载点

## 基本用法

```bash
mount [-t 类型] [-o 选项...] 设备 挂载点
mount [-a] [-t 类型] [-o 选项...]
mount [选项] 设备 挂载点
```

mount 的作用是把一个文件系统接到当前目录树的某个目录上，这个目录称为挂载点。文件系统通常来自一块磁盘分区、一个回环文件、一个网络共享或者内存文件系统，挂载之后你从挂载点往下访问到的就是这个文件系统里的内容，而挂载点目录原有的内容在挂载期间会被暂时遮蔽。比如把第二块硬盘的分区挂到 /mnt/data，之后所有读写 /mnt/data 的操作实际上都发生在这块硬盘上。最典型的调用形式就是给出"设备"和"挂载点"两个参数，设备可以是 /dev/sdb1 这样的设备文件，也可以是 UUID 或标签，挂载点必须是一个已经存在的目录。

mount 不带任何参数运行时不会执行挂载，而是列出当前系统所有已经挂载的文件系统，这是查看挂载状态最常用的方式。系统里有一份 /etc/fstab 配置表，记录了哪些设备应该在开机时自动挂到哪里、用什么类型和选项；mount -a 会读取这份表并把其中符合条件（没有 noauto 标记）的条目全部挂载上，这通常用于开机启动脚本或修改了 fstab 之后验证配置是否正确。当前实际挂载的情况则记录在 /etc/mtab 中，在多数现代发行版里它已经是指向 /proc/mounts 的符号链接，由内核实时维护，mount 命令在挂载时也会尝试同步更新它。

mount 一般只有 root 用户（或通过 sudo）才能执行，因为往内核注册挂载属于特权操作。不过如果 fstab 里给某个条目加了 user 或 users 选项，普通用户也能挂载对应的设备。文件系统类型可以用 -t 明确指定，例如 ext4、xfs、nfs、tmpfs、iso9660；不指定时 mount 会尝试通过读取设备上的签名自动探测，多数情况下能正确识别。需要特别注意的是，卸载之后挂载点目录原本的内容才会重新出现，所以挂载点最好用一个专用空目录；另外把设备挂载到正在被使用的目录上可能造成混乱，操作前应当心里有数。

## 常用选项

- `-t 类型` / `--types 类型`：指定要挂载的文件系统类型，常见值有 ext4、xfs、btrfs、vfat、ntfs、iso9660、nfs、cifs、tmpfs 等。类型可以是逗号分隔的列表，也可以前面加 no 表示排除某类，例如 `-t no nfs` 之类写法用于 -a 时过滤。不指定或写成 auto 时由 mount 自动探测。

- `-o 选项列表` / `--options 选项列表`：指定逗号分隔的挂载选项，是 mount 最能体现灵活性的选项，具体的常用参数在下面单独列出。命令行上通过 -o 给出的选项会和 fstab 中的选项合并，出现冲突时以后出现的为准。

- `-a` / `--all`：挂载 /etc/fstab 中所有符合条件的文件系统，自动跳过带 noauto 的条目，swap 条目也会被忽略。常配合 -t 或 -O 做过滤，是开机脚本和验证 fstab 配置的标准做法。

- `-f` / `--fake`：做完除真正调用 mount 系统调用之外的所有步骤。如今主要保留用于兼容旧脚本，例如清理之前用 -n 挂载而残留在 mtab 里的记录。

- `-v` / `--verbose`：显示详细过程，把 mount 正在做什么打印出来，配合 -a 可以看到每条 fstab 记录的处理情况，排查挂载问题时很有帮助。

- `-n` / `--no-mtab`：挂载但不写入 /etc/mtab。当 /etc 位于只读文件系统上、无法更新 mtab 时需要用它；代价是 mount 输出里看不到这次挂载，卸载时可能也要用对应的 umount -n。

- `-r` / `--ro` / `--read-only`：以只读方式挂载，等价于 `-o ro`。即使底层文件系统本来可写，挂载后也无法在上面创建或修改文件，适合查看和分析数据、挂载恢复环境中的磁盘。要注意某些文件系统在日志重放等情况下仍可能写设备。

- `-w` / `--rw` / `--read-write`：以读写方式挂载，等价于 `-o rw`。显式指定它会强制禁止内核在失败时退回到只读挂载。

- `-L 标签` / `--label 标签`：挂载具有指定卷标的分区，例如 `-L DATA`。相比设备名，卷标在设备插入顺序变化时更稳定，但重名时会出错。

- `-U UUID` / `--uuid UUID`：挂载具有指定 UUID 的分区，例如 `-U 1234-abcd`。UUID 全局唯一且不受设备名变化影响，是 fstab 和脚本里最推荐的标识方式。

- `-B` / `--bind`：绑定挂载，把已有的一个目录（连同其内容）挂到另一个位置，使同一份内容在两个路径下都能访问。它不复制数据，只是多了一个访问入口。

- `-R` / `--rbind`：递归绑定挂载，在绑定目录的同时把它下面已有的所有子挂载也一起绑定过去；简单的 --bind 不会带上子挂载。

- `--bind`：与 -B 完全等价的长选项形式，功能同上，可写成 `--bind 源目录 目标目录`。

- `-M` / `--move`：把一个已经挂载的子树移动到另一个挂载点，原位置不再可见，底层文件位置不变，相当于先卸载再挂载但不会中断对文件系统的访问。

- `-m` / `--mkdir[=模式]`：当目标挂载点目录不存在时自动创建它，默认权限为 0755，等价于 `-o X-mount.mkdir`。

- `-h` / `--help`：显示帮助文本并退出。

- `-V` / `--version`：显示版本信息并退出。

-o 后面常用的挂载参数（逗号分隔）包括：

- `rw` / `ro`：读写或只读挂载。`ro` 是保护数据、防止误写的常用手段。

- `defaults`：使用一组默认值，通常等价于 `rw,suid,dev,exec,auto,nouser,async`，实际默认值依内核和文件系统而异。fstab 里常见这一项作为占位。

- `atime` / `noatime` / `relatime` / `strictatime`：控制访问时间（atime）如何更新。`noatime` 完全不更新文件的访问时间，能减少磁盘写入、提升性能，并隐含 `nodiratime`；`atime` 按内核默认更新；`relatime` 只在访问时间早于或等于修改时间/状态变更时间时才更新，兼顾性能与部分程序需求，是现代内核的常见默认；`strictatime` 则强制每次访问都更新。

- `exec` / `noexec`：是否允许执行该文件系统上的二进制程序。`noexec` 常用于挂载用户上传目录或可移动介质，阻止直接运行上面的可执行文件，是一种安全加固手段。

- `suid` / `nosuid`：执行程序时是否尊重 set-user-ID、set-group-ID 位和文件 capabilities。`nosuid` 可以阻止通过提权位获取额外权限，常和 `noexec,nodev` 一起用于不可信介质。

- `dev` / `nodev`：是否解释文件系统上的字符设备和块设备文件。`nodev` 可防止在挂载的文件系统上通过设备节点访问硬件。

- `user` / `users` / `nouser`：`user` 允许普通用户挂载该文件系统，且只有挂载者本人能卸载，隐含 `noexec,nosuid,nodev`；`users` 允许任何用户挂载和卸载，包括别的普通用户挂载的；`nouser` 是默认行为，禁止普通用户挂载。

- `_netdev`：标记该文件系统依赖网络（如 NFS、CIFS），让系统在启动顺序上等网络就绪后再挂载，避免开机时因网络未起而挂载失败。

- `auto` / `noauto`：`auto` 允许被 `mount -a` 自动挂载；`noauto` 表示只能手动显式挂载，`mount -a` 会跳过它。

- `async` / `sync`：I/O 是异步还是同步完成。`async` 是默认，写入先放内存缓存再异步落盘，性能好；`sync` 让每次 I/O 同步执行，数据更安全但可能明显变慢，并可能缩短闪存介质寿命。

- `remount`：重新挂载一个已经挂载的文件系统，用来改变挂载标志而不更换设备和挂载点，例如把读写改成只读、给 bind 挂载追加 noexec。它经常和其他选项组合，如 `-o remount,ro`。

- `bind`：等价于命令行 --bind，作为 -o 参数使用；`rbind` 对应递归绑定。

- `nofail`：当设备不存在时不报错，常用于可热插拔或可能缺失的设备，避免开机时因找不到设备而中断启动。

## 常用用法示例

**挂载一个分区到指定目录**

最常见的用法，把设备 /dev/sdb1 挂到已经存在的 /mnt/data 目录，之后访问该目录就是访问分区内容。

```bash
sudo mkdir -p /mnt/data
sudo mount /dev/sdb1 /mnt/data
```

挂载成功时通常没有任何输出。可以用 df 验证是否挂载成功。

```bash
df -h /mnt/data
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       100G   20G   80G  20% /mnt/data
```

**指定文件系统类型挂载**

当自动探测不可靠或你明确知道类型时，用 -t 指定，这里挂载一个 FAT32 格式的 U 盘分区。

```bash
sudo mount -t vfat /dev/sdb1 /mnt/usb
```

**以只读方式挂载**

挂载一块需要保全证据或只是查看数据的磁盘，用 -r 防止任何写入。

```bash
sudo mount -r /dev/sdb1 /mnt/read-only
```

随后可以用 mount 查看该挂载点，确认 ro 标志已经生效。

```bash
mount | grep /mnt/read-only
```

输出：

```
/dev/sdb1 on /mnt/read-only type ext4 (ro,relatime)
```

**把一个已挂载的文件系统重新挂载为只读**

系统运行中想临时禁止某个挂载点写入，不必卸载，直接用 remount 改成只读。

```bash
sudo mount -o remount,ro /mnt/data
```

注意 remount 不会更换设备和挂载点，只改变挂载标志；如果上面有进程正在写入，可能失败，需要先停掉相关进程。

**重新挂载为读写**

把之前改成只读的挂载点恢复成可写，同样用 remount。

```bash
sudo mount -o remount,rw /mnt/data
```

**按卷标（LABEL）挂载**

用 -L 通过卷标指定设备，避免设备名因插拔顺序变化而改变，这里挂载卷标为 DATA 的分区。

```bash
sudo mount -L DATA /mnt/data
```

**按 UUID 挂载**

用 -U 通过全局唯一的 UUID 指定分区，是 fstab 和脚本里最稳妥的写法。

```bash
sudo mount -U 0c3a1b5e-7d2f-4a6b-9c11-8f0e2d3a4b56 /mnt/data
```

**禁用访问时间更新以提升性能**

对存放大量小文件、频繁读取的目录加 noatime，减少不必要的元数据写入。

```bash
sudo mount -o noatime /dev/sdb1 /mnt/data
```

**使用默认选项挂载**

-o defaults 采用内核默认的一组选项，是 fstab 条目里最常见的写法。

```bash
sudo mount -o defaults /dev/sdb1 /mnt/data
```

**挂载一个 ISO 镜像文件**

用 -o loop 把 ISO 文件当作回环设备挂到目录，从而像访问光盘一样读取里面的内容，同时加 ro 保持只读。

```bash
sudo mkdir -p /mnt/iso
sudo mount -o loop,ro image.iso /mnt/iso
```

**挂载一个内存文件系统 tmpfs**

tmpfs 把目录放在内存（和交换空间）中，速度极快但断电即失，常用于临时目录；用 size 限制最大占用。

```bash
sudo mount -t tmpfs -o size=512m tmpfs /mnt/ramdisk
```

**绑定挂载把一个目录映射到另一处**

绑定挂载让同一份内容在两个路径都能访问，这里把 /var/www 挂到 /srv/site，两边看到的是同一批文件。

```bash
sudo mkdir -p /srv/site
sudo mount --bind /var/www /srv/site
```

注意绑定挂载不是复制，在一处修改文件另一处立即同步变化；两个挂载点也可以分别卸载。

**递归绑定挂载整个目录树**

如果源目录下面还有别的挂载点，用 -R（rbind）会连同子挂载一起复制过去，普通 bind 不会。

```bash
sudo mount -R /mnt/data /mnt/backup-view
```

**挂载远程 NFS 共享**

挂载网络文件系统时用 -t nfs 指定类型，并给出服务器地址和导出路径。

```bash
sudo mkdir -p /mnt/nfs
sudo mount -t nfs 192.168.1.10:/export/share /mnt/nfs
```

这类依赖网络的挂载通常在 fstab 里配合 _netdev 选项使用，确保网络就绪后再挂载。

**按 /etc/fstab 挂载全部文件系统**

修改完 fstab 后，用 mount -a 验证配置是否能正确挂载所有标记为 auto 的条目，加 -v 可以看到详细过程。

```bash
sudo mount -a -v
```

**只挂载 fstab 中某一类型的文件系统**

给 -a 配合 -t 可以限定类型，例如只处理 fstab 中的 nfs 条目，便于分批排查挂载问题。

```bash
sudo mount -a -t nfs
```

**查看所有已挂载的文件系统**

直接输入 mount 不带参数，会列出当前系统的全部挂载。下面是某台机器的典型输出。

```bash
mount
```

输出：

```
/dev/sda1 on / type ext4 (rw,relatime)
proc on /proc type proc (rw,nosuid,nodev,noexec,relatime)
tmpfs on /run type tmpfs (rw,nosuid,nodev,size=805316k)
/dev/sda2 on /home type ext4 (rw,relatime)
/dev/sdb1 on /mnt/data type ext4 (rw,noatime)
```

每一行对应一个挂载，字段含义逐项说明如下。以第一行 `/dev/sda1 on / type ext4 (rw,relatime)` 为例：第一段 `/dev/sda1` 是挂载源，即提供该文件系统的设备（也可能是 UUID、标签、远程地址或 tmpfs 之类的名称）；关键字 `on` 之后的 `/` 是挂载点，也就是这个文件系统接入目录树的位置；关键字 `type` 之后的 `ext4` 是文件系统类型；最后括号里的 `rw,relatime` 是本次挂载生效的选项，这里表示可读写、按 relatime 策略更新访问时间。再如 `/dev/sdb1 on /mnt/data type ext4 (rw,noatime)` 表示 sdb1 挂到了 /mnt/data，类型 ext4，选项里带 noatime，说明禁用了访问时间更新。像 `proc on /proc type proc (...)` 这类是内核提供的虚拟文件系统，并不对应真实磁盘。
