<#
.SYNOPSIS
    建或拆「当日记录」的开始菜单入口。

.DESCRIPTION
    只碰一个 .lnk：不带参数是建（可重复运行，能把坏掉的入口重建回来）；
    带 -Uninstall 是拆，并在配置存在时问一句是否连配置一起删。
    不复制程序、不写注册表、不碰日记数据。
#>
param([switch]$Uninstall)

$ErrorActionPreference = 'Stop'

$setupDir      = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot   = Split-Path -Parent $setupDir
$openScript    = Join-Path $projectRoot 'script\Open-DailyRecord.ps1'
$scriptDir     = Split-Path -Parent $openScript
$settingsPath  = Join-Path $scriptDir 'settings.ini'
$launcherScript = Join-Path $scriptDir 'Launch-DailyRecord.vbs'
$iconPath      = Join-Path $scriptDir 'DailyRecord.ico'
$programsDir   = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$shortcutPath  = Join-Path $programsDir '当日记录.lnk'
$wscriptExe    = Join-Path $env:SystemRoot 'System32\wscript.exe'

function Install-Shortcut {
    if (-not (Test-Path -LiteralPath $openScript))     { throw ('主脚本不存在：' + $openScript) }
    if (-not (Test-Path -LiteralPath $launcherScript)) { throw ('启动壳不存在：' + $launcherScript) }
    if (-not (Test-Path -LiteralPath $iconPath))       { throw ('图标不存在：' + $iconPath) }
    if (-not (Test-Path -LiteralPath $programsDir))    { throw ('开始菜单目录不存在：' + $programsDir) }

    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath       = $wscriptExe
    $shortcut.Arguments        = '"' + $launcherScript + '"'
    $shortcut.WorkingDirectory = $scriptDir
    $shortcut.IconLocation     = $iconPath + ',0'
    $shortcut.Description      = '打开当日记录'
    $shortcut.Save()

    Write-Host ''
    Write-Host ('已创建：' + $shortcutPath)
    Write-Host ('指向  ：' + $launcherScript + '（wscript 隐藏窗口）')
    Write-Host ('图标  ：' + $iconPath)
    Write-Host '验证  ：Win+S 输入「当日」，第一项就是这个入口。'
}

function Uninstall-Shortcut {
    if (Test-Path -LiteralPath $shortcutPath) {
        Remove-Item -LiteralPath $shortcutPath -Force
        Write-Host ('已移除入口：' + $shortcutPath)
    } else {
        Write-Host ('入口本就不在：' + $shortcutPath)
    }

    if (Test-Path -LiteralPath $settingsPath) {
        $answer = Read-Host '连配置一起删吗？日记本身不会被动 (y/N)'
        if ($answer -match '^[yY]') {
            Remove-Item -LiteralPath $settingsPath -Force
            Write-Host ('已删除配置：' + $settingsPath)
        } else {
            Write-Host ('配置保留：' + $settingsPath)
        }
    }

    Write-Host '日记数据一直没动过。'
}

try {
    if ($Uninstall) { Uninstall-Shortcut } else { Install-Shortcut }
}
catch {
    Write-Host ('失败：' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
