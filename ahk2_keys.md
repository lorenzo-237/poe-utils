# AHK2 — Modificateurs & touches

## Modificateurs dans les hotkeys

| Symbole | Touche   |
|---------|----------|
| `^`     | Ctrl     |
| `+`     | Shift    |
| `!`     | Alt      |
| `#`     | Win      |

```ahk
^F1::       ; Ctrl + F1
+F1::       ; Shift + F1
!F1::       ; Alt + F1
^+F1::      ; Ctrl + Shift + F1
^!F1::      ; Ctrl + Alt + F1
^+!F1::     ; Ctrl + Shift + Alt + F1
```

---

## Envoyer des touches avec `Send`

### Modificateurs tenus pendant l'envoi
```ahk
Send "^c"           ; Ctrl + C
Send "^+s"          ; Ctrl + Shift + S
Send "!{F4}"        ; Alt + F4
Send "#d"           ; Win + D
```

### Touches spéciales entre accolades
```ahk
Send "{Enter}"
Send "{Tab}"
Send "{Escape}"
Send "{Space}"
Send "{Backspace}"
Send "{Delete}"
Send "{Home}"
Send "{End}"
Send "{PgUp}"
Send "{PgDn}"
Send "{Up}{Down}{Left}{Right}"
Send "{F1}"  ..  "{F12}"
```

### Tenir / relâcher manuellement
```ahk
Send "{Ctrl down}"
Click
Send "{Ctrl up}"

Send "{Shift down}"
Send "{End}"          ; Shift + End → sélectionne jusqu'à la fin
Send "{Shift up}"
```

### Répéter une touche N fois
```ahk
Send "{Tab 5}"        ; 5 x Tab
Send "{Left 10}"      ; 10 x flèche gauche
```

---

## Résumé rapide

```ahk
; Ctrl + A
Send "^a"

; Ctrl + Shift + Z  (redo)
Send "^+z"

; Alt + Tab
Send "!{Tab}"

; Shift + clic (sélection)
Send "{Shift down}"
Click 200, 300
Send "{Shift up}"
```
