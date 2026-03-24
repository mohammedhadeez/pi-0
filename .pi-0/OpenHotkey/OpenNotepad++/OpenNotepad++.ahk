#Requires AutoHotkey v2.0

; Ctrl+Win+Alt+N opens a fresh Notepad++ instance (new tab)
^#!n::{
    Run '"C:\Program Files\Notepad++\notepad++.exe" -multiInst -nosession'
}

; Ctrl+Win+Alt+Shift+N opens a fresh Notepad++ instance maximized
^#!+n::{
    Run '"C:\Program Files\Notepad++\notepad++.exe" -multiInst -nosession'
    WinWait "ahk_exe notepad++.exe"
    WinMaximize "ahk_exe notepad++.exe"
}