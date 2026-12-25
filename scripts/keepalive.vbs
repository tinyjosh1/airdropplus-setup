' Reopens AirDropPlus.exe (in this script's folder) if it is not running.
' Run every 5 minutes by the "AirDropPlus keepalive" scheduled task. VBScript, so no window flashes up.
Option Explicit
Dim folder, running, shell
folder = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
Set running = GetObject("winmgmts:\\.\root\cimv2").ExecQuery("SELECT ProcessId FROM Win32_Process WHERE Name = 'AirDropPlus.exe'")
If running.Count = 0 Then
    Set shell = CreateObject("WScript.Shell")
    shell.CurrentDirectory = folder
    shell.Run """" & folder & "\AirDropPlus.exe""", 1, False
End If
