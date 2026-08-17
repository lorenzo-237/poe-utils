#Requires AutoHotkey v2.0
#SingleInstance Force

; ===========================================================
;  MOUSE BIND — associe les boutons latéraux de la souris
;  (MB1 / MB2) à des touches clavier configurables dans
;  mouse_bind.ini
; ===========================================================
;  MB1 = bouton latéral "arrière" de la souris  (XButton1)
;  MB2 = bouton latéral "avant" de la souris    (XButton2)
;  Pour les touches simples (1, e, F1, Insert, ...), la touche
;  reste maintenue tant que le bouton souris est appuyé.
; ===========================================================

global iniFile := A_ScriptDir "\mouse_bind.ini"

if !FileExist(iniFile)
    CreateDefaultConfig()

global mb1Bound := false
global mb2Bound := false

LoadConfig()

; ── Icône et menu système ─────────────────────────────────
A_TrayMenu.Delete()
A_TrayMenu.Add("Recharger la config", (*) => LoadConfig())
A_TrayMenu.Add("Ouvrir le fichier ini", (*) => Run(iniFile))
A_TrayMenu.Add()
A_TrayMenu.Add("Quitter", (*) => ExitApp())
A_TrayMenu.Default := "Recharger la config"

; Recharge la config sans relancer le script (Ctrl+Alt+R)
^!r:: LoadConfig()

; ===========================================================
;  CHARGEMENT / (RE)LIAISON DES TOUCHES
; ===========================================================

; Lit le fichier ini et (re)lie les boutons MB1/MB2 aux touches configurées
LoadConfig(*) {
    global iniFile, mb1Bound, mb2Bound

    mb1Key := IniRead(iniFile, "Keys", "MB1", "")
    mb2Key := IniRead(iniFile, "Keys", "MB2", "")

    BindButton("XButton1", mb1Key, &mb1Bound)
    BindButton("XButton2", mb2Key, &mb2Bound)

    TrayTip "Mouse Bind",
        "MB1 → " (mb1Key = "" ? "(désactivé)" : mb1Key) "`nMB2 → " (mb2Key = "" ? "(désactivé)" : mb2Key), 2
}

; Active/désactive les hotkeys (down/up) d'un bouton souris selon la touche configurée
BindButton(button, key, &bound) {
    formatted := FormatKeySend(key)

    if formatted = "" {
        if bound {
            Hotkey "*" button, "Off"
            Hotkey "*" button " Up", "Off"
        }
        bound := false
        return
    }

    Hotkey "*" button, SendKeyStateFn(formatted, "down"), "On"
    Hotkey "*" button " Up", SendKeyStateFn(formatted, "up"), "On"
    bound := true
}

; Retourne le callback à exécuter quand le bouton souris est pressé/relâché
SendKeyStateFn(formatted, state) {
    return (*) => SendKeyState(formatted, state)
}

; Envoie la touche en maintenant l'état down/up (appui prolongé possible)
; pour les touches simples ({e}, {F1}, ...). Pour les combinaisons avec
; modificateur (^c, +{Tab}, ...), la touche est envoyée une seule fois,
; au moment de l'appui.
SendKeyState(formatted, state) {
    if RegExMatch(formatted, "^\{([A-Za-z0-9]+)\}$", &m)
        Send("{" m[1] " " state "}")
    else if state = "down"
        Send(formatted)
}

; Met la touche au format attendu par Send().
; Les valeurs déjà au format AHK (^c, {F1}, +{Tab}, ...) sont laissées
; telles quelles ; les noms simples (1, F1, Insert, e, ...) sont
; automatiquement entourés d'accolades.
FormatKeySend(key) {
    key := Trim(key)
    if key = ""
        return ""
    if RegExMatch(key, "^[\^\+!#{]")
        return key
    return "{" key "}"
}

; ===========================================================
;  CONFIGURATION PAR DÉFAUT
; ===========================================================

CreateDefaultConfig() {
    global iniFile
    content := "
    (
; ============================================================
;  mouse_bind.ini — boutons latéraux de la souris
; ============================================================
;  MB1 = bouton latéral "arrière" de la souris  (XButton1)
;  MB2 = bouton latéral "avant" de la souris    (XButton2)
;
;  Valeur = touche envoyée au clic. Exemples : 1, 2, F1, Insert,
;  Numpad1, e, ^c (Ctrl+c), +{Tab} (Shift+Tab)
;  Laisser vide pour désactiver un bouton.
;
;  Après modification, choisir "Recharger la config" dans le
;  menu de l'icône en barre des tâches (ou Ctrl+Alt+R).
; ============================================================

[Keys]
MB1=1
MB2=2
    )"
    FileAppend content, iniFile, "UTF-8"
}
