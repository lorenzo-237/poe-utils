#Requires AutoHotkey v2
#SingleInstance Force

CoordMode "Mouse", "Screen"
SetKeyDelay 0, 30
SetMouseDelay -1

; ===========================================================
;  FICHIER INI — persistance des préférences
; ===========================================================
global iniFile := A_ScriptDir "\grid_clicker.ini"

global zx1 := Integer(IniRead(iniFile, "Zone", "x1", "0"))
global zy1 := Integer(IniRead(iniFile, "Zone", "y1", "0"))
global zx2 := Integer(IniRead(iniFile, "Zone", "x2", "0"))
global zy2 := Integer(IniRead(iniFile, "Zone", "y2", "0"))

global colsSaved := Integer(IniRead(iniFile, "Grid", "cols", "12"))
global rowsSaved := Integer(IniRead(iniFile, "Grid", "rows", "5"))
global ctrlSaved := Integer(IniRead(iniFile, "Combo", "ctrl", "1"))
global shiftSaved := Integer(IniRead(iniFile, "Combo", "shift", "0"))
global altSaved := Integer(IniRead(iniFile, "Combo", "alt", "0"))
global clickSaved := IniRead(iniFile, "Combo", "click", "left")
global sleepSaved        := Integer(IniRead(iniFile, "Prefs", "sleep",         "180"))
global repeatSaved       := Integer(IniRead(iniFile, "Prefs", "repeat",        "1"))
global pauseEnabledSaved := Integer(IniRead(iniFile, "Prefs", "pause_enabled", "0"))
global pauseEverySaved   := Integer(IniRead(iniFile, "Prefs", "pause_every",   "20"))
global stopKeySaved := IniRead(iniFile, "Prefs", "stop_key", "Alt+Z")
global winXSaved := Integer(IniRead(iniFile, "Window", "x", "-1"))
global winYSaved := Integer(IniRead(iniFile, "Window", "y", "-1"))

; ===========================================================
;  ÉTAT GLOBAL
; ===========================================================
global running := false
global activeHotkey := ""
global selecting := false
global overlay := 0
global bTop := 0, bBottom := 0, bLeft := 0, bRight := 0
global instrGui := 0
global startX := 0, startY := 0

global stopKeyList := ["Alt+Z", "F9", "F10", "F11", "F12",
    "Ctrl+F9", "Ctrl+F10", "Ctrl+F11", "Ctrl+F12"]

; ===========================================================
;  INTERFACE GRAPHIQUE
; ===========================================================
global myGui := Gui("+AlwaysOnTop", "Grid Clicker")
myGui.SetFont("s10", "Segoe UI")
myGui.MarginX := 14
myGui.MarginY := 10

; ── Zone ──────────────────────────────────────────────────
myGui.Add("Text", "xm cNavy", "▸ Zone")
myGui.Add("Button", "xm y+4 w280 h24", "Sélectionner la zone").OnEvent("Click", OnSelectZone)
global zoneLabel := myGui.Add("Text", "xm y+4 w280 h18",
    (zx1 = 0 && zx2 = 0) ? "Aucune zone sélectionnée" : FormatZoneLabel())

; ── Grille ────────────────────────────────────────────────
myGui.Add("Text", "xm y+10 w280 0x10")
myGui.Add("Text", "xm y+6 cNavy", "▸ Grille")
myGui.Add("Text", "xm y+4 0x200", "Colonnes :")
global colsEdit := myGui.Add("Edit", "x+6 w50 Center", colsSaved)
myGui.Add("Text", "x+14 0x200", "Lignes :")
global rowsEdit := myGui.Add("Edit", "x+6 w50 Center", rowsSaved)

; ── Combinaison de touches ────────────────────────────────
myGui.Add("Text", "xm y+10 w280 0x10")
myGui.Add("Text", "xm y+6 cNavy", "▸ Combinaison de touches")

myGui.Add("Text", "xm y+4", "Modificateurs :")
global ctrlChk := myGui.Add("CheckBox", "x+8 Checked" ctrlSaved, "Ctrl")
global shiftChk := myGui.Add("CheckBox", "x+8 Checked" shiftSaved, "Shift")
global altChk := myGui.Add("CheckBox", "x+8 Checked" altSaved, "Alt")

myGui.Add("Text", "xm y+6", "Bouton souris :")
global clickLeftRad := myGui.Add("Radio", "x+8" (clickSaved = "left" ? " Checked" : ""), "Gauche")
global clickRightRad := myGui.Add("Radio", "x+10" (clickSaved = "right" ? " Checked" : ""), "Droit")

