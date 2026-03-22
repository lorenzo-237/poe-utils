#Requires AutoHotkey v2
#SingleInstance Force

; ===========================================================
; VARIABLES GLOBALES
; Ces variables sont accessibles partout dans le script.
; ===========================================================

global running := false       ; true = la boucle de clics est en cours
global targetX := 0           ; coordonnée X de la cible sur l'écran
global targetY := 0           ; coordonnée Y de la cible sur l'écran
global clickCount := 50       ; nombre de clics à effectuer
global coordSelected := false ; true = l'utilisateur a choisi une coordonnée
global activeHotkey := ""     ; touche d'arrêt actuellement enregistrée (format AHK interne)

; ===========================================================
; FICHIER INI
; On stocke les préférences dans un fichier .ini à côté du script.
; A_ScriptDir = le dossier où se trouve ce fichier .ahk
; ===========================================================
iniFile := A_ScriptDir "\delete_beast.ini"
defaultKey := "Alt+Z"

; Liste des 10 combinaisons proposées dans le dropdown
hotkeyList := [
    defaultKey
]

; ===========================================================
; CHARGEMENT DES PRÉFÉRENCES SAUVEGARDÉES
; IniRead lit une valeur dans le fichier INI.
; Le 4e paramètre est la valeur par défaut si la clé n'existe pas encore.
; ===========================================================
savedX := IniRead(iniFile, "Prefs", "TargetX", "0")
savedY := IniRead(iniFile, "Prefs", "TargetY", "0")
savedCount := IniRead(iniFile, "Prefs", "ClickCount", "50")
savedKey := IniRead(iniFile, "Prefs", "StopKey", defaultKey)

; On convertit les valeurs texte en nombres entiers
targetX := Integer(savedX)
targetY := Integer(savedY)
clickCount := Integer(savedCount)

; Si des coordonnées ont été sauvegardées, on considère qu'une cible est déjà choisie
if (targetX != 0 || targetY != 0)
    coordSelected := true

; ===========================================================
; CONSTRUCTION DE LA FENÊTRE (GUI)
; On crée la fenêtre qui reste toujours au premier plan (+AlwaysOnTop).
; ===========================================================
myGui := Gui("+AlwaysOnTop", "Delete Beast")
myGui.SetFont("s10")

; --- Ligne : affichage des coordonnées actuelles ---
myGui.Add("Text", "w280", "Coordonnées cible :")
; Affiche les coords sauvegardées si elles existent, sinon un message d'invite
coordLabel := myGui.Add("Text", "w280 h20",
    coordSelected ? "X: " targetX "  Y: " targetY : "Aucune coordonnée sélectionnée")

; --- Ligne : boutons Sélectionner / Lancer ---
myGui.Add("Button", "xm w135", "Sélectionner coordonnée").OnEvent("Click", SelectCoord)
myGui.Add("Button", "x+10 w135", "Lancer").OnEvent("Click", StartLoop)

; --- Ligne : champ pour le nombre de clics ---
myGui.Add("Text", "xm w80 h20", "Nb de clics :")
countEdit := myGui.Add("Edit", "x+5 w60", savedCount)  ; pré-rempli avec la valeur sauvegardée

; --- Ligne : dropdown pour choisir la touche d'arrêt ---
myGui.Add("Text", "xm w120 h20", "Touche d'arrêt :")
stopKeyDrop := myGui.Add("DropDownList", "x+5 w120", hotkeyList)
stopKeyDrop.Value := FindInList(hotkeyList, savedKey)   ; sélectionne la touche sauvegardée
; Quand l'utilisateur change la touche dans le dropdown → appelle OnHotkeyChange
stopKeyDrop.OnEvent("Change", OnHotkeyChange)

; --- Bouton d'arrêt manuel (en plus de la touche clavier) ---
myGui.Add("Button", "xm w280", "Arrêter (bouton)").OnEvent("Click", StopLoop)

myGui.OnEvent("Close", (*) => ExitApp())
myGui.Show("w300")

