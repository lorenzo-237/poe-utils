#Requires AutoHotkey v2
#SingleInstance Force

; ─────────────────────────────────────────
;  Fenêtre principale
; ─────────────────────────────────────────
main := Gui("+Resize", "Demo AHK2 GUI")
main.SetFont("s10", "Segoe UI")
main.MarginX := 12
main.MarginY := 12

; ── Tabs ──────────────────────────────────
tabs := main.AddTab3("w460 h380", ["Contrôles", "Liste", "Overlay", "Hotkeys"])

; ════════════════════════════════════════
;  TAB 1 – Contrôles courants
; ════════════════════════════════════════
tabs.UseTab(1)

main.AddText("xm+8 y+12 w440 Section", "Champ texte + bouton")
inputText := main.AddEdit("xs w320 h24")
main.AddButton("x+6 w100 h24", "Copier").OnEvent("Click", (*) => (
    A_Clipboard := inputText.Value,
    TrayTip("Copié !", inputText.Value, 2)
))

main.AddText("xs y+12 w440 Section", "Dropdown")
combo := main.AddDropDownList("xs w200", ["Choix A", "Choix B", "Choix C"])
combo.Value := 1

main.AddText("xs y+12", "Checkbox + Radio")
cb1 := main.AddCheckbox("xs", "Option 1")
cb2 := main.AddCheckbox("x+12", "Option 2")
r1  := main.AddRadio("xs y+6", "Mode A")
r2  := main.AddRadio("x+12", "Mode B")
r1.Value := 1

main.AddText("xs y+12 w440 Section", "Slider + affichage valeur")
slider   := main.AddSlider("xs w300 Range0-100", 50)
lblSlide := main.AddText("x+12 w60", "Val: 50")
slider.OnEvent("Change", (*) => lblSlide.Value := "Val: " slider.Value)

main.AddText("xs y+12 w440 Section", "Progress bar")
prog := main.AddProgress("xs w420 h16 Range0-100 cGreen Background404040", 0)
main.AddButton("xs y+4 w100", "Simuler").OnEvent("Click", SimulateProgress.Bind(prog))

main.AddText("xs y+12 w440 Section", "Résumé des valeurs")
main.AddButton("xs w120 h28 +Default", "Lire les valeurs").OnEvent("Click", ReadValues)

; ════════════════════════════════════════
;  TAB 2 – ListView
; ════════════════════════════════════════
tabs.UseTab(2)

main.AddText("xm+8 y+12", "ListView – clic droit pour menu contextuel")
lv := main.AddListView("xs w440 h260 +Grid -Multi", ["#", "Nom", "Valeur", "Statut"])
lv.ModifyCol(1, 40)
lv.ModifyCol(2, 160)
lv.ModifyCol(3, 100)
lv.ModifyCol(4, 100)

loop 6 {
    lv.Add(, A_Index, "Item " A_Index, Round(Random(1, 999)), "OK")
}

lv.OnEvent("ContextMenu", LvContextMenu)

main.AddButton("xs y+6 w100", "+ Ajouter").OnEvent("Click", (*) => (
    lv.Add(, lv.GetCount() + 1, "Nouveau", Round(Random(1, 999)), "NEW")
))
main.AddButton("x+6 w100", "Supprimer").OnEvent("Click", (*) => (
    (row := lv.GetNext()) ? lv.Delete(row) : 0
))
main.AddButton("x+6 w100", "Tout vider").OnEvent("Click", (*) => lv.Delete())

; ════════════════════════════════════════
;  TAB 3 – Overlay / ToolTip
; ════════════════════════════════════════
tabs.UseTab(3)

main.AddText("xm+8 y+12 w440", "Overlay : fenêtre sans bordure, toujours au-dessus")
main.AddButton("xs y+8 w140", "Overlay 3s").OnEvent("Click", ShowOverlay)
main.AddButton("x+8 w140", "ToolTip 3s").OnEvent("Click", (*) => (
    ToolTip("Tooltip flottant !"),
    SetTimer(() => ToolTip(), -3000)
))
main.AddButton("x+8 w140", "Tray notification").OnEvent("Click", (*) =>
    TrayTip("Titre", "Contenu de la notif", 3)
)

