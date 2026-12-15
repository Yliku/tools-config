# Sublime Text 4 配置文件管理

操作系统：Windows 11（不同的操作系统mac/linux，在 sublime配置上会有微小的差别）

## 一、配置说明
用户配置文件默认存放在： `%APPDATA%\Sublime Text\Packages\User`

目录结构如下：
```text
sublimeText/
├── User
├── install.ps1
└── README.md
```

## 二、安装步骤 
1. 在 PowerShell 5/7 中（以管理员身份打开）运行 `install.ps1` 文件，该文件会自动完成以下事情：
    - 删除原本的配置文件： `%APPDATA%\Sublime Text\Packages\User`  
    - 创建 符号链接（`%APPDATA%\Sublime Text\Packages\User`） 指向该 Git仓库对应的 User文件夹

2. 安装 Package Control（扩展在装好 Package Control 后会自动安装），[官网安装指导](https://packagecontrol.io/installation)：
    - 打开sublime的控制台：`ctrl+shift+p`（Win/Linux）
    - 输入：`Install Package Control`，安装后重启sublime，这样所有的扩展包会自动安装上

## 三、安装的扩展
- ChineseLocalizations： 汉化
- ConverToUTF8： 中文文件正常显示
- Emmet： Web前端开发工具，代码自动补齐
- MarkdownGlance： 预览 Markdown文件，快捷键： Ctrl + Shift + V 
- Package Control： sublime的包管理插件
- Scss: 前端.scss文件代码高亮
- SideBarEnhancements： 增强侧边栏插件，[可用于浏览器预览](http://www.cnblogs.com/binstyle/p/5304842.html)
- Tailwind CSS： 语法识别
- Tailwind CSS Autocomplete： 自动补全
- Vue ： 前端vue框架，语法高亮
- Vuejs Snippets： vue标签自动补全