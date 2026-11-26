import '../models/command.dart';

final List<LinuxCommand> buildCommands = [
  LinuxCommand(
    name: 'cmake',
    category: CategoryId.build,
    function: '根据构建配置文件生成跨平台构建系统并管理项目构建',
    basicUsage: '''```bash
cmake -S 源码目录 -B 构建目录 [选项]
cmake --build 构建目录 [选项]
```

cmake 通过一个名为 CMakeLists.txt 的配置文件来描述项目该怎么构建，然后根据当前平台生成对应的构建文件——在 Linux 上通常生成 Makefile，在 Windows 上可以生成 Visual Studio 工程，而配置文件本身不用改。这样同一份 CMakeLists.txt 就能在不同系统上构建同一个项目，这正是它"跨平台"的含义。你不需要手写平台相关的编译命令，只需告诉 cmake 项目有哪些目标、用到哪些源文件、需要链接什么库。

cmake 的典型流程分两步。第一步是配置：用 `cmake -S . -B build` 读取当前目录的 CMakeLists.txt，检查编译器和依赖，在 build 目录里生成构建系统。`-S` 指源码根目录，也就是放着顶层 CMakeLists.txt 的地方；`-B` 指构建目录，用来存放所有生成的文件和编译产物。把构建产物单独放进 build 目录（称为"外部构建"），可以保持源码目录干净，也方便同时维护多套不同配置的构建。第二步是构建：用 `cmake --build build` 调用刚才生成的构建系统去真正编译链接。这个写法不依赖底层生成器是 Makefile 还是别的工具，因此同样跨平台。

CMakeLists.txt 里是一系列命令。每个项目通常先用 `cmake_minimum_required` 声明所需的 cmake 最低版本，再用 `project` 给出项目名和语言，然后用 `add_executable` 或 `add_library` 定义要构建的目标并列出源文件。想设置编译标准、链接库等，可以用 `set` 和 `target_link_libraries`。构建时还能通过 `-D 变量=值` 传入参数，比如用 `-DCMAKE_BUILD_TYPE=Release` 选择发布构建。配置完成后若修改了 CMakeLists.txt，重新执行配置命令即可，cmake 会保留已有的缓存设置，只更新变化的部分。''',
    options: '''- `cmake_minimum_required(VERSION 3.10)`：声明项目所需的 cmake 最低版本，通常写在 CMakeLists.txt 的第一行。版本过低时 cmake 会报错，避免用到旧版本不支持的命令。

- `project(名称 [LANGUAGES C CXX])`：定义项目名称，并可指定启用的语言，默认启用 C 和 CXX（C++）。它还会设置一系列与项目相关的变量，是几乎每个 CMakeLists.txt 都有的命令。

- `add_executable(目标名 源文件...)`：定义一个可执行目标，并列出构成它的源文件。目标名就是最终生成的可执行文件名，源文件可以是 .c、.cpp 等多种类型。

- `set(变量 值)`：设置变量。最典型的用法是 `set(CMAKE_CXX_STANDARD 17)` 指定 C++ 标准，或配合 `CMAKE_CXX_STANDARD_REQUIRED ON` 要求严格满足该标准。

- `target_link_libraries(目标名 [PRIVATE|PUBLIC|INTERFACE] 库...)`：为指定目标链接库。库可以是系统库名、cmake 目标，或通过 `find_package` 引入的导入目标；关键字决定链接属性的传播方式，简单场景用 PRIVATE 即可。

- `-S 源码目录`：指定包含顶层 CMakeLists.txt 的源码根目录。`.` 表示当前目录。

- `-B 构建目录`：指定用于存放配置结果和构建产物的目录。该目录若不存在，cmake 会自动创建。

- `--build 构建目录`：执行构建，调用配置阶段生成的底层构建系统完成编译链接。可以配合 `--target` 构建特定目标、`--parallel` 并行构建。

- `-D 变量=值`：定义或覆盖 cmake 缓存变量，例如 `-DCMAKE_BUILD_TYPE=Release` 选择发布构建、`-DUSE_FEATURE=ON` 打开某个自定义开关。它可以多次使用，用来在不改 CMakeLists.txt 的情况下调整配置。

- `-G 生成器名称`：指定要生成的构建系统类型，例如 `-G "Ninja"` 或 `-G "Unix Makefiles"`。不指定时使用平台默认生成器，这是体现跨平台能力的一个选项。''',
    examples: '''**最小的 CMakeLists.txt**

一个能编译单个 C++ 源文件的最小配置，后续示例都基于它。

CMakeLists.txt 内容：

```
cmake_minimum_required(VERSION 3.10)
project(Hello)
add_executable(hello main.cpp)
```

把这三行保存为项目根目录下的 CMakeLists.txt，声明了最低版本、项目名，以及一个由 main.cpp 构成的可执行目标 hello。注意文件名大小写要写对，cmake 默认只认 CMakeLists.txt。

**配置并构建项目**

用两步命令完成从配置到生成可执行文件的过程。

```bash
cmake -S . -B build
cmake --build build
```

输出（因 cmake 版本和环境而异，节选）：

```
-- The C compiler identification is GNU 11.4.0
-- The CXX compiler identification is GNU 11.4.0
-- Detecting C compiler ABI info - done
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /path/to/proj/build
[ 50%] Building CXX object CMakeFiles/hello.dir/main.cpp.o
[100%] Linking CXX executable hello
[100%] Built target hello
```

第一段是配置阶段的输出，确认编译器并在 build 目录生成构建文件；第二段是构建阶段，显示编译和链接的进度。生成的可执行文件 hello 位于 build 目录下，可用 `./build/hello` 运行。

**指定 C++ 标准**

用 set 让项目按指定的 C++ 标准编译。

在 add_executable 之前加入：

```
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
```

这样编译器会按 C++17 标准编译。第二行要求严格满足该标准，若编译器不支持则直接报错，而不是悄悄回退到更低标准。代码用到 auto、lambda、结构化绑定等较新特性时，显式指定标准很有必要。

**指定构建类型**

用 -D 传入 CMAKE_BUILD_TYPE 选择 Debug 或 Release 构建。

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

输出（节选）：

```
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /path/to/proj/build
[100%] Building CXX object CMakeFiles/hello.dir/main.cpp.o
[100%] Linking CXX executable hello
[100%] Built target hello
```

Debug 构建不带优化并包含调试信息，适合开发调试；Release 构建开启优化，适合发布。构建类型会改变实际传给编译器的选项，想切换时重新执行带 `-DCMAKE_BUILD_TYPE` 的配置命令即可。

**编译多个源文件**

在 add_executable 里列出多个源文件即可。

```
add_executable(app main.cpp foo.cpp bar.cpp)
```

cmake 会把这三个源文件都编译并链接成目标 app。源文件较多的项目还可以使用 `target_sources` 分批添加，或用变量把它们汇总后再传给 add_executable，避免命令过长。

**为目标链接库**

用 target_link_libraries 为目标链接系统库或导入目标。

```
find_package(Threads REQUIRED)
target_link_libraries(hello PRIVATE Threads::Threads)
```

这里通过 find_package 找到线程库，再链接到 hello 目标。cmake 会替你处理不同平台上链接线程库所需的差异，不必手写 -lpthread 之类的平台相关参数。链接你自己定义的库目标时写法相同，把库目标名放在库列表的位置即可。

**指定生成器**

用 -G 明确选择要生成的构建系统类型。

```bash
cmake -S . -B build -G "Ninja"
cmake --build build
```

输出（节选）：

```
-- The CXX compiler identification is GNU 11.4.0
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /path/to/proj/build
[2/2] Linking CXX executable hello
```

`-G "Ninja"` 让 cmake 生成 Ninja 构建文件，构建阶段的输出风格也随之不同（如 `[2/2]` 进度）。在别的平台上可以换成 "Unix Makefiles" 或 Visual Studio 的生成器名称，而 CMakeLists.txt 一个字都不用改，这正是跨平台构建的体现。''',
  ),
  LinuxCommand(
    name: 'g++',
    category: CategoryId.build,
    function: '把 C++ 源代码编译链接成可执行文件或目标文件',
    basicUsage: '''```bash
g++ [选项] 源文件... [选项]
```

g++ 是 GCC 家族里专门面向 C++ 的编译器前端，用法和 gcc 几乎一模一样：把源文件交给它，默认就在当前目录生成 a.out，运行 `./a.out` 即可。它同样会走完预处理、编译、汇编、链接四个阶段，同样支持 `-c`、`-E`、`-S`、`-o` 这些控制流程的选项，所以熟悉 gcc 之后上手 g++ 几乎没有额外成本。

它和 gcc 最关键的区别有两点。第一点是默认按哪种语言编译：g++ 把所有交给它的源文件都当作 C++ 处理，即使文件后缀是 .c 也按 C++ 的语法规则来编译；而 gcc 是根据后缀判断语言的，.c 当 C、.cpp 当 C++。正因为如此，写 C++ 程序时直接用 g++ 最省心，不必依赖后缀。第二点是链接行为：g++ 在链接时会自动把 C++ 标准库 libstdc++ 链接进来，程序里用到的 iostream、string、容器等设施可以直接工作；用 gcc 编译 C++ 程序则不会自动链接，需要手动补上 `-lstdc++`。这两点合起来，就是"编译 C++ 就用 g++"的原因。

日常开发中，g++ 的选项体系和 gcc 完全通用：控制输出的 `-o`、`-c`、`-E`、`-S`，控制优化与调试的 `-O` 系列和 `-g`，控制警告的 `-Wall`、`-Wextra`，指定路径的 `-I`、`-L`、`-l`，定义宏的 `-D`，以及查看版本的 `--version`。唯一需要注意差异的是 `-std=` 后面跟的 C++ 标准名，例如 `-std=c++11`、`-std=c++17`，要写 c++ 而不是 c。编译成功时同样没有输出，有问题才打印错误或警告。当项目里既有 C 又有 C++ 代码时，通常让 gcc 负责 C 文件、g++ 负责 C++ 文件，最后用 g++ 来统一链接，这样 C++ 标准库才会被正确带上。''',
    options: '''- `-o 文件名`：指定输出文件的名字。不加时可执行文件默认叫 a.out，加上 `-o app` 就生成名为 app 的文件；也可以和输出控制类选项配合指定其他中间文件的名字。

- `-c`：只编译和汇编，不链接，为每个源文件生成 .o 目标文件。多文件项目里常配合分步骤编译使用。

- `-E`：只做预处理，把展开头文件、替换宏之后的结果送到标准输出。想确认包含路径或宏展开是否正确时用得上。

- `-S`：只编译到汇编，生成 .s 文件而不汇编、不链接。想查看 C++ 代码对应的汇编实现时使用。

- `-O0`、`-O1`、`-O2`、`-O3`：优化级别，含义与 gcc 相同。`-O0` 不优化（默认），`-O2` 是发布时常用的平衡点，`-O3` 更激进，另有以减小体积为目标的 `-Os`。

- `-g`：生成调试信息供 gdb 使用，常和 `-O0` 或 `-O2` 一起用，便于定位问题。

- `-Wall`、`-Wextra`：开启常用警告和额外警告，能在编译期发现许多潜在错误，建议日常都打开。

- `-I 目录`：添加头文件搜索路径，用于包含不在系统默认位置的头文件。

- `-L 目录`：添加库文件搜索路径，配合 `-l` 使用，指明第三方库所在的目录。

- `-l 库名`：链接指定库。注意 C++ 标准库 libstdc++ 由 g++ 自动链接，一般不用手动写 `-lstdc++`；只有链接其他库（如 `-lpthread`）时才需要显式指定。

- `-D 宏[=值]`：在编译前定义预处理宏，用来控制条件编译或功能开关。

- `-std=标准`：指定 C++ 语言标准，例如 `-std=c++11`、`-std=c++14`、`-std=c++17`、`-std=c++20`。当代码用到较新特性、默认标准不够时需要显式指定。

- `--version`：显示 g++ 的版本号等基本信息。''',
    examples: '''**编译并运行单个 C++ 文件**

把 hello.cpp 编译成默认的 a.out 再运行。

```bash
g++ hello.cpp
./a.out
```

输出：

```
Hello from C++
```

编译时用 g++ 而非 gcc，即便源文件叫 .c，g++ 也会按 C++ 语法来编译，并自动链接 iostream 等标准库设施。

**指定输出文件名**

用 `-o` 给生成的可执行文件起名。

```bash
g++ hello.cpp -o hello
./hello
```

输出：

```
Hello from C++
```

`-o` 后面紧跟输出文件名，可以带路径，但目标目录需事先存在。

**编译多个源文件**

把多个 .cpp 文件一次性编译链接成一个程序。

```bash
g++ main.cpp foo.cpp bar.cpp -o app
```

执行成功无输出，得到可执行文件 app。由于 g++ 默认按 C++ 处理所有输入文件，无论后缀是 .cpp 还是 .c 都没问题；大项目里同样可以先 `g++ -c` 分别生成 .o，最后再统一链接。

**指定 C++ 标准**

用 `-std=` 让编译器采用指定的语言标准。

```bash
g++ modern.cpp -o modern -std=c++17
```

编译成功无输出。代码若用到了 C++11 及之后的特性（如 auto、lambda、结构化绑定），而编译器默认标准较旧，就必须用 `-std=c++17` 这样的选项显式开启，否则会报语法错误。

**链接外部库**

用 `-l` 链接 pthread 等第三方库，C++ 标准库则由 g++ 自动带上。

```bash
g++ thread_demo.cpp -o thread_demo -lpthread
```

编译成功无输出。这里不需要写 `-lstdc++`，g++ 已经自动链接了标准库；如需链接自定义库，用 `-L 目录` 指定位置再 `-l 库名`。

**开启警告与调试信息**

用 `-Wall -Wextra` 做代码检查，用 `-g` 保留调试信息。

```bash
g++ -Wall -Wextra -g hello.cpp -o hello
```

编译成功无输出，可执行文件已带上调试符号，可用 gdb 单步调试。若源码里有未初始化变量、类型不匹配等问题，`-Wall` 会给出警告，便于在上线前发现隐患。

**指定优化级别**

用 `-O2` 进行优化，兼顾运行速度和体积。

```bash
g++ -O2 hello.cpp -o hello_opt
```

编译成功无输出。调试阶段通常用默认的 `-O0` 便于断点跟踪，发布阶段改用 `-O2`；`-O3` 优化更强但可能增大体积。

**与 gcc 混用时由 g++ 负责链接**

项目里 C 文件用 gcc 编译、C++ 文件用 g++ 编译，最后统一用 g++ 链接，并用 extern "C" 处理跨语言函数。

```bash
gcc -c util.c -o util.o
g++ main.cpp util.o -o app
```

其中 main.cpp 要这样声明来自 C 文件的函数：

```cpp
extern "C" int add(int a, int b);
```

这里有两处要点：最终链接必须由 g++ 完成，才能自动带上 C++ 标准库（若用 gcc 来链接，会报找不到 C++ 标准库符号的错误）；C 函数要用 `extern "C"` 声明，关闭 C++ 的名字改编，否则链接时找不到对应的符号。简单原则就是：只要最终产物里含 C++ 代码，就用 g++ 做最后一步链接。''',
  ),
  LinuxCommand(
    name: 'gcc',
    category: CategoryId.build,
    function: '把 C 语言源代码编译链接成可执行文件或目标文件',
    basicUsage: '''```bash
gcc [选项] 源文件... [选项]
```

gcc 是把 C 源代码变成可运行程序的编译器。最简单的用法是 `gcc hello.c`，它把源文件读进去，默认在当前目录生成一个叫 a.out 的可执行文件，输入 `./a.out` 就能看到运行结果。整个过程中间不需要你介入，适合快速验证一小段代码。

虽然一条命令看起来只是"编译"，gcc 内部其实按顺序走了四个阶段。第一阶段是预处理，把 `#include` 指定的头文件展开、把 `#define` 定义的宏替换掉、处理 `#if` 之类的条件编译指令，得到纯粹的 C 代码。第二阶段是编译，把预处理后的 C 代码翻译成汇编语言。第三阶段是汇编，把汇编代码转成机器指令，产出一个 .o 目标文件。第四阶段是链接，把一个或多个目标文件连同用到的库组合在一起，解析函数调用的地址、补上库里的实现，最终生成可执行文件。默认这四步一气呵成，而 `-E`、`-S`、`-c` 分别让流程停在预处理、编译、汇编之后，方便分阶段排查问题或先生成目标文件留待以后链接。

在稍大的项目里，通常把这个流程拆开来做。先用 `-c` 把每个源文件分别编成 .o 目标文件，最后再把这些目标文件一起链接成程序。这样做的好处是改动某个源文件时，只需重新编译那一个文件，其余的可以直接复用，既省时间也便于管理。

gcc 的选项大致分为几类：控制输出的 `-o`、`-c`、`-E`、`-S`，控制优化与调试的 `-O` 系列和 `-g`，控制警告的 `-Wall`、`-Wextra`，指定头文件和库搜索路径的 `-I`、`-L`、`-l`，定义宏的 `-D`，以及指定语言标准的 `-std=`。编译顺利时 gcc 不会打印任何内容，只有出现错误或警告才在终端给出提示，所以"没消息"通常就是好消息。想确认当前版本可以用 `--version`。''',
    options: '''- `-o 文件名`：指定输出文件的名字。不加时可执行文件默认叫 a.out，加上 `-o hello` 就生成名为 hello 的文件。它也可以和 `-c`、`-E`、`-S` 配合，指定目标文件、预处理结果或汇编文件的输出名。

- `-c`：只做编译和汇编，不进行链接，为每个源文件生成一个 .o 目标文件。这是分步骤编译的基础，常用于大型项目里先分别编译、最后统一链接的场景。

- `-E`：只做预处理，把展开头文件、替换宏之后的结果送到标准输出，并不生成可执行文件。想查看某个头文件是否被正确包含、宏展开成什么样时很好用，通常配合 `-o` 把结果存到 .i 文件。

- `-S`：只编译到汇编阶段，生成 .s 汇编文件而不进行汇编和链接。想观察编译器把 C 代码翻译成了怎样的汇编指令时用得上。

- `-O0`、`-O1`、`-O2`、`-O3`：控制优化级别。`-O0` 关闭优化，是默认行为，编译快、便于调试；`-O1` 做基础优化；`-O2` 在速度和体积间取得较好平衡，是发布时最常用的档位；`-O3` 优化更激进，可能带来性能提升也可能增大体积。另有 `-Os` 以减小生成文件体积为目标。

- `-g`：在生成的可执行文件中加入调试信息，记录变量名、行号等，供 gdb 等调试器使用。它通常和优化选项一起用，方便在发布版本上定位问题。

- `-Wall`：开启一组常用的编译警告，例如未初始化的变量、类型不匹配、可疑的写法等。它不会让编译失败，但能提前发现很多潜在 bug，是日常编译强烈建议开启的选项。

- `-Wextra`：在 `-Wall` 的基础上开启更多额外的警告，检查更严格。和 `-Wall` 一起用可以得到更全面的代码检查。

- `-I 目录`：把指定目录加入头文件的搜索路径。当头文件放在非标准位置、用尖括号或引号包含找不到时，用 `-I` 告诉编译器去哪里找。

- `-L 目录`：把指定目录加入库文件的搜索路径。链接第三方库时，如果库文件不在系统默认路径，用 `-L` 指定它的位置。

- `-l 库名`：链接时加载指定的库。库名要去掉 lib 前缀和 .so 或 .a 后缀，例如 `-lm` 表示链接数学库 libm，`-lpthread` 表示链接线程库。它通常放在源文件或目标文件之后。

- `-D 宏[=值]`：在编译前定义一个预处理宏，相当于在代码里写 `#define`。不写值时宏默认为 1，写成 `-DDEBUG=2` 则指定值。常用来控制条件编译或切换功能开关。

- `-std=标准`：指定遵循的 C 语言标准，例如 `-std=c99`、`-std=c11`、`-std=c17`。当代码用到了较新标准的特性、而编译器默认标准较旧时，需要显式指定。

- `--version`：显示 gcc 的版本号和简要信息，用于确认环境里的编译器版本。''',
    examples: '''**编译并运行单个源文件**

最基本的用法，把 hello.c 编译成默认的 a.out 再运行它。

```bash
gcc hello.c
./a.out
```

输出：

```
Hello, World
```

注意编译成功时 gcc 本身不输出任何内容，只有运行 `./a.out` 才打印这行字；a.out 生成在当前目录。

**指定输出文件名**

用 `-o` 给可执行文件起一个有意义的名字，而不是默认的 a.out。

```bash
gcc hello.c -o hello
./hello
```

输出：

```
Hello, World
```

`-o` 后面紧跟的就是输出文件名，可以带路径，例如 `-o bin/hello`，但目标目录要事先存在。

**只编译不链接**

用 `-c` 生成目标文件，暂不产生可执行文件。

```bash
gcc -c hello.c
ls hello.o
```

输出：

```
hello.o
```

这里得到的是 hello.o，它已经是机器指令但还不能直接运行，需要等链接阶段把它和库组合起来。分模块编译时会对每个源文件各生成一个 .o。

**只做预处理**

用 `-E` 查看头文件展开和宏替换后的结果。

```bash
gcc -E hello.c -o hello.i
head -5 hello.i
```

输出（节选，具体内容因环境和源文件而异）：

```
# 0 "hello.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "hello.c"
```

预处理结果里以 `#` 开头的是行号标记，用来标明各段代码原本来自哪个文件。原本的 `#include` 已被替换成头文件的实际内容，宏也完成了展开。加 `-o` 是把结果存入文件，否则会直接打印到终端。

**编译多个源文件**

把多个 .c 文件一起编译链接成一个程序。

```bash
gcc main.c foo.c bar.c -o app
```

执行成功后没有输出，生成可执行文件 app。更常见的分步写法是先 `gcc -c main.c foo.c bar.c` 分别得到各自的 .o，再用 `gcc main.o foo.o bar.o -o app` 统一链接，这样改动单个文件时只需重编它。

**链接外部库**

用 `-l` 链接数学库，程序里调用了 sqrt 这类数学函数。

```bash
gcc calc.c -o calc -lm
```

编译成功无输出。`-lm` 告诉链接器加载 libm 数学库；如果库文件放在自定义目录，还要加上 `-L 路径` 指明位置，例如 `-L./lib -lfoo` 表示链接 ./lib 下的 libfoo。注意 `-l` 选项要写在源文件之后，链接器按顺序解析依赖。

**开启警告与调试信息**

用 `-Wall -Wextra` 尽量发现问题，用 `-g` 保留调试信息。假设 warn.c 里有个未初始化的变量：

```bash
gcc -Wall -Wextra -g warn.c -o warn
```

输出类似（格式随 gcc 版本变化）：

```
warn.c: In function \u0027main\u0027:
warn.c:2:9: warning: \u0027x\u0027 is used uninitialized [-Wuninitialized]
    2 |     int x;
      |         ^
```

警告不会阻止编译，可执行文件照样生成，但它提示了潜在的错误逻辑。生产构建中建议始终开启 `-Wall`，调试阶段再加上 `-g`，便于用 gdb 单步排查。

**指定优化级别**

用 `-O2` 让编译器在速度和体积之间做平衡优化。

```bash
gcc -O2 hello.c -o hello_opt
```

编译成功无输出，得到的是优化后的 hello_opt。开发调试时用默认 `-O0`（不优化），既能加快编译也方便断点调试；发布时用 `-O2` 是常见的选择；追求极致性能可试 `-O3`，但要注意它偶尔会增大体积或改变浮点运算行为。''',
  ),
  LinuxCommand(
    name: 'make',
    category: CategoryId.build,
    function: '根据 Makefile 的规则自动构建和更新目标文件',
    basicUsage: '''```bash
make [选项] [目标...]
```

make 是一个根据描述文件自动决定"该重新生成什么"的构建工具。它在当前目录寻找名为 Makefile（或 makefile、GNUmakefile）的文件，读取里面写好的规则，然后判断哪些产物过期了，只重新构建那些需要更新的部分。最常见的场景就是编译项目：改动了一个源文件后执行 `make`，它只重新编译受影响的文件并链接，而不是把所有东西从头做一遍。

Makefile 的核心是一条条规则，写法是"目标: 依赖"，下一行用一个 Tab 缩进写出要执行的命令。目标通常是最终要生成的文件（如可执行文件或 .o），依赖是生成它所需要的源文件或其他目标，命令则解释如何由依赖得到目标。比如 `hello: hello.c` 表示 hello 依赖 hello.c，下面缩进行写 `gcc hello.c -o hello`。注意命令行必须以 Tab 开头，用空格代替会报错，这是刚接触 make 时最容易踩的坑。

make 决定是否重建的关键是比较时间戳。它会检查每个目标是否比它的所有依赖都新：如果目标不存在，或者某个依赖的修改时间比目标还晚，就认定目标过期，执行对应命令把它更新；如果目标比所有依赖都新，就认为"已是最新"而跳过。正是这个机制让增量构建成为可能——没改动的部分不会重新编译。执行 make 时，它会先把要运行的命令原样打印到终端再交给 shell 执行，所以你在屏幕上看到的命令行就是它实际做的事。

默认情况下，make 构建 Makefile 里的第一个目标；也可以通过参数显式指定要构建哪个目标，例如 `make clean` 执行清理。还可以通过变量让规则更易维护，用 `\$@` 代表当前目标、`\$^` 代表所有依赖、`\$<` 代表第一个依赖。大型项目里常用 `make -j` 并行跑多个任务来加快构建，用 `make -n` 先看它打算做什么而不真正执行。写 Makefile 时把"不生成真实文件"的动作（如 clean）声明为伪目标，能避免目录里恰好有同名文件时被误判为已最新。''',
    options: '''- `-f 文件`：指定要读取的 Makefile 文件名，代替默认的 GNUmakefile、makefile、Makefile。当规则写在自定义文件（如 Makefile.linux）里时用 `-f Makefile.linux` 指明。

- `-n`：空运行，只把本该执行的命令打印出来，并不真正执行。适合先确认 make 的计划是否正确，例如 `make -n` 看看会重编哪些文件。

- `-B`：强制重建所有目标，不管时间戳是否最新。当你想绕过时间戳判断、完整重新生成一遍所有产物时使用。

- `-j [N]`：并行执行，允许 N 个命令同时运行。写 `make -j4` 表示最多 4 个任务并行，能显著缩短多文件项目的构建时间；不写数字时通常不限制并发数。并行构建要求 Makefile 里的依赖关系写正确，否则可能出现竞争。

- `-s`：静默模式，执行时不打印命令本身，只显示命令产生的输出。想让构建过程更干净时用。

- `-k`：出错后继续。某个目标构建失败时，make 默认会停下；加上 `-k` 后它会跳过依赖该目标的部分，继续构建其他无关目标，便于一次收集多个错误。''',
    examples: '''**最简单的 Makefile**

只有一个目标，把 hello.c 编译成 hello。

Makefile 内容：

```
hello: hello.c
	gcc hello.c -o hello
```

执行 `make` 输出：

```
gcc hello.c -o hello
```

注意命令行必须以一个 Tab 开头，不能用空格。make 先把命令打印出来再执行，编译成功本身没有其他输出。再次执行 `make` 时，由于 hello 比 hello.c 新，会提示 `make: \u0027hello\u0027 is up to date.` 而不再编译。

**多个目标与默认目标**

用一个 all 目标把多个产物组织起来。

Makefile 内容：

```
all: prog1 prog2

prog1: prog1.c
	gcc prog1.c -o prog1

prog2: prog2.c
	gcc prog2.c -o prog2
```

执行 `make` 输出：

```
gcc prog1.c -o prog1
gcc prog2.c -o prog2
```

make 默认构建第一个目标 all，而 all 依赖 prog1 和 prog2，于是两者依次被构建。把 all 放在文件第一行作为默认目标是常见约定。也可以用 `make prog2` 只构建其中一个。

**使用变量与自动变量**

用变量集中管理编译器和选项，用自动变量简化命令。

Makefile 内容：

```
CC = gcc
CFLAGS = -Wall -O2

app: main.o foo.o
	\$(CC) \$(CFLAGS) \$^ -o \$@

%.o: %.c
	\$(CC) \$(CFLAGS) -c \$< -o \$@
```

执行 `make` 输出：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

这里 `\$(CC)` 和 `\$(CFLAGS)` 是变量引用；`\$@` 代表当前目标，`\$^` 代表所有依赖，`\$<` 代表第一个依赖。`%.o: %.c` 是模式规则，表示任意 .o 都由同名 .c 生成。这样新增源文件时不必重复写编译命令。

**伪目标 clean**

用 .PHONY 声明清理目标，避免被同名文件干扰。

Makefile 内容：

```
.PHONY: clean
clean:
	rm -f *.o app
```

执行 `make clean` 输出：

```
rm -f *.o app
```

`.PHONY: clean` 告诉 make 的 clean 是个伪目标，不对应真实文件。这样即使当前目录里恰好有叫 clean 的文件，make 也不会认为"它已存在且最新"而跳过，而是照常执行删除命令。清理、测试这类不产文件的动作通常都这样声明。

**并行编译**

用 -j 同时构建多个目标，加快编译速度。

```bash
make -j4
```

输出（命令顺序可能因并行而交错）：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 -c bar.c -o bar.o
gcc -Wall -O2 main.o foo.o bar.o -o app
```

`-j4` 表示最多 4 个任务并行。注意并行时命令输出顺序不再是严格的书写顺序，这是正常现象。享受并行加速的前提是 Makefile 里的依赖关系写完整、写正确，否则某个目标可能在它依赖的产物还没生成时就开始构建。

**空跑查看执行计划**

用 -n 让 make 只打印命令不执行。

```bash
make -n
```

输出：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

这些命令只是被打印出来，文件并没有真正改动。在真正构建前用它确认 make 会做什么，尤其是改动过 Makefile 之后，能避免误删或误编文件。

**强制重建所有目标**

用 -B 忽略时间戳，全部重新生成。

```bash
make -B
```

输出会再次出现所有构建命令：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

即使目标文件比依赖新，也会被重新构建。当你怀疑时间戳异常、或者想彻底刷新一遍构建产物时使用它。

**出错后继续构建其他目标**

用 -k 在一个目标失败时继续其他无关任务。

```bash
make -k
```

输出类似（具体报错因编译器和 make 版本而异）：

```
gcc -c bad.c -o bad.o
bad.c: In function \u0027main\u0027:
bad.c:2:1: error: expected \u0027;\u0027 before \u0027}\u0027 token
make: *** [<builtin>: bad.o] Error 1
gcc -c good.c -o good.o
```

bad.o 构建失败后，make 没有立即停止，而是继续构建了不依赖它的 good.o。这样一次运行就能暴露多处问题，而不是修一个错才能看到下一个。''',
  ),
];
