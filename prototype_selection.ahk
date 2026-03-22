#Requires AutoHotkey v2

CoordMode "Mouse", "Screen"

global startX := 0, startY := 0
global overlay := 0, bTop := 0, bBottom := 0, bLeft := 0, bRight := 0

^+s:: StartSelection()  ; Ctrl + Shift + S

StartSelection() {
    global startX, startY, overlay, bTop, bBottom, bLeft, bRight

    ; Overlay sombre plein écran, transparent aux clics (+E0x20)
    overlay := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x20")
    overlay.BackColor := "000000"
    WinSetTransparent 160, overlay
    overlay.Show("x0 y0 w" A_ScreenWidth " h" A_ScreenHeight " NoActivate")

    ; Attendre le clic (passe à travers l'overlay grâce à E0x20)
    KeyWait "LButton", "D"
    MouseGetPos &startX, &startY

    bTop    := MakeBar(startX, startY, 1, 2)
    bBottom := MakeBar(startX, startY, 1, 2)
    bLeft   := MakeBar(startX, startY, 2, 1)
    bRight  := MakeBar(startX, startY, 2, 1)

    SetTimer DrawRect, 10
}

MakeBar(x, y, w, h) {
    g := Gui("-Caption +AlwaysOnTop +ToolWindow")
    g.BackColor := "FF4400"
    g.Show("x" x " y" y " w" w " h" h " NoActivate")
    return g
}

DrawRect() {
    global startX, startY, overlay, bTop, bBottom, bLeft, bRight

    MouseGetPos &x, &y

    x1 := Min(startX, x), y1 := Min(startY, y)
    x2 := Max(startX, x), y2 := Max(startY, y)
    w  := Max(x2 - x1, 1)
    h  := Max(y2 - y1, 1)

    bTop.Move(x1, y1, w, 2)
    bBottom.Move(x1, y2, w, 2)
    bLeft.Move(x1, y1, 2, h)
    bRight.Move(x2, y1, 2, h)

    if !GetKeyState("LButton", "P") {
        SetTimer DrawRect, 0
        overlay.Destroy()
        bTop.Destroy(), bBottom.Destroy(), bLeft.Destroy(), bRight.Destroy()
        MsgBox "Zone: " x1 "," y1 " -> " x2 "," y2
    }
}
