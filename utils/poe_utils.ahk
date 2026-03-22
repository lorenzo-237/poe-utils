#Requires AutoHotkey v2
#SingleInstance Force

SetKeyDelay 0, 30
SetMouseDelay -1
CoordMode "Mouse", "Screen"

configFile := "zone.ini"

; préférences utilisateur
; augmenter / diminuer ce temps pour modifier la vitesse entre les clics
sleep_time := 180
sleep_time_map := 200

; app
global selSection := "", selMacros := []
global startX := 0, startY := 0
global overlay := 0, bTop := 0, bBottom := 0, bLeft := 0, bRight := 0, instrGui := 0
global running := false
global selecting := false, cancelled := false

; ── Enregistrement des zones ──────────────
^F1:: SelectZone("ZONE", [{ label: "F2  (clic gauche)", section: "PARAM_F2" }, { label: "⇧F2 (clic droit)", section: "PARAM_SF2" }])
^F2:: SelectZone("ZONE2", [{ label: "F3  (shift+clic gauche)", section: "PARAM_F3" }])

; ── Macros ────────────────────────────────
F2:: TraverseZone("ZONE", "PARAM_F2", "left", "ctrl", sleep_time)
+F2:: TraverseZone("ZONE", "PARAM_SF2", "right", "ctrl", sleep_time)
F3:: TraverseZone("ZONE2", "PARAM_F3", "left", "shift", sleep_time_map)

*::
^*::
+*::
^NumpadMult::
+NumpadMult::
NumpadMult:: {  ; annuler macro en cours ou sélection visuelle
    global running, selecting, cancelled
    running := false
    cancelled := true
    selecting := false
    ReleaseModifiers()
}

