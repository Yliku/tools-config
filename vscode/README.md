# VS Code 配置文件管理

在 Windows 11 中，通过 Git 仓库统一管理 VS Code 配置文件，并使用**符号链接（Symbolic Link）**将配置文件关联到 VS Code 默认配置目录。这样，只需要维护 Git 仓库中的配置文件，即可实现配置同步和版本管理。

## 一、配置说明

VS Code 用户配置文件默认存放在： `%APPDATA%\Code\User\`

本项目中的配置文件存放在： `D:\www\tools-config\vscode\`

目录结构如下：

```text
vscode/
├── settings.json       # VS Code 用户设置
├── keybindings.json    # VS Code 键盘快捷键
└── snippets/           # 用户代码片段
```

## 二、安装步骤

### 1. 删除原有配置文件

创建符号链接之前，需要先删除或备份 VS Code 默认配置目录： `%APPDATA%\Code\User\` 中已有的同名文件或目录：

- `settings.json`
- `keybindings.json`
- `snippets/`

**注意：** 如果原有配置中包含尚未同步的设置或代码片段，建议先备份，避免数据丢失。

### 2. 创建符号链接

根据使用习惯，选择 CMD 或 PowerShell 中的一种方式即可。 

两种启动终端的方式均需要以管理员身份打开：

- 方式一：在 Windows 搜索栏输入 `cmd/powershell`，右键选择「以管理员身份运行」。
- 方式二：按下 `Win + R`，输入 `cmd/powershell`，然后按下 `Ctrl + Shift + Enter`。


#### 方式一：CMD（以管理员身份），执行以下命令：

```cmd
mklink "%APPDATA%\Code\User\settings.json" "D:\www\tools-config\vscode\settings.json"

mklink "%APPDATA%\Code\User\keybindings.json" "D:\www\tools-config\vscode\keybindings.json"

mklink /D "%APPDATA%\Code\User\snippets" "D:\www\tools-config\vscode\snippets"
```

**参数说明：**

| 参数 | 说明 |
| --- | --- |
| `mklink` | 创建符号链接 |
| `/D` | 创建目录符号链接 |
| 不带 `/D` | 创建文件符号链接 |

#### 方式二：PowerShell（以管理员身份），执行以下命令

```powershell
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\settings.json" -Target "D:\www\tools-config\vscode\settings.json"

New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\keybindings.json" -Target "D:\www\tools-config\vscode\keybindings.json"

New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\snippets" -Target "D:\www\tools-config\vscode\snippets"
```

**参数说明：**

| 参数 | 说明 |
| --- | --- |
| `New-Item` | 创建项目 |
| `-ItemType SymbolicLink` | 指定创建符号链接 |
| `-Path` | 指定符号链接的路径 |
| `-Target` | 指定目标文件或目录 |

## 三、验证符号链接

创建完成后，可以通过以下命令检查符号链接是否创建成功。

**CMD：**

```cmd
dir "%APPDATA%\Code\User"
```

**PowerShell：**

```powershell
Get-ChildItem "$env:APPDATA\Code\User" | Format-Table Name, LinkType, Target
```

如果创建成功，可以看到对应文件或目录的链接信息。

## 四、注意事项

1. **配置统一管理：** 日常修改 VS Code 配置时，实际上修改的是 Git 仓库中的文件。
2. **Git 版本管理：** 可以通过 Git 跟踪配置变化，方便在不同设备之间同步。
3. **目录链接：** `snippets` 是目录，因此 CMD 需要使用 `/D` 参数。
4. **权限要求：** 创建符号链接通常需要管理员权限。如果 Windows 已启用开发人员模式，也可以在满足相关条件时免管理员创建。
5. **VS Code 运行状态：** 建议创建符号链接前关闭 VS Code，避免配置文件被占用或产生写入冲突。