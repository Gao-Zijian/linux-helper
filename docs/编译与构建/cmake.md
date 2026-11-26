# cmake

## 功能

根据构建配置文件生成跨平台构建系统并管理项目构建

## 基本用法

```bash
cmake -S 源码目录 -B 构建目录 [选项]
cmake --build 构建目录 [选项]
```

cmake 通过一个名为 CMakeLists.txt 的配置文件来描述项目该怎么构建，然后根据当前平台生成对应的构建文件——在 Linux 上通常生成 Makefile，在 Windows 上可以生成 Visual Studio 工程，而配置文件本身不用改。这样同一份 CMakeLists.txt 就能在不同系统上构建同一个项目，这正是它"跨平台"的含义。你不需要手写平台相关的编译命令，只需告诉 cmake 项目有哪些目标、用到哪些源文件、需要链接什么库。

cmake 的典型流程分两步。第一步是配置：用 `cmake -S . -B build` 读取当前目录的 CMakeLists.txt，检查编译器和依赖，在 build 目录里生成构建系统。`-S` 指源码根目录，也就是放着顶层 CMakeLists.txt 的地方；`-B` 指构建目录，用来存放所有生成的文件和编译产物。把构建产物单独放进 build 目录（称为"外部构建"），可以保持源码目录干净，也方便同时维护多套不同配置的构建。第二步是构建：用 `cmake --build build` 调用刚才生成的构建系统去真正编译链接。这个写法不依赖底层生成器是 Makefile 还是别的工具，因此同样跨平台。

CMakeLists.txt 里是一系列命令。每个项目通常先用 `cmake_minimum_required` 声明所需的 cmake 最低版本，再用 `project` 给出项目名和语言，然后用 `add_executable` 或 `add_library` 定义要构建的目标并列出源文件。想设置编译标准、链接库等，可以用 `set` 和 `target_link_libraries`。构建时还能通过 `-D 变量=值` 传入参数，比如用 `-DCMAKE_BUILD_TYPE=Release` 选择发布构建。配置完成后若修改了 CMakeLists.txt，重新执行配置命令即可，cmake 会保留已有的缓存设置，只更新变化的部分。

## 常用选项

- `cmake_minimum_required(VERSION 3.10)`：声明项目所需的 cmake 最低版本，通常写在 CMakeLists.txt 的第一行。版本过低时 cmake 会报错，避免用到旧版本不支持的命令。

- `project(名称 [LANGUAGES C CXX])`：定义项目名称，并可指定启用的语言，默认启用 C 和 CXX（C++）。它还会设置一系列与项目相关的变量，是几乎每个 CMakeLists.txt 都有的命令。

- `add_executable(目标名 源文件...)`：定义一个可执行目标，并列出构成它的源文件。目标名就是最终生成的可执行文件名，源文件可以是 .c、.cpp 等多种类型。

- `set(变量 值)`：设置变量。最典型的用法是 `set(CMAKE_CXX_STANDARD 17)` 指定 C++ 标准，或配合 `CMAKE_CXX_STANDARD_REQUIRED ON` 要求严格满足该标准。

- `target_link_libraries(目标名 [PRIVATE|PUBLIC|INTERFACE] 库...)`：为指定目标链接库。库可以是系统库名、cmake 目标，或通过 `find_package` 引入的导入目标；关键字决定链接属性的传播方式，简单场景用 PRIVATE 即可。

- `-S 源码目录`：指定包含顶层 CMakeLists.txt 的源码根目录。`.` 表示当前目录。

- `-B 构建目录`：指定用于存放配置结果和构建产物的目录。该目录若不存在，cmake 会自动创建。

- `--build 构建目录`：执行构建，调用配置阶段生成的底层构建系统完成编译链接。可以配合 `--target` 构建特定目标、`--parallel` 并行构建。

- `-D 变量=值`：定义或覆盖 cmake 缓存变量，例如 `-DCMAKE_BUILD_TYPE=Release` 选择发布构建、`-DUSE_FEATURE=ON` 打开某个自定义开关。它可以多次使用，用来在不改 CMakeLists.txt 的情况下调整配置。

- `-G 生成器名称`：指定要生成的构建系统类型，例如 `-G "Ninja"` 或 `-G "Unix Makefiles"`。不指定时使用平台默认生成器，这是体现跨平台能力的一个选项。

## 常用用法示例

**最小的 CMakeLists.txt**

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

`-G "Ninja"` 让 cmake 生成 Ninja 构建文件，构建阶段的输出风格也随之不同（如 `[2/2]` 进度）。在别的平台上可以换成 "Unix Makefiles" 或 Visual Studio 的生成器名称，而 CMakeLists.txt 一个字都不用改，这正是跨平台构建的体现。