; ─────────────────────────────────────────
;  Sélection visuelle
; ─────────────────────────────────────────
SelectZone(section, macros) {
    global selSection, selMacros, startX, startY
    global overlay, bTop, bBottom, bLeft, bRight, instrGui
    global selecting, cancelled

    selSection := section
    selMacros := macros
    selecting := true
    cancelled := false

    overlay := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x20")
    overlay.BackColor := "000000"
    WinSetTransparent 160, overlay
    overlay.Show("x0 y0 w" A_ScreenWidth " h" A_ScreenHeight " NoActivate")

    instrGui := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x20")
    instrGui.SetFont("s11 bold", "Segoe UI")
    instrGui.BackColor := "FFFFFF"
    instrGui.MarginX := 16
    instrGui.MarginY := 10
    instrGui.AddText("c009900", "[ " section " ]  Cliquer-glisser pour définir la zone   •   Touche '*' pour annuler")
    instrGui.Show("Hide NoActivate")
    instrGui.GetPos(, , &gw, &gh)
    gx := (A_ScreenWidth - gw) / 2
    gy := (A_ScreenHeight - gh) / 3
    instrGui.Show("x" gx " y" gy " NoActivate")

    while !GetKeyState("LButton", "P") {
        if cancelled {
            overlay.Destroy()
            instrGui.Destroy()
            selecting := false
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
    global selSection, selMacros, startX, startY
    global overlay, bTop, bBottom, bLeft, bRight, instrGui, configFile, cancelled

    MouseGetPos &x, &y

    x1 := Min(startX, x), y1 := Min(startY, y)
    x2 := Max(startX, x), y2 := Max(startY, y)
    w := Max(x2 - x1, 1)
    h := Max(y2 - y1, 1)

    bTop.Move(x1, y1, w, 2)
    bBottom.Move(x1, y2, w, 2)
    bLeft.Move(x1, y1, 2, h)
    bRight.Move(x2, y1, 2, h)

    if cancelled || !GetKeyState("LButton", "P") {
        SetTimer DrawRect, 0
        overlay.Destroy()
        instrGui.Destroy()
        bTop.Destroy(), bBottom.Destroy(), bLeft.Destroy(), bRight.Destroy()

        if cancelled
            return

        IniWrite x1, configFile, selSection, "x1"
        IniWrite y1, configFile, selSection, "y1"
        IniWrite x2, configFile, selSection, "x2"
        IniWrite y2, configFile, selSection, "y2"

        ShowGridDialog(selSection, selMacros)
    }
}

ShowGridDialog(section, macros) {
    global configFile

    cW := 34, cH := 22, rHdr := 22, colHdr := 18

    dlg := Gui("+AlwaysOnTop", "Grille — " section)
    dlg.SetFont("s9", "Segoe UI")
    dlg.MarginX := 12
    dlg.MarginY := 10

    macroData := []

    for idx, item in macros {
        curCols := Integer(IniRead(configFile, item.section, "cols", 12))
        curRows := Integer(IniRead(configFile, item.section, "rows", 5))
        curIgnore := IniRead(configFile, item.section, "ignore_cells", "")
        ignored := ParseIgnoreCells(curIgnore)

        ; ── séparateur entre macros
        if idx > 1
            dlg.AddText("xm y+10 w" (rHdr + curCols * cW) " 0x10")

        ; ── titre + inputs cols/rows
        dlg.AddText("xm y+8 cNavy", "▸ " item.label)
        dlg.AddText("xm y+6 0x200", "Colonnes :")
        eC := dlg.AddEdit("x+4 w40 Center", curCols)
        dlg.AddText("x+10 0x200", "Lignes :")
        eR := dlg.AddEdit("x+4 w40 Center", curRows)

        ; ── en-têtes colonnes
        dlg.AddText("xm y+10 w" rHdr " h" colHdr, "")
        loop curCols
            dlg.AddText("x+0 w" cW " h" colHdr " Center", A_Index)

        ; ── grille cliquable
        loop curRows {
            r := A_Index
            dlg.AddText("xm y+2 w" rHdr " h" cH " Right 0x200", r)
            loop curCols {
                c := A_Index
                key := c "," r
                btn := dlg.AddButton("x+0 w" cW " h" cH, ignored.Has(key) ? "✗" : "")
                btn.OnEvent("Click", MakeCellToggle(btn, key, ignored))
            }
        }

        dlg.AddButton("xm y+8 w120 h24", "↺ Actualiser").OnEvent("Click", SaveAndRefresh)

        macroData.Push({ cols: eC, rows: eR, section: item.section, ignored: ignored })
    }

    needRefresh := false
    done := false

    dlg.AddButton("xm y+10 h28 Default", "OK").OnEvent("Click", (*) => done := true)
    dlg.OnEvent("Close", (*) => done := true)
    dlg.Show()

    SaveAndRefresh(*) {
        needRefresh := true
        done := true
    }

    while !done
        Sleep 50

    for dat in macroData {
        IniWrite dat.cols.Value, configFile, dat.section, "cols"
        IniWrite dat.rows.Value, configFile, dat.section, "rows"
        ignoreStr := ""
        for key in dat.ignored
            ignoreStr .= (ignoreStr = "" ? "" : ";") key
        IniWrite ignoreStr, configFile, dat.section, "ignore_cells"
    }

    dlg.Destroy()

    if needRefresh
        ShowGridDialog(section, macros)
    else
        TrayTip section, "Zone et grille sauvegardées", 2
}

MakeCellToggle(btn, key, ignored) {
    Toggle(*) {
        if ignored.Has(key) {
            ignored.Delete(key)
            btn.Text := ""
        } else {
            ignored[key] := 1
            btn.Text := "✗"
        }
    }
    return Toggle
}

; ─────────────────────────────────────────
;  Parcours de zone
; ─────────────────────────────────────────
TraverseZone(section, ignoreSection, clickType := "left", controlKey := "ctrl", sleepTime := 180) {
    global configFile, running

    x1 := IniRead(configFile, section, "x1")
    y1 := IniRead(configFile, section, "y1")
    x2 := IniRead(configFile, section, "x2")
    y2 := IniRead(configFile, section, "y2")

    cols := IniRead(configFile, ignoreSection, "cols", 12)
    rows := IniRead(configFile, ignoreSection, "rows", 5)

    ignoreRaw := IniRead(configFile, ignoreSection, "ignore_cells", "")
    ignore := ParseIgnoreCells(ignoreRaw)

    cellW := (x2 - x1) / cols
    cellH := (y2 - y1) / rows

    modifier := (controlKey = "shift") ? "Shift" : "Ctrl"

    running := true
    Send "{" modifier " down}"

    try {
        loop rows {
            r := A_Index
            loop cols {
                if !running
                    break
                c := A_Index

                if ignore.Has(c "," r)
                    continue

                x := x1 + cellW / 2 + (c - 1) * cellW
                y := y1 + cellH / 2 + (r - 1) * cellH

                MouseMove x, y, 0

                if clickType = "right"
                    Click("Right")
                else
                    Click()
                Sleep sleepTime
            }
            if !running
                break
        }
    } finally {
        Send "{" modifier " up}"
        running := false
    }
}

; ─────────────────────────────────────────
;  Helpers
; ─────────────────────────────────────────
ParseIgnoreCells(raw) {
    result := Map()
    if (raw = "" || raw = "0")
        return result
    for _, pair in StrSplit(raw, ";") {
        parts := StrSplit(pair, ",")
        if (parts.Length = 2)
            result[Trim(parts[1]) "," Trim(parts[2])] := 1
    }
    return result
}

ReleaseModifiers() {
    ; éviter les frictions avec le relachement de la touche
    SendEvent "{Ctrl up}{Shift up}"
    SendEvent "{Ctrl down}{Shift down}"
    SendEvent "{Ctrl up}{Shift up}"
}