main.AddText("xs y+20 w440 Section", "Overlay avec texte personnalisé :")
ovInput := main.AddEdit("xs w300 h24", "Mon texte overlay")
main.AddButton("x+6 w100 h24", "Afficher").OnEvent("Click", (*) => ShowOverlayText(ovInput.Value))

; ════════════════════════════════════════
;  TAB 4 – Hotkeys dynamiques
; ════════════════════════════════════════
tabs.UseTab(4)

main.AddText("xm+8 y+12 w440", "Activer / désactiver des hotkeys depuis l'UI")

hkEnabled := false
btnHK := main.AddButton("xs y+8 w160 h30", "Activer ^J (test)")
btnHK.OnEvent("Click", ToggleHotkey)

main.AddText("xs y+12 w440", "Hotkey personnalisé :")
hkEdit := main.AddEdit("xs w160 h24", "^k")
main.AddButton("x+6 w160 h24", "Assigner → MsgBox").OnEvent("Click", AssignCustomHK)

main.AddText("xs y+20 w440 0x10")  ; séparateur HR

main.AddText("xs y+8 w440", "Suspend tous les hotkeys :")
main.AddButton("xs y+4 w120 h28", "Suspendre").OnEvent("Click", (*) => (Suspend(true),  TrayTip("Hotkeys", "Suspendus", 2)))
main.AddButton("x+6 w120 h28",  "Reprendre").OnEvent("Click", (*) => (Suspend(false), TrayTip("Hotkeys", "Actifs", 2)))

; ── Barre de statut ───────────────────────
tabs.UseTab()
sb := main.AddStatusBar()
sb.SetText("  Prêt")

main.OnEvent("Close", (*) => ExitApp())
main.Show("w484 h440")

; ─────────────────────────────────────────
;  Handlers
; ─────────────────────────────────────────
ReadValues(*) {
    global combo, cb1, cb2, r1, slider
    msg := "Dropdown : "  combo.Text   "`n"
        .  "Option 1  : " (cb1.Value ? "oui" : "non") "`n"
        .  "Option 2  : " (cb2.Value ? "oui" : "non") "`n"
        .  "Radio     : " (r1.Value   ? "A" : "B")    "`n"
        .  "Slider    : " slider.Value
    MsgBox msg, "Valeurs", 64
}

SimulateProgress(progCtrl, *) {
    progCtrl.Value := 0
    loop 20 {
        Sleep 50
        progCtrl.Value := A_Index * 5
    }
}

LvContextMenu(ctrl, item, isRClick, x, y) {
    if !item
        return
    m := Menu()
    m.Add("Modifier", (*) => MsgBox("Modifier ligne " item))
    m.Add("Supprimer", (*) => ctrl.Delete(item))
    m.Show()
}

ShowOverlay(*) {
    ShowOverlayText("Overlay AHK2 !")
}

ShowOverlayText(txt) {
    ov := Gui("-Caption +AlwaysOnTop +ToolWindow")
    ov.SetFont("s18 bold", "Segoe UI")
    ov.BackColor := "202020"
    ov.MarginX := 20
    ov.MarginY := 14
    lbl := ov.AddText("cWhite", txt)
    ov.Show("NoActivate")
    SetTimer(() => ov.Destroy(), -3000)
}

ToggleHotkey(*) {
    global hkEnabled, btnHK
    hkEnabled := !hkEnabled
    if hkEnabled {
        Hotkey "^j", (*) => MsgBox("Ctrl+J déclenché !")
        btnHK.Text := "Désactiver ^J"
        sb.SetText("  Hotkey ^J actif")
    } else {
        Hotkey "^j", "Off"
        btnHK.Text := "Activer ^J (test)"
        sb.SetText("  Hotkey ^J désactivé")
    }
}

customHK := ""
AssignCustomHK(*) {
    global customHK, hkEdit
    try {
        if customHK != ""
            Hotkey customHK, "Off"
        customHK := hkEdit.Value
        Hotkey customHK, (*) => MsgBox("Hotkey '" customHK "' !")
        sb.SetText("  Hotkey '" customHK "' assigné")
    } catch as e {
        MsgBox "Hotkey invalide : " e.Message
    }
}
