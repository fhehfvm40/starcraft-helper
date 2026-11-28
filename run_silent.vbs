Set WshShell = CreateObject("WScript.Shell")
WshShell.Run "powershell -WindowStyle Hidden -ExecutionPolicy Bypass -NoProfile -File """ & Replace(WScript.ScriptFullName, WScript.ScriptName, "") & "StarCraft_Overlay.ps1""", 0, False
