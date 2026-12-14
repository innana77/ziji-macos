<div align="center">

# 字迹 · Ziji

**在 Mac 菜单栏里，看见自己每天打了多少字。**

A local keystroke counter for macOS with a customizable Chinese character estimate.

[下载 v1.0.0](https://github.com/innana77/ziji-macos/releases/download/v1.0.0/Ziji-1.0.0-arm64.zip) · [English](README.en.md) · [反馈问题](https://github.com/innana77/ziji-macos/issues) · [MIT](LICENSE)

<img src="preview.png" width="360" alt="字迹面板示例，展示今日敲击次数、估算字数、小时趋势和应用分布">

<sub>示例数据 · 中文界面 · macOS 13+ · Apple 芯片</sub>

</div>

## 开始使用

1. [下载 ZIP](https://github.com/innana77/ziji-macos/releases/tag/v1.0.0)，解压后把「字迹.app」拖入「应用程序」，双击打开。应用只出现在菜单栏。
2. 用你习惯的输入法打一段话。约 3 秒后，点击菜单栏的键盘图标，查看今日次数、估算字数、每小时分布和常用应用。
3. 用左右箭头翻看历史，点日期回到今天。「看近 7 天」显示截至所选日期的趋势。每周从周一开始。
4. 随时点「暂停统计」。齿轮设置中可以关闭应用分类、隐藏菜单栏数字、调整换算比例或开启登录启动。默认不随登录启动。

> 安装包使用本地临时签名，未经 Apple 公证。macOS 可能阻止首次运行。也可以按下方步骤自行编译，无需关闭系统安全保护。

## 字数怎么算？

字迹约每 3 秒读取一次系统累计按键次数，切换应用时也会结算。敲击次数是计数值，**字数是估算值**。默认每 3.5 次估算为 1 个字。比如照着 100 字的中文打了一遍，计数增加 420，就把每字平均敲击调为 4.2。修改比例会重算历史估值，原始次数不变。

- 拼音、选词、删除、方向键和快捷键中的普通键都会计入。单独按修饰键和长按自动重复不计。粘贴只计按键，不计粘贴的内容。
- 快速切换应用时归类可能略有偏差。跨小时或午夜的增量归入采样时刻。退出或暂停期间不补计。

## 隐私与数据

字迹不读取具体按键、输入内容、剪贴板或屏幕，不联网，无需输入监控或辅助功能权限。系统计数可能包含密码框中的敲击次数，无法单独排除。

设置、每小时次数和每日各应用的名称及次数仅保存在本机的 `~/Library/Application Support/ZijiLocal/stats.json`。应用分类默认开启，关闭后停止新增分类。可在设置中打开数据文件夹或清空记录。数据有变化时约 30 秒保存一次，正常退出时也会保存。

## 从源码构建

安装 Xcode 命令行工具，在仓库根目录执行以下命令。重新构建前请先退出字迹。

```sh
zsh build.sh
open 字迹.app
```

运行统计逻辑测试

```sh
mkdir -p build
swiftc Stats.swift Tests.swift -o build/tests
./build/tests
```

[英文说明](README.en.md) · [MIT 许可证](LICENSE) · © 2026 innana77
