#!/usr/bin/env python3
"""解析 docs/ 下的 md 文件，生成 lib/data/commands_*.dart 数据文件。

用法：  python tool/gen_data.py
注意：  会覆盖 lib/data/commands_*.dart，不会碰 docs/ 目录。
"""
import os
import re
import glob

DOCS_DIR = 'docs'
OUTPUT_DIR = 'lib/data'

# 文件夹名 -> (CategoryId 常量名, dart 文件名, 变量名)
CATEGORY_MAP = {
    '文件与目录':     ('file',      'commands_file.dart',      'fileCommands'),
    '文本处理':       ('text',      'commands_text.dart',      'textCommands'),
    '搜索与查找':     ('search',    'commands_search.dart',    'searchCommands'),
    '系统信息':       ('system',    'commands_system.dart',    'systemCommands'),
    '进程管理':       ('process',   'commands_process.dart',   'processCommands'),
    '网络工具':       ('network',   'commands_network.dart',   'networkCommands'),
    '权限管理':       ('permission','commands_permission.dart','permissionCommands'),
    '压缩与归档':     ('archive',   'commands_archive.dart',   'archiveCommands'),
    '磁盘与文件系统': ('disk',      'commands_disk.dart',      'diskCommands'),
    '用户与组':       ('user',      'commands_user.dart',      'userCommands'),
    '软件包管理':     ('package',   'commands_package.dart',   'packageCommands'),
    '系统服务':       ('service',   'commands_service.dart',   'serviceCommands'),
    'Shell 内建':    ('shell',     'commands_shell.dart',     'shellCommands'),
    '系统监控与排障': ('monitor',   'commands_monitor.dart',   'monitorCommands'),
    '编译与构建':     ('build',     'commands_build.dart',     'buildCommands'),
}


def dart_escape_triple(s: str) -> str:
    """把字符串转义后嵌入 Dart '''...''' 三引号字符串。"""
    s = s.replace('\\', '\\\\')
    s = s.replace('$', '\\$')
    s = s.replace("'", "\\u0027")
    return s


def dart_escape_single(s: str) -> str:
    """把字符串转义后嵌入 Dart '...' 单引号字符串。"""
    s = s.replace('\\', '\\\\')
    s = s.replace("'", "\\'")
    s = s.replace('$', '\\$')
    return s


def parse_md_file(filepath: str) -> dict:
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    name = ''
    sections = {}
    current_section = None
    current_lines = []
    in_code = False  # 跟踪 ``` 代码块，避免把代码里的 # 行误判为标题/小节

    for line in content.split('\n'):
        stripped = line.lstrip()

        # 代码块开关（``` 或 ```bash 等）
        if stripped.startswith('```'):
            in_code = not in_code
            current_lines.append(line)
            continue

        if not in_code:
            # 只在第一行的 # 标题处取命令名，忽略代码块内的 # 注释
            if not name and line.startswith('# ') and not line.startswith('## '):
                name = line[2:].strip()
                continue
            if line.startswith('## '):
                if current_section is not None:
                    sections[current_section] = '\n'.join(current_lines).strip()
                current_section = line[3:].strip()
                current_lines = []
                continue
        current_lines.append(line)

    if current_section is not None:
        sections[current_section] = '\n'.join(current_lines).strip()

    return {
        'name': name,
        'function': sections.get('功能', ''),
        'basicUsage': sections.get('基本用法', ''),
        'options': sections.get('常用选项', ''),
        'examples': sections.get('常用用法示例', ''),
    }


def generate_dart_file(category_id: str, var_name: str, commands: list) -> str:
    entries = []
    for cmd in commands:
        entry = (
            "  LinuxCommand(\n"
            f"    name: '{dart_escape_single(cmd['name'])}',\n"
            f"    category: CategoryId.{category_id},\n"
            f"    function: '{dart_escape_single(cmd['function'])}',\n"
            f"    basicUsage: '''{dart_escape_triple(cmd['basicUsage'])}''',\n"
            f"    options: '''{dart_escape_triple(cmd['options'])}''',\n"
            f"    examples: '''{dart_escape_triple(cmd['examples'])}''',\n"
            "  ),"
        )
        entries.append(entry)

    return (
        "import '../models/command.dart';\n"
        "\n"
        f"final List<LinuxCommand> {var_name} = [\n"
        + '\n'.join(entries) + '\n'
        "];\n"
    )


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    total = 0
    for folder_name, (cat_id, dart_file, var_name) in CATEGORY_MAP.items():
        folder_path = os.path.join(DOCS_DIR, folder_name)
        if not os.path.isdir(folder_path):
            print(f'WARN: missing folder {folder_path}')
            continue

        commands = []
        for md_path in sorted(glob.glob(os.path.join(folder_path, '*.md'))):
            commands.append(parse_md_file(md_path))

        code = generate_dart_file(cat_id, var_name, commands)
        out_path = os.path.join(OUTPUT_DIR, dart_file)
        with open(out_path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(code)

        total += len(commands)
        print(f'{dart_file}: {len(commands)} commands')

    print(f'Total: {total} commands')


if __name__ == '__main__':
    main()
