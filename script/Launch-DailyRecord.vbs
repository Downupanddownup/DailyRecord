' Silent launcher: the Start Menu shortcut points to wscript.exe, which runs
' this file and starts the daily-record script with no console window (0 = hidden).
' ASCII only - wscript is picky about encoding. Path is derived, never hardcoded.
Dim fso, here, ps1
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
ps1 = here & "\Open-DailyRecord.ps1"
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & ps1 & """", 0, False