; On enregistre la touche qui est effectivement affichée dans le dropdown
; (pas forcément savedKey : si la touche sauvegardée n'est plus dans la liste,
;  FindInList retombe sur l'index 1, donc on utilise ce que le dropdown montre réellement)
RegisterStopHotkey(hotkeyList[stopKeyDrop.Value])

; ===========================================================
; FONCTIONS UTILITAIRES
; ===========================================================

; Trouve l'index d'une valeur dans une liste (pour sélectionner le bon item du dropdown)
FindInList(list, val) {
    for i, v in list
        if (v = val)
            return i
    return 1  ; si non trouvé, on retourne le 1er élément par défaut
}

; Enregistre la touche d'arrêt comme macro clavier globale.
; AHK utilise ^ pour Ctrl et ! pour Alt, donc on convertit le texte lisible en format interne.
; Exemple : "Ctrl+F6" devient "^F6", "Alt+F7" devient "!F7"
RegisterStopHotkey(key) {
    global activeHotkey

    ; Si une touche était déjà enregistrée, on la désactive d'abord
    ; (sinon les deux touches seraient actives en même temps)
    if (activeHotkey != "")
        Hotkey activeHotkey, "Off"

    ; Conversion du texte affiché vers le format compris par AHK
    ahkKey := StrReplace(StrReplace(key, "Ctrl+", "^"), "Alt+", "!")

    ; Hotkey(..., "On") = active cette combinaison de touches pour déclencher StopLoop
    Hotkey ahkKey, StopLoop, "On"

    ; On mémorise la touche active pour pouvoir la désactiver plus tard si besoin
    activeHotkey := ahkKey
}

; Sauvegarde toutes les préférences dans le fichier INI
SavePrefs() {
    global iniFile, targetX, targetY, clickCount, hotkeyList
    IniWrite targetX, iniFile, "Prefs", "TargetX"
    IniWrite targetY, iniFile, "Prefs", "TargetY"
    IniWrite clickCount, iniFile, "Prefs", "ClickCount"
    ; On récupère le texte affiché dans le dropdown (ex: "Ctrl+F6") et on le sauvegarde
    IniWrite hotkeyList[stopKeyDrop.Value], iniFile, "Prefs", "StopKey"
}

; ===========================================================
; ÉVÉNEMENT : changement de touche dans le dropdown
; Déclenché automatiquement quand l'utilisateur choisit une nouvelle touche.
; ===========================================================
OnHotkeyChange(*) {
    ; On réenregistre la macro avec la nouvelle touche choisie
    ; → l'ancienne est désactivée, la nouvelle prend effet immédiatement
    RegisterStopHotkey(hotkeyList[stopKeyDrop.Value])
    ; On sauvegarde le choix dans l'INI pour la prochaine session
    SavePrefs()
}

; ===========================================================
; ÉVÉNEMENT : clic sur "Sélectionner coordonnée"
; ===========================================================
SelectCoord(*) {
    global targetX, targetY, coordSelected
    myGui.Hide()                              ; cache la fenêtre pour ne pas gêner la sélection
    ToolTip "Cliquez sur la position cible..." ; affiche un message flottant sur l'écran
    KeyWait "LButton", "D"                    ; attend que l'utilisateur clique gauche (D = Down)
    MouseGetPos(&mx, &my)                     ; capture la position X/Y de la souris au moment du clic
    targetX := mx
    targetY := my
    coordSelected := true
    ToolTip                                   ; efface le message flottant
    coordLabel.Value := "X: " targetX "  Y: " targetY  ; met à jour l'affichage dans la GUI
    myGui.Show()
    SavePrefs()                               ; sauvegarde les nouvelles coordonnées
}

; ===========================================================
; ÉVÉNEMENT : clic sur "Lancer"
; ===========================================================
StartLoop(*) {
    global running, clickCount, coordSelected
    if !coordSelected {
        MsgBox "Veuillez d'abord sélectionner une coordonnée.", "Delete Beast", 48
        return
    }
    val := Integer(countEdit.Value)
    if val <= 0 {
        MsgBox "Le nombre de clics doit être supérieur à 0.", "Delete Beast", 48
        return
    }
    clickCount := val
    SavePrefs()
    running := true
    ; SetTimer appelle DoClick toutes les 650ms jusqu'à ce qu'on l'arrête
    SetTimer DoClick, 650
}

; ===========================================================
; ARRÊT DE LA BOUCLE
; Appelé soit par le bouton "Arrêter", soit par la touche clavier choisie dans le dropdown.
; Le (*) permet à la fonction d'être utilisée aussi bien comme callback GUI que comme hotkey.
; ===========================================================
StopLoop(*) {
    global running
    running := false       ; signale à DoClick de s'arrêter au prochain passage
    SetTimer DoClick, 0    ; désactive le timer (0 = arrêt immédiat du timer)
}

; ===========================================================
; FONCTION APPELÉE PAR LE TIMER : effectue un clic Ctrl+Click
; static done = variable qui persiste entre les appels (compte les clics déjà faits)
; ===========================================================
DoClick() {
    global running, targetX, targetY, clickCount
    static done := 0   ; "static" = la variable garde sa valeur d'un appel à l'autre

    ; Si on a demandé l'arrêt entre deux clics, on remet le compteur à zéro et on stoppe
    if !running {
        done := 0
        SetTimer DoClick, 0
        return
    }

    done++

    ; Si on a atteint le nombre de clics demandé, on s'arrête automatiquement
    if done > clickCount {
        done := 0
        running := false
        SetTimer DoClick, 0
        return
    }

    ; Effectue un Ctrl+Click à la position cible
    Send "{Ctrl down}"
    Click targetX, targetY
    Send "{Ctrl up}"
}
