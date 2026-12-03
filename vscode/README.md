操作系统：Windows 11

### 安装步骤
创建配置文件的软链接，指向Git仓库的配置

方式一：CMD 执行命令（以管理员身份打开 ）
```bash
mklink "%APPDATA%\Code\User\settings.json" D:\www\02config\vscode\settings.json
mklink "%APPDATA%\Code\User\keybindings.json" D:\www\02config\vscode\keybindings.json
mklink /D "%APPDATA%\Code\User\snippets" D:\www\02config\vscode\snippets  // 目录需要加 /D 参数
```

方式二：PowerShell 对应命令
```bash
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\settings.json" -Target "D:\www\02config\vscode\settings.json"
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\keybindings.json" -Target "D:\www\02config\vscode\keybindings.json"
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\snippets" -Target "D:\www\02config\vscode\snippets"
```