; Affichage de la combinaison résultante (lecture seule)
global comboEdit := myGui.Add("Edit", "xm y+6 w280 h22 ReadOnly Center")

ctrlChk.OnEvent("Click", OnComboChange)
shiftChk.OnEvent("Click", OnComboChange)
altChk.OnEvent("Click", OnComboChange)
clickLeftRad.OnEvent("Click", OnComboChange)
clickRightRad.OnEvent("Click", OnComboChange)

; ── Paramètres ────────────────────────────────────────────
myGui.Add("Text", "xm y+10 w280 0x10")
myGui.Add("Text", "xm y+6 cNavy", "▸ Paramètres")

myGui.Add("Text", "xm y+4 0x200", "Délai entre clics (ms) :")
global sleepEdit := myGui.Add("Edit", "x+8 w70 Center", sleepSaved)

myGui.Add("Text", "xm y+6 0x200", "Répétitions par cellule :")
global repeatEdit := myGui.Add("Edit", "x+8 w50 Center", repeatSaved)

global pauseChk  := myGui.Add("CheckBox", "xm y+8 Checked" pauseEnabledSaved, "Pause toutes les")
global pauseEdit := myGui.Add("Edit", "x+8 w50 Center", pauseEverySaved)
myGui.Add("Text", "x+6 0x200", "cellules")

myGui.Add("Text", "xm y+8 0x200", "Touche d'arrêt :")
global stopKeyDrop := myGui.Add("DropDownList", "x+8 w130", stopKeyList)
stopKeyDrop.Value := FindInList(stopKeyList, stopKeySaved)
stopKeyDrop.OnEvent("Change", OnStopKeyChange)

; ── Boutons principaux ────────────────────────────────────
myGui.Add("Text", "xm y+10 w280 0x10")
myGui.Add("Button", "xm y+8 w135 h30 Default", "▶  Lancer").OnEvent("Click", StartMacro)
myGui.Add("Button", "x+10 w135 h30", "■  Arrêter").OnEvent("Click", StopMacro)

; ── Log visuel ────────────────────────────────────────────
myGui.Add("Text", "xm y+10 w280 0x10")
myGui.Add("Text", "xm y+6 cNavy", "▸ Log")
global logEdit := myGui.Add("Edit", "xm y+4 w280 h130 ReadOnly Multi -Wrap VScroll")
myGui.Add("Button", "xm y+4 w280 h22", "Effacer le log").OnEvent("Click", (*) => logEdit.Value := "")

myGui.OnEvent("Close", OnClose)
if winXSaved >= 0 && winYSaved >= 0
    myGui.Show("w308 x" winXSaved " y" winYSaved)
else
    myGui.Show("w308")

UpdateComboLabel()
RegisterStopHotkey(stopKeyList[stopKeyDrop.Value])

; ===========================================================
;  FONCTIONS UTILITAIRES
; ===========================================================

FormatZoneLabel() {
    global zx1, zy1, zx2, zy2
    return "X1:" zx1 "  Y1:" zy1 "  X2:" zx2 "  Y2:" zy2
}

FindInList(list, val) {
    for i, v in list
        if v = val
            return i
    return 1
}

; Reconstruit le texte de la combinaison dans la zone de texte
UpdateComboLabel() {
    global ctrlChk, shiftChk, altChk, clickLeftRad, comboEdit
    parts := []
    if ctrlChk.Value
        parts.Push("Ctrl")
    if shiftChk.Value
        parts.Push("Shift")
    if altChk.Value
        parts.Push("Alt")
    parts.Push(clickLeftRad.Value ? "Clic gauche" : "Clic droit")
    result := parts[1]
    loop parts.Length - 1
        result .= " + " parts[A_Index + 1]
    comboEdit.Value := result
}

SavePrefs() {
    global iniFile, zx1, zy1, zx2, zy2, colsEdit, rowsEdit
    global ctrlChk, shiftChk, altChk, clickLeftRad, sleepEdit, repeatEdit, pauseChk, pauseEdit, stopKeyDrop, stopKeyList
    IniWrite zx1, iniFile, "Zone", "x1"
    IniWrite zy1, iniFile, "Zone", "y1"
    IniWrite zx2, iniFile, "Zone", "x2"
    IniWrite zy2, iniFile, "Zone", "y2"
    IniWrite colsEdit.Value, iniFile, "Grid", "cols"
    IniWrite rowsEdit.Value, iniFile, "Grid", "rows"
    IniWrite ctrlChk.Value, iniFile, "Combo", "ctrl"
    IniWrite shiftChk.Value, iniFile, "Combo", "shift"
    IniWrite altChk.Value, iniFile, "Combo", "alt"
    IniWrite (clickLeftRad.Value ? "left" : "right"), iniFile, "Combo", "click"
    IniWrite sleepEdit.Value,  iniFile, "Prefs", "sleep"
    IniWrite repeatEdit.Value, iniFile, "Prefs", "repeat"
    IniWrite pauseChk.Value,   iniFile, "Prefs", "pause_enabled"
    IniWrite pauseEdit.Value,  iniFile, "Prefs", "pause_every"
    IniWrite stopKeyList[stopKeyDrop.Value], iniFile, "Prefs", "stop_key"
}

