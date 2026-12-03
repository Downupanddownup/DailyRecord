<#
.SYNOPSIS
    打开当日记录；不存在则按日期创建。

.DESCRIPTION
    只做三件事：读配置、定位今天的记录文件（缺失则建空文件）、交给编辑器打开。
    不写内容、不删文件、不覆盖已有文件；配置仅在缺失时生成默认值。
#>

$ErrorActionPreference = 'Stop'

$DefaultSettings = @'
[DailyRecord]
Root=D:\PersonWorkSpace\日记

[Editor]
Path=D:\PersonWorkSpace\AiProcessEditor\release\ai-process-editor.exe
'@

function Show-OpenFailure {
    param([string]$Message)
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show($Message, '当日记录打不开', 'OK', 'Error') | Out-Null
}

function Read-Settings {
    param([Parameter(Mandatory)][string]$Path)
    $map = @{}
    $section = ''
    foreach ($line in (Get-Content -LiteralPath $Path -Encoding UTF8)) {
        $t = $line.Trim()
        if ($t -eq '' -or $t.StartsWith(';') -or $t.StartsWith('#')) { continue }
        if ($t -match '^\[(.+)\]$') { $section = $Matches[1].Trim(); continue }
        if ($t -match '^([^=]+)=(.*)$') { $map["$section.$($Matches[1].Trim())"] = $Matches[2].Trim() }
    }
    return $map
}

try {
    $scriptDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
    $settingsPath = Join-Path $scriptDir 'settings.ini'

    if (-not (Test-Path -LiteralPath $settingsPath)) {
        $utf8Bom = New-Object System.Text.UTF8Encoding($true)
        [System.IO.File]::WriteAllText($settingsPath, $DefaultSettings, $utf8Bom)
    }

    $settings = Read-Settings -Path $settingsPath
    $root     = $settings['DailyRecord.Root']
    $editor   = $settings['Editor.Path']

    if (-not $root)   { throw 'settings.ini 缺少 [DailyRecord] Root。' }
    if (-not $editor) { throw 'settings.ini 缺少 [Editor] Path。' }
    if (-not (Test-Path -LiteralPath $editor)) { throw ('编辑器不存在：' + $editor) }

    $today  = Get-Date
    $dayDir = Join-Path $root ('need\{0:yyyy}\{0:MM}' -f $today)
    $file   = Join-Path $dayDir ('{0:yyyy-MM-dd}.txt' -f $today)

    if (-not (Test-Path -LiteralPath $dayDir)) { New-Item -ItemType Directory -Path $dayDir -Force | Out-Null }
    if (-not (Test-Path -LiteralPath $file))   { New-Item -ItemType File -Path $file | Out-Null }

    Start-Process -FilePath $editor -ArgumentList ('"' + $file + '"')
}
catch {
    Show-OpenFailure $_.Exception.Message
    exit 1
}
