操作系统：Windows 11

### 安装步骤
1. 需要删除原有对应路径的配置文件，才能成功创建软连接
2. 创建配置文件的软链接，指向Git仓库的配置  
以管理员身份打开 CMD/PowerShell：  
方式一： 搜索栏 - 输入 `cmd/powershell` - 右键"命令行提示符" - 选择"以管理员身份运行"  
方式二： `Win + R` - 输入 `cmd/powershell` - 按下 `Ctrl + Shift + Enter`  

#### CMD（以管理员身份打开）的方式创建 软链接
```bash
mklink "%APPDATA%\Code\User\settings.json" D:\www\tools-config\vscode\settings.json
mklink "%APPDATA%\Code\User\keybindings.json" D:\www\tools-config\vscode\keybindings.json
mklink /D "%APPDATA%\Code\User\snippets" D:\www\tools-config\vscode\snippets  // 目录需要加 /D 参数
```

#### PowerShell（以管理员身份打开）的方式创建 软链接
```bash
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\settings.json" -Target "D:\www\tools-config\vscode\settings.json"
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\keybindings.json" -Target "D:\www\tools-config\vscode\keybindings.json"
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\snippets" -Target "D:\www\tools-config\vscode\snippets"
```