# 当日记录

一天一份的文本记录：点一下打开今天的文件，没有就建空文件。给"随手记 + 打勾"用，不承担周报聚合。

## 怎么装

双击 `setup\安装.bat`，开始菜单里就会出现「当日记录」。之后 **Win+S 敲「当日」**，第一项即入口。

卸载：双击 `setup\卸载.bat`，会问一句是否连配置一起删；日记本身永远不动。

## 怎么用

1. Win+S 敲「当日」，回车。
2. 首次会建出 `日记\need\年\月\年-月-日.txt` 并打开。
3. 需要打勾时手改字符：`[ ]` → `[x]`。

## 配置

`script\settings.ini`（首次运行时自动生成）：

```ini
[DailyRecord]
Root=D:\PersonWorkSpace\日记

[Editor]
Path=D:\PersonWorkSpace\AiProcessEditor\release\ai-process-editor.exe
```

改 `Root` 换数据位置；改 `Editor.Path` 换编辑器。改完不用重装。

## 目录

```
script\  Open-DailyRecord.ps1    唯一的日常动作：打开当日记录
         Launch-DailyRecord.vbs  无窗口启动壳（快捷方式 → wscript → 这里）
         DailyRecord.ico         快捷方式图标
         settings.ini            本机配置（不入库）
setup\   DailyRecordShortcut.ps1 建/拆开始菜单入口
         安装.bat / 卸载.bat      双击入口
```

数据侧的 `need\` 是编辑器的"仓库根"标记，让左侧目录树停在整库而不是某个月。

## 不做

写模板内容、点击打勾、跨日搬运、周报聚合、wolai 历史迁移、开机自启。