RegisterStopHotkey(key) {
    global activeHotkey
    if activeHotkey != ""
        Hotkey activeHotkey, "Off"
    ahkKey := StrReplace(StrReplace(StrReplace(key, "Ctrl+", "^"), "Alt+", "!"), "Shift+", "+")
    ; Le préfixe "*" permet au hotkey de se déclencher même si d'autres
    ; modificateurs sont tenus (ex : Ctrl maintenu pendant la macro)
    Hotkey "*" ahkKey, StopMacro, "On"
    activeHotkey := "*" ahkKey
}

ReleaseModifiers() {
    Send "{Ctrl up}{Shift up}{Alt up}"
    Sleep 10
}

; Ajoute une ligne en haut du log (plus récent en premier) avec horodatage
AppendLog(msg) {
    global logEdit
    ts := FormatTime(, "HH:mm:ss")
    logEdit.Value := "[" ts "]  " msg "`n" logEdit.Value
}

SaveWindowPos(*) {
    global myGui, iniFile
    myGui.GetPos(&wx, &wy)
    IniWrite wx, iniFile, "Window", "x"
    IniWrite wy, iniFile, "Window", "y"
}

OnClose(*) {
    SaveWindowPos()
    ExitApp()
}

; ===========================================================
;  ÉVÉNEMENTS GUI
; ===========================================================

OnComboChange(*) {
    UpdateComboLabel()
    SavePrefs()
}

OnStopKeyChange(*) {
    global stopKeyList, stopKeyDrop
    RegisterStopHotkey(stopKeyList[stopKeyDrop.Value])
    SavePrefs()
}

; ===========================================================
;  SÉLECTION VISUELLE DE LA ZONE (overlay cliquer-glisser)
; ===========================================================

