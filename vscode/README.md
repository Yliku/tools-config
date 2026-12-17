# VS Code 配置文件管理

在 Windows 11 中，通过 Git 仓库统一管理 VS Code 配置文件，并使用**符号链接（Symbolic Link）**将配置文件关联到 VS Code 默认配置目录。这样，只需要维护 Git 仓库中的配置文件，即可实现配置同步和版本管理。

## 一、配置说明
VS Code 用户配置文件默认存放在： `%APPDATA%\Code\User\`

目录结构如下：
```text
vscode/
├── php-cs-fixer        # 保存PHP文件时，自动格式化工具 php-cs-fixer 的配置文件
│   ├── config.php
│   └── laravel-pint-preset.php
├── scripts\
│   ├── extensions-windows.txt  # 扩展列表，通过 code --list-extensions 命令获取已安装的扩展名
│   ├── extensions-export.ps1   # 一键导出扩展，在 PowerShell下执行该文件，自动导出VSCode已安装的扩展
├── snippets/           # 用户代码片段
├── install.ps1
├── keybindings.json    # VS Code 键盘快捷键
├── README.md
├── settings-wsl.json
└── settings.json       # VS Code 用户设置
```

## 二、安装步骤 
在 PowerShell 5/7 中（以管理员身份打开）运行 `install.ps1` 文件，该文件会自动完成以下事情： 

1. Windows中，备份 VS Code 默认配置目录（`%APPDATA%\Code\User`）下原有的 配置文件 和 目录：  
    - `settings.json`  
    - `keybindings.json`  
    - `snippets/`  

2. 创建软连接： 
    - Windows 中，在 `%APPDATA%\Code\User`文件夹下创建 上述已备份文件 对应的符号链接 指向该 Git仓库对应的文件
    - WSL中，在 `~/.vscode-server/data/Machine/` 文件夹下创建： 
        - `settings.json` 的 符号链接 指向该 Git仓库的 `settings-wsl.json`
        - `php-cs-fixer` 的 符号链接 指向该 Git仓库的 `php-cs-fixer文件夹`

3. 自动安装 `scripts\extensions-windows.txt` 中所有的扩展

## 三、验证符号链接 
在Windows文件夹地址栏中输入：  `%APPDATA%\Code\User`  来查看是否创建成功

## 四、注意事项 
1. **权限要求：** 创建符号链接通常需要管理员权限
2. **VS Code 运行状态：** 建议创建符号链接前关闭 VS Code，避免配置文件被占用或产生写入冲突
3. Ubuntu 中 VS Code Server 对应的远程用户设置。 Windows 的用户设置会被 WSL 窗口复用，但 WSL 远程设置可以覆盖它们，还可考虑把远程设置也纳入 Git