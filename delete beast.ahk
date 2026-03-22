#Requires AutoHotkey v2
#SingleInstance Force

global running := false

count := 20

+F1:: {
    global running
    running := true
    loop 20 {
        if !running
            break
        Send "{Ctrl down}"
        Click
        Send "{Ctrl up}"
        Sleep 650
    }
}

+F2:: {
    global running
    running := false
}