OnSelectZone(*) {
    global selecting, overlay, bTop, bBottom, bLeft, bRight, instrGui, startX, startY
    global myGui

    selecting := true
    myGui.Hide()

    overlay := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x20")
    overlay.BackColor := "000000"
    WinSetTransparent 140, overlay
    overlay.Show("x0 y0 w" A_ScreenWidth " h" A_ScreenHeight " NoActivate")

    instrGui := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x20")
    instrGui.SetFont("s11 bold", "Segoe UI")
    instrGui.BackColor := "FFFFFF"
    instrGui.MarginX := 16
    instrGui.MarginY := 10
    instrGui.Add("Text", "c009900",
        "Cliquer-glisser pour définir la zone   •   Échap pour annuler")
    instrGui.Show("Hide NoActivate")
    instrGui.GetPos(, , &gw, &gh)
    instrGui.Show("x" (A_ScreenWidth - gw) // 2 " y" (A_ScreenHeight - gh) // 3 " NoActivate")

    while !GetKeyState("LButton", "P") {
        if GetKeyState("Escape", "P") {
            overlay.Destroy()
            instrGui.Destroy()
            selecting := false
            myGui.Show()
            return
        }
        Sleep 10
    }

    selecting := false
    MouseGetPos &startX, &startY

    bTop := MakeBar(startX, startY, 1, 2)
    bBottom := MakeBar(startX, startY, 1, 2)
    bLeft := MakeBar(startX, startY, 2, 1)
    bRight := MakeBar(startX, startY, 2, 1)

    SetTimer DrawRect, 10
}

MakeBar(x, y, w, h) {
    g := Gui("-Caption +AlwaysOnTop +ToolWindow")
    g.BackColor := "FF4400"
    g.Show("x" x " y" y " w" w " h" h " NoActivate")
    return g
}

DrawRect() {
    global startX, startY, overlay, bTop, bBottom, bLeft, bRight, instrGui
    global zx1, zy1, zx2, zy2, zoneLabel, myGui

    MouseGetPos &mx, &my
    rx1 := Min(startX, mx), ry1 := Min(startY, my)
    rx2 := Max(startX, mx), ry2 := Max(startY, my)
    w := Max(rx2 - rx1, 1)
    h := Max(ry2 - ry1, 1)

    bTop.Move(rx1, ry1, w, 2)
    bBottom.Move(rx1, ry2, w, 2)
    bLeft.Move(rx1, ry1, 2, h)
    bRight.Move(rx2, ry1, 2, h)

    if !GetKeyState("LButton", "P") {
        SetTimer DrawRect, 0
        overlay.Destroy()
        instrGui.Destroy()
        bTop.Destroy(), bBottom.Destroy(), bLeft.Destroy(), bRight.Destroy()

        zx1 := rx1, zy1 := ry1
        zx2 := rx2, zy2 := ry2
        zoneLabel.Value := FormatZoneLabel()
        SavePrefs()
        myGui.Show()
    }
}

; ===========================================================
;  MACRO : parcours de la grille avec la combinaison choisie
; ===========================================================

StartMacro(*) {
    global running, zx1, zy1, zx2, zy2, colsEdit, rowsEdit, sleepEdit, repeatEdit, pauseChk, pauseEdit
    global ctrlChk, shiftChk, altChk, clickLeftRad

    if zx1 = 0 && zx2 = 0 {
        MsgBox "Veuillez d'abord sélectionner une zone.", "Grid Clicker", 48
        return
    }

    cols := Integer(colsEdit.Value)
    rows := Integer(rowsEdit.Value)
    if cols <= 0 || rows <= 0 {
        MsgBox "Colonnes et lignes doivent être supérieures à 0.", "Grid Clicker", 48
        return
    }

    sleepMs      := Max(Integer(sleepEdit.Value), 0)
    repeat       := Max(Integer(repeatEdit.Value), 1)
    pauseEnabled := pauseChk.Value
    pauseEvery   := Max(Integer(pauseEdit.Value), 1)
    SavePrefs()

    ; Construction dynamique des touches modificatrices
    modDown := ""
    modUp := ""
    if ctrlChk.Value
        modDown .= "{Ctrl down}", modUp .= "{Ctrl up}"
    if shiftChk.Value
        modDown .= "{Shift down}", modUp .= "{Shift up}"
    if altChk.Value
        modDown .= "{Alt down}", modUp .= "{Alt up}"

    clickType := clickLeftRad.Value ? "Left" : "Right"
    cellW := (zx2 - zx1) / cols
    cellH := (zy2 - zy1) / rows

    ; Délai de stabilisation entre le modificateur et le clic (ms).
    ; Augmenter cette valeur si le jeu ne détecte toujours pas le modificateur.
    preClickDelay := 40

    running := true
    AppendLog("▶ Lancer — " cols "×" rows " — ×" repeat " / cellule — délai " sleepMs "ms — " comboEdit.Value)

    ; Clic gauche simple au centre de la zone pour donner le focus à POE
    ; (le bouton "Lancer" ayant mis AHK au premier plan)
    AppendLog("→ Focus clic (centre zone)")
    Sleep 180
    Click "Left", zx1 + (zx2 - zx1) / 2, zy1 + (zy2 - zy1) / 2
    Sleep 100

    if modDown != "" {
        AppendLog("Send " modDown)
        Send modDown
    }

    cellCount := 0

    try {
        loop rows {
            r := A_Index
            loop cols {
                if !running
                    break
                c := A_Index
                cx := Round(zx1 + cellW / 2 + (c - 1) * cellW)
                cy := Round(zy1 + cellH / 2 + (r - 1) * cellH)
                AppendLog("[" r "," c "]  Move → (" cx ", " cy ")")
                MouseMove cx, cy, 0
                Loop repeat {
                    if !running
                        break
                    Sleep preClickDelay
                    AppendLog("[" r "," c "]  Click " clickType " ×" A_Index)
                    Click clickType
                    Sleep sleepMs
                }

                if !running
                    break

                cellCount++
                if pauseEnabled && Mod(cellCount, pauseEvery) = 0 {
                    ; Relâche les modificateurs avant d'afficher le dialogue
                    if modDown != ""
                        Send modUp
                    ReleaseModifiers()
                    AppendLog("⏸ Pause — " cellCount " cellules traitées")
                    result := MsgBox("Pause — " cellCount " cellules traitées.`n`nContinuer ou arrêter ?",
                        "Grid Clicker — Pause", "YesNo")
                    if result = "No" {
                        running := false
                        break
                    }
                    ; Réenclenche les modificateurs avant de reprendre
                    if modDown != ""
                        Send modDown
                }
            }
            if !running
                break
        }
    } finally {
        if modUp != "" {
            AppendLog("Send " modUp)
            Send modUp
        }
        ReleaseModifiers()
        running := false
        AppendLog("■ Terminé")
    }
}

StopMacro(*) {
    global running
    running := false
    ReleaseModifiers()
}
